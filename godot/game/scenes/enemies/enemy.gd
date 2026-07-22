extends CombatEntity

@export var enemy_id: String = "enemy_green_slime"

var _config: Dictionary = {}
var _player: Node2D
var _contact_cooldown: float = 0.0
var _wander_timer: float = 0.0
var _wander_dir: Vector2 = Vector2.ZERO

@onready var sprite: ColorRect = $ColorRect
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var contact_hitbox: Hitbox = $ContactHitbox

func _ready() -> void:
	_config = DataManager.get_enemy(enemy_id)
	if _config.is_empty():
		push_error("未知怪物: %s" % enemy_id)
		queue_free()
		return
	max_hp = int(_config.get("max_hp", 10))
	current_hp = max_hp
	knockback_resist = float(_config.get("knockback_resist", 0))
	hurtbox.owner_entity = self
	contact_hitbox.owner_entity = self
	contact_hitbox.damage = int(_config.get("contact_damage", 1))
	contact_hitbox.knockback = 20.0
	contact_hitbox.deactivate()
	var color_str: String = _config.get("color", "#ffffff")
	sprite.color = Color(color_str)
	var size_f := float(_config.get("size", 12))
	sprite.size = Vector2(size_f * 2, size_f * 2)
	sprite.position = Vector2(-size_f, -size_f)
	died.connect(_on_died)

func setup(id: String, player: Node2D) -> void:
	enemy_id = id
	_player = player
	_config = DataManager.get_enemy(enemy_id)
	max_hp = int(_config.get("max_hp", 10))
	current_hp = max_hp

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if current_hp <= 0:
		return
	if _contact_cooldown > 0.0:
		_contact_cooldown -= delta
		contact_hitbox.deactivate()
	else:
		contact_hitbox.activate()
	if _player == null or not is_instance_valid(_player):
		return
	var to_player := _player.global_position - global_position
	var dist := to_player.length()
	var detection := float(_config.get("detection_range", 120))
	var move_speed := float(_config.get("move_speed", 40))
	if dist < detection and dist > 4.0:
		velocity = to_player.normalized() * move_speed
	elif _wander_timer <= 0.0:
		_wander_timer = randf_range(1.0, 2.5)
		_wander_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		velocity = _wander_dir * move_speed * 0.3
	else:
		_wander_timer -= delta
		velocity = _wander_dir * move_speed * 0.3
	apply_knockback_to_velocity()
	move_and_slide()

func _on_died() -> void:
	_spawn_loot()
	DungeonManager.register_enemy_killed(enemy_id)
	queue_free()

func _spawn_loot() -> void:
	var loot_table_id: String = _config.get("loot_table_id", "")
	var drops := DataManager.roll_loot(loot_table_id)
	for drop in drops:
		var item_id: String = drop.get("item_id", "")
		var count: int = int(drop.get("count", 1))
		if item_id == "":
			continue
		var loot_scene := preload("res://game/scenes/dungeon/loot_drop.tscn")
		var loot := loot_scene.instantiate()
		loot.setup(item_id, count)
		loot.global_position = global_position + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		get_parent().call_deferred("add_child", loot)

func on_hit_landed(_target: Node) -> void:
	_contact_cooldown = float(_config.get("contact_cooldown", 1.0))
