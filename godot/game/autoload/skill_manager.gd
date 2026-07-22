extends Node

signal skill_level_up(skill_id: String, level: int)

func _ready() -> void:
	EventBus.crop_harvested.connect(_on_crop_harvested)
	EventBus.fishing_success.connect(_on_fishing_success)

func get_level(skill_id: String) -> int:
	var thresholds := _get_thresholds(skill_id)
	var exp := get_exp(skill_id)
	for i in range(thresholds.size() - 1, -1, -1):
		if exp >= thresholds[i]:
			return i
	return 0

func get_exp(skill_id: String) -> int:
	if skill_id == "skill_fishing":
		return GameState.fishing_exp
	return int(GameState.skill_exp.get(skill_id, 0))

func add_exp(skill_id: String, amount: int) -> void:
	if amount <= 0:
		return
	var old_level := get_level(skill_id)
	if skill_id == "skill_fishing":
		GameState.fishing_exp += amount
		FishingManager._check_level_up()
	else:
		GameState.skill_exp[skill_id] = get_exp(skill_id) + amount
	var new_level := get_level(skill_id)
	if new_level > old_level:
		skill_level_up.emit(skill_id, new_level)

func get_save_data() -> Dictionary:
	return GameState.skill_exp.duplicate()

func load_data(data: Dictionary) -> void:
	GameState.skill_exp = data.duplicate()

func _get_thresholds(skill_id: String) -> Array:
	var skill := DataManager.get_skill(skill_id)
	var thresholds: Array = skill.get("exp_thresholds", [])
	if thresholds.is_empty():
		return [0]
	return thresholds

func _on_crop_harvested(_crop_id: String, _item_id: String) -> void:
	add_exp("skill_farming", 5)

func _on_fishing_success(_fish_id: String, _item_id: String) -> void:
	pass
