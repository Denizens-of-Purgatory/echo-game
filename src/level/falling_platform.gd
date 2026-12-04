
extends StaticBody2D

# Disappear Timer
@export var disappear_delay: float = 2.0

# Respawn Timer
@export var respawn_delay: float = 5.0

# Rumble Settings
@export var rumble_duration: float = 1.5
@export var rumble_strength: float = 2.0

@export var cracking_audio: AudioStreamPlayer = null
@export var breaking_audio: AudioStreamPlayer = null

@onready var tiles: TileMapLayer = $TileMapLayer
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var trigger: Area2D = $TopTrigger

var activated: bool = false
var rumbling: bool = false

var original_tile_position: Vector2


func _ready() -> void:
	original_tile_position = tiles.position
	trigger.body_entered.connect(_on_trigger_entered)


# Shake the platform visually
func _process(_delta: float) -> void:
	if rumbling:
		tiles.position = original_tile_position + Vector2(
			randf_range(-rumble_strength, rumble_strength),
			randf_range(-rumble_strength, rumble_strength)
		)


func _on_trigger_entered(body: Node2D) -> void:
	if activated or not body.is_in_group("player"):
		return

	activated = true

	# Rumble Start
	var shake_time: float = minf(
		maxf(rumble_duration, 0.0),
		maxf(disappear_delay, 0.0)
	)

	var wait_time: float = maxf(
		0.0, disappear_delay - shake_time
	)

	# Wait before starting the rumble
	if wait_time > 0:
		await get_tree().create_timer(wait_time).timeout

	if not is_inside_tree():
		return

	# Start rumbling
	cracking_audio.play()
	if shake_time > 0:
		rumbling = true

		await get_tree().create_timer(shake_time).timeout

	if not is_inside_tree():
		return

	# Stop rumbling
	rumbling = false
	tiles.position = original_tile_position

	# Hide platform and disable collision
	breaking_audio.play()
	tiles.hide()
	collision.set_deferred("disabled", true)


	# Respawn platform
	if respawn_delay > 0:
		await get_tree().create_timer(respawn_delay).timeout

		if not is_inside_tree():
			return

		collision.set_deferred("disabled", false)
		tiles.position = original_tile_position
		tiles.show()

		activated = false
