extends Node

const SEASONS: Array[String] = ["春", "夏", "秋", "冬"]
const PLAYER_MAX_HP := 100
const DEFAULT_WEAPON := "weapon_rusty_sword"

var money: int = 500
var current_day: int = 1
var current_season_index: int = 0
var current_year: int = 1
var flags: Dictionary = {}

var player_hp: int = PLAYER_MAX_HP
var player_max_hp: int = PLAYER_MAX_HP
var equipped_weapon: String = DEFAULT_WEAPON
var dungeon_loot: Dictionary = {}

func get_season() -> String:
	return SEASONS[current_season_index]

func add_money(amount: int) -> void:
	money += amount
	EventBus.money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if money < amount:
		return false
	money -= amount
	EventBus.money_changed.emit(money)
	return true

func reset_player_combat() -> void:
	player_hp = player_max_hp
	EventBus.player_hp_changed.emit(player_hp, player_max_hp)

func damage_player(amount: int) -> void:
	player_hp = maxi(0, player_hp - amount)
	EventBus.player_hp_changed.emit(player_hp, player_max_hp)
	if player_hp <= 0:
		EventBus.player_died.emit()

func add_loot(item_id: String, count: int) -> void:
	dungeon_loot[item_id] = dungeon_loot.get(item_id, 0) + count
	EventBus.loot_picked.emit(item_id, count)

func merge_loot_to_inventory() -> void:
	for item_id in dungeon_loot:
		flags["loot_%s" % item_id] = flags.get("loot_%s" % item_id, 0) + dungeon_loot[item_id]
	dungeon_loot.clear()
