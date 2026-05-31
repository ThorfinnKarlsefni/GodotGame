extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var level_label: Label = %LevelLabel
@onready var experience_bar: ProgressBar = %ExperienceBar
@onready var time_label: Label = %TimeLabel
@onready var kills_label: Label = %KillsLabel

func _ready() -> void:
	update_health(100, 100)
	update_experience(1, 0, 5)
	update_time(0.0)
	update_kills(0)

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
