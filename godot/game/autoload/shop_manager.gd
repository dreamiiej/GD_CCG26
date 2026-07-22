extends Node

signal shop_opened(shop_id: String)
signal shop_closed
signal item_bought(item_id: String, count: int, price: int)
signal item_sold(item_id: String, count: int, price: int)

var current_shop_id: String = ""
var _stock_used: Dictionary = {}

func open_shop(shop_id: String) -> void:
	if DialogueManager.is_active:
		DialogueManager.end_dialogue()
	current_shop_id = shop_id
	shop_opened.emit(shop_id)
	EventBus.shop_opened.emit(shop_id)

func close_shop() -> void:
	current_shop_id = ""
	shop_closed.emit()
	EventBus.shop_closed.emit()

func buy(item_id: String, count: int = 1) -> bool:
	if current_shop_id == "":
		return false
	var entry := _find_shop_entry(current_shop_id, item_id)
	if entry.is_empty():
		return false
	var price := int(entry.get("price", 0)) * count
	var stock := int(entry.get("stock", -1))
	if stock >= 0:
		var used := int(_stock_used.get(_stock_key(current_shop_id, item_id), 0))
		if used + count > stock:
			return false
	if not GameState.spend_money(price):
		return false
	InventoryManager.add_item(item_id, count)
	if stock >= 0:
		var key := _stock_key(current_shop_id, item_id)
		_stock_used[key] = int(_stock_used.get(key, 0)) + count
	item_bought.emit(item_id, count, price)
	return true

func sell(item_id: String, count: int = 1) -> bool:
	var item := DataManager.get_item(item_id)
	if item.is_empty():
		return false
	var sell_price := int(item.get("sell_price", 0))
	if sell_price <= 0:
		return false
	if not InventoryManager.remove_item(item_id, count):
		return false
	var total := sell_price * count
	GameState.add_money(total)
	item_sold.emit(item_id, count, total)
	return true

func get_available_stock(shop_id: String, item_id: String) -> int:
	var entry := _find_shop_entry(shop_id, item_id)
	if entry.is_empty():
		return 0
	var stock := int(entry.get("stock", -1))
	if stock < 0:
		return 999
	return maxi(0, stock - int(_stock_used.get(_stock_key(shop_id, item_id), 0)))

func execute_action(action: String) -> void:
	var parts := action.split("|", false, 1)
	if parts.is_empty():
		return
	if parts[0] == "open_shop" and parts.size() > 1:
		open_shop(parts[1])

func get_save_data() -> Dictionary:
	return _stock_used.duplicate()

func load_data(data: Dictionary) -> void:
	_stock_used = data.duplicate()

func _find_shop_entry(shop_id: String, item_id: String) -> Dictionary:
	for row in DataManager.get_shop_items(shop_id):
		if row.get("item_id", "") == item_id:
			return row
	return {}

func _stock_key(shop_id: String, item_id: String) -> String:
	return "%s|%s" % [shop_id, item_id]
