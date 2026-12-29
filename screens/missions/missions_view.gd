class_name MissionsView
extends RefCounted
## Missões da história agrupadas por capítulo (MissionsScreen.tsx): concluída, atual em destaque, bloqueadas sem spoiler.

const ICONS: Dictionary = {"battle": "swords", "discover": "question", "collect": "sparkle", "talk": "bubble", "quest": "compass", "deliver": "parcel"}


static func _t(host: Control, key: String) -> String:
	return str(host.call("_t", key))


## Coluna à esquerda do conteúdo, com o cabeçalho; devolve a área onde a lista é montada.
static func shell(host: Control, character: String, done: Array, tab: String, has_world: bool, percent: int) -> VBoxContainer:
	var view := host.get_viewport_rect().size
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.anchor_left = 0.5
	column.anchor_right = 0.5
	column.anchor_bottom = 1.0
	var width := minf(520.0, view.x - 32.0)
	column.offset_left = -width / 2.0
	column.offset_right = width / 2.0
	column.offset_top = 10.0
	column.offset_bottom = -Ui.BACK_RESERVE
	host.add_child(column)
	var total := StoryData.missions(character).size()
	var header := Ui.row(column, 16)
	var title := Ui.text(header, _t(host, "missions_title"), 20, Ui.GOLD, 800)
	title.add_theme_font_override("font", Ui.font(800, 1))
	Ui.text(header, "%s: %d/%d" % [_t(host, "missions_progress"), done.size(), total], 13, Color(1, 1, 1, 0.85), 700).size_flags_vertical = Control.SIZE_SHRINK_END
	var progress := Ui.tile(header, Ui.box(Color(1, 0.843, 0, 0.18), Ui.GOLD, 1, 8, 10.0, 4.0), host.call.bind("_goto", "progress"), "Progress")
	progress.text = "%s %d%%" % [_t(host, "progress_title"), percent]
	progress.add_theme_font_override("font", Ui.font(800))
	progress.add_theme_font_size_override("font_size", 12)
	progress.add_theme_color_override("font_color", Ui.GOLD)
	var tabs := Ui.row(column, 8)
	for key: String in ["story", "bosses"]:
		Ui.chip(tabs, _t(host, "missions_tab_" + key), tab == key, host.call.bind("_set_and_render", "missions_tab", key), Ui.GOLD, Ui.GOLD, Color("1a1200"), "MissionTab_" + key)
	if not has_world and tab == "story":
		Ui.paragraph(column, _t(host, "missions_no_world"), 11, Color("9fe8ff"), 700)
	var scroller := Ui.scroll(column, "MissionScroll")
	var list := Ui.column(scroller, 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return list


static func story(host: Control, list: VBoxContainer, character: String, done: Array, language: String) -> void:
	var chapters: Array[String] = []
	var groups: Dictionary = {}
	for state: Dictionary in StoryData.mission_states(character, done):
		var chapter := StoryData.pick((state["def"] as Dictionary)["chapter"], language)
		if not groups.has(chapter):
			chapters.append(chapter)
			groups[chapter] = []
		(groups[chapter] as Array).append(state)
	for chapter in chapters:
		var states: Array = groups[chapter]
		var visible := states.any(func(state: Dictionary) -> bool: return bool(state["available"]) or bool(state["done"]))
		var name_label := Ui.text(list, chapter if visible else "???", 12, Ui.GOLD, 800)
		name_label.modulate.a = 1.0 if visible else 0.45
		for state: Dictionary in states:
			_row(host, list, state, done, language)


static func _row(host: Control, list: VBoxContainer, state: Dictionary, done: Array, language: String) -> void:
	var mission: Dictionary = state["def"]
	var is_done := bool(state["done"])
	var current := bool(state["current"])
	var shown := (is_done or bool(state["available"])) and StoryData.secret_revealed(mission, done)
	var fill := Color(1, 0.843, 0, 0.12) if current else Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.6)
	var row := Ui.panel(list, Ui.box(fill, Ui.GOLD if current else Color(1, 0.843, 0, 0.25), 2 if current else 1, 8, 10.0, 6.0))
	row.name = "Mission_" + str(mission["id"])
	row.modulate.a = 0.55 if is_done else 1.0
	var line := Ui.row(row, 10)
	var icon := "check" if is_done else (str(ICONS.get(mission["type"], "question")) if shown else "lock")
	Ui.image(line, "res://assets/icons/%s.png" % icon, Vector2(18, 18))
	var texts := Ui.column(line, 1)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := StoryData.pick(mission["title"], language) if shown else ("???" if bool(mission.get("secret", false)) else _t(host, "missions_locked"))
	var heading := Ui.text(texts, title, 13, Color.WHITE, 700)
	heading.clip_text = true
	heading.modulate.a = 1.0 if shown else 0.45
	if shown and not is_done:
		Ui.paragraph(texts, StoryData.pick(mission["hint"], language), 11, Color("dddddd"))
