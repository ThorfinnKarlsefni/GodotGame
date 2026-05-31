extends Node2D

var survival_time: float = 0.0
var kills: int = 0

@onready var player_health := $Player/PlayerHealth
@onready var hud := $HUD
@onready var enemy_spawner := $EnemySpawner

func _ready() -> void:
	player_health.health_changed.connect(hud.update_health)
	enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	hud.update_health(player_health.current_health, player_health.max_health)
	hud.update_time(survival_time)
	hud.update_kills(kills)

func _process(delta: float) -> void:
	survival_time += delta
	hud.update_time(survival_time)

func _on_enemy_spawned(enemy: Node) -> void:
	enemy.defeated.connect(_on_enemy_defeated)

func _on_enemy_defeated(_enemy: Node) -> void:
	kills += 1
	hud.update_kills(kills)
