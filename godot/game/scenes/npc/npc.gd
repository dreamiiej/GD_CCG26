extends CharacterBody2D

@export var npc_id: String = ""

var _player_in_range: bool = false

@onready var interact_area: Area2D = $InteractArea
@onready var name_label: Label = $NameLabel

func _ready() -> void:
	var data := DataManager.get_npc(npc_id)
	if not data.is_empty():
		name_label.text = str(data.get("name", ""))
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	NpcManager.register_npc(npc_id, self)

func _exit_tree() -> void:
	NpcManager.unregister_npc(npc_id)

func interact() -> void:
	if not _player_in_range or DialogueManager.is_active:
		return
	var data := DataManager.get_npc(npc_id)
	var default_id := str(data.get("default_dialogue_id", ""))
	var entry_id := NpcManager.get_entry_dialogue(npc_id, default_id)
	DialogueManager.start_dialogue(npc_id, entry_id)

func is_player_nearby() -> bool:
	return _player_in_range

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		if body.has_method("register_nearby_npc"):
			body.register_nearby_npc(self)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		if body.has_method("unregister_nearby_npc"):
			body.unregister_nearby_npc(self)
