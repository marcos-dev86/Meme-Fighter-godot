class_name SkillTreeView
extends RefCounted
## Árvore de habilidades (SkillTreeView.tsx) em modo de consulta: aprender depende de níveis e efeitos de combate
## que ainda não existem na versão Godot.


static func tree(character: String) -> Dictionary:
	return StoryData.table("skill_trees").get(character, {})


static func build(root: Control, translate: Callable, language: String, character: String, selected: String, pick: Callable) -> void:
	var data := tree(character)
	if data.is_empty():
		return
	var t := func(key: String) -> String: return str(translate.call(key))
	var column := Ui.column(Ui.stage(root), 8)
	var head := Ui.row(column, 12)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.text(head, "%s · %s" % [t.call("skills_title"), StoryData.character(character).get("name", character)], 14, Ui.GOLD, 900)
	var points := Ui.text(head, "0 %s" % t.call("upgrade_points_abbr"), 12, Color.WHITE, 900)
	points.add_theme_stylebox_override("normal", Ui.box(Color(1, 0.843, 0, 0.16), Color.TRANSPARENT, 0, 6, 8.0, 1.0))
	var body := Ui.row(column, 26)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var left := Ui.column(body, 8)
	var columns := Ui.row(left, 12)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	var skills: Array = data["skills"]
	var branch_names: Array = data["branches"]
	for branch in 5:
		var list := skills.filter(func(skill: Dictionary) -> bool: return int(skill["branch"]) == branch)
		if list.is_empty():
			continue
		var stack := Ui.column(columns, 6)
		Ui.text(stack, StoryData.pick(branch_names[branch], language), 10, Color("ff9f43"), 800, true).custom_minimum_size.x = 56
		for skill: Dictionary in list:
			_node(stack, skill, selected, pick)
	Ui.text(left, StoryData.pick(branch_names[5], language), 10, Color("ff9f43"), 800, true)
	var finals := Ui.row(left, 12)
	finals.alignment = BoxContainer.ALIGNMENT_CENTER
	for skill: Dictionary in skills:
		if int(skill["branch"]) == 5:
			_node(finals, skill, selected, pick)
	var chosen: Dictionary = skills[0]
	for skill: Dictionary in skills:
		if str(skill["id"]) == selected:
			chosen = skill
	_detail(body, t, language, chosen, skills)


static func _node(parent: Node, skill: Dictionary, selected: String, pick: Callable) -> void:
	var id := str(skill["id"])
	var supreme := bool(skill.get("supreme", false))
	var border := Color.WHITE if id == selected else (Color("ffb300") if supreme else Color(1, 0.843, 0, 0.25))
	var tile := Ui.tile(parent, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.85), border, 2, 8), pick.bind(id), "Skill_" + id)
	tile.custom_minimum_size = Vector2(44, 44) if not supreme else Vector2(50, 50)
	tile.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var art := Ui.image(tile, "res://assets/icons/%s.png" % skill["icon"], Vector2.ZERO)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 8
	art.offset_top = 8
	art.offset_right = -8
	art.offset_bottom = -8
	art.modulate = Color(0.75, 0.75, 0.75)
	var cost := Ui.text(tile, str(int(skill["cost"])), 9, Ui.GOLD, 900)
	cost.position = tile.custom_minimum_size - Vector2(11, 15)


static func _detail(parent: Node, t: Callable, language: String, skill: Dictionary, skills: Array) -> void:
	var card := Ui.panel(parent, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.82), Color(1, 0.843, 0, 0.3), 1, 10, 10.0, 10.0))
	card.custom_minimum_size.x = 220
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var box := Ui.column(card, 6)
	var head := Ui.row(box, 8)
	Ui.image(head, "res://assets/icons/%s.png" % skill["icon"], Vector2(20, 20))
	Ui.paragraph(head, StoryData.pick(skill["name"], language), 13, Color.WHITE, 800)
	if bool(skill.get("supreme", false)):
		Ui.text(box, t.call("skills_supreme_tag"), 10, Color("ffb300"), 900)
	Ui.text(box, "%d %s" % [int(skill["cost"]), t.call("upgrade_points_abbr")], 11, Ui.GOLD, 800)
	Ui.paragraph(box, StoryData.pick(skill["desc"], language), 11, Color("e4e8f5"))
	var needs: Array[String] = []
	for required: Variant in skill.get("requires", []):
		for other: Dictionary in skills:
			if str(other["id"]) == str(required):
				needs.append(StoryData.pick(other["name"], language))
	if not needs.is_empty():
		Ui.paragraph(box, "%s: %s" % [t.call("skills_requires"), " + ".join(needs)], 10, Color("ff8c7a"))
	var locked := Ui.text(box, t.call("prototype_pending"), 10, Color("9fe8ff"), 700, true)
	locked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
