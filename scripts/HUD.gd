extends CanvasLayer

signal upgrade_selected(upgrade_id: String)
signal start_pressed
signal continue_pressed
signal restart_pressed

@onready var health_bar: ProgressBar = %HealthBar
@onready var level_label: Label = %LevelLabel
@onready var experience_bar: ProgressBar = %ExperienceBar
@onready var time_label: Label = %TimeLabel
@onready var kills_label: Label = %KillsLabel
@onready var start_screen: Control = %StartScreen
@onready var start_button: Button = %StartButton
@onready var upgrade_overlay: Control = %UpgradeOverlay
@onready var pause_menu: Control = %PauseMenu
@onready var continue_button: Button = %ContinueButton
@onready var pause_restart_button: Button = %PauseRestartButton
@onready var game_over_panel: Control = %GameOverPanel
@onready var final_time_label: Label = %FinalTimeLabel
@onready var final_kills_label: Label = %FinalKillsLabel
@onready var final_level_label: Label = %FinalLevelLabel
@onready var game_over_restart_button: Button = %GameOverRestartButton
@onready var upgrade_buttons: Array[Button] = [
	%UpgradeButton1,
	%UpgradeButton2,
	%UpgradeButton3,
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	update_health(100, 100)
	update_experience(1, 0, 5)
	update_time(0.0)
	update_kills(0)
	start_screen.hide()
	upgrade_overlay.hide()
	pause_menu.hide()
	game_over_panel.hide()

	start_button.pressed.connect(_on_start_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)
	pause_restart_button.pressed.connect(_on_restart_button_pressed)
	game_over_restart_button.pressed.connect(_on_restart_button_pressed)

	for button in upgrade_buttons:
		button.pressed.connect(_on_upgrade_button_pressed.bind(button))

func update_health(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health

func update_experience(level: int, current_experience: int, experience_to_next_level: int) -> void:
	level_label.text = "Level: %d" % level
	experience_bar.max_value = experience_to_next_level
	experience_bar.value = current_experience

func update_time(seconds: float) -> void:
	time_label.text = "Time: %s" % _format_time(seconds)

func update_kills(kills: int) -> void:
	kills_label.text = "Kills: %d" % kills

func show_start_screen() -> void:
	start_screen.show()
	start_button.grab_focus()

func hide_start_screen() -> void:
	start_screen.hide()

func show_pause_menu() -> void:
	pause_menu.show()
	continue_button.grab_focus()

func hide_pause_menu() -> void:
	pause_menu.hide()

func show_game_over(seconds: float, kills: int, level: int) -> void:
	final_time_label.text = "Time: %s" % _format_time(seconds)
	final_kills_label.text = "Kills: %d" % kills
	final_level_label.text = "Level: %d" % level
	game_over_panel.show()
	game_over_restart_button.grab_focus()

func hide_game_over() -> void:
	game_over_panel.hide()

func _format_time(seconds: float) -> String:
	var total_seconds := floori(seconds)
	var minutes := total_seconds / 60
	var remaining_seconds := total_seconds % 60
	return "%02d:%02d" % [minutes, remaining_seconds]

func show_upgrade_choices(upgrades: Array[Dictionary]) -> void:
	for index in upgrade_buttons.size():
		var button := upgrade_buttons[index]
		var has_upgrade := index < upgrades.size()
		button.visible = has_upgrade
		button.disabled = not has_upgrade

		if not has_upgrade:
			button.set_meta("upgrade_id", "")
			continue

		var upgrade := upgrades[index]
		button.text = str(upgrade.get("name", "Upgrade"))
		button.tooltip_text = str(upgrade.get("description", ""))
		button.set_meta("upgrade_id", str(upgrade.get("id", "")))

	upgrade_overlay.show()

func hide_upgrade_choices() -> void:
	upgrade_overlay.hide()

func _on_upgrade_button_pressed(button: Button) -> void:
	var upgrade_id := str(button.get_meta("upgrade_id", ""))
	if upgrade_id.is_empty():
		return

	hide_upgrade_choices()
	upgrade_selected.emit(upgrade_id)

func _on_start_button_pressed() -> void:
	start_pressed.emit()

func _on_continue_button_pressed() -> void:
	continue_pressed.emit()

func _on_restart_button_pressed() -> void:
	restart_pressed.emit()
