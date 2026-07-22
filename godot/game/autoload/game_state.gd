extends Node

const SEASONS: Array[String] = ["春", "夏", "秋", "冬"]
const PLAYER_MAX_HP := 100
const DEFAULT_WEAPON := "weapon_rusty_sword"
const DEFAULT_ROD := "rod_bamboo"

var money: int = 500
var current_day: int = 1
var current_season_index: int = 0
var current_year: int = 1
var flags: Dictionary = {}

var player_hp: int = PLAYER_MAX_HP
var player_max_hp: int = PLAYER_MAX_HP
var equipped_weapon: String = DEFAULT_WEAPON
var equipped_rod: String = DEFAULT_ROD
var dungeon_loot: Dictionary = {}
var inventory: Dictionary = {
	"item_hoe": 1,
	"item_watering_can": 1,
	"item_turnip_seed": 15,
	"item_rod_bamboo": 1,
}
var fishing_level: int = 0
var fishing_exp: int = 0
var npc_affection: Dictionary = {}
var skill_exp: Dictionary = {}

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

func add_item(item_id: String, count: int) -> void:
	inventory[item_id] = inventory.get(item_id, 0) + count
	EventBus.item_collected.emit(item_id, count)

func get_item_count(item_id: String) -> int:
	return inventory.get(item_id, 0)

func merge_loot_to_inventory() -> void:
	for item_id in dungeon_loot:
		add_item(item_id, dungeon_loot[item_id])
	dungeon_loot.clear()

func get_time_slot() -> String:
	return "全天" if current_day % 2 == 1 else "夜晚"
