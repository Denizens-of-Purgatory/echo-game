class_name Hero
extends Actor

@export var input_controller: InputController = null
@export var ladder_user: LadderUser = null

func _ready() -> void:
	super._ready()
	if is_instance_valid(Game.hero) and not Game.hero == self:
		push_warning("Multiple hero nodes cannot exist in the game at once")
		queue_free()
	else:
		Game.hero = self

func _on_die() -> void:
	ladder_user.stop_climbing()

	var movement_vec: MovementVector = Component.get_component(self, MovementVector)
	if movement_vec: movement_vec.movement_vector = Vector2.ZERO

	var screen := get_tree().get_first_node_in_group("death_screen") as DeathScreen
	if screen:
		screen.show_death()

func _on_revive() -> void:
	pass
