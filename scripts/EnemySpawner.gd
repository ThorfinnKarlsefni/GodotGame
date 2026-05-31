extends Node2D

signal enemy_spawned(enemy: Node)

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 2.0
@export var arena_size: Vector2 = Vector2(1280, 720)
@export var edge_offset: float = 40.0

@onready var spawn_timer: Timer = $SpawnTimer

func _ready() -> void:
	randomize()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_spawn_enemy)
	spawn_timer.start()
	_spawn_enemy.call_deferred()

func _spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy := enemy_scene.instantiate() as Node2D
	enemy.global_position = _get_random_spawn_position()
	get_parent().add_child(enemy)
	enemy_spawned.emit(enemy)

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
