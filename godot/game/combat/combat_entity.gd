class_name CombatEntity
extends CharacterBody2D

signal died
signal hp_changed(current: int, maximum: int)

@export var max_hp: int = 100
@export var knockback_resist: float = 0.0

var current_hp: int = 100
var _invincible_timer: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO
const INVINCIBLE_DURATION := 0.8
const KNOCKBACK_DECAY := 8.0

func _ready() -> void:
	current_hp = max_hp

func _physics_process(delta: float) -> void:
	if _invincible_timer > 0.0:
		_invincible_timer -= delta
	if _knockback_velocity.length() > 1.0:
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * 60.0 * delta)
	else:
		_knockback_velocity = Vector2.ZERO

func is_invincible() -> bool:
	return _invincible_timer > 0.0

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO, _source: Node = null) -> void:
	if is_invincible() or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_invincible_timer = INVINCIBLE_DURATION
	var resisted := knockback * (1.0 - knockback_resist)
	_knockback_velocity += resisted
	hp_changed.emit(current_hp, max_hp)
	modulate = Color(1.5, 0.5, 0.5)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)
	if current_hp <= 0:
		died.emit()

func apply_knockback_to_velocity() -> void:
	velocity += _knockback_velocity

func heal(amount: int) -> void:
	current_hp = mini(max_hp, current_hp + amount)
	hp_changed.emit(current_hp, max_hp)
