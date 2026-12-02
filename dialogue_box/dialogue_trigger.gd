class_name DialogueTrigger
extends Area2D

## The lines this trigger will play, in order.
@export var lines: Array[DialogueLine] = []
## If true, the trigger only fires once, then removes itself.
@export var one_shot: bool = true
## If true, plays as soon as the level loads instead of waiting for the player.
@export var play_on_start: bool = false

var _box: DialogueBox


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if play_on_start:
		# wait a frame so the DialogueBox has finished its own _ready
		await get_tree().process_frame
		_play()


func _on_body_entered(body: Node2D) -> void:
	print("DialogueTrigger: body entered -> ", body.name)
	if not body.is_in_group("player"):
		print("  not in group 'player', ignoring")
		return
	_play()


func _play() -> void:
	# look the box up now, not in _ready, because the box may not be ready yet
	_box = get_tree().get_first_node_in_group("dialogue_box") as DialogueBox
	if _box == null:
		push_warning("DialogueTrigger: no DialogueBox found in group 'dialogue_box'.")
		return
	if _box.visible or lines.is_empty():
		print("  box already open or no lines set")
		return

	var data: Array = []
	for line in lines:
		data.append({
			"portrait": line.portrait,
			"text": line.text,
		})
	_box.start(data)

	if one_shot:
		# defer so we don't change physics state mid-callback
		set_deferred("monitoring", false)
		_box.dialogue_finished.connect(queue_free, CONNECT_ONE_SHOT)
