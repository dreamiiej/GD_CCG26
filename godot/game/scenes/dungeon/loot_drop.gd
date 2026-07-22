extends Area2D

var item_id: String = ""
var count: int = 1

@onready var label: Label = $Label

func setup(p_item_id: String, p_count: int) -> void:
	item_id = p_item_id
	count = p_count
	var item_data := DataManager.get_item(item_id)
	label.text = item_data.get("name", item_id)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		GameState.add_loot(item_id, count)
		queue_free()
