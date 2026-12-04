class_name DeathScreen
extends CanvasLayer

@onready var root: Control = %Root
@onready var respawn_button: Button = %RespawnButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("death_screen")
	root.hide()
	respawn_button.pressed.connect(_on_respawn_pressed)


@export var show_delay: float = 1.5

var _showing := false


func show_death() -> void:
	if _showing:
		return
	_showing = true

	# let the death animation / moment play out first
	await get_tree().create_timer(show_delay, true).timeout

	Game.pause()
	root.show()
	respawn_button.grab_focus()


func _on_respawn_pressed() -> void:
	root.hide()
	_showing = false

	var hero: Hero = Game.hero
	if is_instance_valid(hero):
		var health := Component.get_component(hero, Health) as Health
		if health:
			health.health = health.max_health

	Game.resume()

	var level_path: String = owner.scene_file_path   # e.g. "res://levels/level_02.tscn"
	Level.start_level(Level.load_level(load(owner.scene_file_path)))
