extends Node

signal shipping_deposited(item_id: String, count: int)
signal shipping_processed(total: int)

var box: Dictionary = {}

func _ready() -> void:
	EventBus.day_ended.connect(_on_day_ended)

func deposit(item_id: String, count: int = 1) -> bool:
	if item_id == "" or count <= 0:
		return false
	if not InventoryManager.remove_item(item_id, count):
		return false
	box[item_id] = int(box.get(item_id, 0)) + count
	shipping_deposited.emit(item_id, count)
	return true

func deposit_selected() -> bool:
	var item_id := InventoryManager.get_selected_item_id()
	if item_id == "":
		return false
	return deposit(item_id, 1)

func get_total_value() -> int:
	var total := 0
	for item_id in box.keys():
		var item := DataManager.get_item(item_id)
		total += int(item.get("sell_price", 0)) * int(box[item_id])
	return total

func process_shipping() -> int:
	var total := 0
	for item_id in box.keys():
		var item := DataManager.get_item(item_id)
		var count := int(box[item_id])
		total += int(item.get("sell_price", 0)) * count
	box.clear()
	if total > 0:
		GameState.add_money(total)
	shipping_processed.emit(total)
	return total

func get_save_data() -> Dictionary:
	return box.duplicate()

func load_data(data: Dictionary) -> void:
	box = data.duplicate()

func _on_day_ended(_day: int, _season: String) -> void:
	process_shipping()
