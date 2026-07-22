extends Node2D

var grid_pos: Vector2i

@onready var bg: ColorRect = $Bg
@onready var crop_rect: ColorRect = $CropRect

const COLORS := {
	FarmManager.TileState.UNTILLED: Color(0.30, 0.50, 0.22),
	FarmManager.TileState.TILLED: Color(0.45, 0.28, 0.14),
	FarmManager.TileState.WATERED: Color(0.32, 0.22, 0.10),
	FarmManager.TileState.PLANTED: Color(0.40, 0.26, 0.12),
}

func setup(pos: Vector2i) -> void:
	grid_pos = pos
	position = FarmManager.grid_origin + Vector2(pos) * FarmManager.CELL_SIZE
	refresh()

func refresh() -> void:
	var tile := FarmManager.get_tile(grid_pos)
	var state: int = tile.state
	bg.color = COLORS.get(state, COLORS[FarmManager.TileState.UNTILLED])
	crop_rect.visible = state == FarmManager.TileState.PLANTED
	if crop_rect.visible:
		var crop := DataManager.get_crop(tile.crop_id)
		var max_days: int = maxi(int(crop.get("grow_days", 1)), 1)
		var progress: float = clampf(float(tile.grow_days) / float(max_days), 0.05, 1.0)
		var height: float = (FarmManager.CELL_SIZE - 4) * progress
		crop_rect.offset_top = FarmManager.CELL_SIZE - 2.0 - height
		crop_rect.offset_bottom = FarmManager.CELL_SIZE - 2.0
		crop_rect.color = Color(0.2, 0.5, 0.2).lerp(Color(0.1, 0.9, 0.1), progress)
