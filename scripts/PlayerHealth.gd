extends Node

signal health_changed(current_health: int, max_health: int)
signal died

@export var max_health: int = 5
@export var current_health: int = 5
@export var damage_cooldown: float = 1.0

var is_dead: bool = false
var _can_take_damage: bool = true

func _ready() -> void:
	current_health = clampi(current_health, 0, max_health)
	health_changed.emit(current_health, max_health)

func take_damage(amount: int) -> bool:
	if is_dead or not _can_take_damage or amount <= 0:
		return false

	current_health = max(current_health - amount, 0)
	health_changed.emit(current_health, max_health)

	if current_health == 0:
		_die()
		return true

	_start_damage_cooldown()
	return true

func increase_max_health(amount: int) -> void:
	if amount <= 0:
		return

	max_health += amount
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

func _start_damage_cooldown() -> void:
	_can_take_damage = false
	await get_tree().create_timer(damage_cooldown).timeout
	_can_take_damage = true

func _die() -> void:
	is_dead = true
	died.emit()
	get_parent().queue_free()
