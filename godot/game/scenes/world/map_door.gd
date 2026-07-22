extends Area2D

@export var target_map: String = "town"
@export var spawn_position: Vector2 = Vector2(-40, 0)

var _player_nearby: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interact() -> void:
	if not _player_nearby:
		return
	var player := _get_active_player()
	if player:
		WorldManager.travel_to(target_map, spawn_position, player.global_position)

func _get_active_player() -> Node2D:
	for node in get_tree().get_nodes_in_group("player"):
		if node.get_parent().visible:
			return node
	return null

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
