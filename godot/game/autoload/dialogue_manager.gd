extends Node

signal node_changed(npc_name: String, text: String, choices: Array, has_continue: bool)

var is_active: bool = false
var _npc_id: String = ""
var _current_id: String = ""

func start_dialogue(npc_id: String, dialogue_id: String = "") -> void:
	var npc := DataManager.get_npc(npc_id)
	if npc.is_empty():
		return
	var entry_id := dialogue_id if dialogue_id != "" else str(npc.get("default_dialogue_id", ""))
	if entry_id == "":
		return
	_npc_id = npc_id
	_current_id = entry_id
	is_active = true
	EventBus.dialogue_started.emit(npc_id)
	_show_current()

func advance() -> void:
	var node := DataManager.get_dialogue(_current_id)
	var next_id := str(node.get("next_id", ""))
	if next_id == "":
		end_dialogue()
		return
	_current_id = next_id
	_show_current()

func select_choice(index: int) -> void:
	var node := DataManager.get_dialogue(_current_id)
	var raw_choices: Array = node.get("choices", [])
	if index < 0 or index >= raw_choices.size():
		return
	var parsed := _parse_choice(str(raw_choices[index]))
	var next_id := parsed.get("next_id", "")
	if next_id == "":
		end_dialogue()
		return
	_current_id = next_id
	_show_current()

func end_dialogue() -> void:
	if not is_active:
		return
	var npc_id := _npc_id
	is_active = false
	_npc_id = ""
	_current_id = ""
	EventBus.dialogue_ended.emit(npc_id)

func _show_current() -> void:
	var node := DataManager.get_dialogue(_current_id)
	if node.is_empty():
		end_dialogue()
		return
	var npc := DataManager.get_npc(_npc_id)
	var choices: Array = []
	for raw in node.get("choices", []):
		choices.append(_parse_choice(str(raw)))
	var next_id := str(node.get("next_id", ""))
	var has_continue := choices.is_empty() and next_id != ""
	for raw in node.get("actions", []):
		_execute_action(str(raw))
	node_changed.emit(
		str(npc.get("name", "")),
		str(node.get("text", "")),
		choices,
		has_continue
	)

func _execute_action(action: String) -> void:
	QuestManager.execute_action(action)
	ShopManager.execute_action(action)
	CraftingManager.execute_action(action)
	NpcManager.execute_action(action)

func _parse_choice(raw: String) -> Dictionary:
	var parts := raw.split("|", false, 1)
	return {
		"label": parts[0],
		"next_id": parts[1] if parts.size() > 1 else ""
	}
