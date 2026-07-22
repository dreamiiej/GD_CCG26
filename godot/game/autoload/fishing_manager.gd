extends Node

enum State { IDLE, CASTING, WAITING, BITING, MINIGAME, REELING }

signal state_changed(state: State)

var current_state: State = State.IDLE
var current_spot_id: String = ""
var current_fish_id: String = ""
var _wait_timer: float = 0.0

func _ready() -> void:
	set_state(State.IDLE)

func _process(delta: float) -> void:
	if current_state == State.WAITING:
		_wait_timer -= delta
		if _wait_timer <= 0.0:
			_on_bite()

func can_cast() -> bool:
	return current_state == State.IDLE

func is_busy() -> bool:
	return current_state != State.IDLE

func start_cast(spot_id: String) -> void:
	if not can_cast():
		return
	current_spot_id = spot_id
	set_state(State.CASTING)
	EventBus.fishing_cast.emit(spot_id)
	await get_tree().create_timer(0.5).timeout
	set_state(State.WAITING)
	_wait_timer = randf_range(1.5, 4.0)

func _on_bite() -> void:
	var spot := DataManager.get_fishing_spot(current_spot_id)
	var pool: Array = spot.get("fish_pool", [])
	current_fish_id = DataManager.roll_fish(pool)
	if current_fish_id == "":
		cancel()
		return
	set_state(State.BITING)
	EventBus.fishing_bite.emit(current_fish_id)
	await get_tree().create_timer(0.3).timeout
	set_state(State.MINIGAME)
	EventBus.fishing_minigame_start.emit(current_fish_id)

func on_minigame_finished(success: bool) -> void:
	set_state(State.REELING)
	if success:
		var fish := DataManager.get_fish(current_fish_id)
		var item_id: String = fish.get("item_id", "")
		GameState.add_item(item_id, 1)
		GameState.fishing_exp += int(fish.get("difficulty", 10))
		_check_level_up()
		EventBus.fishing_success.emit(current_fish_id, item_id)
	else:
		EventBus.fishing_failed.emit()
	await get_tree().create_timer(0.8).timeout
	cancel()

func cancel() -> void:
	current_spot_id = ""
	current_fish_id = ""
	set_state(State.IDLE)

func set_state(state: State) -> void:
	current_state = state
	state_changed.emit(state)
	EventBus.fishing_state_changed.emit(state)

func _check_level_up() -> void:
	var thresholds := [0, 50, 150, 350, 700]
	for i in range(thresholds.size() - 1, -1, -1):
		if GameState.fishing_exp >= thresholds[i]:
			if GameState.fishing_level != i:
				GameState.fishing_level = i
				EventBus.fishing_level_up.emit(i)
			break

func get_rod_data() -> Dictionary:
	return DataManager.get_fishing_rod(GameState.equipped_rod)
