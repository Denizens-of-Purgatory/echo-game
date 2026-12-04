class_name RisingTerrain
extends Component

@export var speed: float = 10

var entity2d: Node2D:
	get: return entity as Node2D

func _physics_process(delta: float) -> void:
	if DialogueBox.is_active: return
	
	var death := Component.get_component(Game.hero, Death) as Death
	if death.is_dead: return
		
	entity2d.global_position += Vector2.UP * speed * delta
