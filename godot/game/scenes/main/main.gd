extends Node

@onready var dungeon: Node2D = $Dungeon
@onready var fishing_pond: Node2D = $FishingPond
@onready var farm: Node2D = $Farm

var _scene_index := 2

func _ready() -> void:
	_show_scene(_scene_index)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_scene"):
		_scene_index = (_scene_index + 1) % 3
		_show_scene(_scene_index)

func _show_scene(index: int) -> void:
	dungeon.visible = index == 0
	fishing_pond.visible = index == 1
	farm.visible = index == 2
