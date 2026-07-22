extends Node

signal map_changed(map_id: String)

var current_map: String = "farm"
var _spawn_positions: Dictionary = {
	"farm": Vector2(0, 40),
	"town": Vector2(-40, 0),
}

func travel_to(map_id: String, spawn_position: Vector2 = Vector2.INF, from_position: Vector2 = Vector2.INF) -> void:
	if from_position != Vector2.INF:
		_spawn_positions[current_map] = from_position
	if spawn_position != Vector2.INF:
		_spawn_positions[map_id] = spawn_position
	current_map = map_id
	map_changed.emit(map_id)

func get_spawn_position(map_id: String) -> Vector2:
	return _spawn_positions.get(map_id, Vector2.ZERO)

func get_save_data() -> Dictionary:
	return {
		"current_map": current_map,
		"spawn_positions": _spawn_positions.duplicate(),
	}

func load_data(data: Dictionary) -> void:
	current_map = str(data.get("current_map", "farm"))
	_spawn_positions = data.get("spawn_positions", _spawn_positions).duplicate()
	map_changed.emit(current_map)
