class_name CharacterPanel
extends RefCounted
## Painel do personagem (CharacterInfoPanel.tsx): história, habilidade de Versus e de exploração, árvore e campanha.


static func build(parent: Node, translate: Callable, language: String, id: String, locked: bool, unlock_hint: String, width: float) -> void:
	var data := StoryData.character(id)
	if data.is_empty():
		return
	var box := Ui.column(parent, 6)
	box.custom_minimum_size.x = width
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.text(box, str(data["name"]), 18, Ui.GOLD, 900)
	Ui.paragraph(box, StoryData.pick(data.get("tagline"), language), 12, Color("ffb347"), 700)
	if locked and not unlock_hint.is_empty():
		Ui.paragraph(box, unlock_hint, 11, Color("ff8c7a"), 700)
	Ui.text(box, str(translate.call("char_panel_story")), 10, Color("9fd0ff"), 800)
	Ui.paragraph(box, StoryData.pick(data.get("summary"), language), 12, Color("e4e8f5"))
	_ability(box, translate, language, data.get("versus"), "versus", Color("ff5a4a"))
	_ability(box, translate, language, data.get("exploration"), "exploration", Color("3ecf8e"))
	var tree: Variant = data.get("tree")
	if tree is Dictionary:
		Ui.text(box, str(translate.call("char_tree")), 11, Color("9fd0ff"), 800)
		Ui.paragraph(box, str(translate.call("char_tree_info")).replace("{n}", str(int(tree["skills"]))).replace("{p}", str(int(tree["points"]))), 11, Color("d0d4e0"))
		var supreme: Variant = (tree as Dictionary).get("supreme")
		if supreme is Dictionary:
			var card := Ui.panel(box, Ui.box(Color(1, 0.7, 0, 0.12), Color("ffb300"), 2, 8, 8.0, 5.0))
			var line := Ui.row(card, 6)
			_icon(line, str(supreme.get("icon", "")), 20)
			Ui.paragraph(line, "%s: %s" % [translate.call("char_supreme"), StoryData.pick(supreme["name"], language)], 11, Ui.GOLD, 800)
	Ui.text(box, str(translate.call("char_campaign")), 11, Color("9fd0ff"), 800)
	Ui.paragraph(box, str(translate.call("char_missions_total")).replace("{total}", str(int(data.get("missions", 0)))), 11, Color("d0d4e0"))
	Ui.paragraph(box, str(translate.call("char_secrets_total")).replace("{total}", str(int(data.get("secrets", 0)))), 11, Color("d0d4e0"))


static func _icon(parent: Node, icon: String, size: float) -> void:
	var path := "res://assets/icons/%s.png" % icon
	if ResourceLoader.exists(path):
		Ui.image(parent, path, Vector2(size, size))


static func _ability(parent: Node, translate: Callable, language: String, ability: Variant, kind: String, color: Color) -> void:
	var card := Ui.panel(parent, Ui.box(Color(color, 0.1), color, 2, 10, 8.0, 6.0))
	var box := Ui.column(card, 3)
	var head := Ui.row(box, 8)
	var chip := Ui.text(head, str(translate.call("ability_cat_" + kind)), 9, Color.WHITE, 900)
	chip.add_theme_stylebox_override("normal", Ui.box(color.darkened(0.15), Color.TRANSPARENT, 0, 5, 6.0, 1.0))
	Ui.paragraph(head, str(translate.call("ability_cat_%s_hint" % kind)), 9, Color(1, 1, 1, 0.6))
	if not ability is Dictionary:
		Ui.paragraph(box, str(translate.call("ability_soon")), 11, Color(1, 1, 1, 0.6))
		return
	var entry: Dictionary = ability
	var title := Ui.row(box, 6)
	_icon(title, str(entry.get("icon", "")), 26)
	Ui.text(title, StoryData.pick(entry["name"], language), 13, Color.WHITE, 800)
	for pair: Array in [["ability_effect_label", "effect"], ["ability_usage_label", "usage"]]:
		Ui.paragraph(box, "%s: %s" % [translate.call(pair[0]), StoryData.pick(entry[pair[1]], language)], 11, Color("e4e8f5"))
