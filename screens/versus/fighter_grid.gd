class_name FighterGrid
extends RefCounted
## Grade de retratos (logo no meio), vaga do P1 e navegação por setas da seleção de lutadores.

static func build(select: FighterSelect, parent: Control, width: float, height: float, logo: float) -> int:
	var total := select.roster.size()
	var picked := select._cols
	var best_tile := 0.0
	var scroll_needed := false
	var max_cols := maxi(1, mini(total, floori(width / 54.0)))
	for cols in range(1, max_cols + 1):
		var side_size := minf(minf(floorf(width / cols) - 6.0, floorf(maxf(96.0, height) / ceili(total / float(cols))) - 6.0), 84.0)
		if side_size >= 48.0 and (side_size > best_tile or (side_size == best_tile and absi(cols - 4) < absi(picked - 4))):
			best_tile = side_size
			picked = cols
	if best_tile <= 0.0:
		picked = max_cols
		best_tile = 48.0
		scroll_needed = true
	var holder: Control = parent
	if scroll_needed:
		var scroller := Ui.scroll(parent, "FighterScroll")
		scroller.custom_minimum_size.y = maxf(96.0, height)
		holder = Ui.column(scroller, 0)
		holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var grid := Ui.column(holder, 6)
	var rows := ceili(total / float(picked))
	var logo_after := ceili(rows / 2.0) if rows >= 2 else 0
	for row_index in rows:
		if logo_after > 0 and row_index == logo_after:
			Ui.image(grid, "res://assets/images/game-logo-gold.png", Vector2(logo, logo))
		var line := Ui.row(grid, 6)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		for index in range(row_index * picked, mini(total, (row_index + 1) * picked)):
			_build_tile(select, line, index, best_tile)
	if logo_after == 0:
		Ui.image(grid, "res://assets/images/game-logo-gold.png", Vector2(logo, logo))
	return picked


static func _build_tile(select: FighterSelect, line: HBoxContainer, index: int, tile_size: float) -> void:
	var id := select._ids()[index]
	var current := index == select.cursor and select.armed
	var mine := select.side == 2 and id == select.locked_p1
	var border := Color(1, 0.843, 0, 0.35)
	if mine:
		border = Ui.P1
	if select.single and index == 0 and not current:
		border = Color("7ee0a0")
	if current:
		border = select._accent()
	var fill := Color(1, 1, 1, 0.16) if current else Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.6)
	var style := Ui.box(fill, border, 3 if current else 2, 8)
	var tile := Ui.tile(line, style, select._on_tile.bind(index))
	tile.name = "Fighter_" + id
	tile.custom_minimum_size = Vector2(tile_size, tile_size)
	var art := Ui.image(tile, "res://assets/avatars/%s.png" % id, Vector2.ZERO)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 4
	art.offset_top = 4
	art.offset_right = -4
	art.offset_bottom = -4
	if not select._can_pick(id):
		art.modulate.a = 0.3
		if select._for_sale(id):
			var price := select._tag(tile, "%d" % select._price(id), Color(0, 0, 0, 0.72), 9)
			Ui.image(price, "res://assets/icons/gem.png", Vector2(11, 11)).position = Vector2(-9, 1)
			price.position = Vector2(tile_size - 38, tile_size - 17)
		else:
			var lock := Ui.image(tile, "res://assets/icons/lock.png", Vector2.ZERO)
			lock.position = Vector2(tile_size * 0.64, tile_size * 0.64)
			lock.size = Vector2(tile_size / 3.0, tile_size / 3.0)
	if mine:
		select._tag(tile, "P1", Ui.P1, 9).position = Vector2(-2, -2)
	elif current and not select.single:
		select._tag(tile, select._side_tag(), select._accent(), 9).position = Vector2(-2, -2)


static func build_slot(select: FighterSelect, row: HBoxContainer, width: float) -> void:
	var border := Ui.P1 if select.side == 2 else Color(1, 1, 1, 0.25)
	var frame := Ui.panel(row, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.55), border, 2, 12, 8.0, 10.0))
	frame.custom_minimum_size = Vector2(width, 150)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := Ui.column(frame, 6)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	select._tag(box, "P1", Ui.P1, 12).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if select.side == 2:
		Ui.image(box, "res://assets/sprites-v2/%s/portrait.png" % select.locked_p1, Vector2(0, 90))
		Ui.paragraph(box, str(select.names.get(select.locked_p1, select.locked_p1)), 12, Ui.GOLD, 900, true)
	else:
		Ui.text(box, select._t("vs_slot_empty"), 14, Color(1, 1, 1, 0.4), 900, true)


## Move o cursor com volta nas bordas (moveCursor do original).
static func move_cursor(index: int, step_x: int, step_y: int, total: int, cols: int) -> int:
	if total <= 0:
		return 0
	var current := clampi(index, 0, total - 1)
	var rows := ceili(total / float(cols))
	var row := current / cols
	var col := current % cols
	if step_x != 0:
		var length := mini(cols, total - row * cols)
		return row * cols + posmod(col + step_x, length)
	var next := posmod(row + step_y, rows)
	return next * cols + mini(col, mini(cols, total - next * cols) - 1)
