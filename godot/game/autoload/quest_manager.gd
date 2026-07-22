extends Node

signal quest_updated(quest_id: String)
signal quest_completed(quest_id: String)

const STATE_AVAILABLE := "available"
const STATE_ACTIVE := "active"
const STATE_READY := "ready"
const STATE_COMPLETED := "completed"

var _active: Dictionary = {}
var _completed: Array[String] = []

func _ready() -> void:
	EventBus.crop_harvested.connect(_on_crop_harvested)
	EventBus.item_collected.connect(_on_item_collected)

func get_state(quest_id: String) -> String:
	if quest_id in _completed:
		return STATE_COMPLETED
	if _active.has(quest_id):
		if _is_objectives_met(quest_id):
			return STATE_READY
		return STATE_ACTIVE
	if _prerequisites_met(quest_id):
		return STATE_AVAILABLE
	return "locked"

func accept_quest(quest_id: String) -> bool:
	if get_state(quest_id) != STATE_AVAILABLE:
		return false
	_active[quest_id] = _build_progress(quest_id)
	quest_updated.emit(quest_id)
	return true

func try_complete_quest(quest_id: String) -> bool:
	if get_state(quest_id) != STATE_READY:
		return false
	var quest := DataManager.get_quest(quest_id)
	_consume_objectives(quest_id)
	_grant_rewards(quest)
	_active.erase(quest_id)
	_completed.append(quest_id)
	quest_completed.emit(quest_id)
	quest_updated.emit(quest_id)
	return true

func execute_action(action: String) -> void:
	var parts := action.split("|", false, 1)
	if parts.is_empty():
		return
	match parts[0]:
		"accept_quest":
			if parts.size() > 1:
				accept_quest(parts[1])
		"complete_quest":
			if parts.size() > 1:
				try_complete_quest(parts[1])

func get_npc_entry_dialogue(npc_id: String, default_id: String) -> String:
	for quest_id in _get_npc_quests(npc_id):
		var state := get_state(quest_id)
		var quest := DataManager.get_quest(quest_id)
		if state == STATE_READY and str(quest.get("turn_in_npc_id", "")) == npc_id:
			return str(quest.get("complete_dialogue_id", default_id))
		if state == STATE_ACTIVE and str(quest.get("giver_npc_id", "")) == npc_id:
			var active_dlg := str(quest.get("active_dialogue_id", ""))
			if active_dlg != "":
				return active_dlg
	return default_id

func get_active_quests() -> Array:
	var result: Array = []
	for quest_id in _active.keys():
		result.append(quest_id)
	return result

func get_progress_text(quest_id: String) -> String:
	var quest := DataManager.get_quest(quest_id)
	var objectives: Array = quest.get("objectives", [])
	var progress: Dictionary = _active.get(quest_id, {})
	var lines: PackedStringArray = []
	for i in objectives.size():
		var obj := _parse_objective(str(objectives[i]))
		var current := int(progress.get(str(i), 0))
		var need := int(obj.get("count", 1))
		if obj.get("type", "") == "collect":
			var item := DataManager.get_item(str(obj.get("target", "")))
			var item_name := str(item.get("name", obj.get("target", "")))
			current = InventoryManager.get_count(str(obj.get("target", "")))
			lines.append("%s %d/%d" % [item_name, current, need])
		else:
			lines.append("%d/%d" % [current, need])
	return "\n".join(lines)

func on_item_changed(item_id: String) -> void:
	for quest_id in _active.keys():
		var quest := DataManager.get_quest(quest_id)
		for raw in quest.get("objectives", []):
			var obj := _parse_objective(str(raw))
			if obj.get("type", "") == "collect" and obj.get("target", "") == item_id:
				_sync_collect_progress(quest_id)
				quest_updated.emit(quest_id)
				break

func load_data(active: Dictionary, completed: Array) -> void:
	_active = active.duplicate(true)
	_completed.assign(completed)
	for quest_id in _active.keys():
		_sync_collect_progress(quest_id)

func get_save_data() -> Dictionary:
	return {
		"active": _active.duplicate(true),
		"completed": _completed.duplicate(),
	}

func _get_npc_quests(npc_id: String) -> Array:
	var result: Array = []
	for row in DataManager.get_table("quests").values():
		if row.get("giver_npc_id", "") == npc_id or row.get("turn_in_npc_id", "") == npc_id:
			result.append(str(row.get("id", "")))
	return result

func _build_progress(quest_id: String) -> Dictionary:
	var progress := {}
	var quest := DataManager.get_quest(quest_id)
	for i in quest.get("objectives", []).size():
		progress[str(i)] = 0
		var obj := _parse_objective(str(quest.get("objectives", [])[i]))
		if obj.get("type", "") == "collect":
			progress[str(i)] = InventoryManager.get_count(str(obj.get("target", "")))
	return progress

func _sync_collect_progress(quest_id: String) -> void:
	if not _active.has(quest_id):
		return
	var quest := DataManager.get_quest(quest_id)
	for i in quest.get("objectives", []).size():
		var obj := _parse_objective(str(quest.get("objectives", [])[i]))
		if obj.get("type", "") == "collect":
			_active[quest_id][str(i)] = InventoryManager.get_count(str(obj.get("target", "")))

func _is_objectives_met(quest_id: String) -> bool:
	var quest := DataManager.get_quest(quest_id)
	var progress: Dictionary = _active.get(quest_id, {})
	for i in quest.get("objectives", []).size():
		var obj := _parse_objective(str(quest.get("objectives", [])[i]))
		var need := int(obj.get("count", 1))
		var current := int(progress.get(str(i), 0))
		if obj.get("type", "") == "collect":
			current = InventoryManager.get_count(str(obj.get("target", "")))
		if current < need:
			return false
	return true

func _consume_objectives(quest_id: String) -> void:
	var quest := DataManager.get_quest(quest_id)
	for raw in quest.get("objectives", []):
		var obj := _parse_objective(str(raw))
		if obj.get("type", "") == "collect":
			InventoryManager.remove_item(str(obj.get("target", "")), int(obj.get("count", 1)))

func _grant_rewards(quest: Dictionary) -> void:
	for raw in quest.get("rewards", []):
		var reward := _parse_reward(str(raw))
		match reward.get("type", ""):
			"money":
				GameState.add_money(int(reward.get("count", 0)))
			"item":
				InventoryManager.add_item(str(reward.get("target", "")), int(reward.get("count", 1)))

func _prerequisites_met(quest_id: String) -> bool:
	var quest := DataManager.get_quest(quest_id)
	for pre in quest.get("prerequisite_quests", []):
		if str(pre) != "" and str(pre) not in _completed:
			return false
	return true

func _parse_objective(raw: String) -> Dictionary:
	var parts := raw.split("|")
	return {
		"type": parts[0] if parts.size() > 0 else "",
		"target": parts[1] if parts.size() > 1 else "",
		"count": int(parts[2]) if parts.size() > 2 else 1,
	}

func _parse_reward(raw: String) -> Dictionary:
	var parts := raw.split("|")
	if parts[0] == "money":
		return {"type": "money", "count": int(parts[1]) if parts.size() > 1 else 0}
	return {
		"type": parts[0],
		"target": parts[1] if parts.size() > 1 else "",
		"count": int(parts[2]) if parts.size() > 2 else 1,
	}

func _on_crop_harvested(_crop_id: String, item_id: String) -> void:
	InventoryManager.add_item(item_id, 1)

func _on_item_collected(item_id: String, _count: int) -> void:
	on_item_changed(item_id)
