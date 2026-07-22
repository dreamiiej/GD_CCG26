class_name Hitbox
extends Area2D

@export var damage: int = 1
@export var knockback: float = 0.0
@export var owner_entity: Node2D

var _hit_targets: Array[Node] = []

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func activate() -> void:
	_hit_targets.clear()
	monitoring = true
	set_deferred("monitoring", true)

func deactivate() -> void:
	monitoring = false
	_hit_targets.clear()

func _try_hit(target: Node) -> void:
	if target == owner_entity or target in _hit_targets:
		return
	if not target.has_method("take_damage"):
		return
	_hit_targets.append(target)
	var direction := Vector2.RIGHT
	if owner_entity:
		direction = (target.global_position - owner_entity.global_position).normalized()
	target.take_damage(damage, direction * knockback, owner_entity)
	if owner_entity.has_method("on_hit_landed"):
		owner_entity.on_hit_landed(target)

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		_try_hit(area.owner_entity)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		_try_hit(body)
