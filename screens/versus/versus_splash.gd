class_name VersusSplash
extends Control
## Tela "VS" antes da luta (VersusSplash.tsx): arena escurecida, lutadores deslizando, batida do VS. Toque pula.

signal done

const DURATION := 2.6
const SLIDE_END := 0.65
const VS_HIT := 0.8
const NAMES_IN := 1.1
const HOLD_END := 2.2

var _time := 0.0
var _finished := false
var _left: Control
var _right: Control
var _left_home := 0.0
var _right_home := 0.0
var _arena: TextureRect
var _vs: Label
var _flash: ColorRect
var _fade: ColorRect
var _fading: Array[CanvasItem] = []


func setup(p1: String, p2: String, p1_name: String, p2_name: String, p2_tag: String, stage: int, stage_name: String, skip_text: String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 60
	_fill(Color("0a0612"))
	_arena = TextureRect.new()
	_arena.texture = load("res://assets/legacy-art/stages/stage%d.webp" % stage)
	_arena.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_arena.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_arena.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_arena)
	_fill(Color(8.0 / 255.0, 4.0 / 255.0, 16.0 / 255.0, 0.55))
	var view := get_viewport_rect().size
	var art := minf(view.y * 0.62, view.x * 0.34)
	_left = _side(p1, p1_name, "P1", Ui.P1, art, false)
	_right = _side(p2, p2_name, p2_tag, Ui.P2, art, true)
	_left_home = view.x * 0.06
	_right_home = view.x * 0.94 - art
	_vs = Ui.text(self, "VS", 96, Ui.GOLD, 900, true)
	_vs.size = Vector2(240, 130)
	_vs.position = view / 2.0 - Vector2(120, 80)
	_vs.pivot_offset = Vector2(120, 65)
	_vs.add_theme_color_override("font_shadow_color", Color("c1421b"))
	_vs.add_theme_constant_override("shadow_offset_y", 5)
	_vs.add_theme_constant_override("shadow_outline_size", 10)
	var arena_name := Ui.text(self, stage_name, 14, Color.WHITE, 700, true)
	arena_name.add_theme_font_override("font", Ui.font(700, 2))
	arena_name.size = Vector2(view.x, 20)
	arena_name.position = Vector2(0, view.y / 2.0 + 50.0)
	var skip := Ui.text(self, skip_text, 11, Ui.SOFT, 400, true)
	skip.size = Vector2(view.x, 18)
	skip.position = Vector2(0, view.y - 30.0)
	_fading.append(arena_name)
	_fading.append(skip)
	_flash = _fill(Color(1, 1, 1, 0))
	_fade = _fill(Color(0, 0, 0, 0))
	_update(0.0)


func _fill(color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect


func _side(id: String, name_text: String, tag: String, color: Color, art: float, mirrored: bool) -> Control:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	box.size = Vector2(art, get_viewport_rect().size.y)
	add_child(box)
	var image := Ui.image(box, "res://assets/sprites-v2/%s/portrait.png" % id, Vector2(art, art))
	image.flip_h = mirrored
	var badge := Ui.text(box, tag, 14, Color.WHITE, 900, true)
	badge.add_theme_stylebox_override("normal", Ui.box(color, Color.TRANSPARENT, 0, 6, 10.0, 3.0))
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var label := Ui.text(box, name_text, 22, Ui.GOLD, 900, true)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 6)
	_fading.append(label)
	return box


func _update(time: float) -> void:
	var view := get_viewport_rect().size
	var slide := 1.0 - pow(1.0 - clampf(time / SLIDE_END, 0.0, 1.0), 3.0)
	_left.position.x = _left_home - view.x * 0.5 * (1.0 - slide)
	_right.position.x = _right_home + view.x * 0.5 * (1.0 - slide)
	var since := time - VS_HIT
	var scale_value := 0.0
	if since >= 0.0:
		var k := clampf(since / 0.32, 0.0, 1.0)
		scale_value = k / 0.6 * 1.35 if k < 0.6 else 1.35 - (k - 0.6) / 0.4 * 0.35
	_vs.visible = scale_value > 0.0
	_vs.scale = Vector2(scale_value, scale_value)
	_flash.color.a = clampf(1.0 - since / 0.26, 0.0, 1.0) * 0.85 if since >= 0.0 else 0.0
	var names_alpha := clampf((time - NAMES_IN) / 0.3, 0.0, 1.0)
	for item in _fading:
		item.modulate.a = names_alpha
	_arena.modulate.a = 0.55 * (0.4 + 0.6 * names_alpha)
	_fade.color.a = clampf((time - HOLD_END) / (DURATION - HOLD_END), 0.0, 1.0)


func _process(delta: float) -> void:
	_time += delta
	_update(_time)
	if _time >= DURATION:
		_finish()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	set_process(false)
	done.emit()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		accept_event()
		_finish()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_finish()
