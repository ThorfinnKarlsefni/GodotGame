extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var time_label: Label = %TimeLabel
@onready var kills_label: Label = %KillsLabel

func _ready() -> void:
	update_health(100, 100)
	update_time(0.0)
	update_kills(0)

func update_health(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health

func update_time(seconds: float) -> void:
	var total_seconds := floori(seconds)
	var minutes := total_seconds / 60
	var remaining_seconds := total_seconds % 60
	time_label.text = "Time: %02d:%02d" % [minutes, remaining_seconds]

func update_kills(kills: int) -> void:
	kills_label.text = "Kills: %d" % kills
