class_name InputController
extends Component

@export var control_moveRight: StringName = &"move_right"
@export var control_moveLeft: StringName = &"move_left"
@export var control_moveDown: StringName = &"move_down"
@export var control_moveUp: StringName = &"move_up"
@export var control_jump: StringName = &"jump"
@export var control_melee: StringName = &"melee"
@export var control_dash: StringName = &"dash"

@export var use_projectile: bool = false

var movement: Movement = null
var jumping: GroundJump = null
var dash: Dash = null
var ladder_user: LadderUser = null
var death: Death = null

var last_horizontal_facing_direction: float = 1
var action_ids: Array[StringName] = []
var action_pressed_map: Dictionary[StringName, bool] = {}

func _ready() -> void:
	action_ids = [
		control_moveLeft, 
		control_moveRight,
		control_moveDown,
		control_moveUp,
		control_jump,
		control_melee,
		control_dash,
	]
	movement = Component.get_component(entity, GroundMovement)
	jumping = Component.get_component(entity, GroundJump)
	dash = Component.get_component(entity, Dash)
	ladder_user = Component.get_component(entity, LadderUser)
	death = Component.get_component(entity, Death)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_type():
		for id in action_ids:
			if event.is_action(id):
				action_pressed_map.set(id, event.is_pressed())

func _process(_delta: float) -> void:
	var move_input: Vector2 = Vector2.ZERO
	if not dash or not dash.is_dashing():
		if is_action_pressed(control_moveLeft):
			move_input.x -= 1
		if is_action_pressed(control_moveRight):
			move_input.x += 1
		if is_action_pressed(control_moveDown):
			move_input.y += 1
		if is_action_pressed(control_moveUp):
			move_input.y -= 1
		movement.move(move_input)
	
	## store last input direction along the horizontal axis
	if move_input.x < 0:
		last_horizontal_facing_direction = -1
	elif move_input.x > 0:
		last_horizontal_facing_direction = 1
	
	if is_action_pressed(control_melee):
		if use_projectile:
			var attack := get_component(entity, ProjectileAttack) as ProjectileAttack
			attack.attack()
		else:
			var melee := get_component(entity, MeleeAttack) as MeleeAttack
			melee.begin_attack()
	
	if jumping and is_action_pressed(control_jump):
		jumping.jump()
	
	if dash and is_action_pressed(control_dash):
		if ladder_user and ladder_user.is_climbing():
			ladder_user.stop_climbing()
		dash.dash(last_horizontal_facing_direction)

func is_action_pressed(action_id: StringName) -> bool:
	if DialogueBox.is_active or death.is_dead:
		return false
	return action_pressed_map.get(action_id, false)

func reset_input() -> void:
	for key in action_pressed_map.keys():
		action_pressed_map.set(key, false)
