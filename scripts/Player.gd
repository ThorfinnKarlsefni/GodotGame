extends CharacterBody2D

@export var speed: float = 500.0
@export var arena_bounds: Rect2 = Rect2(18, 18, 1244, 684)
@export var bullet_scene: PackedScene
@export var shoot_interval: float = 1.0

var _shoot_timer: Timer

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	velocity = direction * speed
	move_and_slide()
	global_position = global_position.clamp(arena_bounds.position, arena_bounds.end)

func _ready() -> void:
	_shoot_timer = Timer.new()
	_shoot_timer.wait_time = shoot_interval
	_shoot_timer.autostart = true
	_shoot_timer.timeout.connect(_shoot_at_nearest_enemy)
	add_child(_shoot_timer)

func _shoot_at_nearest_enemy() -> void:
	if bullet_scene == null:
		return

	var enemy := _get_nearest_enemy()
	if enemy == null:
		return

	var bullet := bullet_scene.instantiate() as Node2D
	get_parent().add_child(bullet)

	var direction := global_position.direction_to(enemy.global_position)
	if bullet.has_method("setup"):
		bullet.call("setup", global_position, direction)
	else:
		bullet.global_position = global_position

func _get_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance_squared := INF

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var enemy_node := enemy as Node2D
		if enemy_node == null or not is_instance_valid(enemy_node):
			continue

		var distance_squared := global_position.distance_squared_to(enemy_node.global_position)
		if distance_squared < nearest_distance_squared:
			nearest_distance_squared = distance_squared
			nearest_enemy = enemy_node

	return nearest_enemy
