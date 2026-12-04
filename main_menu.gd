extends Control

@onready var play_button: Button = %PlayButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.pause()
	play_button.pressed.connect(_on_play_pressed)
	play_button.grab_focus()

func _on_play_pressed() -> void:
	Game.resume()
	Level.start_level(Level.load_level(Game.starting_level))
	queue_free()
