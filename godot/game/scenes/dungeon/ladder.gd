extends Area2D

signal activated

var _active: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	visible = false
	monitoring = false
	body_entered.connect(_on_body_entered)

func show_ladder() -> void:
	visible = true
	monitoring = true
	_active = true
	label.text = "▼ 按 E 下楼"

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Input.is_action_just_pressed("interact"):
		activated.emit()
