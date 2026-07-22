extends Node

@onready var day_label: Label = $Farm/HUD/DayLabel
@onready var money_label: Label = $Farm/HUD/MoneyLabel

func _ready() -> void:
	_update_hud()
	EventBus.day_started.connect(_on_day_started)
	EventBus.money_changed.connect(_on_money_changed)

func _on_day_started(day: int, season: String) -> void:
	day_label.text = "第%d天 %s" % [day, season]

func _on_money_changed(amount: int) -> void:
	money_label.text = "金钱: %d" % amount

func _update_hud() -> void:
	day_label.text = "第%d天 %s" % [GameState.current_day, GameState.get_season()]
	money_label.text = "金钱: %d" % GameState.money
