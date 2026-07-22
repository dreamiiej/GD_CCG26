extends Control

@onready var hotbar: HBoxContainer = $Hotbar
@onready var panel: PanelContainer = $InventoryPanel
@onready var grid: GridContainer = $InventoryPanel/Margin/VBox/Grid

const SLOT_COLORS := {
	"tool": Color(0.6, 0.5, 0.3),
	"crop_seed": Color(0.4, 0.7, 0.3),
	"crop": Color(0.3, 0.8, 0.3),
	"fish": Color(0.3, 0.5, 0.9),
	"material": Color(0.5, 0.4, 0.6),
	"ore": Color(0.55, 0.55, 0.55),
}

func _ready() -> void:
	panel.visible = false
	InventoryManager.inventory_changed.connect(_refresh)
	InventoryManager.selection_changed.connect(_refresh)
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		panel.visible = not panel.visible
		get_viewport().set_input_as_handled()
	for i in range(9):
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			InventoryManager.select_slot(i)
			get_viewport().set_input_as_handled()

func _refresh() -> void:
	_clear_children(hotbar)
	_clear_children(grid)
	var slots := InventoryManager.get_slot_items()
	for i in slots.size():
		var entry: Dictionary = slots[i]
		var btn := _make_slot_button(entry, i, i == InventoryManager.selected_slot)
		hotbar.add_child(btn)
	for i in range(maxi(slots.size(), 8)):
		if i >= slots.size():
			var empty := _make_empty_slot()
			hotbar.add_child(empty)
	for item_id in GameState.inventory.keys():
		var count: int = GameState.inventory[item_id]
		if count <= 0:
			continue
		var item := DataManager.get_item(item_id)
		var slot_btn := _make_inventory_entry(str(item.get("name", item_id)), count, str(item.get("type", "")))
		grid.add_child(slot_btn)

func _make_slot_button(entry: Dictionary, index: int, selected: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(36, 36)
	btn.focus_mode = Control.FOCUS_NONE
	btn.text = "%s\n%d" % [entry.get("short", "?"), entry.get("count", 0)]
	btn.modulate = SLOT_COLORS.get(entry.get("type", ""), Color(0.7, 0.7, 0.7))
	if selected:
		btn.modulate = btn.modulate.lightened(0.3)
	var idx := index
	btn.pressed.connect(func(): InventoryManager.select_slot(idx))
	return btn

func _make_empty_slot() -> Control:
	var box := ColorRect.new()
	box.custom_minimum_size = Vector2(36, 36)
	box.color = Color(0.2, 0.2, 0.2, 0.5)
	return box

func _make_inventory_entry(item_name: String, count: int, item_type: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(72, 48)
	btn.focus_mode = Control.FOCUS_NONE
	btn.text = "%s x%d" % [item_name, count]
	btn.modulate = SLOT_COLORS.get(item_type, Color.WHITE)
	return btn

func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
