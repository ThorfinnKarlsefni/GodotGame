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
var is_started: bool = false
var is_game_over: bool = false
var is_upgrade_menu_open: bool = false

@onready var player := $Player
@onready var player_health := $Player/PlayerHealth
@onready var hud := $HUD
@onready var enemy_spawner := $EnemySpawner
@onready var audio_manager := $AudioManager

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy_spawner.process_mode = Node.PROCESS_MODE_PAUSABLE
	player_health.health_changed.connect(hud.update_health)
	player_health.damaged.connect(_on_player_damaged)
	player_health.died.connect(_on_player_died)
	player.experience_changed.connect(hud.update_experience)
	player.leveled_up.connect(_on_player_leveled_up)
	player.shot.connect(_on_player_shot)
	hud.start_pressed.connect(_on_start_pressed)
	hud.upgrade_selected.connect(_on_upgrade_selected)
	hud.continue_pressed.connect(_on_continue_pressed)
	hud.restart_pressed.connect(_on_restart_pressed)
	enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	hud.update_health(player_health.current_health, player_health.max_health)
	hud.update_experience(player.level, player.experience, player.get_experience_to_next_level())
	hud.update_time(survival_time)
	hud.update_kills(kills)
	hud.show_start_screen()
	get_tree().paused = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not is_started:
		_on_start_pressed()
		return

	if event.is_action_pressed("ui_cancel") and not is_game_over and not is_upgrade_menu_open:
		_toggle_pause()

func _process(delta: float) -> void:
	if not is_started or get_tree().paused or is_game_over:
		return

	survival_time += delta
	enemy_spawner.set_elapsed_time(survival_time)
	hud.update_time(survival_time)

func _on_enemy_spawned(enemy: Node) -> void:
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy.defeated.connect(_on_enemy_defeated)
	if enemy.has_signal("damaged"):
		enemy.damaged.connect(_on_enemy_damaged)

func _on_enemy_defeated(enemy: Node) -> void:
	kills += 1
	hud.update_kills(kills)
	audio_manager.play_hit()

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
	audio_manager.play_level_up()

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
	audio_manager.play_select()

func _toggle_pause() -> void:
	if not is_started:
		return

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
	audio_manager.play_select()

func _on_start_pressed() -> void:
	if is_started:
		return

	is_started = true
	hud.hide_start_screen()
	get_tree().paused = false
	enemy_spawner.start_spawning()
	audio_manager.play_select()
	audio_manager.play_music()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_player_died() -> void:
	if is_game_over:
		return

	is_game_over = true
	is_upgrade_menu_open = false
	get_tree().paused = true
	enemy_spawner.stop_spawning()
	hud.hide_upgrade_choices()
	hud.hide_pause_menu()
	hud.show_game_over(survival_time, kills, player.level)
	audio_manager.stop_music()
	audio_manager.play_death()

func _on_player_shot() -> void:
	audio_manager.play_shoot()

func _on_player_damaged() -> void:
	audio_manager.play_hurt()

func _on_enemy_damaged(position: Vector2) -> void:
	audio_manager.play_hit()
	_spawn_hit_effect(position)

func _spawn_hit_effect(position: Vector2) -> void:
	var effect := Node2D.new()
	effect.process_mode = Node.PROCESS_MODE_PAUSABLE
	effect.global_position = position
	add_child(effect)

	var ring := Line2D.new()
	ring.closed = true
	ring.width = 4.0
	ring.default_color = Color(1.0, 0.85, 0.22, 0.95)
	ring.points = _make_circle_points(18.0, 20)
	effect.add_child(ring)

	var burst := Polygon2D.new()
	burst.color = Color(1.0, 1.0, 1.0, 0.8)
	burst.polygon = PackedVector2Array([
		Vector2(0, -10),
		Vector2(4, -2),
		Vector2(12, 0),
		Vector2(4, 2),
		Vector2(0, 10),
		Vector2(-4, 2),
		Vector2(-12, 0),
		Vector2(-4, -2),
	])
	effect.add_child(burst)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(effect, "scale", Vector2.ONE * 1.9, 0.16).from(Vector2.ONE * 0.45)
	tween.tween_property(effect, "modulate:a", 0.0, 0.16).from(1.0)
	tween.set_parallel(false)
	tween.tween_callback(effect.queue_free)

func _make_circle_points(radius: float, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in steps:
		var angle := TAU * float(index) / float(steps)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points
