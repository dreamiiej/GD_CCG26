extends Node

const SAVE_DIR := "user://saves/"
const SAVE_VERSION := 1

func save_game(slot: int = 0) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var data := {
		"version": SAVE_VERSION,
		"time": {
			"day": GameState.current_day,
			"season": GameState.get_season(),
			"year": GameState.current_year,
		},
		"player": {
			"money": GameState.money,
			"flags": GameState.flags,
		},
	}
	var path := "%sslot_%d.json" % [SAVE_DIR, slot]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true

func load_game(slot: int = 0) -> bool:
	var path := "%sslot_%d.json" % [SAVE_DIR, slot]
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	if data == null:
		return false
	var time_data: Dictionary = data.get("time", {})
	GameState.current_day = int(time_data.get("day", 1))
	GameState.current_year = int(time_data.get("year", 1))
	var season: String = time_data.get("season", "春")
	GameState.current_season_index = GameState.SEASONS.find(season)
	var player_data: Dictionary = data.get("player", {})
	GameState.money = int(player_data.get("money", 500))
	GameState.flags = player_data.get("flags", {})
	return true
