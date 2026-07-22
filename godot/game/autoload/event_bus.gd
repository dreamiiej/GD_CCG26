extends Node

signal day_started(day: int, season: String)
signal day_ended(day: int, season: String)
signal season_changed(season: String)
signal item_collected(item_id: String, count: int)
signal crop_harvested(crop_id: String, item_id: String)
signal money_changed(amount: int)
signal dialogue_started(npc_id: String)
signal dialogue_ended(npc_id: String)
signal player_hp_changed(current: int, maximum: int)
signal player_died
signal enemy_killed(enemy_id: String)
signal floor_cleared(floor: int)
signal floor_changed(floor: int)
signal loot_picked(item_id: String, count: int)
signal attack_performed
signal fishing_cast(spot_id: String)
signal fishing_bite(fish_id: String)
signal fishing_minigame_start(fish_id: String)
signal fishing_success(fish_id: String, item_id: String)
signal fishing_failed
signal fishing_state_changed(state: int)
signal fishing_level_up(level: int)
signal shop_opened(shop_id: String)
signal shop_closed
signal crafting_opened(station: String)
signal crafting_closed
signal weather_changed(weather_id: String)
signal affection_changed(npc_id: String, amount: int)
signal map_changed(map_id: String)
signal hour_changed(hour: int)
signal game_saved(slot: int)
signal game_loaded(slot: int)
