extends Node

signal inventory_changed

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
