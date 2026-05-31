extends Area2D

@export var speed: float = 720.0
@export var lifetime: float = 1.0
@export var damage: int = 1

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func setup(start_position: Vector2, travel_direction: Vector2) -> void:
	global_position = start_position
	direction = travel_direction.normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("enemies"):
		return

	if body.has_method("take_damage"):
		body.call("take_damage", damage)
	elif body.has_method("defeat"):
		body.call("defeat")
	else:
		body.queue_free()

	queue_free()
