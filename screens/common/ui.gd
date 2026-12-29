class_name Ui
extends RefCounted
## Peças visuais comuns, com as medidas e cores do projeto de referência (1 px do original = 1 px aqui).

const GOLD := Color("ffd700")
const GOLD_FACE := Color("ffcd3c")
const SOFT := Color("cfd6f5")
const P1 := Color("4aa3ff")
const P2 := Color("ff5a4a")
const DARK := Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.88)
## Faixa de baixo reservada ao VOLTAR (backReserve do original).
const BACK_RESERVE := 72.0

const PALETTES: Dictionary = {
	"primary": [Color("ffcd3c"), Color("b9820a"), Color("4a2e00")],
	"ghost": [Color("ffe9a8"), Color("c79a3c"), Color("5a3e10")],
	"danger": [Color("ff8a65"), Color("c1421b"), Color("4a1200")],
}

## Definido pelo menu principal: animação de foco/hover já usada no projeto.
static var feedback: Callable = Callable()
static var _fonts: Dictionary = {}


## Solta as referências estáticas quando o menu fecha.
static func release() -> void:
	_fonts.clear()
	feedback = Callable()


static func font(weight: int = 400, spacing: int = 0) -> Font:
	if weight < 600 and spacing == 0:
		return ThemeDB.fallback_font
	var key := weight * 100 + spacing
	if not _fonts.has(key):
		var variation := FontVariation.new()
		variation.base_font = ThemeDB.fallback_font
		variation.variation_embolden = 0.0 if weight < 600 else (0.55 if weight < 800 else 0.85)
		variation.spacing_glyph = spacing
		_fonts[key] = variation
	return _fonts[key]


static func box(bg: Color, border: Color = Color.TRANSPARENT, width: int = 0, radius: int = 0, pad_x: float = 0.0, pad_y: float = 0.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	return style


const GEM := "💎"


## A fonte padrão não desenha o emoji do diamante: quem precisa do ícone usa a imagem.
static func without_gem(value: String) -> String:
	return value.replace(" " + GEM, "").replace(GEM, "").strip_edges()


static func gem(button_node: Button, size: int = 20) -> void:
	button_node.icon = load("res://assets/icons/gem.png")
	button_node.expand_icon = false
	button_node.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button_node.add_theme_constant_override("icon_max_width", size)


static func text(parent: Node, value: String, size: int = 14, color: Color = Color.WHITE, weight: int = 400, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = without_gem(value)
	label.add_theme_font_override("font", font(weight))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("line_spacing", 0)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


## Texto que quebra linha e ocupa a largura disponível.
static func paragraph(parent: Node, value: String, size: int = 12, color: Color = Color.WHITE, weight: int = 400, centered: bool = false) -> Label:
	var label := text(parent, value, size, color, weight, centered)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


static func column(parent: Node, gap: int = 6) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	parent.add_child(node)
	return node


static func row(parent: Node, gap: int = 6) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	parent.add_child(node)
	return node


static func flow(parent: Node, gap: int = 8, centered: bool = false) -> HFlowContainer:
	var node := HFlowContainer.new()
	node.add_theme_constant_override("h_separation", gap)
	node.add_theme_constant_override("v_separation", gap)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if centered:
		node.alignment = FlowContainer.ALIGNMENT_CENTER
	parent.add_child(node)
	return node


static func panel(parent: Node, style: StyleBox) -> PanelContainer:
	var node := PanelContainer.new()
	node.add_theme_stylebox_override("panel", style)
	parent.add_child(node)
	return node


static func scroll(parent: Node, name: String) -> ScrollContainer:
	var node := ScrollContainer.new()
	node.name = name
	node.set_meta("keep_scroll", true)
	node.follow_focus = true
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	return node


static func image(parent: Node, path: String, size: Vector2) -> TextureRect:
	var node := TextureRect.new()
	if ResourceLoader.exists(path):
		node.texture = load(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


## Área central da tela, acima da faixa do VOLTAR.
static func stage(root: Control) -> CenterContainer:
	var area := CenterContainer.new()
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.offset_bottom = -BACK_RESERVE
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(area)
	return area


static func wire(button: Button) -> void:
	button.focus_mode = Control.FOCUS_ALL
	if feedback.is_valid():
		feedback.call(button)


## Botão "chunky" do original: face clara, base escura de 5 px e afundamento ao apertar.
static func button(parent: Node, label: String, callback: Callable, variant: String = "primary", min_width: float = 260.0, compact: bool = false, id: String = "") -> Button:
	var colors: Array = PALETTES[variant]
	var face: Color = colors[0]
	var shade: Color = colors[1]
	var ink: Color = colors[2]
	var node := Button.new()
	if not id.is_empty():
		node.name = id
	node.text = without_gem(label)
	if label.contains(GEM):
		gem(node)
	node.custom_minimum_size = Vector2(min_width, 40.0 if compact else 50.0)
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.add_theme_font_override("font", font(800, 1))
	node.add_theme_font_size_override("font_size", 16)
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(key, ink)
	node.add_theme_color_override("font_disabled_color", Color(ink, 0.5))
	var pad := 16.0 if compact else 30.0
	var normal := box(face, Color(0, 0, 0, 0.55), 3, 10, pad, 6.0)
	normal.shadow_color = shade
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(0, 4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = face.lightened(0.08)
	var pressed := box(face, Color(0, 0, 0, 0.55), 3, 10, pad, 6.0)
	pressed.expand_margin_top = -4.0
	pressed.expand_margin_bottom = 4.0
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(face, 0.4)
	disabled.shadow_color = Color(shade, 0.4)
	node.add_theme_stylebox_override("normal", normal)
	node.add_theme_stylebox_override("hover", hover)
	node.add_theme_stylebox_override("pressed", pressed)
	node.add_theme_stylebox_override("disabled", disabled)
	wire(node)
	node.pressed.connect(callback)
	parent.add_child(node)
	return node


## Botão plano (abas, fichas, cartões): mesmo estilo em todos os estados.
static func tile(parent: Node, style: StyleBoxFlat, callback: Callable, id: String = "") -> Button:
	var node := Button.new()
	if not id.is_empty():
		node.name = id
	for key: String in ["normal", "pressed", "disabled"]:
		node.add_theme_stylebox_override(key, style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = style.bg_color.lightened(0.07)
	node.add_theme_stylebox_override("hover", hover)
	wire(node)
	node.pressed.connect(callback)
	parent.add_child(node)
	return node


static func chip(parent: Node, label: String, on: bool, callback: Callable, border: Color, fill: Color, ink: Color, id: String = "", size: int = 12) -> Button:
	var style := box(fill if on else Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.55), border, 2, 10, 12.0, 6.0)
	var node := tile(parent, style, callback, id)
	node.text = label
	node.add_theme_font_override("font", font(800, 0))
	node.add_theme_font_size_override("font_size", size)
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(key, ink if on else Color.WHITE)
	return node


## Coloca os filhos de um botão plano numa coluna centralizada (ícone em cima, legenda embaixo).
static func fill_tile(button_node: Button, padding: float = 4.0) -> VBoxContainer:
	var inner := VBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = padding
	inner.offset_top = padding
	inner.offset_right = -padding
	inner.offset_bottom = -padding
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_theme_constant_override("separation", 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button_node.add_child(inner)
	return inner


static func bar(parent: Node, ratio: float, color: Color, height: float = 8.0) -> ProgressBar:
	var node := ProgressBar.new()
	node.show_percentage = false
	node.max_value = 1.0
	node.step = 0.001
	node.value = clampf(ratio, 0.0, 1.0)
	node.custom_minimum_size = Vector2(0, height)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var radius := int(height / 2.0)
	node.add_theme_stylebox_override("background", box(Color(1, 1, 1, 0.15), Color.TRANSPARENT, 0, radius))
	node.add_theme_stylebox_override("fill", box(color, Color.TRANSPARENT, 0, radius))
	parent.add_child(node)
	return node
