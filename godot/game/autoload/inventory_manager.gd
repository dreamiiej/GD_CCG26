extends Node

signal inventory_changed
signal selection_changed

var selected_slot: int = 0

const _PRIORITY: Array[String] = [
	"item_hoe",
	"item_watering_can",
	"item_turnip_seed",
]

func _ready() -> void:
	inventory_changed.connect(_clamp_selection)
	_clamp_selection()

func add_item(item_id: String, count: int = 1) -> void:
	if item_id == "" or count <= 0:
		return
	GameState.add_item(item_id, count)
	inventory_changed.emit()

func remove_item(item_id: String, count: int = 1) -> bool:
	if not has_item(item_id, count):
		return false
	var current := GameState.get_item_count(item_id)
	GameState.inventory[item_id] = current - count
	if GameState.inventory[item_id] <= 0:
		GameState.inventory.erase(item_id)
	inventory_changed.emit()
	return true

func get_count(item_id: String) -> int:
	return GameState.get_item_count(item_id)

func has_item(item_id: String, count: int = 1) -> bool:
	return get_count(item_id) >= count

func get_all() -> Dictionary:
	return GameState.inventory.duplicate()

func load_data(data: Dictionary) -> void:
	GameState.inventory = data.duplicate()
	inventory_changed.emit()

func get_save_data() -> Dictionary:
	return GameState.inventory.duplicate()

func get_slot_items() -> Array:
	var result: Array = []
	var added: Dictionary = {}
	for item_id in _PRIORITY:
		if get_count(item_id) <= 0:
			continue
		result.append(_make_slot_entry(item_id))
		added[item_id] = true
	for item_id in GameState.inventory.keys():
		if added.has(item_id):
			continue
		if get_count(item_id) <= 0:
			continue
		result.append(_make_slot_entry(item_id))
		if result.size() >= 12:
			break
	return result

func get_selected_item_id() -> String:
	var slots := get_slot_items()
	if selected_slot < slots.size():
		return str(slots[selected_slot].get("item_id", ""))
	return ""

func select_slot(index: int) -> void:
	selected_slot = maxi(0, index)
	selection_changed.emit()

func _make_slot_entry(item_id: String) -> Dictionary:
	var item := DataManager.get_item(item_id)
	var name: String = str(item.get("name", item_id))
	return {
		"item_id": item_id,
		"count": get_count(item_id),
		"type": str(item.get("type", "")),
		"short": name.substr(0, 2),
	}

func _clamp_selection() -> void:
	var slots := get_slot_items()
	if selected_slot >= slots.size():
		selected_slot = maxi(0, slots.size() - 1)
	selection_changed.emit()
