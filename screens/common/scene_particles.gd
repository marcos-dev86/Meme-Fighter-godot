class_name SceneParticles
extends Control
## Partículas procedurais de cada cenário (SceneParticles.tsx + sceneArt.ts).

## [quantidade, cores, tamanho mín/máx, ciclo mín/máx (s), movimento, forma, balanço, alfa, pisca, faixa y0/y1]
const PRESETS: Dictionary = {
	"lava": [26, ["ff8a2a", "ffb347", "ff5a1f"], 2.0, 5.0, 4.5, 8.5, "up", "square", 18.0, 0.9, false, 0.0, 1.0],
	"ice": [34, ["ffffff", "cfe8ff", "9fd0ff"], 2.0, 4.0, 6.5, 11.5, "down", "dot", 26.0, 0.85, false, 0.0, 1.0],
	"shadow": [18, ["b06bff", "7a3fd1", "d9b0ff"], 3.0, 7.0, 6.0, 10.5, "up", "dot", 22.0, 0.55, false, 0.0, 1.0],
	"tree": [16, ["e08a3c", "b9602a", "f0b060"], 4.0, 7.0, 7.0, 12.0, "down", "square", 44.0, 0.8, false, 0.0, 1.0],
	"sunset": [22, ["fff3b0", "ffd27a", "ffffff"], 2.0, 4.0, 2.2, 4.2, "float", "dot", 6.0, 0.9, true, 0.55, 0.95],
	"trio": [24, ["ff4a3a", "ff9a5a", "ffffff"], 2.0, 5.0, 4.5, 8.0, "up", "square", 16.0, 0.85, false, 0.0, 1.0],
	"battle": [22, ["9be7ff", "c8ff7a", "ffffff"], 2.0, 4.0, 1.8, 3.6, "up", "square", 20.0, 0.9, false, 0.35, 1.0],
	"city": [16, ["ffd98a", "fff0c2"], 2.0, 3.0, 3.0, 6.0, "float", "dot", 10.0, 0.8, true, 0.3, 0.95],
	"casino": [24, ["ffe27a", "fff6c8", "ffc24a"], 2.0, 5.0, 1.8, 3.8, "float", "square", 6.0, 0.95, true, 0.0, 1.0],
	"cave": [20, ["d8a8ff", "9b6bff", "ffffff"], 2.0, 4.0, 2.6, 5.2, "float", "dot", 8.0, 0.85, true, 0.0, 1.0],
	"forest": [22, ["d9a8ff", "ffe9a0", "9ee6ff"], 3.0, 5.0, 3.5, 7.0, "float", "dot", 24.0, 0.85, true, 0.0, 1.0],
	"duel": [24, ["ffd24a", "ff8a2a", "ffffff"], 2.0, 4.0, 1.5, 3.4, "up", "square", 22.0, 0.9, false, 0.4, 1.0],
	"sea": [26, ["ffffff", "cfefff"], 3.0, 9.0, 5.0, 10.0, "up", "ring", 14.0, 0.7, false, 0.0, 1.0],
}

var _preset: Array = []
var _items: Array[Dictionary] = []
var _time := 0.0


func setup(scene: String, light: bool) -> void:
	_preset = PRESETS.get(scene, PRESETS["sunset"])
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var count := int(_preset[0])
	if light:
		count = ceili(count / 2.0)
	var colors: Array = _preset[1]
	for index in count:
		var cycle := randf_range(float(_preset[4]), float(_preset[5]))
		_items.append({
			"x": randf(), "y0": randf_range(_preset[11], _preset[12]), "y1": randf_range(_preset[11], _preset[12]),
			"size": randf_range(_preset[2], _preset[3]), "color": Color(str(colors[index % colors.size()])),
			"cycle": cycle, "offset": randf() * cycle, "phase": randf() * TAU,
		})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _preset.is_empty():
		return
	var top := float(_preset[11]) * size.y - 10.0
	var bottom := float(_preset[12]) * size.y + 10.0
	var motion := str(_preset[6])
	var shape := str(_preset[7])
	for item: Dictionary in _items:
		var k := fposmod((_time + float(item["offset"])) / float(item["cycle"]), 1.0)
		var y := lerpf(float(item["y0"]), float(item["y1"]), k) * size.y
		if motion == "up":
			y = bottom - k * (bottom - top)
		elif motion == "down":
			y = top + k * (bottom - top)
		var phase := float(item["phase"])
		var x := float(item["x"]) * size.x + sin(k * TAU + phase) * float(_preset[8])
		var edge := k / 0.12 if k < 0.12 else ((1.0 - k) / 0.18 if k > 0.82 else 1.0)
		var twinkle := 0.35 + 0.65 * absf(sin(k * TAU * 2.0 + phase)) if bool(_preset[10]) else 1.0
		var color: Color = item["color"]
		color.a = clampf(edge, 0.0, 1.0) * twinkle * float(_preset[9])
		var side := float(item["size"])
		if shape == "square":
			draw_rect(Rect2(x, y, side, side), color)
		elif shape == "ring":
			draw_arc(Vector2(x, y), side / 2.0, 0.0, TAU, 16, color, 1.0, true)
		else:
			draw_circle(Vector2(x, y), side / 2.0, color)
