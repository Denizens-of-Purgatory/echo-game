class_name HeroSfx
extends Component

@export var footstep_stream: AudioStreamPlayer = null
@export var hurt_stream: AudioStreamPlayer = null
@export var death_stream: AudioStreamPlayer = null
@export var jump_stream: AudioStreamPlayer = null
@export var ground_jump_stream: AudioStreamPlayer = null
@export var dash_stream: AudioStreamPlayer = null
@export var ground_impact_stream: AudioStreamPlayer = null
@export var footstep_interval: float = 0.5

var _playing_footsteps: bool = false
var _footstep_wait: float = 0
var _death_comp: Death = null
var _ground_detection: GroundDetection = null
var _movement_vector: MovementVector = null

var death: Death:
	get:
		if not _death_comp:
			_death_comp = Component.get_component(entity, Death)
		return _death_comp

var ground_detection: GroundDetection:
	get:
		if not _ground_detection:
			_ground_detection = Component.get_component(entity, GroundDetection)
		return _ground_detection

var movement_vector: MovementVector:
	get:
		if not _movement_vector:
			_movement_vector = Component.get_component(entity, MovementVector)
		return _movement_vector

func _ready() -> void:
	death.on_die.connect(play_death)
	
	var damageable := Component.get_component(entity, Damageable) as Damageable
	damageable.on_damaged_noarg.connect(play_hurt)

	var jump := Component.get_component(entity, GroundJump) as GroundJump
	jump.on_jump_begin.connect(play_jump)
	
	var dash := Component.get_component(entity, Dash) as Dash
	dash.on_dash_start.connect(play_dash)

func _process(delta: float) -> void:
	_handle_footsteps(delta)
	if ground_detection:
		if not ground_detection.was_on_ground():
			if ground_detection.is_on_ground():
				play_ground_impact()

func _handle_footsteps(delta: float) -> void:
	if movement_vector and ground_detection:
		if ground_detection.is_on_ground() and absf(movement_vector.movement_vector.x) > 0.1:
			play_footsteps()
	if _footstep_wait > 0:
		_footstep_wait -= delta
	if not _playing_footsteps: return
	if _footstep_wait <= 0:
		footstep_stream.play(0)
		_playing_footsteps = false
		_footstep_wait = footstep_interval

func play_ground_impact() -> void:
	if death.is_dead: return
	ground_impact_stream.play()

func play_footsteps() -> void:
	if death.is_dead: return
	_playing_footsteps = true

func play_jump() -> void:
	if death.is_dead: return
	if ground_detection.is_on_ground() or ground_detection.was_on_ground():
		play_ground_jump()
	else:
		play_air_jump()

func play_ground_jump() -> void:
	if death.is_dead: return
	ground_jump_stream.play(0)

func play_air_jump() -> void:
	if death.is_dead: return
	jump_stream.play(0)

func play_dash() -> void:
	if death.is_dead: return
	dash_stream.play(0)

func play_death() -> void:
	death_stream.play(0)

func play_hurt() -> void:
	if death.is_dead: return
	hurt_stream.play()
