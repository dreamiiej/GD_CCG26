extends Node

@onready var dungeon: Node2D = $Dungeon
@onready var fishing_pond: Node2D = $FishingPond
@onready var farm: Node2D = $Farm
@onready var town: Node2D = $Town

var _scene_index := 2

func _ready() -> void:
	WorldManager.map_changed.connect(_update_world_visibility)
	_show_scene(_scene_index)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_scene"):
		_scene_index = (_scene_index + 1) % 3
		_show_scene(_scene_index)

func _show_scene(index: int) -> void:
	dungeon.visible = index == 0
	fishing_pond.visible = index == 1
	var world_active := index == 2
	if not world_active:
		farm.visible = false
		town.visible = false
	else:
		_update_world_visibility(WorldManager.current_map)

func _update_world_visibility(map_id: String = "") -> void:
	var current := map_id if map_id != "" else WorldManager.current_map
	var world_active := _scene_index == 2
	farm.visible = world_active and current == "farm"
	town.visible = world_active and current == "town"
