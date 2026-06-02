extends CharacterBody2D

signal defeated(enemy: Node)
signal damaged(position: Vector2)

@export var speed: float = 180.0
@export var target_path: NodePath
@export var contact_damage: int = 1
@export var max_health: int = 3
@export var experience_reward: int = 1

const ELITE_MODULATE := Color(0.95, 0.55, 0.12, 1.0)

var target: Node2D
var current_health: int
var is_defeated: bool = false
	
func _ready() -> void:
	current_health = max_health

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

func take_damage(amount: int) -> void:
	if is_defeated:
		return

	current_health = max(current_health - amount, 0)
	damaged.emit(global_position)
	_flash_hit()

	if current_health <= 0:
		defeat()

func apply_difficulty(speed_multiplier: float, health_bonus: int, is_elite: bool) -> void:
	speed *= speed_multiplier
	max_health += health_bonus

	if is_elite:
		speed *= 1.15
		max_health += 4
		contact_damage = 2
		experience_reward = 3
		scale = Vector2.ONE * 1.25

		var sprite := get_node_or_null("Sprite2D") as Sprite2D
		if sprite != null:
			sprite.modulate = ELITE_MODULATE

func defeat() -> void:
	if is_defeated:
		return

	is_defeated = true
	defeated.emit(self)
	queue_free()

func _flash_hit() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return

	var base_modulate := sprite.modulate
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.04)
	tween.tween_property(sprite, "modulate", base_modulate, 0.09)

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		take_damage(1)
