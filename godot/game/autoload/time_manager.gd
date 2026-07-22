extends Node

const DAYS_PER_SEASON := 28

var minutes_per_day: float = 10.0
var _elapsed: float = 0.0
var _current_hour: int = 6
var paused: bool = false

func _ready() -> void:
	call_deferred("_emit_initial")

func _emit_initial() -> void:
	EventBus.day_started.emit(GameState.current_day, GameState.get_season())

func _process(delta: float) -> void:
	if paused:
		return
	var old_hour := _current_hour
	_elapsed += delta
	_current_hour = int(floor(_elapsed / minutes_per_day * 24.0)) % 24
	if _current_hour != old_hour:
		EventBus.hour_changed.emit(_current_hour)
	if _elapsed >= minutes_per_day:
		_elapsed = 0.0
		_current_hour = 6
		advance_day()

func get_hour() -> int:
	return _current_hour

func set_hour(hour: int) -> void:
	_current_hour = clampi(hour, 0, 23)
	_elapsed = float(_current_hour) / 24.0 * minutes_per_day

func get_time_string() -> String:
	return "%02d:00" % _current_hour

func advance_day() -> void:
	EventBus.day_ended.emit(GameState.current_day, GameState.get_season())
	SaveManager.save_game(0)
	GameState.current_day += 1
	if GameState.current_day > DAYS_PER_SEASON:
		GameState.current_day = 1
		GameState.current_season_index = (GameState.current_season_index + 1) % GameState.SEASONS.size()
		if GameState.current_season_index == 0:
			GameState.current_year += 1
		EventBus.season_changed.emit(GameState.get_season())
	EventBus.day_started.emit(GameState.current_day, GameState.get_season())
