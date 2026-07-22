extends Control

@onready var panel: PanelContainer = $Panel
@onready var recipe_list: VBoxContainer = $Panel/Margin/VBox/RecipeList
@onready var close_button: Button = $Panel/Margin/VBox/CloseButton

var _station: String = ""

func _ready() -> void:
	visible = false
	close_button.pressed.connect(func(): visible = false)
	EventBus.crafting_opened.connect(_on_crafting_opened)
	CraftingManager.recipe_crafted.connect(func(_id): _refresh())

func _on_crafting_opened(station: String) -> void:
	_station = station
	visible = true
	_refresh()

func _refresh() -> void:
	_clear_children(recipe_list)
	for row in DataManager.get_recipes_by_station(_station):
		var recipe_id := str(row.get("id", ""))
		var output := DataManager.get_item(str(row.get("output_item", "")))
		var can := CraftingManager.can_craft(recipe_id)
		var btn := Button.new()
		btn.text = "%s%s" % [output.get("name", recipe_id), "" if can else " (材料不足)"]
		btn.disabled = not can
		btn.pressed.connect(func(): CraftingManager.craft(recipe_id))
		recipe_list.add_child(btn)

func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
