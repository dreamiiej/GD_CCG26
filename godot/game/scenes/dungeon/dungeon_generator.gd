class_name DungeonGenerator
extends RefCounted

const TILE_SIZE := 16
const ROOM_WIDTH := 24
const ROOM_HEIGHT := 18

static func generate(floor_data: Dictionary) -> Dictionary:
	var grid: Array = []
	for y in ROOM_HEIGHT:
		var row: Array = []
		for x in ROOM_WIDTH:
			row.append(1 if _is_border(x, y) else 0)
		grid.append(row)
	var obstacle_count := int(floor_data.get("obstacle_count", 6))
	_place_obstacles(grid, obstacle_count)
	var spawn_points := _collect_floor_tiles(grid)
	var player_spawn := Vector2(3 * TILE_SIZE + TILE_SIZE / 2, (ROOM_HEIGHT - 4) * TILE_SIZE + TILE_SIZE / 2)
	var ladder_pos := Vector2((ROOM_WIDTH - 4) * TILE_SIZE + TILE_SIZE / 2, 3 * TILE_SIZE + TILE_SIZE / 2)
	return {
		"grid": grid,
		"spawn_points": spawn_points,
		"player_spawn": player_spawn,
		"ladder_pos": ladder_pos,
		"pixel_size": Vector2(ROOM_WIDTH * TILE_SIZE, ROOM_HEIGHT * TILE_SIZE),
	}

static func _is_border(x: int, y: int) -> bool:
	return x == 0 or y == 0 or x == ROOM_WIDTH - 1 or y == ROOM_HEIGHT - 1

static func _place_obstacles(grid: Array, count: int) -> void:
	var placed := 0
	var attempts := 0
	while placed < count and attempts < count * 20:
		attempts += 1
		var x := randi_range(2, ROOM_WIDTH - 3)
		var y := randi_range(2, ROOM_HEIGHT - 3)
		if grid[y][x] == 0:
			grid[y][x] = 1
			placed += 1

static func _collect_floor_tiles(grid: Array) -> Array:
	var points: Array = []
	for y in grid.size():
		for x in grid[y].size():
			if grid[y][x] == 0:
				points.append(Vector2(x * TILE_SIZE + TILE_SIZE / 2, y * TILE_SIZE + TILE_SIZE / 2))
	points.shuffle()
	return points
