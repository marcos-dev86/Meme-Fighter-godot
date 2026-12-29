class_name WorldViews
extends RefCounted
## Lista de mundos, criação e edição (SaveSlotsScreen.tsx). O estado fica no menu principal (host).

const PURPLE := Color("2b2647")
const INK := Color("1a1530")


static func _t(host: Control, key: String) -> String:
	return str(host.call("_t", key))


static func _page(host: Control) -> VBoxContainer:
	var view := host.get_viewport_rect().size
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.anchor_left = 0.5
	column.anchor_right = 0.5
	column.anchor_bottom = 1.0
	var width := minf(736.0, view.x - 24.0)
	column.offset_left = -width / 2.0
	column.offset_right = width / 2.0
	column.offset_bottom = -Ui.BACK_RESERVE
	host.add_child(column)
	return column


static func _duration(seconds: int) -> String:
	var minutes := seconds / 60
	return "%dmin" % minutes if minutes < 60 else "%dh %02dmin" % [minutes / 60, minutes % 60]


static func _date(unix: int) -> String:
	var date := Time.get_date_dict_from_unix_time(unix + int(Time.get_time_zone_from_system()["bias"]) * 60)
	return "%02d/%02d/%d" % [date["day"], date["month"], date["year"]]


static func list(host: Control, diamonds: int, confirm_buy: bool, message: String) -> void:
	var data := WorldSaves.load_data()
	var slots: Dictionary = data["slots"]
	var page := _page(host)
	var tabs := Ui.row(page, 8)
	var worlds_tab := Ui.panel(tabs, _tab_style(Ui.GOLD, 22.0))
	worlds_tab.custom_minimum_size.y = 40
	var head := Ui.row(worlds_tab, 8)
	Ui.text(head, _t(host, "worlds_title"), 16, INK, 900).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge := Ui.text(head, str(slots.size()), 12, Color.WHITE, 800)
	badge.add_theme_stylebox_override("normal", Ui.box(INK, Color.TRANSPARENT, 0, 0, 7.0, 0.0))
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var friends := Ui.tile(tabs, _tab_style(PURPLE, 16.0), host.call.bind("_show_friends_notice"), "Friends")
	friends.text = _t(host, "online_friends")
	friends.add_theme_font_override("font", Ui.font(800))
	friends.add_theme_font_size_override("font_size", 14)
	var close := Ui.tile(tabs, Ui.box(Color(INK, 0.95), Ui.GOLD, 2, 0), host.call.bind("_go_back"), "Close")
	close.text = "✕"
	close.custom_minimum_size = Vector2(44, 40)
	var balance := Ui.text(tabs, _t(host, "slots_diamonds").replace("{n}", str(diamonds)), 12, Color("9fe8ff"), 800)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	balance.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balance.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 96
	tabs.add_child(spacer)
	var frame := Ui.panel(page, Ui.box(Ui.DARK, Ui.GOLD, 4, 0, 12.0, 12.0))
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var content := Ui.column(frame, 6)
	var create := Ui.button(content, _t(host, "slots_new"), host.call.bind("_open_world_form", -1), "primary", 0.0, true, "NewWorld")
	create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.disabled = WorldSaves.first_empty(data) < 0
	if create.disabled:
		Ui.paragraph(content, _t(host, "worlds_full"), 11, Color("9fe8ff"), 700, true)
	Ui.text(content, _t(host, "worlds_title"), 13, Color.WHITE, 800)
	var scroller := Ui.scroll(content, "WorldScroll")
	var rows := Ui.column(scroller, 8)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for index in WorldSaves.total_slots(data):
		if slots.has(str(index)):
			_world_row(host, rows, index, slots[str(index)])
	var price := WorldSaves.next_price(data)
	if price < 0:
		Ui.paragraph(rows, _t(host, "slots_buy_max"), 11, Color("9fe8ff"), 700, true)
		return
	var card := Ui.panel(rows, Ui.box(Color.TRANSPARENT, Color(0.62, 0.91, 1.0, 0.6), 2, 0, 12.0, 10.0))
	var buy := Ui.column(card, 6)
	Ui.paragraph(buy, _t(host, "slots_buy_hint"), 11, Color("d0d4e0"), 400, true)
	if confirm_buy:
		Ui.paragraph(buy, _t(host, "slots_buy_confirm").replace("{price}", str(price)), 12, Color("ffb199"), 700, true)
		Ui.button(buy, _t(host, "slots_buy_yes"), host.call.bind("_buy_world_slot"), "primary", 0.0, true, "BuyYes")
		Ui.button(buy, _t(host, "exit_cancel"), host.call.bind("_set_and_render", "world_buy_confirm", false), "ghost", 0.0, true, "BuyNo")
	else:
		var button := Ui.button(buy, _t(host, "slots_buy_button").replace("{price}", str(price)), host.call.bind("_ask_world_slot"), "primary", 0.0, true, "Buy")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not message.is_empty():
		Ui.paragraph(buy, message, 11, Color("9fe8ff"), 700, true)


static func _tab_style(color: Color, pad: float) -> StyleBoxFlat:
	var style := Ui.box(color, Color.TRANSPARENT, 0, 0, pad, 6.0)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	return style


static func _world_row(host: Control, parent: Node, slot: int, entry: Dictionary) -> void:
	var line := Ui.row(parent, 4)
	var main := Ui.tile(line, Ui.box(Color(1, 1, 1, 0.03), Color.TRANSPARENT, 0, 0), host.call.bind("_play_world", slot), "Play_%d" % slot)
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.custom_minimum_size.y = 76
	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 8
	inner.offset_right = -8
	inner.add_theme_constant_override("separation", 10)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main.add_child(inner)
	_cover(inner, str(entry.get("character", "dogge")), Vector2(88, 60)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var middle := Ui.column(inner, 1)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	var difficulty := str(entry.get("difficulty", "medium"))
	Ui.text(middle, str(entry.get("name", "")), 16, Color.WHITE, 800)
	Ui.text(middle, "%s, %s" % [_t(host, "worlds_mode_story"), _t(host, "difficulty_" + difficulty)], 13, Color(str(VersusViews.COLORS.get(difficulty, "ffd700"))), 800)
	var total := StoryData.missions(str(entry.get("character", "dogge"))).size()
	Ui.text(middle, "%s: %d/%d   %s: %d" % [_t(host, "slots_missions"), (entry.get("missions_done", []) as Array).size(), total, _t(host, "slots_coins"), int(entry.get("coins", 0))], 11, Color("d0d4e0"))
	var meta := Ui.column(inner, 2)
	meta.alignment = BoxContainer.ALIGNMENT_CENTER
	for value: String in [_date(int(entry.get("saved_at", 0))), _duration(int(entry.get("play_time", 0)))]:
		Ui.text(meta, value, 11, Color("d0d4e0")).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Ui.text(meta, _t(host, "slots_play"), 12, Ui.GOLD, 900).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var edit := Ui.tile(line, Ui.box(PURPLE, Color(1, 0.843, 0, 0.55), 2, 0), host.call.bind("_open_world_form", slot), "Edit_%d" % slot)
	edit.custom_minimum_size.x = 58
	edit.text = "✎"
	edit.tooltip_text = _t(host, "worlds_edit")
	edit.add_theme_font_size_override("font_size", 28)


static func _cover(parent: Node, id: String, size: Vector2) -> PanelContainer:
	var frame := Ui.panel(parent, Ui.box(Color("24344d"), Color.BLACK, 2, 0, 2.0, 2.0))
	Ui.image(frame, "res://assets/avatars/%s.png" % id, size - Vector2(4, 4))
	return frame


## slot < 0 cria um mundo novo; slot >= 0 edita.
static func form(host: Control, slot: int, tab: String, world_name: String, difficulty: String, character: String, unlocked: bool, error: bool, unlock_hint: String) -> void:
	var is_new := slot < 0
	var page := _page(host)
	var bar := Ui.panel(page, Ui.box(Ui.GOLD, Color.TRANSPARENT, 0, 0, 10.0, 0.0))
	var bar_row := Ui.row(bar, 8)
	bar_row.custom_minimum_size.y = 44
	var back := Ui.tile(bar_row, Ui.box(Ui.GOLD), host.call.bind("_close_world_form"), "FormBack")
	back.text = "< " + _t(host, "slots_new_title" if is_new else "worlds_edit_title")
	var title := Ui.text(bar_row, _t(host, "worlds_settings"), 15, INK, 900)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 90
	bar_row.add_child(spacer)
	for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		back.add_theme_color_override(key, INK)
	back.add_theme_font_override("font", Ui.font(900))
	back.add_theme_font_size_override("font_size", 15)
	var gap := Control.new()
	gap.custom_minimum_size.y = 4
	page.add_child(gap)
	var scroller := Ui.scroll(page, "FormScroll")
	var body := Ui.row(scroller, 12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var side := Ui.column(body, 5)
	side.custom_minimum_size.x = 280
	_cover(side, character, Vector2(280, 92))
	var submit := Ui.button(side, _t(host, "slots_create" if is_new else "worlds_save"), host.call.bind("_submit_world_form"), "primary", 260.0, false, "Submit")
	submit.disabled = is_new and not unlocked
	if error:
		Ui.paragraph(side, _t(host, "save_fail"), 12, Color("ff8a65"), 700, true)
	if not is_new:
		var hold := HoldButton.new()
		hold.name = "HoldDelete"
		hold.setup(_t(host, "slots_hold_delete"), _t(host, "slots_hold_going"))
		hold.confirmed.connect(host.call.bind("_delete_world", slot), CONNECT_DEFERRED)
		side.add_child(hold)
		Ui.paragraph(side, _t(host, "slots_hold_hint"), 9, Color(1, 1, 1, 0.55), 400, true)
	else:
		Ui.text(side, _t(host, "worlds_config"), 13, Color.WHITE, 800)
		for key: String in ["general", "char"]:
			var on := tab == key
			var choice := Ui.tile(side, Ui.box(Ui.GOLD if on else PURPLE, Color(1, 0.843, 0, 0.55), 2, 0, 14.0, 10.0), host.call.bind("_set_and_render", "world_tab", key), "Tab_" + key)
			choice.text = _t(host, "worlds_tab_" + key)
			choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
			choice.add_theme_font_override("font", Ui.font(800))
			choice.add_theme_font_size_override("font_size", 14)
			for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
				choice.add_theme_color_override(state, INK if on else Color.WHITE)
	var panel := Ui.panel(body, Ui.box(Ui.DARK, Color.TRANSPARENT, 0, 0, 12.0, 12.0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var fields := Ui.column(panel, 8)
	if tab == "general" or not is_new:
		_general_tab(host, fields, world_name, difficulty)
	else:
		_character_tab(host, fields, character, unlocked, unlock_hint)


static func _general_tab(host: Control, fields: VBoxContainer, world_name: String, difficulty: String) -> void:
	Ui.text(fields, _t(host, "slots_world_name"), 13, Color.WHITE, 700)
	var edit := LineEdit.new()
	edit.name = "WorldName"
	edit.text = world_name
	edit.placeholder_text = _t(host, "slots_name_placeholder")
	edit.max_length = WorldSaves.NAME_MAX
	edit.custom_minimum_size.y = 44
	edit.add_theme_font_size_override("font_size", 16)
	var style := Ui.box(PURPLE, Ui.GOLD, 2, 0, 12.0, 8.0)
	edit.add_theme_stylebox_override("normal", style)
	edit.add_theme_stylebox_override("focus", Ui.box(Color.TRANSPARENT, Color("fff3b0"), 3, 0))
	edit.text_changed.connect(func(value: String) -> void: host.set("new_world_name", value))
	fields.add_child(edit)
	Ui.text(fields, _t(host, "worlds_mode"), 13, Color.WHITE, 700)
	var mode := Ui.panel(fields, Ui.box(PURPLE, Color(1, 1, 1, 0.35), 2, 0, 12.0, 12.0))
	Ui.text(mode, _t(host, "worlds_mode_story"), 13, Ui.GOLD, 800)
	Ui.text(fields, _t(host, "difficulty_title"), 13, Color.WHITE, 700)
	VersusViews.difficulty_picker(host, fields, difficulty, func(level: String) -> void: host.call("_set_and_render", "new_world_difficulty", level), 400.0)


static func _character_tab(host: Control, fields: VBoxContainer, character: String, unlocked: bool, unlock_hint: String) -> void:
	var select := Ui.tile(fields, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.7), Ui.GOLD, 2, 12), host.call.bind("_set_and_render", "world_selecting", true), "SelectCharacter")
	select.custom_minimum_size = Vector2(300, 72)
	select.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 8
	inner.offset_right = -8
	inner.add_theme_constant_override("separation", 12)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	select.add_child(inner)
	Ui.image(inner, "res://assets/avatars/%s.png" % character, Vector2(56, 56))
	var labels := Ui.column(inner, 0)
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.text(labels, _t(host, "char_select_btn"), 10, Color(1, 1, 1, 0.7), 800)
	Ui.text(labels, str(StoryData.character(character).get("name", character)), 18, Ui.GOLD, 900)
	Ui.text(inner, ">", 22, Ui.GOLD, 900).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var card := Ui.panel(fields, Ui.box(Color(8.0 / 255.0, 10.0 / 255.0, 28.0 / 255.0, 0.72), Color(1, 1, 1, 0.18), 1, 12, 10.0, 10.0))
	var scroller := Ui.scroll(card, "CharScroll")
	scroller.custom_minimum_size.y = 300
	CharacterPanel.build(scroller, Callable(host, "_t"), str(host.get("lang")), character, not unlocked, unlock_hint, 360.0)
