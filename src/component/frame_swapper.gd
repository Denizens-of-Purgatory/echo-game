class_name FrameSwapper
extends Component

@export var sprite: Sprite2D = null
@export var frame_numbers: Array[int] = [0]
@export var frame_rate: int = 12

var anim_delta: float = 0

func _process(delta: float) -> void:
	anim_delta += delta * frame_rate
	while anim_delta > frame_numbers.size():
		anim_delta -= frame_numbers.size()
	
	var frame_index = frame_numbers[floori(anim_delta)]
	sprite.frame = frame_index
