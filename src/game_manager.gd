class_name GameManager
extends Node

signal on_paused()
signal on_resumed()
signal on_cutscene_fade()
signal on_accept_pressed()
signal on_cutscene_transition()

@export var starting_level: PackedScene = null
@export var music_player: MusicPlayer = null
@export var camera: Camera2D = null
@export var hero: Hero = null
@export var sfx_player: AudioStreamPlayer = null
@export var cutscene_overlay: Control = null
@export var cutscene_image: TextureRect = null
@export var cutscene_fade_time: float = 1.0
@export var default_foreground_palette: Palette = null
@export var default_background_palette: Palette = null
@export var _foreground_palette: Palette = null
@export var _background_palette: Palette = null

var elapsed_time: float = 0

var current_level: Level = null
var _is_paused: bool = false
var _cutscene_fade_delta: float = 0
var _cutscene_fading: float = 0
var _cutscene_transition: bool = false

var is_paused: bool:
	get: return _is_paused

var foreground_palette: Palette:
	get: return _foreground_palette
	set(val):
		_foreground_palette = val
		apply_foreground_palette(val)

var background_palette: Palette:
	get: return _background_palette
	set(val):
		_background_palette = val
		apply_background_palette(val)

func _search_for_level() -> void:
	for child in get_tree().root.get_children():
		var level := Component.find_uninitialized_component(child, Level) as Level
		if level:
			print("Found level '%s'" % [level.level_title])
			Level.start_level(level)
			break

func _search_for_hero() -> void:
	for child in get_tree().root.get_children():
		if child is Hero:
			hero = child
			
		for child2 in child.get_children():
			if child2 is Hero:
				hero = child2
			if hero: break
			
		if hero: break
		
	if hero:
		print("Found hero '%s'" % [hero.name])

func _search_for_camera() -> void:
	for child in get_tree().root.get_children():
		if child is Camera2D:
			camera = child
			
		for child2 in child.get_children():
			if camera and child2 is Camera2D:
				camera = child2
			if camera: break
			
		if camera: break

	if camera:
		camera.reparent.call_deferred(get_tree().root)
		print("Found camera")

func _handle_cutscene_fade(delta: float) -> void:
	_cutscene_fade_delta += _cutscene_fading * delta / cutscene_fade_time
	
	if _cutscene_transition and _cutscene_fading < 0:
		if _cutscene_fade_delta <= 0.5:
			_cutscene_fading *= -1
			_cutscene_transition = false
			_cutscene_fade_delta = 0.5
			on_cutscene_transition.emit()
			return
	
	if _cutscene_fade_delta >= 1:
		_cutscene_fade_delta = 1
		_cutscene_fading = 0
		on_cutscene_fade.emit()
	elif _cutscene_fade_delta <= 0:
		_cutscene_fade_delta = 0
		_cutscene_fading = 0
		get_tree().paused = false
	
	if _cutscene_fading < 0:
		if _cutscene_fade_delta <= 0.5:
			if get_tree().paused:
				get_tree().paused = false
	
	var fade := _cutscene_fade_delta * 2
	var fade_a := clampf(fade, 0, 1)
	music_player.audio_player.volume_linear = 1 - fade_a
	cutscene_overlay.modulate.a = fade_a
	cutscene_image.modulate.a = clampf(fade - 1, 0, 1)

func _ready() -> void:
	if not hero: _search_for_hero()
	if not camera: _search_for_camera()
	if not current_level: _search_for_level()
	
	if hero:
		hero.reparent.call_deferred(get_tree().root)
		if camera:
			var cam_follow := Component.get_component(camera, CameraFollow) as CameraFollow
			if cam_follow:
				cam_follow.target = hero
	
	print("Game manager ready")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and event.is_action("ui_accept"):
		on_accept_pressed.emit()
	if event.is_pressed() and event.is_action("admin_win_level"):
		win_level()
	if event.is_pressed() and event.is_action("pause_game"):
		if is_paused: resume()
		else: 
			var hero_death: Death = Component.get_component(hero, Death)
			if hero_death and hero_death.is_dead:
				restart_level()
			else: pause()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not _is_paused:
		elapsed_time += delta
	if _cutscene_fading != 0:
		_handle_cutscene_fade(delta)

func play_sound(audio: AudioStream):
	sfx_player.stream = audio
	sfx_player.play()

func fade_to_cutscene(image: Texture2D, hard_cut: bool = false) -> void:
	cutscene_overlay.modulate.a = 0
	cutscene_image.modulate.a = 0
	cutscene_overlay.get_canvas_layer_node().visible = true
	cutscene_image.texture = image
	_cutscene_fading = 1
	_cutscene_fade_delta = 0
	if hard_cut:
		_cutscene_fade_delta = 1
	get_tree().paused = true

func fade_transition_cutscene(image: Texture2D, hard_cut: bool = false, sfx: AudioStream = null) -> void:
	if _cutscene_transition: return
	
	if sfx:
		play_sound(sfx)
		
	if hard_cut:
		cutscene_image.texture = image
		return
	
	cutscene_overlay.modulate.a = 1
	cutscene_image.modulate.a = 1
	_cutscene_fading = -1
	_cutscene_fade_delta = 1
	_cutscene_transition = true
	
	await on_cutscene_transition
	cutscene_image.texture = image

func fade_away_cutscene() -> void:
	cutscene_overlay.modulate.a = 1
	cutscene_image.modulate.a = 1
	_cutscene_fading = -1
	_cutscene_fade_delta = 1

func apply_foreground_palette(palette: Palette = foreground_palette) -> void:
	for layer in current_level.palette_gfx_foreground:
		var swapper := Component.get_component(layer, PaletteSwapper) as PaletteSwapper
		if not swapper:
			swapper = PaletteSwapper.new()
			swapper._entity = layer
			swapper.gfx_root = layer
			swapper.original_palette = Game.default_foreground_palette
			layer.add_child(swapper)
		swapper.current_palette = palette
		if swapper.is_node_ready():
			swapper.apply_palette()
		else:
			swapper.ready.connect(swapper.apply_palette, CONNECT_ONE_SHOT)

func apply_background_palette(palette: Palette = background_palette) -> void:
	for layer in current_level.palette_gfx_background:
		var swapper := Component.get_component(layer, PaletteSwapper) as PaletteSwapper
		if not swapper:
			swapper = PaletteSwapper.new()
			swapper._entity = layer
			swapper.gfx_root = layer
			swapper.original_palette = Game.default_background_palette
			layer.add_child(swapper)
		swapper.current_palette = palette
		if swapper.is_node_ready():
			swapper.apply_palette()
		else:
			swapper.ready.connect(swapper.apply_palette, CONNECT_ONE_SHOT)

func restart_level() -> void:
	
	# revive hero
	var hero_death: Death = Component.get_component(hero, Death)
	if hero_death and hero_death.is_dead:
		var health: Health = Component.get_component(hero, Health)
		health.health = health.max_health
	
	# restart level
	var level_node := load(current_level.entity.scene_file_path).instantiate() as Node2D
	var level_reset: Level = Component.find_uninitialized_component(
		level_node,
		Level
	)
	Level.start_level(level_reset)

func win_level() -> void:
	var portal: LevelPortal = null
	for child in current_level.get_children():
		if child is Area2D:
			if Component.find_uninitialized_component(child, LevelPortal):
				portal = Component.find_uninitialized_component(child, LevelPortal)
	if not portal:
		for child in current_level.entity.get_children():
			if child is Area2D:
				if Component.find_uninitialized_component(child, LevelPortal):
					portal = Component.find_uninitialized_component(child, LevelPortal)
	if not portal: return
	hero.global_position = (portal.entity as Node2D).global_position

func pause() -> void:
	if _is_paused: return
	
	get_tree().paused = true
	
	_is_paused = true
	on_paused.emit()

func resume() -> void:
	if not _is_paused: return
	
	get_tree().paused = false
	
	var input: InputController = Component.get_component(hero, InputController)
	if input: 
		input.reset_input()
	
	_is_paused = false
	on_resumed.emit()
