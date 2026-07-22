extends CharacterBody2D

@export var speed: float = 70.0

var facing: Vector2 = Vector2.DOWN
var near_spot: FishingSpot = null
var _frozen: bool = false

@onready var sprite: ColorRect = $Sprite2D
@onready var bobber: Node2D = $Bobber

func _ready() -> void:
	bobber.visible = false
	FishingManager.state_changed.connect(_on_fishing_state_changed)
	EventBus.fishing_cast.connect(_on_cast)
	EventBus.fishing_bite.connect(_on_bite)

func _physics_process(_delta: float) -> void:
	if _frozen or FishingManager.is_busy():
		velocity = Vector2.ZERO
		move_and_slide()
		_try_cast()
		return
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if direction.length() > 0.1:
		facing = direction.normalized()
	velocity = direction * speed
	move_and_slide()
	_find_nearby_spot()
	_try_cast()

func _find_nearby_spot() -> void:
	near_spot = null
	for spot in get_tree().get_nodes_in_group("fishing_spots"):
		if spot is FishingSpot and spot.can_fish():
			var dist := global_position.distance_to(spot.global_position)
			if dist < 100.0:
				near_spot = spot

func _try_cast() -> void:
	if not Input.is_action_just_pressed("fish_cast"):
		return
	if near_spot == null:
		return
	if not near_spot.can_fish():
		return
	FishingManager.start_cast(near_spot.spot_id)

func _on_fishing_state_changed(state: FishingManager.State) -> void:
	_frozen = state != FishingManager.State.IDLE

func _on_cast(_spot_id: String) -> void:
	bobber.visible = true
	bobber.global_position = global_position + facing * 40.0

func _on_bite(_fish_id: String) -> void:
	bobber.visible = false
