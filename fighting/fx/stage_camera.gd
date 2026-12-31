class_name StageCamera
extends RefCounted
## Segue os dois lutadores: centro entre eles, zoom pela distância e leve subida nos pulos.
## Não move nós: devolve a transformação mundo -> tela (1280x720), com a base da tela presa no chão.

var config: StageCameraConfig
var zoom := 1.0
var focus_x := CombatConfig.ARENA_SIZE.x * 0.5
var rise := 0.0
var _target_zoom := 1.0


func _init(settings: StageCameraConfig = null) -> void:
	config = settings if settings != null else StageCameraConfig.new()


## Zoom desejado só pela distância entre os centros.
func zoom_for_distance(distance: float) -> float:
	if distance <= config.reference_distance:
		return remap(clampf(distance, config.near_distance, config.reference_distance),
				config.near_distance, config.reference_distance, config.zoom_max, 1.0)
	return remap(clampf(distance, config.reference_distance, config.far_distance),
			config.reference_distance, config.far_distance, 1.0, config.zoom_min)


## Enquadra sem suavização (início da luta).
func snap(first: Rect2, second: Rect2, feet_y: float) -> void:
	_target_zoom = _wanted_zoom(first, second)
	zoom = _target_zoom
	focus_x = _clamp_focus((minf(first.position.x, second.position.x) + maxf(first.end.x, second.end.x)) * 0.5)
	rise = _wanted_rise(first, second, feet_y)


## `first` e `second` são os corpos em pé (posição e tamanho no mundo).
func step(delta: float, first: Rect2, second: Rect2, feet_y: float) -> void:
	var wanted := _wanted_zoom(first, second)
	if absf(wanted - _target_zoom) > config.zoom_dead_zone or wanted <= config.zoom_min or wanted >= config.zoom_max:
		_target_zoom = wanted
	zoom = lerpf(zoom, _target_zoom, _weight(config.zoom_speed, delta))
	var left := minf(first.position.x, second.position.x)
	var right := maxf(first.end.x, second.end.x)
	# Os dois sempre visíveis: o zoom para fora não espera a suavização.
	zoom = clampf(minf(zoom, CombatConfig.ARENA_SIZE.x / maxf(1.0, right - left + 16.0)), config.zoom_min, config.zoom_max)
	focus_x = lerpf(focus_x, (left + right) * 0.5, _weight(config.follow_speed, delta))
	var half := CombatConfig.ARENA_SIZE.x * 0.5 / zoom
	if right - left <= half * 2.0:
		focus_x = clampf(focus_x, right - half, left + half)
	focus_x = _clamp_focus(focus_x)
	rise = lerpf(rise, _wanted_rise(first, second, feet_y), _weight(config.rise_speed, delta))


func transform() -> Transform2D:
	var screen := CombatConfig.ARENA_SIZE
	var origin := Vector2(screen.x * 0.5 - focus_x * zoom, screen.y - (screen.y - rise) * zoom)
	return Transform2D(Vector2(zoom, 0.0), Vector2(0.0, zoom), origin)


## Retângulo do mundo que aparece na tela.
func visible_rect() -> Rect2:
	return transform().affine_inverse() * Rect2(Vector2.ZERO, CombatConfig.ARENA_SIZE)


func _wanted_zoom(first: Rect2, second: Rect2) -> float:
	var distance := absf(first.get_center().x - second.get_center().x)
	var extent := maxf(first.end.x, second.end.x) - minf(first.position.x, second.position.x) + config.side_margin * 2.0
	return clampf(minf(zoom_for_distance(distance), CombatConfig.ARENA_SIZE.x / extent), config.zoom_min, config.zoom_max)


func _wanted_rise(first: Rect2, second: Rect2, feet_y: float) -> float:
	var head := minf(first.position.y, second.position.y)
	var view_top := CombatConfig.ARENA_SIZE.y * (1.0 - 1.0 / zoom)
	var limit := minf(config.max_rise, CombatConfig.ARENA_SIZE.y - feet_y - config.floor_margin)
	return clampf(view_top + config.head_margin - head, 0.0, maxf(0.0, limit))


func _clamp_focus(value: float) -> float:
	var half := CombatConfig.ARENA_SIZE.x * 0.5 / zoom
	return clampf(value, CombatConfig.STAGE_LEFT + half, CombatConfig.STAGE_RIGHT - half)


static func _weight(speed: float, delta: float) -> float:
	return 1.0 - exp(-speed * delta)
