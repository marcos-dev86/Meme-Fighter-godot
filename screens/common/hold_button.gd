class_name HoldButton
extends Button
## Segurar para confirmar (HoldToConfirm.tsx): um clique não faz nada; soltar antes cancela.

signal confirmed

const HOLD_SECONDS := 1.1

var _progress := 0.0
var _holding := false
var _done := false
var _idle_text := ""
var _holding_text := ""


func setup(idle_text: String, holding_text: String) -> void:
	_idle_text = idle_text
	_holding_text = holding_text
	text = idle_text
	custom_minimum_size = Vector2(0, 40)
	add_theme_font_override("font", Ui.font(900, 1))
	add_theme_font_size_override("font_size", 12)
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(key, Color("fff3ea"))
	for key: String in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(key, StyleBoxEmpty.new())
	focus_mode = Control.FOCUS_ALL
	button_down.connect(_begin)
	button_up.connect(_cancel)
	focus_exited.connect(_cancel)


func _begin() -> void:
	if _done:
		return
	_holding = true
	text = _holding_text


func _cancel() -> void:
	_holding = false
	text = _idle_text


func _process(delta: float) -> void:
	if _done:
		return
	_progress = clampf(_progress + (delta / HOLD_SECONDS if _holding else -delta * 4.0), 0.0, 1.0)
	queue_redraw()
	if _progress >= 1.0:
		_done = true
		confirmed.emit()


func _draw() -> void:
	draw_style_box(Ui.box(Color("5a160b"), Color.TRANSPARENT, 0, 10), Rect2(Vector2(0, 4), size - Vector2(0, 4)))
	var border := Color("6b1d12").lerp(Color("ffb199"), _progress)
	draw_style_box(Ui.box(Color("7c2a1c"), Color.TRANSPARENT, 0, 10), Rect2(Vector2.ZERO, size - Vector2(0, 4)))
	if _progress > 0.0:
		draw_style_box(Ui.box(Color("ff6a3d"), Color.TRANSPARENT, 0, 10), Rect2(Vector2.ZERO, Vector2(size.x * _progress, size.y - 4)))
	var outline := Ui.box(Color.TRANSPARENT, border, 3, 10)
	draw_style_box(outline, Rect2(Vector2.ZERO, size - Vector2(0, 4)))
	if has_focus():
		draw_style_box(Ui.box(Color.TRANSPARENT, Ui.GOLD, 2, 12), Rect2(Vector2(-3, -3), size + Vector2(6, 2)))
	var font := get_theme_font("font")
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2((size.x - width) / 2.0, size.y / 2.0 + 2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff3ea"))
