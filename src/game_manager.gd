class_name GameManager
extends Node

signal on_paused()
signal on_resumed()

@export var music_player: MusicPlayer = null
@export var camera: Camera2D = null
@export var hero: Hero = null
@export var default_foreground_palette: Palette = null
@export var _foreground_palette: Palette = null

var elapsed_time: float = 0

var current_level: Level = null
var _is_paused: bool = false

var is_paused: bool:
	get: return _is_paused

var foreground_palette: Palette:
	get: return _foreground_palette
	set(val):
		_foreground_palette = val
		apply_foreground_palette(val)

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

func pause() -> void:
	if _is_paused: return
	
	get_tree().paused = true
	
	_is_paused = true
	on_paused.emit()

func resume() -> void:
	if not _is_paused: return
	
	get_tree().paused = false
	
	_is_paused = false
	on_resumed.emit()
