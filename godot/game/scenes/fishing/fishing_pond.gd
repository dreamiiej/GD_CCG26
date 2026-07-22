extends Node2D

@onready var fisherman: CharacterBody2D = $Fisherman
@onready var camera: Camera2D = $Camera2D
@onready var fishing_spot: Area2D = $FishingSpot

func _ready() -> void:
	camera.enabled = true
	fishing_spot.add_to_group("fishing_spots")
	fisherman.add_to_group("fisherman")

func _process(_delta: float) -> void:
	if fisherman:
		camera.global_position = fisherman.global_position
