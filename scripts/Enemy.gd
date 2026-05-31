extends CharacterBody2D

@export var speed: float = 180.0
@export var target_path: NodePath

var target: Node2D
	
func _ready() -> void:
	if target_path != NodePath():
		target = get_node_or_null(target_path) as Node2D

	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(_delta: float) -> void:
	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := global_position.direction_to(target.global_position)
	velocity = direction * speed
	move_and_slide() 
