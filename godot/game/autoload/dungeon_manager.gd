extends Node

var current_floor: int = 1
var enemies_alive: int = 0
var floor_cleared: bool = false

func enter_dungeon(start_floor: int = 1) -> void:
	current_floor = start_floor
	enemies_alive = 0
	floor_cleared = false
	GameState.reset_player_combat()

func start_floor(enemy_count: int) -> void:
	enemies_alive = enemy_count
	floor_cleared = false
	EventBus.floor_changed.emit(current_floor)

func register_enemy_killed(enemy_id: String) -> void:
	enemies_alive = maxi(0, enemies_alive - 1)
	EventBus.enemy_killed.emit(enemy_id)
	if enemies_alive <= 0 and not floor_cleared:
		floor_cleared = true
		EventBus.floor_cleared.emit(current_floor)

func descend_floor() -> int:
	var floor_data := DataManager.get_dungeon_floor(current_floor)
	var next_floor := int(floor_data.get("next_floor", current_floor + 1))
	if DataManager.get_dungeon_floor(next_floor).is_empty():
		next_floor = current_floor + 1
	current_floor = next_floor
	floor_cleared = false
	return current_floor

func get_floor_data() -> Dictionary:
	return DataManager.get_dungeon_floor(current_floor)

func on_player_died() -> void:
	current_floor = 1
	floor_cleared = false
	enemies_alive = 0

func get_save_data() -> Dictionary:
	return {"current_floor": current_floor}

func load_data(data: Dictionary) -> void:
	current_floor = int(data.get("current_floor", 1))
