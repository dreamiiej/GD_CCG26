extends Node2D

@export var map_id: String = "farm"

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var day_label: Label = $HUD/DayLabel
@onready var money_label: Label = $HUD/MoneyLabel
@onready var weather_label: Label = $HUD/WeatherLabel
@onready var weather_overlay: ColorRect = $WeatherOverlay

func _ready() -> void:
	camera.enabled = true
	_update_hud()
	_update_weather()
	WorldManager.map_changed.connect(_on_map_changed)
	EventBus.day_started.connect(_on_day_started)
	EventBus.money_changed.connect(_on_money_changed)
	EventBus.weather_changed.connect(_on_weather_changed)
	EventBus.hour_changed.connect(_on_hour_changed)
	EventBus.game_saved.connect(func(_s): _show_hint("已保存"))
	EventBus.game_loaded.connect(func(_s): _update_hud())
	_on_map_changed(WorldManager.current_map)

func _process(_delta: float) -> void:
	if visible and player:
		camera.global_position = player.global_position

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("use_tool") and map_id == "farm":
		if DialogueManager.is_active:
			return
		var grid_pos := _get_target_cell()
		if grid_pos.x >= 0:
			FarmManager.use_tool_at(grid_pos, InventoryManager.get_selected_item_id())
	if event.is_action_pressed("save_game"):
		SaveManager.save_game(0)
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("load_game"):
		SaveManager.load_game(0)
		get_viewport().set_input_as_handled()

func _get_target_cell() -> Vector2i:
	if not player:
		return Vector2i(-1, -1)
	var facing: Vector2 = player.facing if "facing" in player else Vector2.DOWN
	var target_pos := player.global_position + facing * 20.0
	var grid_pos := FarmManager.world_to_grid(target_pos)
	if FarmManager.is_in_grid(grid_pos):
		return grid_pos
	return Vector2i(-1, -1)

func _on_map_changed(current: String) -> void:
	visible = current == map_id
	if visible and player:
		player.global_position = WorldManager.get_spawn_position(map_id)

func _on_day_started(day: int, season: String) -> void:
	day_label.text = "第%d天 %s %s" % [day, season, TimeManager.get_time_string()]

func _on_hour_changed(_hour: int) -> void:
	if visible:
		day_label.text = "第%d天 %s %s" % [GameState.current_day, GameState.get_season(), TimeManager.get_time_string()]

func _on_money_changed(amount: int) -> void:
	money_label.text = "金钱: %d" % amount

func _on_weather_changed(_weather_id: String) -> void:
	_update_weather()

func _update_hud() -> void:
	day_label.text = "第%d天 %s %s" % [GameState.current_day, GameState.get_season(), TimeManager.get_time_string()]
	money_label.text = "金钱: %d" % GameState.money

func _update_weather() -> void:
	weather_label.text = "天气: %s" % WeatherManager.get_weather_name()
	match WeatherManager.current_weather:
		"weather_rain":
			weather_overlay.color = Color(0.3, 0.4, 0.6, 0.25)
			weather_overlay.visible = true
		"weather_storm":
			weather_overlay.color = Color(0.2, 0.25, 0.4, 0.4)
			weather_overlay.visible = true
		"weather_snow":
			weather_overlay.color = Color(0.9, 0.95, 1.0, 0.2)
			weather_overlay.visible = true
		_:
			weather_overlay.visible = false

func _show_hint(text: String) -> void:
	var hint: Label = $HUD/HintLabel
	if hint:
		hint.text = text
