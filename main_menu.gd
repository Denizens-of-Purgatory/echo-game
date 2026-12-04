extends Control

@onready var play_button: Button = %PlayButton
@onready var cutscene = %Cutscene
@onready var eyes_open: TextureRect = %EyesOpen
@onready var eyes_closed: TextureRect = %EyesClosed
@onready var dialogue_box: DialogueBox = %DialogueBox
@onready var intro: DialogueTrigger = %Intro

var blinking := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.pause()

	cutscene.visible = false
	eyes_open.hide()
	eyes_closed.hide()
	intro.monitoring = false   # we only use it as a holder for the lines

	play_button.pressed.connect(_on_play_pressed)
	play_button.grab_focus()


func _on_play_pressed() -> void:
	play_button.hide()

	if intro.lines.is_empty():
		_end_intro()
		return

	var data: Array = []
	for line in intro.lines:
		data.append({
			"name": line.speaker_name,
			"portrait": line.portrait,
			"text": line.text,
		})
	cutscene.layer = 100
	cutscene.visible = true
	_start_blinking()
	dialogue_box.start(data)
	await dialogue_box.dialogue_finished
	_end_intro()


func _start_blinking() -> void:
	blinking = true
	while blinking:
		eyes_open.show()
		eyes_closed.hide()
		await get_tree().create_timer(randf_range(0.4, 1.0)).timeout
		if not blinking:
			return
		eyes_open.hide()
		eyes_closed.show()
		await get_tree().create_timer(0.12).timeout


func _end_intro() -> void:
	blinking = false
	cutscene.visible = false   # hides eyes and dialogue box together

	Game.resume()
	Level.start_level(Level.load_level(Game.starting_level))
	queue_free()
