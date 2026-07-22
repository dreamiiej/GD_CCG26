extends CombatEntity

@export var speed: float = 80.0

var facing: Vector2 = Vector2.DOWN
var _attack_cooldown: float = 0.0
var _is_attacking: bool = false
var _nearby: Array = []

@onready var sprite: ColorRect = $Sprite2D
@onready var attack_hitbox: Hitbox = $AttackPivot/AttackHitbox
@onready var attack_pivot: Node2D = $AttackPivot
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var attack_visual: Polygon2D = $AttackPivot/AttackVisual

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
	max_hp = GameState.player_max_hp
	current_hp = GameState.player_hp
	knockback_resist = 0.2
	hurtbox.owner_entity = self
	attack_hitbox.owner_entity = self
	attack_hitbox.deactivate()
	attack_visual.visible = false
	hp_changed.connect(_on_hp_changed)
	died.connect(_on_died)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if DialogueManager.is_active:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if _is_attacking:
		apply_knockback_to_velocity()
		move_and_slide()
		return
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if direction.length() > 0.1:
		facing = direction.normalized()
	velocity = direction * speed
	apply_knockback_to_velocity()
	move_and_slide()
	if Input.is_action_just_pressed("attack"):
		_try_attack()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if DialogueManager.is_active:
		return
	for node in _nearby:
		if node.has_method("interact"):
			node.interact()
			return

func _try_attack() -> void:
	if _attack_cooldown > 0.0 or _is_attacking:
		return
	var weapon := DataManager.get_weapon(GameState.equipped_weapon)
	if weapon.is_empty():
		return
	_is_attacking = true
	_attack_cooldown = float(weapon.get("cooldown", 0.45))
	attack_hitbox.damage = int(weapon.get("damage", 10))
	attack_hitbox.knockback = float(weapon.get("knockback", 50))
	var attack_range := float(weapon.get("range", 30))
	attack_pivot.rotation = facing.angle()
	attack_hitbox.position = Vector2(attack_range * 0.5, 0)
	var shape := attack_hitbox.get_child(0) as CollisionShape2D
	if shape and shape.shape is RectangleShape2D:
		(shape.shape as RectangleShape2D).size = Vector2(attack_range, attack_range * 0.6)
	attack_visual.rotation = 0
	attack_visual.visible = true
	attack_hitbox.activate()
	EventBus.attack_performed.emit()
	var swing_duration := float(weapon.get("swing_duration", 0.12))
	await get_tree().create_timer(swing_duration).timeout
	attack_hitbox.deactivate()
	attack_visual.visible = false
	_is_attacking = false

func _on_hp_changed(current: int, maximum: int) -> void:
	GameState.player_hp = current
	GameState.player_max_hp = maximum
	EventBus.player_hp_changed.emit(current, maximum)

func _on_died() -> void:
	EventBus.player_died.emit()

func take_damage(amount: int, knockback_force: Vector2 = Vector2.ZERO, source: Node = null) -> void:
	super.take_damage(amount, knockback_force, source)
	if current_hp <= 0:
		GameState.player_hp = 0
