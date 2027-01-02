class_name ShieldFx
extends Node2D
## Barreira de energia: forma, pulsa, reage ao bloqueio e se dissipa.
## Só mostra o estado da defesa; as regras continuam no modelo.

enum Phase { OFF, FORMING, ACTIVE, BREAKING }

const SHEET: Texture2D = preload("res://assets/effects/shield/escudo_sheet.png")
const FRAMES := 10
const FRAME_SIZE := Vector2(128, 128)
## Mesmo tempo por quadro do GIF original.
const FRAME_TIME := 0.09
const FORM_TIME := 0.14
const BREAK_TIME := 0.18
const IMPACT_TIME := 0.24
const ENERGY := Color(0.45, 0.85, 1.0)
## Sem energia para bloquear, a barreira fica avermelhada e falha.
const EMPTY := Color(1.0, 0.45, 0.35)

var reduce := false
var light := false
var phase := Phase.OFF
var time := 0.0
var impact_left := 0.0

var _clock := 0.0
var _body := Vector2(150, 220)
var _side := 1.0
var _can_block := true
var _hit_at := Vector2.ZERO


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## `body` é o tamanho do lutador em pé; a origem do nó fica entre os pés.
func advance(delta: float, shielding: bool, can_block: bool, body: Vector2, facing: int) -> void:
	_clock += delta
	time += delta
	impact_left = maxf(0.0, impact_left - delta)
	_body = body
	_side = float(facing)
	_can_block = can_block
	if shielding and (phase == Phase.OFF or phase == Phase.BREAKING):
		_enter(Phase.FORMING)
	elif not shielding and (phase == Phase.FORMING or phase == Phase.ACTIVE):
		_enter(Phase.BREAKING)
	elif phase == Phase.FORMING and time >= FORM_TIME:
		_enter(Phase.ACTIVE)
	elif phase == Phase.BREAKING and time >= BREAK_TIME:
		_enter(Phase.OFF)
	queue_redraw()


## Um bloqueio válido. `at` é o ponto de contato em relação aos pés.
func impact(at: Vector2) -> void:
	impact_left = IMPACT_TIME
	var center := _center()
	# O contato é levado para a borda da barreira, do lado de onde veio.
	var toward := signf(at.x - center.x) if absf(at.x - center.x) > 1.0 else _side
	_hit_at = Vector2(center.x + toward * _size().x * 0.44, clampf(at.y, -_body.y * 0.85, -_body.y * 0.15))


func _enter(next: Phase) -> void:
	phase = next
	time = 0.0


func _center() -> Vector2:
	return Vector2(_side * _body.x * 0.04, -_body.y * 0.5)


## Quadrado proporcional à altura; só alarga em quem é mais largo que alto.
func _size() -> Vector2:
	var side := _body.y * 1.28
	return Vector2(maxf(side, _body.x * 1.1), side)


func _draw() -> void:
	if phase == Phase.OFF and impact_left <= 0.0:
		return
	var color := ENERGY if _can_block else EMPTY
	var center := _center()
	var size := _size()
	var grow := 1.0
	var alpha := 0.5
	match phase:
		Phase.FORMING:
			var k := clampf(time / FORM_TIME, 0.0, 1.0)
			grow = 1.0 if reduce else 0.45 + 0.55 * JuiceEase.out_cubic(k) + sin(k * PI) * 0.12
			alpha = 0.2 + 0.45 * k
		Phase.ACTIVE:
			if not reduce:
				grow = 1.0 + sin(_clock * 6.0) * 0.015
				alpha += sin(_clock * 6.0) * 0.08
		Phase.BREAKING:
			var k := clampf(time / BREAK_TIME, 0.0, 1.0)
			grow = 1.0 if reduce else 1.0 + 0.28 * k
			alpha = 0.5 * (1.0 - k)
		Phase.OFF:
			alpha = 0.0
	if not _can_block and not reduce and int(_clock / 0.07) % 3 == 0:
		alpha *= 0.45
	var struck := impact_left / IMPACT_TIME
	if struck > 0.0 and not reduce:
		center.x -= signf(_hit_at.x - center.x) * sin(struck * PI * 4.0) * 7.0 * struck
		alpha = minf(0.8, alpha + 0.25 * struck)
	var tint := Color(1, 1, 1) if _can_block else Color(1.6, 0.6, 0.45)
	if struck > 0.0:
		tint = tint.lerp(Color(1.7, 1.7, 1.7), struck * 0.5)
	var frame := int(_clock / FRAME_TIME) % FRAMES
	var shown := size * grow
	draw_texture_rect_region(SHEET, Rect2(center - shown * 0.5, shown),
			Rect2(Vector2(frame * FRAME_SIZE.x, 0.0), FRAME_SIZE), Color(tint, alpha))
	if phase == Phase.ACTIVE:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.18))
		draw_arc(Vector2(center.x, 0.0), size.x * 0.34, 0.0, TAU, 32, Color(color, 0.55), 6.0)
		draw_set_transform(Vector2.ZERO)
	if not reduce:
		if phase == Phase.FORMING:
			_draw_sparks(center, size, 1.0 - time / FORM_TIME, color)
		elif phase == Phase.BREAKING:
			_draw_sparks(center, size, time / BREAK_TIME, color)
	if struck > 0.0:
		_draw_impact(1.0 - struck, color)


## Fragmentos de energia: convergem ao formar e se espalham ao desfazer.
func _draw_sparks(center: Vector2, size: Vector2, k: float, color: Color) -> void:
	var count := 6 if light else 12
	for i in count:
		var angle := TAU * i / count + 0.3
		var at := center + Vector2(cos(angle) * size.x, sin(angle) * size.y) * (0.42 + 0.3 * k)
		var side := 8.0 * (1.0 - k * 0.5)
		draw_rect(Rect2(at - Vector2(side, side) * 0.5, Vector2(side, side)), Color(color, 0.9 * (1.0 - k * 0.7)))


## Ondulação hexagonal e faíscas no ponto em que o golpe bateu.
func _draw_impact(k: float, color: Color) -> void:
	for ring in (1 if reduce or light else 2):
		var t := clampf(k - ring * 0.18, 0.0, 1.0)
		var points := PackedVector2Array()
		for i in 7:
			points.append(_hit_at + Vector2.from_angle(TAU * i / 6.0) * (14.0 + t * 62.0))
		draw_polyline(points, Color(color.lerp(Color.WHITE, 0.6), 1.0 - t), 5.0 * (1.0 - t) + 1.0)
	if reduce:
		return
	var away := signf(_hit_at.x - _center().x)
	for i in 6:
		var direction := Vector2(away, (i - 2.5) * 0.45).normalized()
		var from := _hit_at + direction * (10.0 + k * 55.0)
		draw_line(from, from + direction * 16.0 * (1.0 - k), Color(1, 1, 1, 1.0 - k), 3.0)
