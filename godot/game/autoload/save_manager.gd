extends Node

const SAVE_DIR := "user://saves/"
const SAVE_VERSION := 2

func save_game(slot: int = 0) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var data := {
		"version": SAVE_VERSION,
		"time": {
			"day": GameState.current_day,
			"season": GameState.get_season(),
			"year": GameState.current_year,
			"hour": TimeManager.get_hour(),
		},
		"weather": WeatherManager.get_save_data(),
		"world": WorldManager.get_save_data(),
		"player": {
			"money": GameState.money,
			"flags": GameState.flags,
			"inventory": InventoryManager.get_save_data(),
			"quests": QuestManager.get_save_data(),
			"fishing_level": GameState.fishing_level,
			"fishing_exp": GameState.fishing_exp,
			"player_hp": GameState.player_hp,
			"player_max_hp": GameState.player_max_hp,
			"equipped_weapon": GameState.equipped_weapon,
			"equipped_rod": GameState.equipped_rod,
			"npc_affection": NpcManager.get_save_data(),
			"skills": SkillManager.get_save_data(),
		},
		"systems": {
			"dungeon": DungeonManager.get_save_data(),
			"shipping": ShippingManager.get_save_data(),
			"shop": ShopManager.get_save_data(),
		},
		"farm_tiles": FarmManager.get_save_data(),
	}
	var path := "%sslot_%d.json" % [SAVE_DIR, slot]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	EventBus.game_saved.emit(slot)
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
	TimeManager.set_hour(int(time_data.get("hour", 6)))
	WeatherManager.load_data(str(data.get("weather", "weather_sunny")))
	WorldManager.load_data(data.get("world", {}))
	var player_data: Dictionary = data.get("player", {})
	GameState.money = int(player_data.get("money", 500))
	GameState.flags = player_data.get("flags", {})
	GameState.fishing_level = int(player_data.get("fishing_level", 0))
	GameState.fishing_exp = int(player_data.get("fishing_exp", 0))
	GameState.player_hp = int(player_data.get("player_hp", GameState.PLAYER_MAX_HP))
	GameState.player_max_hp = int(player_data.get("player_max_hp", GameState.PLAYER_MAX_HP))
	GameState.equipped_weapon = str(player_data.get("equipped_weapon", GameState.DEFAULT_WEAPON))
	GameState.equipped_rod = str(player_data.get("equipped_rod", GameState.DEFAULT_ROD))
	NpcManager.load_data(player_data.get("npc_affection", {}))
	SkillManager.load_data(player_data.get("skills", {}))
	InventoryManager.load_data(player_data.get("inventory", {}))
	var quest_data: Dictionary = player_data.get("quests", {})
	QuestManager.load_data(quest_data.get("active", {}), quest_data.get("completed", []))
	var systems: Dictionary = data.get("systems", {})
	DungeonManager.load_data(systems.get("dungeon", {}))
	ShippingManager.load_data(systems.get("shipping", {}))
	ShopManager.load_data(systems.get("shop", {}))
	FarmManager.load_data(data.get("farm_tiles", []))
	EventBus.money_changed.emit(GameState.money)
	EventBus.game_loaded.emit(slot)
	return true
