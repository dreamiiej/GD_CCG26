extends Node

signal inventory_changed

var _items: Dictionary = {}

func add_item(item_id: String, count: int = 1) -> void:
	if item_id == "" or count <= 0:
		return
	_items[item_id] = int(_items.get(item_id, 0)) + count
	inventory_changed.emit()
	EventBus.item_collected.emit(item_id, count)

func remove_item(item_id: String, count: int = 1) -> bool:
	if not has_item(item_id, count):
		return false
	_items[item_id] = int(_items[item_id]) - count
	if _items[item_id] <= 0:
		_items.erase(item_id)
	inventory_changed.emit()
	return true

func get_count(item_id: String) -> int:
	return int(_items.get(item_id, 0))

func has_item(item_id: String, count: int = 1) -> bool:
	return get_count(item_id) >= count

func get_all() -> Dictionary:
	return _items.duplicate()

func load_data(data: Dictionary) -> void:
	_items = {}
	for item_id in data.keys():
		_items[item_id] = int(data[item_id])
	inventory_changed.emit()

func get_save_data() -> Dictionary:
	return _items.duplicate()
