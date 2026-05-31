extends CharacterBody2D

@export var speed: float = 500.0
@export var arena_bounds: Rect2 = Rect2(18, 18, 1244, 684)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	velocity = direction * speed
	move_and_slide()
	global_position = global_position.clamp(arena_bounds.position, arena_bounds.end)
