extends Node

signal tile_changed(grid_pos: Vector2i)

enum TileState { UNTILLED, TILLED, WATERED, PLANTED }

const CELL_SIZE := 16
const GRID_WIDTH := 12
const GRID_HEIGHT := 8

var grid_origin: Vector2 = Vector2(-96, -64)
var _tiles: Dictionary = {}

func _ready() -> void:
	EventBus.day_started.connect(_on_day_started)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	var local := world_pos - grid_origin
	return Vector2i(floori(local.x / CELL_SIZE), floori(local.y / CELL_SIZE))

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return grid_origin + Vector2(grid_pos) * CELL_SIZE + Vector2(CELL_SIZE, CELL_SIZE) * 0.5

func is_in_grid(grid_pos: Vector2i) -> bool:
	return grid_pos.x >= 0 and grid_pos.x < GRID_WIDTH and grid_pos.y >= 0 and grid_pos.y < GRID_HEIGHT

func get_tile(grid_pos: Vector2i) -> Dictionary:
	return _tiles.get(_key(grid_pos), _default_tile())

func use_tool_at(grid_pos: Vector2i, item_id: String) -> bool:
	if not is_in_grid(grid_pos):
		return false
	var item := DataManager.get_item(item_id)
	if item.is_empty():
		return _try_harvest(grid_pos)
	var item_type: String = item.get("type", "")
	match item_type:
		"tool":
			return _use_tool(grid_pos, item_id)
		"crop_seed":
			return _plant_seed(grid_pos, item_id)
		_:
			return _try_harvest(grid_pos)

func _use_tool(grid_pos: Vector2i, item_id: String) -> bool:
	var tile := get_tile(grid_pos)
	match item_id:
		"item_hoe":
			if tile.state != TileState.UNTILLED:
				return false
			_set_tile(grid_pos, {"state": TileState.TILLED, "crop_id": "", "grow_days": 0, "watered": false})
			return true
		"item_watering_can":
			if tile.state == TileState.TILLED:
				_set_tile(grid_pos, {"state": TileState.WATERED, "crop_id": "", "grow_days": 0, "watered": true})
				return true
			if tile.state == TileState.PLANTED:
				tile.watered = true
				_set_tile(grid_pos, tile)
				return true
	return false

func _plant_seed(grid_pos: Vector2i, seed_item_id: String) -> bool:
	var tile := get_tile(grid_pos)
	if tile.state != TileState.TILLED and tile.state != TileState.WATERED:
		return false
	if tile.state == TileState.PLANTED:
		return false
	var crop := DataManager.get_crop_by_seed(seed_item_id)
	if crop.is_empty():
		return false
	var seasons: Array = crop.get("seasons", [])
	if not seasons.is_empty() and GameState.get_season() not in seasons:
		return false
	if not InventoryManager.remove_item(seed_item_id, 1):
		return false
	_set_tile(grid_pos, {
		"state": TileState.PLANTED,
		"crop_id": crop.get("id", ""),
		"grow_days": 0,
		"watered": tile.state == TileState.WATERED,
	})
	return true

func _try_harvest(grid_pos: Vector2i) -> bool:
	var tile := get_tile(grid_pos)
	if tile.state != TileState.PLANTED:
		return false
	var crop := DataManager.get_crop(tile.crop_id)
	if crop.is_empty():
		return false
	if int(tile.grow_days) < int(crop.get("grow_days", 999)):
		return false
	var harvest_id: String = crop.get("harvest_item_id", "")
	InventoryManager.add_item(harvest_id, 1)
	EventBus.crop_harvested.emit(tile.crop_id, harvest_id)
	_set_tile(grid_pos, {"state": TileState.TILLED, "crop_id": "", "grow_days": 0, "watered": false})
	return true

func water_all_tilled() -> void:
	for key in _tiles.keys():
		var tile: Dictionary = _tiles[key]
		if tile.state == TileState.TILLED:
			tile.state = TileState.WATERED
			tile.watered = true
			_tiles[key] = tile
			tile_changed.emit(_parse_key(key))
		elif tile.state == TileState.PLANTED:
			tile.watered = true
			_tiles[key] = tile
			tile_changed.emit(_parse_key(key))

func _on_day_started(_day: int, _season: String) -> void:
	for key in _tiles.keys():
		var tile: Dictionary = _tiles[key]
		if tile.state == TileState.PLANTED and tile.watered:
			tile.grow_days = int(tile.grow_days) + 1
		if tile.state == TileState.WATERED and tile.crop_id == "":
			tile.state = TileState.TILLED
		tile.watered = false
		_tiles[key] = tile
		tile_changed.emit(_parse_key(key))

func get_save_data() -> Array:
	var result: Array = []
	for key in _tiles.keys():
		var parts: PackedStringArray = key.split(",")
		var tile: Dictionary = _tiles[key]
		result.append({
			"x": int(parts[0]),
			"y": int(parts[1]),
			"state": tile.state,
			"crop_id": tile.crop_id,
			"grow_days": tile.grow_days,
			"watered": tile.watered,
		})
	return result

func load_data(data: Array) -> void:
	_tiles.clear()
	for entry in data:
		var pos := Vector2i(int(entry.get("x", 0)), int(entry.get("y", 0)))
		_tiles[_key(pos)] = {
			"state": int(entry.get("state", TileState.UNTILLED)),
			"crop_id": str(entry.get("crop_id", "")),
			"grow_days": int(entry.get("grow_days", 0)),
			"watered": bool(entry.get("watered", false)),
		}
		tile_changed.emit(pos)

func _set_tile(grid_pos: Vector2i, tile: Dictionary) -> void:
	_tiles[_key(grid_pos)] = tile
	tile_changed.emit(grid_pos)

func _default_tile() -> Dictionary:
	return {"state": TileState.UNTILLED, "crop_id": "", "grow_days": 0, "watered": false}

func _key(grid_pos: Vector2i) -> String:
	return "%d,%d" % [grid_pos.x, grid_pos.y]

func _parse_key(key: String) -> Vector2i:
	var parts := key.split(",")
	return Vector2i(int(parts[0]), int(parts[1]))
