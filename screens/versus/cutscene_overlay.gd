class_name CutsceneOverlay
extends Control
## Parte 2D da abertura: faixas de cinema, cartão "A x B", caixa de fala e o impacto do "VS".

signal skip_pressed

const SCREEN := Vector2(1280, 720)
const BAR := 58.0
const BOX := Rect2(90, 528, 1100, 150)
const PORTRAIT := 132.0
const SIDE_COLORS: Array[Color] = [Color(0.35, 0.72, 1.0), Color(1.0, 0.45, 0.38)]

var reduce := false
## 0 a 1: quanto as faixas já entraram.
var bars := 0.0
var title_left := ""
var title_right := ""
## 0 a 1: entrada e saída do cartão de título.
var title := 0.0
var flash := 0.0
var slam := 0.0
var speed_lines := 0.0
var box := 0.0

var _side := 0
var _portrait: Texture2D
var _clock := 0.0
var _name := Label.new()
var _text := Label.new()
var _hint := Label.new()
var _skip := Button.new()


func setup(skip_label: String, hint: String) -> void:
	size = SCREEN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label: Label in [_name, _text, _hint]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		label.add_theme_constant_override("outline_size", 6)
		add_child(label)
	_name.add_theme_font_size_override("font_size", 26)
	_text.add_theme_font_size_override("font_size", 28)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.text = hint
	_skip.text = skip_label
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.position = Vector2(SCREEN.x - 190.0, 10.0)
	_skip.size = Vector2(170, 38)
	_skip.pressed.connect(func() -> void: skip_pressed.emit())
	add_child(_skip)
	hide_line()


func show_line(side: int, speaker: String, portrait: Texture2D, text: String) -> void:
	_side = side
	_portrait = portrait
	var left := side == 0
	var text_x := BOX.position.x + (PORTRAIT + 30.0 if left else 30.0)
	_name.text = speaker
	_name.add_theme_color_override("font_color", SIDE_COLORS[side])
	_name.position = Vector2(text_x, BOX.position.y + 10.0)
	_name.size = Vector2(BOX.size.x - PORTRAIT - 60.0, 32.0)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_RIGHT
	_text.text = text
	_text.visible_characters = 0
	_text.position = Vector2(text_x, BOX.position.y + 48.0)
	_text.size = Vector2(BOX.size.x - PORTRAIT - 60.0, 92.0)
	_hint.position = Vector2(BOX.end.x - 260.0 if left else BOX.position.x + 14.0, BOX.end.y - 26.0)
	for node: CanvasItem in [_name, _text]:
		node.visible = true


func portrait() -> Texture2D:
	return _portrait


func hide_line() -> void:
	box = 0.0
	for node: CanvasItem in [_name, _text, _hint]:
		node.visible = false


func reveal(characters: int) -> void:
	_text.visible_characters = characters
	_hint.visible = characters >= _text.text.length()


func step(delta: float) -> void:
	_clock += delta
	flash = maxf(0.0, flash - delta * 3.2)
	if _name.visible:
		box = minf(1.0, box + delta * 7.0)
	var slide := (1.0 - box) * 40.0
	_name.position.y = BOX.position.y + 10.0 + slide
	_text.position.y = BOX.position.y + 48.0 + slide
	queue_redraw()


func _draw() -> void:
	if speed_lines > 0.0 and not reduce:
		_draw_speed_lines()
	var bar := BAR * bars
	draw_rect(Rect2(0, 0, SCREEN.x, bar), Color.BLACK)
	draw_rect(Rect2(0, SCREEN.y - bar * 0.6, SCREEN.x, bar * 0.6), Color.BLACK)
	if title > 0.0:
		_draw_title()
	if box > 0.0:
		_draw_box()
	if slam > 0.0:
		_draw_slam()
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(1, 1, 1, flash * (0.35 if reduce else 0.85)))


func _draw_box() -> void:
	var color := SIDE_COLORS[_side]
	var rect := BOX
	rect.position.y += (1.0 - box) * 40.0
	draw_rect(rect, Color(0.04, 0.05, 0.09, 0.88 * box))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 5)), Color(color, box))
	draw_rect(rect, Color(color, 0.7 * box), false, 2.0)
	if _portrait != null:
		var x := rect.position.x + 14.0 if _side == 0 else rect.end.x - PORTRAIT - 14.0
		var frame := Rect2(x, rect.position.y + 9.0, PORTRAIT, PORTRAIT)
		draw_rect(frame, Color(color.darkened(0.6), box))
		# Mantém a proporção do retrato dentro da moldura.
		var tex_size := _portrait.get_size()
		var k := minf(frame.size.x / tex_size.x, frame.size.y / tex_size.y)
		var shown := tex_size * k
		# Largura negativa espelha: o ícone da direita olha para o adversário.
		var origin := frame.get_center() - shown * 0.5
		var facing := Vector2(shown.x if _side == 0 else -shown.x, shown.y)
		draw_texture_rect(_portrait, Rect2(origin, facing), false, Color(1, 1, 1, box))
		draw_rect(frame, Color(color, box), false, 3.0)
	if _hint.visible:
		var tip := Vector2(rect.end.x - 24.0 if _side == 0 else rect.position.x + 190.0, rect.end.y - 16.0 + sin(_clock * 8.0) * 3.0)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(-7, -5), tip + Vector2(7, -5), tip + Vector2(0, 5)]), color)


func _draw_title() -> void:
	var font := get_theme_default_font()
	var ease_in := 1.0 - pow(1.0 - clampf(title, 0.0, 1.0), 3.0)
	var y := 120.0
	for side in 2:
		var word := title_left if side == 0 else title_right
		var width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x
		var x := lerpf(-width - 40.0, 600.0 - width, ease_in) if side == 0 else lerpf(SCREEN.x + 40.0, 680.0, ease_in)
		draw_string_outline(font, Vector2(x, y), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, 12, Color.BLACK)
		draw_string(font, Vector2(x, y), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, SIDE_COLORS[side])
	draw_string_outline(font, Vector2(622, y), "×", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, 12, Color.BLACK)
	draw_string(font, Vector2(622, y), "×", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color(1.0, 0.85, 0.3, title))


## Corte diagonal com o "VS" batendo no centro.
func _draw_slam() -> void:
	var font := get_theme_default_font()
	var k := clampf(slam, 0.0, 1.0)
	var spread := 46.0 * k
	draw_colored_polygon(PackedVector2Array([Vector2(700 - spread, 0), Vector2(700 + spread, 0),
			Vector2(580 + spread, 720), Vector2(580 - spread, 720)]), Color(1.0, 0.82, 0.25, 0.55 * k))
	draw_line(Vector2(700, 0), Vector2(580, 720), Color(1, 1, 1, k), 6.0 * k)
	var font_size := int(220.0 - 90.0 * k)
	var width := font.get_string_size("VS", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := Vector2(640 - width * 0.5, 360 + font_size * 0.35)
	draw_string_outline(font, at, "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 24, Color(0.1, 0.02, 0.02, k))
	draw_string(font, at, "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1.0, 0.93, 0.6, k))


func _draw_speed_lines() -> void:
	var center := Vector2(640, 340)
	var step_seed := int(_clock * 18.0)
	for i in 36:
		var angle := TAU * i / 36.0 + float((i * 13 + step_seed * 7) % 11) * 0.02
		var direction := Vector2.from_angle(angle)
		var inner := 430.0 + float((i * 29 + step_seed * 17) % 120)
		draw_line(center + direction * inner, center + direction * 900.0, Color(1, 1, 1, 0.4 * speed_lines), 3.0)
