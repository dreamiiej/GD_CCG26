extends Node2D

var _cells: Dictionary = {}

func _ready() -> void:
	for x in FarmManager.GRID_WIDTH:
		for y in FarmManager.GRID_HEIGHT:
			var cell := preload("res://game/scenes/farming/soil_cell.tscn").instantiate()
			var pos := Vector2i(x, y)
			cell.setup(pos)
			add_child(cell)
			_cells[pos] = cell
	FarmManager.tile_changed.connect(_on_tile_changed)

func _on_tile_changed(grid_pos: Vector2i) -> void:
	if _cells.has(grid_pos):
		_cells[grid_pos].refresh()
