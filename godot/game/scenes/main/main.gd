extends Node

@onready var dungeon: Node2D = $Dungeon
@onready var fishing_pond: Node2D = $FishingPond

func _ready() -> void:
	dungeon.visible = false
	fishing_pond.visible = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_scene"):
		var show_fishing := not fishing_pond.visible
		fishing_pond.visible = show_fishing
		dungeon.visible = not show_fishing
