extends Control

@onready var panel: PanelContainer = $Panel
@onready var name_label: Label = $Panel/Margin/VBox/NameLabel
@onready var text_label: Label = $Panel/Margin/VBox/TextLabel
@onready var choices_box: VBoxContainer = $Panel/Margin/VBox/ChoicesBox
@onready var continue_button: Button = $Panel/Margin/VBox/ContinueButton
@onready var end_button: Button = $Panel/Margin/VBox/EndButton

func _ready() -> void:
	visible = false
	DialogueManager.node_changed.connect(_on_node_changed)
	EventBus.dialogue_started.connect(func(_npc_id): visible = true)
	EventBus.dialogue_ended.connect(func(_npc_id): visible = false)
	continue_button.pressed.connect(_on_continue_pressed)
	end_button.pressed.connect(_on_end_pressed)

func _on_node_changed(npc_name: String, text: String, choices: Array, has_continue: bool) -> void:
	name_label.text = npc_name
	text_label.text = text
	_clear_choices()
	for i in choices.size():
		var btn := Button.new()
		btn.text = str(choices[i].get("label", ""))
		var idx := i
		btn.pressed.connect(func(): DialogueManager.select_choice(idx))
		choices_box.add_child(btn)
	continue_button.visible = has_continue
	end_button.visible = choices.is_empty() and not has_continue

func _on_continue_pressed() -> void:
	DialogueManager.advance()

func _on_end_pressed() -> void:
	DialogueManager.end_dialogue()

func _clear_choices() -> void:
	for child in choices_box.get_children():
		child.queue_free()
