extends Node2D

const UPGRADE_CHOICES: Array[Dictionary] = [
	{
		"id": "move_speed",
		"name": "Move Speed Up",
		"description": "+70 movement speed",
	},
	{
		"id": "bullet_damage",
		"name": "Bullet Damage Up",
		"description": "+1 bullet damage",
	},
	{
		"id": "attack_cooldown",
		"name": "Attack Cooldown Down",
		"description": "-0.15 seconds between shots",
	},
	{
		"id": "max_health",
		"name": "Max Health Up",
		"description": "+2 max health and heal 2",
	},
]

var survival_time: float = 0.0
var kills: int = 0

@onready var player := $Player
@onready var player_health := $Player/PlayerHealth
@onready var hud := $HUD
@onready var enemy_spawner := $EnemySpawner

func _ready() -> void:
	player_health.health_changed.connect(hud.update_health)
	player.experience_changed.connect(hud.update_experience)
	player.leveled_up.connect(_on_player_leveled_up)
	hud.upgrade_selected.connect(_on_upgrade_selected)
	enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	hud.update_health(player_health.current_health, player_health.max_health)
	hud.update_experience(player.level, player.experience, player.get_experience_to_next_level())
	hud.update_time(survival_time)
	hud.update_kills(kills)

func _process(delta: float) -> void:
	survival_time += delta
	enemy_spawner.set_elapsed_time(survival_time)
	hud.update_time(survival_time)

func _on_enemy_spawned(enemy: Node) -> void:
	enemy.defeated.connect(_on_enemy_defeated)

func _on_enemy_defeated(enemy: Node) -> void:
	kills += 1
	hud.update_kills(kills)

	var experience_reward := 1
	var reward_value = enemy.get("experience_reward")
	if reward_value != null:
		experience_reward = int(reward_value)

	player.add_experience(experience_reward)

func _on_player_leveled_up(_level: int) -> void:
	get_tree().paused = true
	hud.show_upgrade_choices(_get_upgrade_choices())

func _get_upgrade_choices() -> Array[Dictionary]:
	var choices := UPGRADE_CHOICES.duplicate()
	choices.shuffle()
	return choices.slice(0, 3)

func _on_upgrade_selected(upgrade_id: String) -> void:
	match upgrade_id:
		"move_speed":
			player.increase_speed(70.0)
		"bullet_damage":
			player.increase_bullet_damage(1)
		"attack_cooldown":
			player.reduce_shoot_interval(0.15)
		"max_health":
			player_health.increase_max_health(2)

	get_tree().paused = false
