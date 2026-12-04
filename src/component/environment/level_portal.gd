class_name LevelPortal
extends Component

signal on_cutscenes_finished()
signal on_progress_cutscene()

@export var next_level_scene: PackedScene = null
@export var cutscenes: Array[Texture2D] = []
@export var cutscene_hard_transition: bool = false
@export var cutscene_sfx: AudioStream = null
@export var cutscene_lines: Array[DialogueLine] = []

var _cutscene_index: int = 0
var _cutscenes_finished: bool = false

func _ready() -> void:
	assert(entity is Area2D)
	var area := entity as Area2D
	area.body_entered.connect(_on_body_entered)

func _enter_tree() -> void:
	Game.on_accept_pressed.connect(on_progress_cutscene.emit)

func _exit_tree() -> void:
	Game.on_accept_pressed.disconnect(on_progress_cutscene.emit)

func _on_body_entered(body: Node2D) -> void:
	if not body is Hero: return
	if cutscenes.size() > 0:
		Game.fade_to_cutscene(cutscenes[0])
		Game.on_cutscene_fade.connect(_on_cutscene_shown, CONNECT_ONE_SHOT)
	else:
		_goto_next_level()

func _handle_cutscene_transitions() -> void:
	while _cutscene_index < cutscenes.size():
		await on_progress_cutscene
		_cutscene_index += 1
		if _cutscene_index < cutscenes.size():
			Game.fade_transition_cutscene(
				cutscenes[_cutscene_index], 
				cutscene_hard_transition, 
				cutscene_sfx
			)
	_cutscenes_finished = true
	on_cutscenes_finished.emit()

func _on_cutscene_shown() -> void:
	_handle_cutscene_transitions()
	var box := get_tree().get_first_node_in_group("dialogue_box") as DialogueBox
	if box and not cutscene_lines.is_empty():
		box.start(cutscene_lines.map(func(l): return {"portrait": l.portrait, "text": l.text}))
		await box.dialogue_finished
		on_progress_cutscene.emit()
	if not _cutscenes_finished:
		await on_cutscenes_finished
	Game.fade_away_cutscene()
	_goto_next_level()

func _goto_next_level() -> void:
	var level_scene = next_level_scene
	if not level_scene: level_scene = Game.starting_level
	var level := Level.load_level(level_scene)
	Level.start_level(level)
