extends CanvasLayer

@onready var hint_label: Label = $Margin/VBox/HintLabel
@onready var status_label: Label = $Margin/VBox/StatusLabel
@onready var level_label: Label = $Margin/VBox/LevelLabel
@onready var catch_label: Label = $Margin/VBox/CatchLabel

func _ready() -> void:
	EventBus.fishing_state_changed.connect(_on_state_changed)
	EventBus.fishing_success.connect(_on_success)
	EventBus.fishing_failed.connect(_on_failed)
	EventBus.fishing_level_up.connect(_on_level_up)
	EventBus.item_collected.connect(_on_item_collected)
	_update_level()
	hint_label.text = "靠近水域按 F 抛竿 | Tab 切换地牢"

func _process(_delta: float) -> void:
	if FishingManager.is_busy():
		return
	var fisherman := get_tree().get_first_node_in_group("fisherman")
	if fisherman and fisherman.near_spot:
		hint_label.text = "按 F 抛竿"
	else:
		hint_label.text = "靠近水域按 F 抛竿 | Tab 切换地牢"

func _on_state_changed(state: int) -> void:
	match state:
		FishingManager.State.CASTING:
			status_label.text = "抛竿中..."
		FishingManager.State.WAITING:
			status_label.text = "等待咬钩..."
		FishingManager.State.BITING:
			status_label.text = "!"
		FishingManager.State.MINIGAME:
			status_label.text = "控杆！按住F/空格"
		FishingManager.State.REELING:
			status_label.text = "收线中..."
		_:
			status_label.text = ""

func _on_success(fish_id: String, _item_id: String) -> void:
	var fish := DataManager.get_fish(fish_id)
	catch_label.text = "钓获 %s!" % fish.get("name", "")

func _on_failed() -> void:
	catch_label.text = "鱼逃走了..."

func _on_level_up(level: int) -> void:
	_update_level()
	catch_label.text = "钓鱼等级提升至 Lv.%d!" % level

func _on_item_collected(item_id: String, count: int) -> void:
	if item_id.begins_with("item_fish"):
		var item := DataManager.get_item(item_id)
		catch_label.text = "获得 %s x%d" % [item.get("name", ""), count]

func _update_level() -> void:
	level_label.text = "钓鱼 Lv.%d (%d EXP)" % [GameState.fishing_level, GameState.fishing_exp]
