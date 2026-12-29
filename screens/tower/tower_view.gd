class_name TowerView
extends RefCounted
## TORRE DOS DESAFIOS (TowerScreen.tsx): melhor andar e partida à esquerda, ranking local à direita.


static func build(root: Control, translate: Callable, best: int, start: Callable) -> void:
	var t := func(key: String) -> String: return str(translate.call(key))
	var column := Ui.column(Ui.stage(root), 6)
	var title := Ui.text(column, t.call("tower_title"), 20, Ui.GOLD, 800, true)
	title.add_theme_font_override("font", Ui.font(800, 1))
	var about := Ui.paragraph(column, t.call("tower_desc"), 11, Color(1, 1, 1, 0.8), 400, true)
	about.custom_minimum_size.x = 440
	about.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var columns := Ui.row(column, 26)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	var left := Ui.column(columns, 10)
	left.custom_minimum_size.x = 260
	Ui.text(left, "%s: %d" % [t.call("tower_best"), best], 16, Color("9be89b"), 800, true)
	var upcoming := best + 1
	if upcoming % 10 == 0 or upcoming % 25 == 0:
		var line := Ui.row(left, 6)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		var boss := upcoming % 10 == 0
		Ui.image(line, "res://assets/icons/%s.png" % ("skull" if boss else "swords"), Vector2(16, 16))
		Ui.text(line, "%s %d: %s" % [t.call("tower_floor"), upcoming, "BOSS" if boss else "RIVAL"], 12, Color("ff9f43"), 800)
	Ui.button(left, "%s 1" % t.call("tower_start"), start.bind(1), "primary", 260.0, false, "TowerStart")
	var checkpoint := best / 10 * 10 + 1
	if checkpoint > 1:
		Ui.button(left, "%s %d" % [t.call("tower_checkpoint"), checkpoint], start.bind(checkpoint), "ghost", 260.0, false, "TowerCheckpoint")
	var right := Ui.column(columns, 4)
	right.custom_minimum_size.x = 250
	var head := Ui.row(right, 6)
	Ui.image(head, "res://assets/icons/trophy.png", Vector2(16, 16))
	Ui.text(head, t.call("tower_ranking"), 13, Ui.GOLD, 800)
	var entries := TowerRanking.load_entries()
	if entries.is_empty():
		Ui.paragraph(right, t.call("tower_no_runs"), 11, Color(1, 1, 1, 0.7))
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var card := Ui.panel(right, Ui.box(Color(1, 1, 1, 0.06), Color.TRANSPARENT, 0, 6, 8.0, 4.0))
		var line := Ui.row(card, 6)
		Ui.text(line, "%d." % (index + 1), 12, Ui.GOLD, 800).custom_minimum_size.x = 20
		var who := Ui.text(line, "%s · %s %d" % [entry["name"], t.call("upgrade_level_abbr"), int(entry["level"])], 12)
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Ui.text(line, "%s %d" % [t.call("tower_floor"), int(entry["floor"])], 12, Color("9be89b"), 800)
