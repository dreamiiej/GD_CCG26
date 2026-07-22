extends Control

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/Margin/VBox/TitleLabel
@onready var item_list: VBoxContainer = $Panel/Margin/VBox/ItemList
@onready var sell_list: VBoxContainer = $Panel/Margin/VBox/SellList
@onready var close_button: Button = $Panel/Margin/VBox/CloseButton

var _shop_id: String = ""

func _ready() -> void:
	visible = false
	close_button.pressed.connect(_on_close_pressed)
	EventBus.shop_opened.connect(_on_shop_opened)
	EventBus.shop_closed.connect(func(): visible = false)
	ShopManager.item_bought.connect(func(_a, _b, _c): _refresh())
	ShopManager.item_sold.connect(func(_a, _b, _c): _refresh())
	InventoryManager.inventory_changed.connect(_refresh_sell)

func _on_shop_opened(shop_id: String) -> void:
	_shop_id = shop_id
	visible = true
	_refresh()

func _refresh() -> void:
	_clear_children(item_list)
	_clear_children(sell_list)
	title_label.text = "杂货店"
	for row in DataManager.get_shop_items(_shop_id):
		var item_id := str(row.get("item_id", ""))
		var item := DataManager.get_item(item_id)
		var price := int(row.get("price", 0))
		var stock := ShopManager.get_available_stock(_shop_id, item_id)
		var btn := Button.new()
		btn.text = "%s - %d金 (库存:%s)" % [item.get("name", item_id), price, str(stock) if stock < 999 else "∞"]
		btn.pressed.connect(func(): ShopManager.buy(item_id, 1))
		item_list.add_child(btn)
	for item_id in GameState.inventory.keys():
		var item := DataManager.get_item(item_id)
		var sell_price := int(item.get("sell_price", 0))
		if sell_price <= 0:
			continue
		var count := GameState.get_item_count(item_id)
		var btn := Button.new()
		btn.text = "卖出 %s x%d (%d金)" % [item.get("name", item_id), count, sell_price]
		btn.pressed.connect(func(): ShopManager.sell(item_id, 1))
		sell_list.add_child(btn)

func _refresh_sell() -> void:
	if visible:
		_refresh()

func _on_close_pressed() -> void:
	ShopManager.close_shop()

func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
