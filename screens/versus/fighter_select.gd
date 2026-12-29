class_name FighterSelect
extends VBoxContainer
## Seleção de lutadores (FighterSelect.tsx): prévia à esquerda, grade com a logo no meio e vaga do P1 à direita.
## Dois toques: o primeiro mostra a prévia, o segundo confirma. Setas/WASD, Enter/Espaço e Backspace.

signal chosen(p1: String, p2: String)
## A escolha mudou (o menu guarda para sobreviver a uma reconstrução da tela).
signal moved(side: int, id: String, armed: bool, locked: String)

## Ordem da grade, nomes e preços (data/story_characters.json).
var roster: Array = []
var names: Dictionary = {}
var tr_key: Callable
## pool.call(lado) -> Array com os ids que o lado pode escolher.
var pool: Callable
var single := false
var title_text := ""
var tag_text := ""
var cpu := true
## detail.call(id, pai) preenche o painel extra (modo de escolha única).
var detail: Callable

var side := 1
var cursor := 0
var armed := false
var locked_p1 := ""
var initial_p2 := ""
var _cols := 4
var _buy_message := ""
var _stats: Dictionary = {}


func open(initial: String, second: String, start_armed: bool = false) -> void:
	initial_p2 = second
	var ids := _ids()
	var allowed: Array = pool.call(side)
	cursor = ids.find(initial) if allowed.has(initial) else maxi(0, ids.find(str(allowed[0]) if not allowed.is_empty() else ""))
	armed = single or start_armed
	add_theme_constant_override("separation", 4)
	alignment = BoxContainer.ALIGNMENT_CENTER
	_compute_stats()
	_build()


func _ids() -> Array[String]:
	var ids: Array[String] = []
	for entry: Dictionary in roster:
		ids.append(str(entry["id"]))
	return ids


func _current() -> String:
	return _ids()[clampi(cursor, 0, roster.size() - 1)]


func _compute_stats() -> void:
	var highest := Vector3.ONE
	for id in _ids():
		var def := CombatLibrary.fighter(StringName(id))
		var raw := Vector3(def.max_health, def.speed, (def.flash_damage + def.strong_damage + def.ultimate_damage) / 3.0)
		_stats[id] = raw
		highest = highest.max(raw)
	for id in _ids():
		_stats[id] = (Vector3(_stats[id]) / highest).clamp(Vector3(0.15, 0.15, 0.15), Vector3.ONE)


func _t(key: String) -> String:
	return str(tr_key.call(key))


func _profile() -> Node:
	return get_node("/root/ProfileData")


func _price(id: String) -> int:
	for entry: Dictionary in roster:
		if str(entry["id"]) == id:
			return int(entry.get("price", 0))
	return 0


func _can_pick(id: String) -> bool:
	return (pool.call(side) as Array).has(id)


func _for_sale(id: String) -> bool:
	return not _can_pick(id) and bool(_profile().call("is_fighter_earned", id)) and not bool(_profile().call("is_fighter_unlocked", id))


func _accent() -> Color:
	return Ui.P1 if side == 1 else Ui.P2


func _side_tag() -> String:
	if single:
		return tag_text
	return "P1" if side == 1 else ("CPU" if cpu else "P2")


func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var accent := _accent()
	var heading := title_text if single else _t("vs_pick_p1" if side == 1 else ("vs_pick_cpu" if cpu else "vs_pick_p2"))
	var head := Ui.text(self, heading, 17, accent, 900, true)
	head.add_theme_font_override("font", Ui.font(900, 1))
	var view := get_viewport_rect().size
	var left := clampf(roundf(view.x * 0.25), 160.0, 260.0)
	var right := 0.0
	if single and detail.is_valid():
		right = clampf(roundf(view.x * 0.3), 230.0, 340.0)
	elif not single:
		right = clampf(roundf(view.x * 0.15), 110.0, 190.0)
	var logo := clampf(roundf(view.y * 0.17), 46.0, 104.0)
	var center := minf(view.x - left - right - 56.0, 780.0)
	var row := Ui.row(self, 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_build_preview(row, left, accent)
	var middle := Ui.column(row, 4)
	middle.custom_minimum_size.x = center
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	_cols = FighterGrid.build(self, middle, center, view.y - (146.0 + logo), logo)
	var actions := Ui.row(middle, 10)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	if side == 2:
		Ui.button(actions, _t("vs_back_p1"), _back_to_p1, "ghost", 0.0, false, "BackToP1")
	var id := _current()
	if _for_sale(id):
		var buy := Ui.button(actions, "%s · %d 💎" % [_t("vs_buy"), _price(id)], _buy, "primary", 0.0, false, "Buy")
		buy.disabled = not armed or int(_profile().call("get_value", "diamonds")) < _price(id)
	else:
		var confirm := Ui.button(actions, _t("vs_confirm"), _confirm, "primary", 0.0, false, "Confirm")
		confirm.disabled = not armed or not _can_pick(id)
	if single and detail.is_valid():
		_build_detail(row, right, view.y)
	elif not single:
		FighterGrid.build_slot(self, row, right)
	moved.emit(side, _current(), armed, locked_p1)
	_focus_cursor.call_deferred()


func _build_preview(row: HBoxContainer, width: float, accent: Color) -> void:
	var view := get_viewport_rect().size
	var frame := Ui.panel(row, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.7), accent, 3, 12, 9.0, 11.0))
	frame.custom_minimum_size = Vector2(width, minf(531.0, view.y - 189.0))
	var box := Ui.column(frame, 4)
	if not _side_tag().is_empty():
		_tag(box, _side_tag(), accent, 12).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not armed:
		var empty := Ui.column(box, 2)
		empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty.alignment = BoxContainer.ALIGNMENT_CENTER
		Ui.text(empty, "?", 56, Color(1, 1, 1, 0.35), 900, true)
		Ui.paragraph(empty, _t("vs_tap_preview"), 11, Ui.SOFT, 400, true)
		return
	var id := _current()
	var art := Ui.image(box, "res://assets/sprites-v2/%s/portrait.png" % id, Vector2(0, 120))
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.name = "PreviewArt"
	Ui.paragraph(box, str(names.get(id, id)), 16, Ui.GOLD, 900, true)
	var stats: Vector3 = _stats[id]
	for entry: Array in [["vs_stat_health", stats.x], ["vs_stat_speed", stats.y], ["vs_stat_force", stats.z]]:
		var line := Ui.row(box, 6)
		var label := Ui.text(line, _t(entry[0]), 9, Ui.SOFT, 700)
		label.custom_minimum_size.x = 58
		Ui.bar(line, float(entry[1]), Ui.GOLD, 6.0)
	var hint := _t("vs_tap_again")
	var color := Ui.SOFT
	if not _can_pick(id):
		hint = _buy_message if not _buy_message.is_empty() else ("%s · 💎 %d" % [_t("vs_for_sale"), _price(id)] if _for_sale(id) else _t("vs_locked"))
		color = Color("7ee0a0") if _for_sale(id) else Color("ff8c7a")
	Ui.paragraph(box, hint, 11, color, 400, true)


func _tag(parent: Node, value: String, color: Color, size: int) -> Label:
	var label := Ui.text(parent, value, size, Color.WHITE, 900, true)
	label.add_theme_stylebox_override("normal", Ui.box(color, Color.TRANSPARENT, 0, 6, 8.0, 1.0))
	return label


func _build_detail(row: HBoxContainer, width: float, view_height: float) -> void:
	var frame := Ui.panel(row, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.55), Color(1, 1, 1, 0.25), 2, 12, 8.0, 8.0))
	frame.custom_minimum_size = Vector2(width, maxf(160.0, view_height - 90.0))
	var scroller := Ui.scroll(frame, "DetailScroll")
	var box := Ui.column(scroller, 6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.call(_current(), box)


func _focus_cursor() -> void:
	var tile := find_child("Fighter_" + _current(), true, false) as Button
	if tile != null and is_inside_tree():
		tile.grab_focus()


func _on_tile(index: int) -> void:
	if armed and index == cursor:
		if _for_sale(_current()):
			_buy()
		else:
			_confirm()
		return
	MenuAudio.sfx("ui_hover")
	cursor = index
	armed = true
	_buy_message = ""
	_build()


func _buy() -> void:
	var id := _current()
	var result := str(_profile().call("buy_fighter", id, _price(id)))
	MenuAudio.sfx("ui_confirm" if result == "purchased" else "ui_denied")
	_buy_message = _t("vs_bought") if result == "purchased" else _t("vs_no_diamonds")
	_build()


func _confirm() -> void:
	var id := _current()
	if not _can_pick(id):
		MenuAudio.sfx("ui_denied")
		return
	MenuAudio.sfx("ui_confirm")
	armed = false
	if single:
		chosen.emit(id, id)
	elif side == 1:
		locked_p1 = id
		side = 2
		var allowed: Array = pool.call(2)
		var next := initial_p2 if allowed.has(initial_p2) else (str(allowed[0]) if not allowed.is_empty() else id)
		cursor = maxi(0, _ids().find(next))
		_build()
	else:
		chosen.emit(locked_p1, id)


func _back_to_p1() -> void:
	side = 1
	cursor = maxi(0, _ids().find(locked_p1))
	locked_p1 = ""
	armed = false
	_build()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var key := (event as InputEventKey).keycode if event is InputEventKey else KEY_NONE
	var move := Vector2i.ZERO
	if key == KEY_A or event.is_action_pressed("ui_left"):
		move.x = -1
	elif key == KEY_D or event.is_action_pressed("ui_right"):
		move.x = 1
	elif key == KEY_W or event.is_action_pressed("ui_up"):
		move.y = -1
	elif key == KEY_S or event.is_action_pressed("ui_down"):
		move.y = 1
	if move != Vector2i.ZERO:
		cursor = FighterGrid.move_cursor(cursor, move.x, move.y, roster.size(), _cols)
		armed = true
		_buy_message = ""
		MenuAudio.sfx("ui_hover")
		_build()
	elif event.is_action_pressed("ui_accept"):
		if _for_sale(_current()):
			_buy()
		else:
			armed = true
			_confirm()
	elif key == KEY_BACKSPACE and side == 2:
		_back_to_p1()
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()
