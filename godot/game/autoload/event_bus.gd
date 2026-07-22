extends Node

signal day_started(day: int, season: String)
signal day_ended(day: int, season: String)
signal season_changed(season: String)
signal item_collected(item_id: String, count: int)
signal crop_harvested(crop_id: String, item_id: String)
signal money_changed(amount: int)
signal dialogue_started(npc_id: String)
signal dialogue_ended(npc_id: String)
