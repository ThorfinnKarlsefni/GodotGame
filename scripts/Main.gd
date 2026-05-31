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
var is_game_over: bool = false
var is_upgrade_menu_open: bool = false

@onready var player := $Player
@onready var player_health := $Player/PlayerHealth
@onready var hud := $HUD
@onready var enemy_spawner := $EnemySpawner

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player_health.health_changed.connect(hud.update_health)
	player_health.died.connect(_on_player_died)
	player.experience_changed.connect(hud.update_experience)
	player.leveled_up.connect(_on_player_leveled_up)
	hud.upgrade_selected.connect(_on_upgrade_selected)
	hud.continue_pressed.connect(_on_continue_pressed)
	hud.restart_pressed.connect(_on_restart_pressed)
	enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	hud.update_health(player_health.current_health, player_health.max_health)
	hud.update_experience(player.level, player.experience, player.get_experience_to_next_level())
	hud.update_time(survival_time)
	hud.update_kills(kills)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not is_game_over and not is_upgrade_menu_open:
		_toggle_pause()

func _process(delta: float) -> void:
	if get_tree().paused or is_game_over:
		return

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
	is_upgrade_menu_open = true
	get_tree().paused = true
	hud.hide_pause_menu()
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

	is_upgrade_menu_open = false
	get_tree().paused = false

func _toggle_pause() -> void:
	var should_pause := not get_tree().paused
	get_tree().paused = should_pause

	if should_pause:
		hud.show_pause_menu()
	else:
		hud.hide_pause_menu()

func _on_continue_pressed() -> void:
	if is_game_over:
		return

	hud.hide_pause_menu()
	get_tree().paused = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_player_died() -> void:
	if is_game_over:
		return

	is_game_over = true
	is_upgrade_menu_open = false
	get_tree().paused = true
	hud.hide_upgrade_choices()
	hud.hide_pause_menu()
	hud.show_game_over(survival_time, kills, player.level)
