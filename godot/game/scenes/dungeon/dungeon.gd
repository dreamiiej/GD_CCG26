extends Node2D

const TILE_SIZE := 16
const ENEMY_SCENE := preload("res://game/scenes/enemies/enemy.tscn")

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var walls: Node2D = $Walls
@onready var floor_bg: ColorRect = $FloorBg
@onready var ladder: Area2D = $Ladder
@onready var combat_hud: CanvasLayer = $CombatHUD

var _spawn_points: Array = []

func _ready() -> void:
	DungeonManager.enter_dungeon(1)
	EventBus.player_died.connect(_on_player_died)
	EventBus.floor_cleared.connect(_on_floor_cleared)
	ladder.activated.connect(_on_ladder_activated)
	_load_floor()

func _load_floor() -> void:
	_clear_enemies()
	var floor_data := DungeonManager.get_floor_data()
	if floor_data.is_empty():
		push_error("楼层数据不存在: %d" % DungeonManager.current_floor)
		return
	var gen := DungeonGenerator.generate(floor_data)
	_build_map(gen)
	_spawn_points = gen["spawn_points"].duplicate()
	player.global_position = gen["player_spawn"]
	ladder.global_position = gen["ladder_pos"]
	ladder.show_ladder()
	ladder.visible = false
	var enemy_count := _spawn_enemies(floor_data)
	DungeonManager.start_floor(enemy_count)
	combat_hud.update_floor(DungeonManager.current_floor, floor_data.get("name", ""))
	GameState.reset_player_combat()
	player.current_hp = GameState.player_hp
	player.max_hp = GameState.player_max_hp

func _build_map(gen: Dictionary) -> void:
	var grid: Array = gen["grid"]
	var pixel_size: Vector2 = gen["pixel_size"]
	floor_bg.size = pixel_size
	floor_bg.position = Vector2.ZERO
	for child in walls.get_children():
		child.queue_free()
	for y in grid.size():
		for x in grid[y].size():
			if grid[y][x] == 1:
				var wall := StaticBody2D.new()
				wall.collision_layer = 1
				wall.collision_mask = 0
				var shape := CollisionShape2D.new()
				var rect := RectangleShape2D.new()
				rect.size = Vector2(TILE_SIZE, TILE_SIZE)
				shape.shape = rect
				shape.position = Vector2(x * TILE_SIZE + TILE_SIZE / 2, y * TILE_SIZE + TILE_SIZE / 2)
				wall.add_child(shape)
				var visual := ColorRect.new()
				visual.size = Vector2(TILE_SIZE, TILE_SIZE)
				visual.position = Vector2(x * TILE_SIZE, y * TILE_SIZE)
				visual.color = Color(0.25, 0.2, 0.18)
				wall.add_child(visual)
				walls.add_child(wall)

func _spawn_enemies(floor_data: Dictionary) -> int:
	var pool: Array = floor_data.get("enemy_pool", [])
	if pool.is_empty():
		return 0
	var min_spawn := int(floor_data.get("spawn_min", 3))
	var max_spawn := int(floor_data.get("spawn_max", 5))
	var count := randi_range(min_spawn, max_spawn)
	var spawned := 0
	for i in count:
		if _spawn_points.is_empty():
			break
		var pos: Vector2 = _spawn_points.pop_front()
		if pos.distance_to(player.global_position) < 80:
			continue
		var enemy_id: String = pool[randi() % pool.size()]
		var enemy := ENEMY_SCENE.instantiate()
		enemy.setup(enemy_id, player)
		enemy.global_position = pos
		add_child(enemy)
		spawned += 1
	return spawned

func _clear_enemies() -> void:
	for child in get_children():
		if child is CharacterBody2D and child != player:
			child.queue_free()
		elif child.name == "LootDrop":
			child.queue_free()

func _on_floor_cleared(_floor: int) -> void:
	ladder.show_ladder()

func _on_ladder_activated() -> void:
	DungeonManager.descend_floor()
	_load_floor()

func _on_player_died() -> void:
	DungeonManager.on_player_died()
	GameState.merge_loot_to_inventory()
	await get_tree().create_timer(1.5).timeout
	DungeonManager.enter_dungeon(1)
	_load_floor()

func _process(_delta: float) -> void:
	if player:
		camera.global_position = player.global_position
