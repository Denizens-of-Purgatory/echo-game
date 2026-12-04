class_name Level
extends Component

static func convert_to_level(node: Node) -> Level:
	var level := Component.find_uninitialized_component(node, Level) as Level
	if not level:
		level = Level.new()
		level._entity = node
		node.add_child(level)
	
	# search for player to use as spawn point
	if not level.spawn_point:
		for child in node.get_children():
			if child is Hero:
				level.spawn_point = child
				break
	
	# convert spawn point to to plain 2D Node
	if level.spawn_point is Hero:
		var new_spawn_point := Node2D.new()
		level.add_child(new_spawn_point)
		new_spawn_point.global_position = level.spawn_point.global_position
		level.spawn_point = new_spawn_point
	
	# remove any cameras
	if Game.camera:
		for child in node.get_children():
			if child is Camera2D:
				child.queue_free()
	
	return level

static func load_level(scene: PackedScene) -> Level:
	var level_node: Node = scene.instantiate()
	var level := Component.find_uninitialized_component(level_node, Level)
	if level == null:
		level = convert_to_level(level_node)
	return level

static func start_level(level: Level) -> void:
	# unload the previous level and set the new level
	if is_instance_valid(Game.current_level):
		Game.current_level.on_end.emit()
		Game.current_level.entity.queue_free()
	Game.current_level = level
	
	# add the level to the scene
	if not level.entity.get_parent():
		Game.get_tree().root.add_child.call_deferred(level.entity)
		Game.get_tree().root.move_child.call_deferred(level.entity, 1)
	
	# start the next level
	Game.hero.global_position = level.spawn_point.global_position
	if level.foreground_palette: Game.foreground_palette = level.foreground_palette
	if level.background_palette: Game.background_palette = level.background_palette
	level.on_start.emit()
	
	print("Starting level: %s" % [level.level_title])
	
	# reset input and teleport camera to hero
	var input_controller: InputController = Component.get_component(Game.hero, InputController)
	if input_controller:
		input_controller.reset_input()
	if Game.camera:
		var follow: CameraFollow = Component.get_component(Game.camera, CameraFollow)
		if follow:
			follow.teleport_to_target()
		

signal on_start()
signal on_end()

@export var level_title: String = "Default Level Name"
@export var spawn_point: Node2D = null
@export var foreground_palette: Palette = null
@export var background_palette: Palette = null
@export var palette_gfx_foreground: Array[CanvasItem] = []
@export var palette_gfx_background: Array[CanvasItem] = []

var elapsed_time: float = 0

func _ready() -> void:
	if false: on_end.emit() # just to silence the false compiler warning
	
	# assert only properly loaded levels are added to the scene
	assert(Game.current_level == self)

func _process(delta: float) -> void:
	elapsed_time += delta
