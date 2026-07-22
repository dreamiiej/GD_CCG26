extends Node

signal weather_changed(weather_id: String)

var current_weather: String = "weather_sunny"

func _ready() -> void:
	EventBus.day_started.connect(_on_day_started)

func roll_weather() -> String:
	var season := GameState.get_season()
	var candidates: Array = []
	var total_weight := 0
	for row in DataManager.get_table("weather").values():
		var seasons: Array = row.get("seasons", [])
		if not seasons.is_empty() and season not in seasons:
			continue
		var weight := int(row.get("weight", 0))
		if weight <= 0:
			continue
		candidates.append({"id": str(row.get("id", "")), "weight": weight})
		total_weight += weight
	if candidates.is_empty():
		return "weather_sunny"
	var roll := randi_range(1, total_weight)
	var cumulative := 0
	for c in candidates:
		cumulative += c["weight"]
		if roll <= cumulative:
			return c["id"]
	return str(candidates[0]["id"])

func get_weather_name() -> String:
	var data := DataManager.get_weather(current_weather)
	return str(data.get("name", current_weather))

func is_raining() -> bool:
	var data := DataManager.get_weather(current_weather)
	return bool(data.get("rain_waters_farm", false))

func get_save_data() -> String:
	return current_weather

func load_data(weather_id: String) -> void:
	current_weather = weather_id if weather_id != "" else "weather_sunny"
	weather_changed.emit(current_weather)

func _on_day_started(_day: int, _season: String) -> void:
	current_weather = roll_weather()
	weather_changed.emit(current_weather)
	if is_raining():
		FarmManager.water_all_tilled()
