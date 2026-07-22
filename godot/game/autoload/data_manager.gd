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

func get_npc(npc_id: String) -> Dictionary:
	return get_row("npcs", npc_id)

func get_dialogue(dialogue_id: String) -> Dictionary:
	return get_row("dialogues", dialogue_id)

func get_quest(quest_id: String) -> Dictionary:
	return get_row("quests", quest_id)

func get_shop_items(shop_id: String) -> Array:
	var result: Array = []
	for row in get_table("shops").values():
		if row.get("shop_id", "") == shop_id:
			result.append(row)
	return result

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
