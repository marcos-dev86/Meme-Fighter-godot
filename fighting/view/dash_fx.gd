class_name DashFx
extends Node2D
## Entrada e saída do dash por código: rastro do lutador, poeira, anel no chão e faíscas.
## Tudo fica preso ao cenário (coordenadas do mundo) e continua se espalhando depois que o lutador sai.

const COLORS_PATH := "res://data/combat/dash_colors.json"
const DUST := Color(0.76, 0.64, 0.48)
const TRAIL_STEP := 0.028
const GHOST_LIFE := 0.16

static var _colors: Dictionary = {}

var reduce := false
var light := false

var _bright := Color.WHITE
var _main := Color(0.55, 0.78, 1.0)
var _particles: Array[Dictionary] = []
var _ghosts: Array[Dictionary] = []
var _origin := Vector2.ZERO
var _trail_left := 0.0
var _rng := RandomNumberGenerator.new()


func setup(id: StringName) -> void:
	if _colors.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(COLORS_PATH))
		_colors = data if data is Dictionary else {}
	var pair: Array = _colors.get(String(id), [])
	if pair.size() == 2:
		_bright = Color(str(pair[0]))
		_main = Color(str(pair[1]))
	_rng.seed = hash(id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Arranque: estouro de poeira para trás, anel no chão e faíscas saindo dos pés.
func start(feet: Vector2, direction: int, height: float, airborne: bool = false) -> void:
	_trail_left = 0.0
	if not reduce:
		if not airborne:
			_add(&"ring", feet, Vector2.ZERO, 0.24, height * 0.14)
		_add(&"flash", feet + Vector2(direction * height * 0.28, -height * 0.46), Vector2.ZERO, 0.12, height * 0.16)
	for i in (0 if airborne else _count(9)):
		_dust(feet + Vector2(-direction * _rng.randf_range(0, 45), -_rng.randf_range(2, 18)),
				Vector2(-direction * _rng.randf_range(60, 240), -_rng.randf_range(10, 90)), 0.4, height)
	for i in _count(10):
		_spark(feet + Vector2(0, -_rng.randf_range(10, height * 0.5)),
				Vector2(-direction * _rng.randf_range(120, 380), -_rng.randf_range(-40, 220)), 0.28)


## Durante o impulso: poeira no rastro e faíscas soltas.
func trail(delta: float, feet: Vector2, direction: int, height: float, airborne: bool = false) -> void:
	_trail_left -= delta
	if _trail_left > 0.0:
		return
	_trail_left = TRAIL_STEP
	for i in (0 if airborne else _count(3)):
		_dust(feet + Vector2(-direction * _rng.randf_range(10, 60), -_rng.randf_range(0, 14)),
				Vector2(-direction * _rng.randf_range(20, 90), -_rng.randf_range(20, 70)), 0.42, height)
	for i in _count(2):
		_spark(feet + Vector2(0, -_rng.randf_range(height * 0.15, height * 0.75)),
				Vector2(-direction * _rng.randf_range(80, 220), _rng.randf_range(-90, 60)), 0.3)


## Saída: poeira para os dois lados e faíscas de energia se espalhando pelo ar.
func stop(feet: Vector2, direction: int, height: float, airborne: bool = false) -> void:
	if not reduce and not airborne:
		_add(&"ring", feet, Vector2.ZERO, 0.32, height * 0.2)
	for i in (0 if airborne else _count(16)):
		var side := 1.0 if i % 2 == 0 else -1.0
		_dust(feet + Vector2(side * _rng.randf_range(0, 30), -_rng.randf_range(0, 14)),
				Vector2(side * _rng.randf_range(50, 210) + direction * 70.0, -_rng.randf_range(15, 130)), 0.6, height)
	for i in _count(36):
		var aim := Vector2.from_angle(_rng.randf_range(-PI, 0.15))
		_spark(feet + Vector2(direction * 20.0, -height * 0.46) + aim * 20.0,
				aim * _rng.randf_range(220, 600) + Vector2(direction * 90.0, 0), _rng.randf_range(0.4, 0.75))


## Pulo duplo (só Versus): um anel de energia sob os pés.
func air_jump(feet: Vector2, height: float) -> void:
	if not reduce:
		_add(&"ring", feet, Vector2.ZERO, 0.3, height * 0.14)
	for i in _count(12):
		_spark(feet, Vector2(_rng.randf_range(-170, 170), _rng.randf_range(60, 260)), _rng.randf_range(0.2, 0.4))


## Cópia desbotada do quadro atual, deixada para trás.
func ghost(texture: Texture2D, center: Vector2, offset: Vector2, size: Vector2, flip: bool) -> void:
	if reduce or (not _ghosts.is_empty() and float(_ghosts.back()["life"]) > GHOST_LIFE - TRAIL_STEP):
		return
	_ghosts.append({"texture": texture, "at": center, "offset": offset, "scale": size, "flip": flip, "life": GHOST_LIFE})


## `origin` é a posição do lutador (este nó anda com ele; os desenhos não).
func advance(delta: float, origin: Vector2) -> void:
	_origin = origin
	for ghost_data in _ghosts:
		ghost_data["life"] = float(ghost_data["life"]) - delta
	for p in _particles:
		p["life"] = float(p["life"]) - delta
		var velocity: Vector2 = p["vel"]
		if p["kind"] == &"spark":
			velocity.y += 520.0 * delta
		velocity *= exp(-(4.5 if p["kind"] == &"dust" else 2.2) * delta)
		p["vel"] = velocity
		p["at"] = (p["at"] as Vector2) + velocity * delta
	_particles = _particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)
	_ghosts = _ghosts.filter(func(g: Dictionary) -> bool: return float(g["life"]) > 0.0)
	queue_redraw()


func particle_count() -> int:
	return _particles.size()


func _count(full: int) -> int:
	return maxi(1, full / (4 if reduce else (2 if light else 1)))


func _dust(at: Vector2, velocity: Vector2, life: float, height: float) -> void:
	_add(&"dust", at, velocity, life * _rng.randf_range(0.7, 1.2), height * _rng.randf_range(0.035, 0.075))


func _spark(at: Vector2, velocity: Vector2, life: float) -> void:
	_add(&"spark", at, velocity, life, _rng.randf_range(6.0, 11.0))


func _add(kind: StringName, at: Vector2, velocity: Vector2, life: float, size: float) -> void:
	_particles.append({"kind": kind, "at": at, "vel": velocity, "life": life, "total": life, "size": size})


func _draw() -> void:
	for g in _ghosts:
		var texture: Texture2D = g["texture"]
		var half := texture.get_size() * 0.5
		var width := texture.get_width() * (-1.0 if g["flip"] else 1.0)
		draw_set_transform((g["at"] as Vector2) - _origin, 0.0, g["scale"])
		draw_texture_rect(texture, Rect2((g["offset"] as Vector2) - half, Vector2(width, texture.get_height())),
				false, Color(_main.lerp(Color.WHITE, 0.35), 0.4 * float(g["life"]) / GHOST_LIFE))
	draw_set_transform(Vector2.ZERO)
	for p in _particles:
		var at := (p["at"] as Vector2) - _origin
		var left := clampf(float(p["life"]) / float(p["total"]), 0.0, 1.0)
		var size: float = p["size"]
		match p["kind"]:
			&"dust":
				var side := size * (1.0 + (1.0 - left) * 1.6)
				var alpha := minf(0.92, 1.3 * left)
				draw_rect(_block(at, side, side * 0.7), Color(DUST.darkened(0.25), alpha))
				draw_rect(_block(at + Vector2(-side * 0.25, -side * 0.3), side * 0.72, side * 0.62), Color(DUST, alpha))
				draw_rect(_block(at + Vector2(side * 0.22, -side * 0.16), side * 0.5, side * 0.45), Color(DUST.lightened(0.3), alpha))
			&"spark":
				var tail: Vector2 = (p["vel"] as Vector2) * 0.035
				draw_line(at - tail, at, Color(_main, left), size * 0.6)
				draw_rect(_block(at, size * (0.5 + left), size * (0.5 + left)), Color(_bright, minf(1.0, left * 1.6)))
			&"ring":
				draw_set_transform(at, 0.0, Vector2(1.0, 0.24))
				draw_arc(Vector2.ZERO, size * (1.0 + (1.0 - left) * 4.0), 0.0, TAU, 32, Color(_bright, 0.8 * left), 9.0 * left + 2.0)
				draw_set_transform(Vector2.ZERO)
			&"flash":
				var r := size * (1.6 - left * 0.6)
				draw_colored_polygon(PackedVector2Array([at + Vector2(-r * 1.6, 0), at + Vector2(0, -r * 0.5),
						at + Vector2(r * 1.6, 0), at + Vector2(0, r * 0.5)]), Color(_main, 0.75 * left))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-r, 0), at + Vector2(0, -r * 0.24),
						at + Vector2(r, 0), at + Vector2(0, r * 0.24)]), Color(_bright, left))


static func _block(center: Vector2, width: float, height: float) -> Rect2:
	return Rect2(center - Vector2(width, height) * 0.5, Vector2(width, height))
