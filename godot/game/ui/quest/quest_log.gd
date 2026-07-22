extends Control

@onready var list_box: VBoxContainer = $Panel/Margin/VBox/ListBox

func _ready() -> void:
	QuestManager.quest_updated.connect(func(_id): _refresh())
	QuestManager.quest_completed.connect(func(_id): _refresh())
	_refresh()

func _refresh() -> void:
	for child in list_box.get_children():
		child.queue_free()
	var active := QuestManager.get_active_quests()
	if active.is_empty():
		var empty := Label.new()
		empty.text = "暂无任务"
		list_box.add_child(empty)
		return
	for quest_id in active:
		var quest := DataManager.get_quest(quest_id)
		var panel := VBoxContainer.new()
		var title := Label.new()
		title.text = str(quest.get("name", quest_id))
		title.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		panel.add_child(title)
		var desc := Label.new()
		desc.text = str(quest.get("description", ""))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		panel.add_child(desc)
		var progress := Label.new()
		progress.text = QuestManager.get_progress_text(quest_id)
		panel.add_child(progress)
		list_box.add_child(panel)
