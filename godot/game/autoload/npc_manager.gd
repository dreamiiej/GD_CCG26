extends Node

signal schedule_updated

var _npc_nodes: Dictionary = {}

func _ready() -> void:
	EventBus.day_started.connect(_refresh_all)
	EventBus.hour_changed.connect(_refresh_all)
	WorldManager.map_changed.connect(_refresh_all)

func register_npc(npc_id: String, node: Node) -> void:
	_npc_nodes[npc_id] = node
	_refresh_npc(npc_id)

func unregister_npc(npc_id: String) -> void:
	_npc_nodes.erase(npc_id)

func get_npc_location(npc_id: String) -> Dictionary:
	var npc := DataManager.get_npc(npc_id)
	var weekday := _get_weekday()
	var hour := TimeManager.get_hour()
	var schedule := DataManager.get_npc_schedule_at(npc_id, GameState.get_season(), weekday, hour)
	if not schedule.is_empty():
		var pos: Array = schedule.get("position", [])
		return {
			"map_id": str(schedule.get("map_id", "")),
			"position": Vector2(int(pos[0]) * 16, int(pos[1]) * 16) if pos.size() >= 2 else Vector2.ZERO,
		}
	var default_pos: Array = npc.get("default_position", [])
	return {
		"map_id": str(npc.get("default_map", "town")),
		"position": Vector2(int(default_pos[0]) * 16, int(default_pos[1]) * 16) if default_pos.size() >= 2 else Vector2.ZERO,
	}

func get_affection(npc_id: String) -> int:
	return int(GameState.npc_affection.get(npc_id, 0))

func add_affection(npc_id: String, amount: int) -> void:
	GameState.npc_affection[npc_id] = get_affection(npc_id) + amount
	EventBus.affection_changed.emit(npc_id, get_affection(npc_id))

func get_entry_dialogue(npc_id: String, default_id: String) -> String:
	var affection := get_affection(npc_id)
	if affection >= 50:
		var friend_id := "dlg_%s_friend" % npc_id.trim_prefix("npc_")
		if not DataManager.get_dialogue(friend_id).is_empty():
			return friend_id
	return QuestManager.get_npc_entry_dialogue(npc_id, default_id)

func execute_action(action: String) -> void:
	var parts := action.split("|")
	if parts.is_empty():
		return
	if parts[0] == "add_affection" and parts.size() >= 3:
		add_affection(parts[1], int(parts[2]))

func get_save_data() -> Dictionary:
	return GameState.npc_affection.duplicate()

func load_data(data: Dictionary) -> void:
	GameState.npc_affection = data.duplicate()

func _refresh_all(_arg = null) -> void:
	for npc_id in _npc_nodes.keys():
		_refresh_npc(npc_id)
	schedule_updated.emit()

func _refresh_npc(npc_id: String) -> void:
	if not _npc_nodes.has(npc_id):
		return
	var node: Node = _npc_nodes[npc_id]
	var loc := get_npc_location(npc_id)
	var on_map := str(loc.get("map_id", "")) == WorldManager.current_map
	node.visible = on_map
	if on_map:
		node.global_position = loc.get("position", Vector2.ZERO)

func _get_weekday() -> int:
	return (GameState.current_day - 1) % 7 + 1
