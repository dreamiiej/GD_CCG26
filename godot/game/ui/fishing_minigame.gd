extends Control

signal finished(success: bool)

const TRACK_HEIGHT := 200.0

var _fish_data: Dictionary = {}
var _rod_data: Dictionary = {}
var _fish_pos: float = 50.0
var _bar_pos: float = 40.0
var _bar_velocity: float = 0.0
var _progress: float = 30.0
var _time: float = 0.0
var _dart_timer: float = 0.0
var _dart_target: float = 50.0
var _mixed_target: float = 50.0
var _active: bool = false

@onready var fish_marker: ColorRect = $Panel/Track/FishMarker
@onready var bar_marker: ColorRect = $Panel/Track/BarMarker
@onready var progress_bar: ProgressBar = $Panel/ProgressBar
@onready var fish_label: Label = $Panel/FishLabel

func _ready() -> void:
	visible = false
	EventBus.fishing_minigame_start.connect(_on_minigame_start)

func _on_minigame_start(fish_id: String) -> void:
	var fish := DataManager.get_fish(fish_id)
	var rod := FishingManager.get_rod_data()
	start(fish, rod)

func start(fish_data: Dictionary, rod_data: Dictionary) -> void:
	_fish_data = fish_data
	_rod_data = rod_data
	_fish_pos = 50.0
	_bar_pos = 40.0
	_bar_velocity = 0.0
	_progress = 30.0
	_time = 0.0
	_dart_timer = 0.0
	_mixed_target = randf_range(20, 80)
	_dart_target = randf_range(20, 80)
	_active = true
	visible = true
	fish_label.text = "钓获: %s" % fish_data.get("name", "")
	_update_visuals()

func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	_update_fish(delta)
	_update_bar(delta)
	_update_progress(delta)
	_update_visuals()
	if _progress >= 100.0:
		_end(true)
	elif _progress <= 0.0:
		_end(false)

func _update_fish(delta: float) -> void:
	var behavior: String = _fish_data.get("behavior", "mixed")
	var speed := float(_fish_data.get("difficulty", 30)) * 0.4
	match behavior:
		"smooth":
			_fish_pos = 50.0 + sin(_time * 1.8) * 35.0
		"dart":
			_dart_timer -= delta
			if _dart_timer <= 0.0:
				_dart_timer = randf_range(0.3, 0.8)
				_dart_target = randf_range(10, 90)
			_fish_pos = move_toward(_fish_pos, _dart_target, speed * 2.5 * delta)
		"sinker":
			_fish_pos = move_toward(_fish_pos, randf_range(65, 92), speed * 0.6 * delta)
		"floater":
			_fish_pos = move_toward(_fish_pos, randf_range(8, 35), speed * 0.6 * delta)
		_:
			_fish_pos = move_toward(_fish_pos, _mixed_target, speed * delta)
			if absf(_fish_pos - _mixed_target) < 2.0:
				_mixed_target = randf_range(15, 85)
	_fish_pos = clampf(_fish_pos, 5.0, 95.0)

func _update_bar(delta: float) -> void:
	var bar_size := float(_rod_data.get("bar_size", 36))
	var gravity := float(_rod_data.get("bar_gravity", 120))
	var lift := float(_rod_data.get("bar_lift", 200))
	if Input.is_action_pressed("fish_reel"):
		_bar_velocity -= lift * delta
	else:
		_bar_velocity += gravity * delta
	_bar_velocity = clampf(_bar_velocity, -250.0, 250.0)
	_bar_pos += _bar_velocity * delta
	_bar_pos = clampf(_bar_pos, 0.0, 100.0 - bar_size * 100.0 / TRACK_HEIGHT)

func _update_progress(delta: float) -> void:
	var bar_size := float(_rod_data.get("bar_size", 36))
	var bar_size_pct := bar_size * 100.0 / TRACK_HEIGHT
	var fish_in_bar := _fish_pos >= _bar_pos and _fish_pos <= _bar_pos + bar_size_pct
	if fish_in_bar:
		_progress += float(_fish_data.get("progress_rate", 20)) * delta
	else:
		_progress -= float(_fish_data.get("escape_rate", 20)) * delta
	_progress = clampf(_progress, 0.0, 100.0)

func _update_visuals() -> void:
	var bar_size := float(_rod_data.get("bar_size", 36))
	var fish_y := _fish_pos / 100.0 * TRACK_HEIGHT - 4
	var bar_y := _bar_pos / 100.0 * TRACK_HEIGHT
	fish_marker.position.y = fish_y
	var color_str: String = _fish_data.get("color", "#ffffff")
	fish_marker.color = Color(color_str)
	bar_marker.position.y = bar_y
	bar_marker.size.y = bar_size
	progress_bar.value = _progress

func _end(success: bool) -> void:
	_active = false
	visible = false
	finished.emit(success)
	FishingManager.on_minigame_finished(success)
