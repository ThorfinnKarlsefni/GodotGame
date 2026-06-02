extends Node2D

signal enemy_spawned(enemy: Node)

@export var enemy_scene: PackedScene
@export var starting_spawn_interval: float = 2.4
@export var minimum_spawn_interval: float = 0.45
@export var arena_size: Vector2 = Vector2(1280, 720)
@export var edge_offset: float = 40.0

@onready var spawn_timer: Timer = $SpawnTimer

var elapsed_time: float = 0.0
var is_spawning: bool = false

func _ready() -> void:
	randomize()
	spawn_timer.wait_time = starting_spawn_interval
	spawn_timer.timeout.connect(_spawn_enemy)
	spawn_timer.stop()

func start_spawning() -> void:
	if is_spawning:
		return

	is_spawning = true
	spawn_timer.start()
	_spawn_enemy.call_deferred()

func stop_spawning() -> void:
	is_spawning = false
	spawn_timer.stop()

func set_elapsed_time(seconds: float) -> void:
	elapsed_time = max(seconds, 0.0)
	if not is_spawning:
		return

	var new_interval := _get_spawn_interval()
	spawn_timer.wait_time = new_interval

	if spawn_timer.time_left > new_interval:
		spawn_timer.start()

func _spawn_enemy() -> void:
	if enemy_scene == null or not is_spawning:
		return

	var enemy := enemy_scene.instantiate() as Node2D
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	_configure_enemy(enemy)
	enemy.global_position = _get_random_spawn_position()
	get_parent().add_child(enemy)
	enemy_spawned.emit(enemy)

func _configure_enemy(enemy: Node2D) -> void:
	var is_elite := elapsed_time >= 180.0 and randf() < _get_elite_spawn_chance()
	var speed_multiplier := _get_enemy_speed_multiplier()
	var health_bonus := _get_enemy_health_bonus()

	if enemy.has_method("apply_difficulty"):
		enemy.apply_difficulty(speed_multiplier, health_bonus, is_elite)
		return

	enemy.set("speed", float(enemy.get("speed")) * speed_multiplier)
	enemy.set("max_health", int(enemy.get("max_health")) + health_bonus)

func _get_spawn_interval() -> float:
	if elapsed_time < 30.0:
		return starting_spawn_interval

	var tension_progress := clampf((elapsed_time - 30.0) / 150.0, 0.0, 1.0)
	var interval := lerpf(starting_spawn_interval, 0.65, tension_progress)

	if elapsed_time >= 180.0:
		var hard_progress := clampf((elapsed_time - 180.0) / 120.0, 0.0, 1.0)
		interval = lerpf(interval, minimum_spawn_interval, hard_progress)

	return max(interval, minimum_spawn_interval)

func _get_enemy_speed_multiplier() -> float:
	var tension_progress := clampf(elapsed_time / 180.0, 0.0, 1.0)
	var speed_multiplier := 1.0 + tension_progress * 0.55

	if elapsed_time >= 180.0:
		var hard_progress := clampf((elapsed_time - 180.0) / 120.0, 0.0, 1.0)
		speed_multiplier += hard_progress * 0.35

	return speed_multiplier

func _get_enemy_health_bonus() -> int:
	if elapsed_time < 60.0:
		return 0

	return min(5, int((elapsed_time - 60.0) / 45.0) + 1)

func _get_elite_spawn_chance() -> float:
	var hard_progress := clampf((elapsed_time - 180.0) / 120.0, 0.0, 1.0)
	return lerpf(0.25, 0.5, hard_progress)

func _get_random_spawn_position() -> Vector2:
	var side := randi_range(0, 3)

	match side:
		0:
			return Vector2(randf_range(0.0, arena_size.x), -edge_offset)
		1:
			return Vector2(randf_range(0.0, arena_size.x), arena_size.y + edge_offset)
		2:
			return Vector2(-edge_offset, randf_range(0.0, arena_size.y))
		_:
			return Vector2(arena_size.x + edge_offset, randf_range(0.0, arena_size.y))
