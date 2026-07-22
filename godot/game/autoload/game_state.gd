extends Node

const SEASONS: Array[String] = ["春", "夏", "秋", "冬"]

var money: int = 500
var current_day: int = 1
var current_season_index: int = 0
var current_year: int = 1
var flags: Dictionary = {}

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
