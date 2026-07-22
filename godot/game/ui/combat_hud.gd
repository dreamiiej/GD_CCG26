extends CanvasLayer

@onready var hp_bar: ProgressBar = $MarginContainer/VBox/HPBar
@onready var hp_label: Label = $MarginContainer/VBox/HPLabel
@onready var floor_label: Label = $MarginContainer/VBox/FloorLabel
@onready var hint_label: Label = $MarginContainer/VBox/HintLabel
@onready var loot_label: Label = $MarginContainer/VBox/LootLabel

func _ready() -> void:
	EventBus.player_hp_changed.connect(_on_hp_changed)
	EventBus.floor_changed.connect(_on_floor_changed)
	EventBus.floor_cleared.connect(_on_floor_cleared)
	EventBus.loot_picked.connect(_on_loot_picked)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	_on_hp_changed(GameState.player_hp, GameState.player_max_hp)
	hint_label.text = "WASD移动 J/鼠标左键攻击 E交互"

func update_floor(floor_num: int, floor_name: String) -> void:
	floor_label.text = "第%d层 %s" % [floor_num, floor_name]
	hint_label.text = "消灭所有怪物"

func _on_hp_changed(current: int, maximum: int) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = current
	hp_label.text = "HP %d / %d" % [current, maximum]

func _on_floor_changed(floor_num: int) -> void:
	var data := DataManager.get_dungeon_floor(floor_num)
	update_floor(floor_num, data.get("name", ""))

func _on_floor_cleared(_floor: int) -> void:
	hint_label.text = "清层完成！前往梯子按 E 下楼"

func _on_loot_picked(item_id: String, count: int) -> void:
	var item := DataManager.get_item(item_id)
	var name_str: String = item.get("name", item_id)
	loot_label.text = "获得 %s x%d" % [name_str, count]

func _on_enemy_killed(_enemy_id: String) -> void:
	var remaining := DungeonManager.enemies_alive
	if remaining > 0:
		hint_label.text = "剩余怪物: %d" % remaining
