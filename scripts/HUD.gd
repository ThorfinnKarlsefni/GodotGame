extends CanvasLayer

signal upgrade_selected(upgrade_id: String)

@onready var health_bar: ProgressBar = %HealthBar
@onready var level_label: Label = %LevelLabel
@onready var experience_bar: ProgressBar = %ExperienceBar
@onready var time_label: Label = %TimeLabel
@onready var kills_label: Label = %KillsLabel
@onready var upgrade_overlay: Control = %UpgradeOverlay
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
	upgrade_overlay.hide()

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
	var total_seconds := floori(seconds)
	var minutes := total_seconds / 60
	var remaining_seconds := total_seconds % 60
	time_label.text = "Time: %02d:%02d" % [minutes, remaining_seconds]

func update_kills(kills: int) -> void:
	kills_label.text = "Kills: %d" % kills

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
