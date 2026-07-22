extends Area2D

var _player_nearby: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interact() -> void:
	if not _player_nearby:
		return
	if ShippingManager.deposit_selected():
		EventBus.item_collected.emit(InventoryManager.get_selected_item_id(), 1)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		if body.has_method("register_nearby_npc"):
			body.register_nearby_npc(self)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		if body.has_method("unregister_nearby_npc"):
			body.unregister_nearby_npc(self)
