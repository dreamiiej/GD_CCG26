extends Node

const DAYS_PER_SEASON := 28

var minutes_per_day: float = 10.0
var _elapsed: float = 0.0
var paused: bool = false

func _process(delta: float) -> void:
	if paused:
		return
	_elapsed += delta
	if _elapsed >= minutes_per_day:
		_elapsed = 0.0
		advance_day()

func advance_day() -> void:
	EventBus.day_ended.emit(GameState.current_day, GameState.get_season())
	GameState.current_day += 1
	if GameState.current_day > DAYS_PER_SEASON:
		GameState.current_day = 1
		GameState.current_season_index = (GameState.current_season_index + 1) % GameState.SEASONS.size()
		if GameState.current_season_index == 0:
			GameState.current_year += 1
		EventBus.season_changed.emit(GameState.get_season())
	EventBus.day_started.emit(GameState.current_day, GameState.get_season())
