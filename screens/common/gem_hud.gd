class_name GemHud
extends Control
## Contador fixo de diamantes no canto superior direito (DiamondHud.tsx). Nunca recebe clique.

static var _last := -1


static func attach(root: Control, amount: int) -> void:
	var hud := GemHud.new()
	hud.name = "GemHud"
	hud.z_index = 40
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.anchor_left = 1.0
	hud.anchor_right = 1.0
	hud.offset_left = -138.0
	hud.offset_right = -22.0
	hud.offset_top = 12.0
	hud.offset_bottom = 46.0
	root.add_child(hud)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", Ui.box(Color("00d8ff"), Color.TRANSPARENT, 0, 15))
	pill.position = Vector2(14, 2)
	pill.size = Vector2(102, 30)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(pill)
	var value := Ui.text(hud, str(amount), 17, Color.WHITE, 900)
	value.position = Vector2(34, 4)
	value.size = Vector2(70, 26)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_color_override("font_outline_color", Color("04607a"))
	value.add_theme_constant_override("outline_size", 3)
	var icon := Ui.image(hud, "res://assets/icons/gem.png", Vector2(36, 36))
	icon.position = Vector2(-2, -1)
	icon.size = Vector2(36, 36)
	# pulinho quando o saldo muda
	if _last >= 0 and _last != amount:
		hud.pivot_offset = Vector2(116, 0)
		hud.scale = Vector2(1.22, 1.22)
		hud.create_tween().tween_property(hud, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_last = amount
