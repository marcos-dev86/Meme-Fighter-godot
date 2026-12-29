class_name VersusViews
extends RefCounted
## Passos do Versus (VersusScreen.tsx). O estado e o fluxo continuam no menu principal (host).

const LEVELS: Array[String] = ["beginner", "easy", "medium", "hard", "hardcore"]
const COLORS: Dictionary = {"beginner": "8bc34a", "easy": "26c6da", "medium": "ffd700", "hard": "ff7a00", "hardcore": "e23c14"}


static func _t(host: Control, key: String) -> String:
	return str(host.call("_t", key))


static func mode(host: Control) -> void:
	var column := Ui.column(Ui.stage(host), 16)
	Ui.button(column, _t(host, "versus_mode_cpu"), host.call.bind("_choose_versus_mode", "cpu"), "primary", 260.0, false, "ModeCpu")
	Ui.button(column, _t(host, "versus_mode_2p"), host.call.bind("_choose_versus_mode", "2p"), "primary", 260.0, false, "Mode2p")
	Ui.button(column, _t(host, "rank_menu"), host.call.bind("_goto", "ranking"), "ghost", 260.0, false, "ModeRank")


## Cinco fichas coloridas + descrição do nível (DifficultyPicker.tsx). Também usado na criação de mundo.
static func difficulty_picker(host: Control, parent: Node, current: String, pick: Callable, width: float = 560.0) -> void:
	var wrap := Ui.column(parent, 10)
	wrap.custom_minimum_size.x = width
	var line := Ui.flow(wrap, 8, true)
	for level in LEVELS:
		var color := Color(str(COLORS[level]))
		Ui.chip(line, _t(host, "difficulty_" + level), level == current, pick.bind(level), color, color, Color("1a1200"), "Diff_" + level)
	Ui.paragraph(wrap, _t(host, "difficulty_%s_desc" % current), 12, Color(1, 1, 1, 0.85), 400, true)


static func difficulty(host: Control, current: String) -> void:
	var column := Ui.column(Ui.stage(host), 0)
	Ui.text(column, _t(host, "difficulty_title"), 18, Ui.GOLD, 700, true)
	_gap(column, 20)
	difficulty_picker(host, column, current, func(level: String) -> void: host.call("_set_option_and_render", "difficulty", level))
	var hint := VersusRanking.hint(VersusRanking.load_data()["cpu_history"], current)
	if not hint.is_empty() and not bool(host.get("training_mode")):
		var suggested := str(hint["suggested"])
		var message := _t(host, str(hint["key"])).replace("{n}", str(hint["streak"])).replace("{level}", _t(host, "difficulty_" + current)).replace("{suggested}", _t(host, "difficulty_" + suggested))
		_gap(column, 10)
		var box := Ui.chip(column, message, false, func() -> void: host.call("_set_option_and_render", "difficulty", suggested), Color("26c6da"), Color.BLACK, Color.BLACK, "Hint")
		box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gap(column, 24)
	Ui.button(column, _t(host, "versus_next_diff"), host.call.bind("_set_and_render", "versus_step", "characters"), "primary", 260.0, false, "Continue")


static func _gap(parent: Node, height: float) -> void:
	var space := Control.new()
	space.custom_minimum_size.y = height
	parent.add_child(space)


static func stage_select(host: Control, selected: int, count: int, fallback_names: Array) -> void:
	var view := host.get_viewport_rect().size
	var column := Ui.column(Ui.stage(host), 0)
	column.custom_minimum_size.x = view.x - 60.0
	Ui.text(column, _t(host, "versus_choose_stage"), 18, Ui.GOLD, 700, true)
	_gap(column, 20)
	var scroller := Ui.scroll(column, "StageScroll")
	scroller.custom_minimum_size.y = minf(250.0, view.y - 330.0)
	var grid := Ui.flow(scroller, 12, true)
	for index in range(1, count + 1):
		var border := Ui.GOLD if index == selected else Color(1, 0.843, 0, 0.3)
		var card := Ui.tile(grid, Ui.box(Color(0, 0, 0, 0.5), border, 2, 10), host.call.bind("_set_and_render", "selected_stage", index), "Stage_%d" % index)
		card.custom_minimum_size = Vector2(140, 110)
		card.clip_contents = true
		var inner := Ui.fill_tile(card, 2.0)
		var thumb := Ui.image(inner, "res://assets/legacy-art/stages/stage%d.webp" % index, Vector2(136, 80))
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var key := "stage_name_%d" % index
		var label := _t(host, key)
		if label == key:
			label = str(fallback_names[index - 1])
		Ui.text(inner, label.to_upper(), 11, Color.WHITE, 400, true).custom_minimum_size.y = 24
	_gap(column, 12)
	Ui.button(column, _t(host, "versus_next"), host.call.bind("_open_item_step"), "primary", 260.0, false, "Next")


static func items(host: Control, offer: Array[StringName], picks: Array[StringName], enabled: bool, rerolls: int, language: String) -> void:
	var column := Ui.column(Ui.stage(host), 0)
	Ui.text(column, _t(host, "versus_items_title"), 18, Ui.GOLD, 700, true)
	_gap(column, 20)
	var note := Ui.paragraph(column, _t(host, "versus_items_note" if enabled else "versus_items_off"), 11, Ui.SOFT, 400, true)
	note.custom_minimum_size.x = 440
	note.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gap(column, 8)
	if enabled:
		var line := Ui.row(column, 10)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		for id in offer:
			var on := picks.has(id)
			var fill := Color(1, 0.843, 0, 0.18) if on else Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.6)
			var card := Ui.tile(line, Ui.box(fill, Ui.GOLD if on else Color(1, 1, 1, 0.25), 2, 10), host.call.bind("_toggle_item", id), "Item_" + String(id))
			card.custom_minimum_size = Vector2(92, 80)
			card.tooltip_text = ItemTable.display_name(id, language)
			var inner := Ui.fill_tile(card, 8.0)
			Ui.image(inner, ItemTable.icon_path(id), Vector2(44, 44))
			var label := Ui.text(inner, ItemTable.display_name(id, language), 10, Color.WHITE, 700, true)
			label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			label.clip_text = true
		_gap(column, 10)
	var actions := Ui.row(column, 10)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	if enabled:
		var reroll := Ui.button(actions, "%s (%d)" % [_t(host, "versus_items_reroll"), rerolls], host.call.bind("_reroll_items"), "ghost", 0.0, false, "Reroll")
		reroll.disabled = rerolls <= 0
	Ui.button(actions, _t(host, "versus_items_none" if enabled else "versus_items_use"), host.call.bind("_toggle_versus_items"), "ghost", 0.0, false, "ItemsToggle")
	_gap(column, 10)
	Ui.button(column, _t(host, "versus_start"), host.call.bind("_show_versus_splash"), "primary", 260.0, false, "Start")


## RANKING local: recordes, tabela e últimas partidas (VersusRankingScreen.tsx).
static func ranking(host: Control, names: Dictionary, confirm_reset: bool) -> void:
	var data := VersusRanking.load_data()
	var rows := VersusRanking.rank(data)
	var column := Ui.column(Ui.stage(host), 8)
	Ui.text(column, _t(host, "rank_title"), 20, Ui.GOLD, 800, true)
	if rows.is_empty():
		var empty := Ui.paragraph(column, _t(host, "rank_empty"), 13, Color(1, 1, 1, 0.85), 400, true)
		empty.custom_minimum_size.x = 380
		return
	var scroller := Ui.scroll(column, "RankScroll")
	scroller.custom_minimum_size = Vector2(400, minf(460.0, host.get_viewport_rect().size.y - 180.0))
	var list := Ui.column(scroller, 3)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var records := Ui.row(list, 14)
	records.alignment = BoxContainer.ALIGNMENT_CENTER
	var lines: Array[Array] = [["rank_matches", VersusRanking.total_matches(data)], ["rank_best_streak", int(data["best_streak"])]]
	if int(data["fastest_win"]) > 0:
		lines.append(["rank_fastest", int(data["fastest_win"])])
	for entry in lines:
		Ui.text(records, _t(host, entry[0]).replace("{n}", str(entry[1])), 12, Color("ffe9a0"), 800)
	_rank_line(list, ["#", "", _t(host, "rank_col_wins"), _t(host, "rank_col_losses"), _t(host, "rank_col_perfect"), _t(host, "rank_col_rate")], "", Color.TRANSPARENT, false)
	for index in rows.size():
		var row: Dictionary = rows[index]
		var id := str(row["id"])
		_rank_line(list, [str(index + 1), str(names.get(id, id.to_upper())), str(row["wins"]), str(row["losses"]), str(row["perfect"]), "%d%%" % int(row["rate"])], id, Color(6.0 / 255.0, 8.0 / 255.0, 24.0 / 255.0, 0.72), index == 0)
	Ui.text(list, _t(host, "rank_recent"), 12, Ui.GOLD, 800, true)
	var recent: Array = (data["recent"] as Array).duplicate()
	recent.reverse()
	for log_entry: Dictionary in recent:
		var won := bool(log_entry["p1_won"])
		var winner := str(log_entry["p1"] if won else log_entry["p2"])
		var loser := str(log_entry["p2"] if won else log_entry["p1"])
		var mode_text := _t(host, "rank_mode_cpu" if bool(log_entry["cpu"]) else "rank_mode_2p")
		Ui.text(list, "%s > %s · %s · %ds" % [names.get(winner, winner), names.get(loser, loser), mode_text, int(log_entry["seconds"])], 11, Color("dfe6ff"), 400, true)
	Ui.paragraph(list, _t(host, "rank_note"), 10, Color(1, 1, 1, 0.65), 400, true)
	_gap(list, 14)
	Ui.button(list, _t(host, "rank_reset_confirm" if confirm_reset else "rank_reset"), host.call.bind("_reset_ranking"), "ghost", 0.0, true, "Reset")


static func _rank_line(parent: Node, cells: Array, avatar_id: String, fill: Color, first: bool) -> void:
	var frame := Ui.panel(parent, Ui.box(fill, Ui.GOLD if first else Color.TRANSPARENT, 2 if first else 0, 8, 6.0, 3.0))
	frame.custom_minimum_size.x = 360
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var line := Ui.row(frame, 4)
	Ui.text(line, cells[0], 12, Color.WHITE, 800, true).custom_minimum_size.x = 22
	var who := Ui.row(line, 6)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not avatar_id.is_empty():
		Ui.image(who, "res://assets/avatars/%s.png" % avatar_id, Vector2(24, 24))
	Ui.text(who, cells[1], 12, Color.WHITE, 800)
	for index in range(2, cells.size()):
		var color := Color("7dff9a") if index == 2 and not avatar_id.is_empty() else Color.WHITE
		Ui.text(line, cells[index], 12, color, 800, true).custom_minimum_size.x = 42
