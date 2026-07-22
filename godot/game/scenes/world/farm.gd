extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	camera.enabled = true

func _process(_delta: float) -> void:
	if player:
		camera.global_position = player.global_position
