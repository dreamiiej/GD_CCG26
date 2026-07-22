extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var day_label: Label = $HUD/DayLabel
@onready var money_label: Label = $HUD/MoneyLabel

func _ready() -> void:
	camera.enabled = true
	_update_hud()
	EventBus.day_started.connect(_on_day_started)
	EventBus.money_changed.connect(_on_money_changed)

func _process(_delta: float) -> void:
	if player:
		camera.global_position = player.global_position

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("use_tool"):
		return
	if DialogueManager.is_active:
		return
	var grid_pos := _get_target_cell()
	if grid_pos.x < 0:
		return
	FarmManager.use_tool_at(grid_pos, InventoryManager.get_selected_item_id())

func _get_target_cell() -> Vector2i:
	if not player:
		return Vector2i(-1, -1)
	var facing: Vector2 = player.facing if "facing" in player else Vector2.DOWN
	var target_pos := player.global_position + facing * 20.0
	var grid_pos := FarmManager.world_to_grid(target_pos)
	if FarmManager.is_in_grid(grid_pos):
		return grid_pos
	return Vector2i(-1, -1)

func _on_day_started(day: int, season: String) -> void:
	day_label.text = "第%d天 %s" % [day, season]

func _on_money_changed(amount: int) -> void:
	money_label.text = "金钱: %d" % amount

func _update_hud() -> void:
	day_label.text = "第%d天 %s" % [GameState.current_day, GameState.get_season()]
	money_label.text = "金钱: %d" % GameState.money
