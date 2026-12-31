class_name StageAmbience
extends Node2D
## Elementos animados de um cenário numa profundidade: aves, torcida, fumaça, luzes, água, clima.
## Posições em coordenadas do mundo (pixel da arte * 4 - 640 no eixo x).

const CROWD_SHEETS: Array[String] = ["w1_0", "w1_3", "w2_1", "w2_5", "w3_2", "w3_6", "w4_0", "w4_4", "w1_6", "w4_7"]
const CROWD_DIR := "res://assets/npc-walk/%s.png"
const CROWD_STAGES: Array[int] = [1, 2, 3, 8, 10, 11]
const CROWD_X: Array[float] = [-540, -478, -420, -250, -196, 40, 1210, 1268, 1450, 1520, 1580, 1790]
const CROWD_FEET := 566.0
const FRAME := Vector2(128, 192)
## cenário -> profundidade -> efeitos
const TABLE: Dictionary = {
	1: {&"sky": ["birds"], &"mid": ["waterfall"], &"weather": ["petals"]},
	2: {&"sky": ["birds"], &"mid": ["windmill", "bunting", "chimneys"]},
	3: {&"mid": ["water_mid", "boat_river"], &"weather": ["leaves"]},
	4: {&"far": ["craters"], &"mid": ["lava_glow"], &"weather": ["embers"]},
	5: {&"sky": ["birds"], &"weather": ["snow"]},
	6: {&"sky": ["bats"], &"mid": ["fog"], &"weather": ["wisps"]},
	7: {&"sky": ["birds"], &"mid": ["motes_mid"], &"weather": ["wisps"]},
	8: {&"mid": ["casino_lights"]},
	9: {&"mid": ["motes_mid"], &"weather": ["leaves"]},
	10: {&"sky": ["birds"], &"mid": ["campfire"], &"weather": ["embers"]},
	11: {&"sky": ["birds"], &"far": ["water_far", "boat_sea"]},
	12: {&"mid": ["crystals", "bats"], &"weather": ["drips"]},
	13: {&"sky": ["birds"], &"weather": ["spray"]},
}
## tipo de clima -> [cor, queda (px/s), vento, tamanho, quantidade]
const WEATHER: Dictionary = {
	"petals": [Color(1.0, 0.75, 0.82, 0.9), 45.0, -30.0, 5.0, 22],
	"leaves": [Color(0.95, 0.55, 0.15, 0.95), 60.0, -45.0, 7.0, 24],
	"embers": [Color(1.0, 0.55, 0.2, 0.9), -40.0, 15.0, 4.0, 34],
	"snow": [Color(1.0, 1.0, 1.0, 0.95), 70.0, -20.0, 5.0, 80],
	"wisps": [Color(0.8, 0.7, 1.0, 0.6), -18.0, 10.0, 5.0, 24],
	"drips": [Color(0.55, 0.75, 1.0, 0.7), 300.0, 0.0, 3.0, 12],
	"spray": [Color(1.0, 1.0, 1.0, 0.6), 25.0, -110.0, 3.0, 30],
}
const CRYSTALS: Array[Array] = [[70, 70, "6affd0"], [148, 100, "ff8ae6"], [232, 62, "a28bff"], [330, 58, "a28bff"], [410, 80, "6aaaff"], [525, 96, "ff8ae6"], [600, 66, "6affd0"]]

var factor := 1.0
var _effects: Array = []
var _time := 0.0
var _excitement := 0.0
var _light := false
var _reduce := false
var _crowd: Array[Texture2D] = []
var _flakes: Array[Vector3] = []


func setup(stage: int, depth: StringName, light: bool, reduce: bool) -> bool:
	_light = light
	_reduce = reduce
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if depth == &"crowd":
		if not CROWD_STAGES.has(stage):
			return false
		for sheet in CROWD_SHEETS:
			var path := CROWD_DIR % sheet
			if ResourceLoader.exists(path):
				_crowd.append(load(path) as Texture2D)
		_effects = ["crowd"]
		return not _crowd.is_empty()
	_effects = (TABLE.get(stage, {}) as Dictionary).get(depth, [])
	if depth == &"weather" and (_reduce or _effects.is_empty()):
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = stage * 31
	for i in 90:
		_flakes.append(Vector3(rng.randf(), rng.randf(), rng.randf()))
	return not _effects.is_empty()



func advance(time: float, _delta: float, excitement: float) -> void:
	_time = time
	_excitement = excitement
	queue_redraw()


func _draw() -> void:
	for effect: String in _effects:
		match effect:
			"crowd":
				_draw_crowd()
			"birds":
				_draw_flyers(Color(0.12, 0.14, 0.22, 0.85), 120.0, 55.0, 5.0)
			"bats":
				_draw_flyers(Color(0.08, 0.04, 0.14, 0.95), 190.0, 95.0, 9.0)
			"windmill":
				_draw_windmill(Vector2(-304, 312))
			"bunting":
				_draw_bunting(Vector2(288, 330), Vector2(1584, 330))
			"chimneys":
				for x: float in [-420.0, 180.0, 760.0, 1400.0]:
					_draw_smoke(Vector2(x, 420), Color(0.9, 0.9, 0.92), 5, 0.8)
			"craters":
				_draw_smoke(Vector2(820, 160), Color(0.45, 0.36, 0.34), 10, 2.6)
				_draw_smoke(Vector2(-328, 312), Color(0.45, 0.36, 0.34), 7, 1.6)
			"lava_glow":
				draw_rect(Rect2(-640, 520, 2560, 24), Color(1.0, 0.35, 0.05, 0.10 + 0.08 * sin(_time * 2.4)))
			"waterfall":
				for i in 14:
					var y := 372.0 + fposmod(_time * 120.0 + i * 37.0, 168.0)
					draw_rect(Rect2(952 + (i % 3) * 12, y, 4, 12), Color(1, 1, 1, 0.8))
			"water_mid":
				_draw_glints(476.0, 540.0, 46)
			"water_far":
				_draw_glints(392.0, 500.0, 40)
			"boat_river":
				_draw_boat(Vector2(fposmod(_time * 22.0, 2560.0) - 640.0, 506), 0.8)
			"boat_sea":
				_draw_boat(Vector2(fposmod(-_time * 14.0, 2560.0) - 640.0, 444), 1.1)
			"campfire":
				_draw_fire(Vector2(640, 540))
			"casino_lights":
				_draw_casino()
			"crystals":
				_draw_crystals()
			"fog":
				_draw_fog()
			"motes_mid":
				_draw_motes(Color(0.85, 1.0, 0.45))
			_:
				if WEATHER.has(effect):
					_draw_weather(WEATHER[effect])


func _draw_crowd() -> void:
	for i in CROWD_X.size():
		var sheet := _crowd[i % _crowd.size()]
		var phase := float(i) * 0.73
		var step_frame := [0, 1, 2, 1][int(_time * 3.0 + phase * 4.0) % 4] as int
		var hop := absf(sin(_time * 11.0 + phase * 3.0)) * 16.0 * _excitement
		var size := FRAME * 0.62
		var at := Vector2(CROWD_X[i] - size.x * 0.5, CROWD_FEET - size.y - hop + (i % 3) * 3.0)
		draw_texture_rect_region(sheet, Rect2(at, size), Rect2(Vector2(step_frame * FRAME.x, 0.0), FRAME), Color(0.82, 0.82, 0.9))


func _draw_flyers(color: Color, height: float, speed: float, wing: float) -> void:
	for i in (3 if _light else 6):
		var x := fposmod(_time * speed * (0.8 + 0.07 * i) + i * 437.0, 2800.0) - 760.0
		var y := height + (i % 3) * 38.0 + sin(_time * 1.7 + i) * 14.0
		var flap := sin(_time * 9.0 + i * 2.0) * wing
		var at := Vector2(x, y)
		draw_polyline(PackedVector2Array([at + Vector2(-wing * 2.0, -flap), at, at + Vector2(wing * 2.0, -flap)]), color, 3.0)


func _draw_windmill(hub: Vector2) -> void:
	for i in 4:
		var angle := _time * 0.9 + i * PI * 0.5
		var along := Vector2.from_angle(angle)
		var across := along.orthogonal()
		draw_line(hub, hub + along * 88.0, Color("5a3418"), 6.0)
		draw_colored_polygon(PackedVector2Array([hub + along * 24.0, hub + along * 88.0,
				hub + along * 88.0 + across * 22.0, hub + along * 24.0 + across * 22.0]), Color("efe6d0"))
	draw_circle(hub, 9.0, Color("5a3418"))


func _draw_bunting(from: Vector2, to: Vector2) -> void:
	var colors: Array[Color] = [Color("d63a4a"), Color("f0c440"), Color("2a8ad0"), Color("5ab04a")]
	var last := from
	for i in range(1, 37):
		var t := i / 36.0
		var at := from.lerp(to, t) + Vector2(0.0, sin(t * PI) * 44.0 + sin(_time * 2.0 + t * 9.0) * 3.0)
		draw_line(last, at, Color(0.2, 0.15, 0.1, 0.8), 2.0)
		var sway := sin(_time * 4.0 + i) * 5.0
		draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 0), at + Vector2(9, 0), at + Vector2(sway, 22)]), colors[i % 4])
		last = at


func _draw_smoke(base: Vector2, color: Color, puffs: int, size: float) -> void:
	for i in puffs:
		var t := fposmod(_time * 0.16 + float(i) / puffs, 1.0)
		var at := base + Vector2(sin(t * 5.0 + i) * 16.0 * size + t * 45.0 * size, -t * 120.0 * size)
		var side := (8.0 + t * 26.0) * size
		draw_rect(Rect2(at - Vector2(side, side) * 0.5, Vector2(side, side * 0.75)), Color(color, 0.55 * (1.0 - t)))


func _draw_glints(top: float, bottom: float, count: int) -> void:
	for i in count:
		var f := _flakes[i]
		var alpha := maxf(0.0, sin(_time * (2.0 + f.z * 3.0) + f.x * 40.0))
		draw_rect(Rect2(f.x * 2560.0 - 640.0, lerpf(top, bottom, f.y), 10.0, 4.0), Color(1, 1, 0.9, alpha * 0.8))


func _draw_boat(at: Vector2, size: float) -> void:
	at.y += sin(_time * 2.0) * 3.0
	draw_colored_polygon(PackedVector2Array([at + Vector2(-40, 0) * size, at + Vector2(40, 0) * size,
			at + Vector2(26, 14) * size, at + Vector2(-26, 14) * size]), Color("6a3a20"))
	draw_line(at, at + Vector2(0, -54) * size, Color("4a2a14"), 3.0)
	draw_colored_polygon(PackedVector2Array([at + Vector2(3, -52) * size, at + Vector2(32, -8) * size, at + Vector2(3, -8) * size]), Color("f4efe4"))


func _draw_fire(base: Vector2) -> void:
	draw_circle(base + Vector2(0, -10), 56.0 + sin(_time * 7.0) * 6.0, Color(1.0, 0.55, 0.15, 0.14))
	var colors: Array[Color] = [Color("d6381a"), Color("ff6a1a"), Color("ffa21a"), Color("ffe27a")]
	for i in colors.size():
		var half := 30.0 - i * 7.0
		var tall := 62.0 - i * 12.0 + sin(_time * (11.0 + i * 3.0) + i) * 8.0
		draw_colored_polygon(PackedVector2Array([base + Vector2(-half, 0), base + Vector2(sin(_time * 8.0 + i) * 7.0, -tall), base + Vector2(half, 0)]), colors[i])
	_draw_smoke(base + Vector2(0, -56), Color(0.7, 0.7, 0.72), 6, 0.9)


func _draw_casino() -> void:
	var colors: Array[Color] = [Color("ff5566"), Color("ffdd55"), Color("66ddff")]
	for i in 64:
		var x := -616.0 + i * 40.0
		var on := (int(_time * 4.0) + i) % 3
		draw_rect(Rect2(x, 90 + absf(sin(x / 120.0)) * 16.0, 8, 8), Color(colors[on], 0.95))
	for x: float in [-192.0, 640.0, 1472.0]:
		var glow := 0.35 + 0.35 * sin(_time * 3.0 + x)
		draw_rect(Rect2(x - 108, 204, 216, 80), Color(1.0, 0.85, 0.3, glow), false, 6.0)


func _draw_crystals() -> void:
	for i in CRYSTALS.size():
		var item: Array = CRYSTALS[i]
		var at := Vector2(float(item[0]) * 4.0 - 640.0, float(item[1]) * 4.0)
		var color := Color(str(item[2]))
		var pulse := 0.5 + 0.5 * sin(_time * 1.8 + i * 1.3)
		for ring in 3:
			draw_circle(at, 30.0 + ring * 22.0 + pulse * 8.0, Color(color, 0.09 - ring * 0.022))


func _draw_fog() -> void:
	for i in 6:
		var x := fposmod(_time * (12.0 + i * 3.0) + i * 470.0, 2900.0) - 820.0
		var y := 470.0 + (i % 3) * 26.0
		for k in 3:
			draw_rect(Rect2(x + k * 26.0, y + k * 9.0, 300.0 - k * 52.0, 12.0), Color(0.75, 0.68, 0.9, 0.16))


func _draw_motes(color: Color) -> void:
	for i in (14 if _light else 30):
		var f := _flakes[i]
		var at := Vector2(f.x * 2560.0 - 640.0 + sin(_time * (0.5 + f.z) + f.y * 9.0) * 30.0,
				340.0 + f.y * 190.0 + cos(_time * (0.7 + f.x)) * 18.0)
		var alpha := 0.35 + 0.65 * maxf(0.0, sin(_time * (1.0 + f.z * 2.0) + f.x * 30.0))
		draw_rect(Rect2(at, Vector2(5, 5)), Color(color, alpha))


func _draw_weather(data: Array) -> void:
	var color: Color = data[0]
	var fall: float = data[1]
	var wind: float = data[2]
	var side: float = data[3]
	var count: int = data[4]
	if _light:
		count = count / 2
	for i in mini(count, _flakes.size()):
		var f := _flakes[i]
		var x := fposmod(f.x * 2900.0 + _time * wind * (0.6 + f.z) + sin(_time * 2.0 + i) * 14.0, 2900.0) - 820.0
		var y := fposmod(f.y * 820.0 + _time * fall * (0.6 + f.z), 820.0) - 80.0
		draw_rect(Rect2(x, y, side, side * (2.5 if fall > 200.0 else 1.0)), color)
