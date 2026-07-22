extends CharacterBody2D

@export var speed: float = 80.0

var _nearby: Array = []

func register_nearby(node: Node) -> void:
	if node not in _nearby:
		_nearby.append(node)

func unregister_nearby(node: Node) -> void:
	_nearby.erase(node)

func register_nearby_npc(npc: Node) -> void:
	register_nearby(npc)

func unregister_nearby_npc(npc: Node) -> void:
	unregister_nearby(npc)

func _ready() -> void:
	add_to_group("player")

func _physics_process(_delta: float) -> void:
	if DialogueManager.is_active:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if direction.length() > 1.0:
		direction = direction.normalized()
	velocity = direction * speed
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if DialogueManager.is_active:
		return
	for node in _nearby:
		if node.has_method("interact"):
			node.interact()
			return
