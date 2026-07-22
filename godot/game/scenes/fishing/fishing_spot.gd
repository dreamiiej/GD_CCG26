extends Area2D
class_name FishingSpot

@export var spot_id: String = "spot_farm_pond"

var player_inside: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var spot := DataManager.get_fishing_spot(spot_id)
	label.text = spot.get("name", "钓点")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Fisherman":
		player_inside = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Fisherman":
		player_inside = false

func can_fish() -> bool:
	return player_inside and not FishingManager.is_busy()
