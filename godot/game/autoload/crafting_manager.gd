extends Node

signal recipe_crafted(recipe_id: String)

func craft(recipe_id: String) -> bool:
	var recipe := DataManager.get_recipe(recipe_id)
	if recipe.is_empty():
		return false
	var skill_id := str(recipe.get("skill_id", ""))
	var min_level := int(recipe.get("min_skill_level", 0))
	if skill_id != "" and SkillManager.get_level(skill_id) < min_level:
		return false
	for raw in recipe.get("inputs", []):
		var input := _parse_input(str(raw))
		if not InventoryManager.has_item(str(input.get("item_id", "")), int(input.get("count", 1))):
			return false
	for raw in recipe.get("inputs", []):
		var input := _parse_input(str(raw))
		InventoryManager.remove_item(str(input.get("item_id", "")), int(input.get("count", 1)))
	var output := str(recipe.get("output_item", ""))
	var count := int(recipe.get("output_count", 1))
	InventoryManager.add_item(output, count)
	var skill := str(recipe.get("skill_id", ""))
	if skill != "":
		SkillManager.add_exp(skill, 10)
	recipe_crafted.emit(recipe_id)
	return true

func get_available_recipes() -> Array:
	var result: Array = []
	for recipe_id in DataManager.get_table("recipes").keys():
		if can_craft(str(recipe_id)):
			result.append(recipe_id)
	return result

func can_craft(recipe_id: String) -> bool:
	var recipe := DataManager.get_recipe(recipe_id)
	if recipe.is_empty():
		return false
	var skill_id := str(recipe.get("skill_id", ""))
	if skill_id != "" and SkillManager.get_level(skill_id) < int(recipe.get("min_skill_level", 0)):
		return false
	for raw in recipe.get("inputs", []):
		var input := _parse_input(str(raw))
		if not InventoryManager.has_item(str(input.get("item_id", "")), int(input.get("count", 1))):
			return false
	return true

func execute_action(action: String) -> void:
	var parts := action.split("|", false, 1)
	if parts.is_empty():
		return
	if parts[0] == "open_craft" and parts.size() > 1:
		EventBus.crafting_opened.emit(parts[1])

func _parse_input(raw: String) -> Dictionary:
	var parts := raw.split("|")
	return {
		"item_id": parts[0] if parts.size() > 0 else "",
		"count": int(parts[1]) if parts.size() > 1 else 1,
	}
