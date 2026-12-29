class_name ArtBackdrop
extends Control
## Arte de fundo ancorada no canto inferior direito, sombra à esquerda, escurecimento opcional e partículas.

const SCRIMS: Dictionary = {
	"lava": [20, 4, 2], "ice": [4, 8, 26], "shadow": [8, 2, 16], "tree": [22, 10, 6], "sunset": [8, 6, 30],
	"trio": [24, 2, 2], "battle": [4, 14, 30], "city": [3, 3, 14], "casino": [8, 4, 20], "cave": [4, 2, 12],
	"forest": [6, 3, 18], "duel": [10, 20, 34], "sea": [2, 16, 34],
}

var key := ""


func setup(scene: String, dim: bool, light: bool) -> void:
	key = "%s:%s" % [scene, dim]
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art := TextureRect.new()
	art.texture = load("res://assets/scenes/scene_%s.webp" % scene)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	resized.connect(_fit_art.bind(art))
	_fit_art(art)
	var rgb: Array = SCRIMS.get(scene, [6, 4, 28])
	var scrim := Color(float(rgb[0]) / 255.0, float(rgb[1]) / 255.0, float(rgb[2]) / 255.0)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(scrim, 0.72), Color(scrim, 0.38), Color(scrim, 0.0), Color(scrim, 0.0)])
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 0.8, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 4
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	if dim:
		var overlay := ColorRect.new()
		overlay.color = Color(scrim, 0.58)
		overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(overlay)
	var particles := SceneParticles.new()
	particles.setup(scene, light)
	add_child(particles)


## contentFit "cover" + contentPosition {right: 0, bottom: 0}.
func _fit_art(art: TextureRect) -> void:
	var source := art.texture.get_size()
	var area := size if size.x > 1.0 else get_viewport_rect().size
	var ratio := maxf(area.x / source.x, area.y / source.y)
	art.size = source * ratio
	art.position = area - art.size
