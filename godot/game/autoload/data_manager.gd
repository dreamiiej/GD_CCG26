extends Node

const DATA_DIR := "res://data/"

var _tables: Dictionary = {}

func _ready() -> void:
	_load_all_tables()

func _load_all_tables() -> void:
	for file_name in DirAccess.get_files_at(DATA_DIR):
		if not file_name.ends_with(".json"):
			continue
		var table_name := file_name.get_basename()
		var path := DATA_DIR + file_name
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			push_error("无法加载数据表: %s" % path)
			continue
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed == null:
			push_error("JSON 解析失败: %s" % path)
			continue
		_tables[table_name] = parsed

func get_table(table_name: String) -> Dictionary:
	return _tables.get(table_name, {})

func get_row(table_name: String, id: String) -> Dictionary:
	return get_table(table_name).get(id, {})

func get_item(item_id: String) -> Dictionary:
	return get_row("items", item_id)

func get_crop(crop_id: String) -> Dictionary:
	return get_row("crops", crop_id)

func get_crop_by_seed(seed_item_id: String) -> Dictionary:
	for row in get_table("crops").values():
		if row.get("seed_item_id", "") == seed_item_id:
			return row
	return {}

func get_npc(npc_id: String) -> Dictionary:
	return get_row("npcs", npc_id)

func get_dialogue(dialogue_id: String) -> Dictionary:
	return get_row("dialogues", dialogue_id)

func get_quest(quest_id: String) -> Dictionary:
	return get_row("quests", quest_id)

func get_enemy(enemy_id: String) -> Dictionary:
	return get_row("enemies", enemy_id)

func get_weapon(weapon_id: String) -> Dictionary:
	return get_row("weapons", weapon_id)

func get_dungeon_floor(floor_num: int) -> Dictionary:
	return get_table("dungeon_floors").get(str(floor_num), {})

func get_loot_entries(loot_table_id: String) -> Array:
	var result: Array = []
	for row in get_table("loot_tables").values():
		if row.get("id", "").begins_with(loot_table_id + "|"):
			result.append(row)
	return result

func get_shop_items(shop_id: String) -> Array:
	var result: Array = []
	for row in get_table("shops").values():
		if row.get("shop_id", "") == shop_id:
			result.append(row)
	return result

func get_npc_schedule_at(npc_id: String, season: String, weekday: int, hour: int) -> Dictionary:
	for row in get_table("schedules").values():
		if row.get("npc_id") != npc_id or row.get("season") != season:
			continue
		if int(row.get("weekday", -1)) != weekday:
			continue
		if _hour_in_schedule(hour, str(row.get("time_start", "")), str(row.get("time_end", ""))):
			return row
	return {}

func get_skill(skill_id: String) -> Dictionary:
	return get_row("skills", skill_id)

func get_recipe(recipe_id: String) -> Dictionary:
	return get_row("recipes", recipe_id)

func get_weather(weather_id: String) -> Dictionary:
	return get_row("weather", weather_id)

func get_recipes_by_station(station: String) -> Array:
	var result: Array = []
	for row in get_table("recipes").values():
		if row.get("station", "") == station:
			result.append(row)
	return result

func _hour_in_schedule(hour: int, start: String, end: String) -> bool:
	var start_hour := _parse_hour(start)
	var end_hour := _parse_hour(end)
	if start_hour <= end_hour:
		return hour >= start_hour and hour < end_hour
	return hour >= start_hour or hour < end_hour

func _parse_hour(time_str: String) -> int:
	if time_str == "":
		return 0
	var parts := time_str.split(":")
	return int(parts[0])

func get_npc_schedule(npc_id: String, season: String, weekday: int) -> Dictionary:
	for row in get_table("schedules").values():
		if row.get("npc_id") == npc_id and row.get("season") == season and int(row.get("weekday", -1)) == weekday:
			return row
	return {}

func get_npc_dialogues(npc_id: String) -> Array:
	var result: Array = []
	for row in get_table("dialogues").values():
		if row.get("npc_id") == npc_id:
			result.append(row)
	return result

func roll_loot(loot_table_id: String) -> Array:
	var entries := get_loot_entries(loot_table_id)
	if entries.is_empty():
		return []
	var total_weight := 0
	for entry in entries:
		total_weight += int(entry.get("weight", 0))
	if total_weight <= 0:
		return []
	var roll := randi_range(1, total_weight)
	var cumulative := 0
	for entry in entries:
		cumulative += int(entry.get("weight", 0))
		if roll <= cumulative:
			var min_c := int(entry.get("min_count", 1))
			var max_c := int(entry.get("max_count", 1))
			var count := randi_range(min_c, max_c)
			return [{"item_id": entry.get("item_id", ""), "count": count}]
	return []

func get_fish(fish_id: String) -> Dictionary:
	return get_row("fish", fish_id)

func get_fishing_rod(rod_id: String) -> Dictionary:
	return get_row("fishing_rods", rod_id)

func get_fishing_spot(spot_id: String) -> Dictionary:
	return get_row("fishing_spots", spot_id)

func roll_fish(pool: Array) -> String:
	if pool.is_empty():
		return ""
	var season := GameState.get_season()
	var time_slot := GameState.get_time_slot()
	var candidates: Array = []
	var total_weight := 0
	for fish_id in pool:
		var fish := get_fish(fish_id)
		if fish.is_empty():
			continue
		if int(fish.get("min_fishing_level", 0)) > GameState.fishing_level:
			continue
		var seasons: Array = fish.get("seasons", [])
		if not seasons.is_empty() and season not in seasons:
			continue
		var slots: Array = fish.get("time_slots", [])
		if not slots.is_empty() and "全天" not in slots and time_slot not in slots:
			continue
		var weight := int(fish.get("spawn_weight", 1))
		candidates.append({"id": fish_id, "weight": weight})
		total_weight += weight
	if candidates.is_empty():
		return ""
	var roll := randi_range(1, total_weight)
	var cumulative := 0
	for c in candidates:
		cumulative += c["weight"]
		if roll <= cumulative:
			return c["id"]
	return candidates[0]["id"]
