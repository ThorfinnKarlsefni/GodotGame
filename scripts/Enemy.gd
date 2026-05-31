extends CharacterBody2D

signal defeated(enemy: Node)

@export var speed: float = 180.0
@export var target_path: NodePath
@export var contact_damage: int = 1

var target: Node2D
	
func _ready() -> void:
	if target_path != NodePath():
		target = get_node_or_null(target_path) as Node2D

	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(_delta: float) -> void:
	if target == null or not is_instance_valid(target):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := global_position.direction_to(target.global_position)
	velocity = direction * speed
	move_and_slide()
	_deal_contact_damage()

func _deal_contact_damage() -> void:
	for index in range(get_slide_collision_count()):
		var collision := get_slide_collision(index)
		var collider := collision.get_collider()
		if collider == null:
			continue

		var player_health: Node = collider.get_node_or_null("PlayerHealth")
		if player_health != null and player_health.has_method("take_damage"):
			player_health.take_damage(contact_damage)
			break

func defeat() -> void:
	defeated.emit(self)
	queue_free()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		defeat()
