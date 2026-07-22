extends Node

signal player_hp_changed(current: int, maximum: int)
signal player_died
signal enemy_killed(enemy_id: String)
signal floor_cleared(floor: int)
signal floor_changed(floor: int)
signal loot_picked(item_id: String, count: int)
signal attack_performed
