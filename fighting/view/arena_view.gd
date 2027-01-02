class_name ArenaView
extends Node2D
## Cenário largo (2560x720, de STAGE_LEFT a STAGE_RIGHT) em camadas de Parallax, com vida de fundo.
## Parallax2D depende de Camera2D; aqui a câmera é a transformação do mundo, então cada camada
## se desloca em função do foco: fator 0 fica preso à tela, 1 anda com o chão, acima de 1 passa na frente.

const LAYER_DIR := "res://assets/stage-layers/stage%d/%s.png"
const SIZE := Vector2(2560, 720)
const CENTER_X := 640.0
const CLOUD_DRIFT := 9.0

var light := false
var reduce := false
## Primeiro plano: a tela de batalha o coloca na frente dos lutadores.
var foreground := Node2D.new()

var _layers: Array[Dictionary] = []
var _ambience: Array[StageAmbience] = []
var _time := 0.0
var _excitement := 0.0
var _focus_x := CENTER_X


func setup(stage: int) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foreground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sky := _load(stage, "sky")
	if sky == null:
		sky = _load(1, "sky")
		stage = 1
	_add_fill(sky, 0, Rect2(-1400, -600, 4100, 602))
	# Extensão do chão, para a câmera da abertura poder descer um pouco.
	var floor_texture := _load(stage, "ground")
	_add_fill(floor_texture if floor_texture != null else sky, 179, Rect2(-1400, 718, 4100, 300))
	_add_texture(sky, 0.05)
	_add_texture(_load(stage, "clouds"), 0.12, CLOUD_DRIFT)
	_add_ambience(stage, &"sky", 0.18)
	_add_texture(_load(stage, "float"), 0.22, 0.0, 6.0)
	_add_texture(_load(stage, "far"), 0.32)
	_add_ambience(stage, &"far", 0.32)
	_add_texture(_load(stage, "mid"), 0.62)
	_add_ambience(stage, &"mid", 0.62)
	_add_texture(_load(stage, "ground"), 1.0)
	_add_ambience(stage, &"crowd", 1.0)
	_add_ambience(stage, &"weather", 1.1, foreground)
	var front := _load(stage, "front")
	if front != null:
		_add_texture(front, 1.3, 0.0, 0.0, foreground)
	follow(CENTER_X, 0.0)


## Chamado a cada quadro da luta (parado na pausa, porque a tela não chama).
func follow(focus_x: float, delta: float) -> void:
	_focus_x = focus_x
	_time += delta
	_excitement = maxf(0.0, _excitement - delta * 1.6)
	for layer in _layers:
		var node: Node2D = layer["node"]
		var x := (focus_x - CENTER_X) * (1.0 - float(layer["factor"]))
		var drift := float(layer["drift"])
		if drift != 0.0:
			x += fposmod(_time * drift, SIZE.x)
		var bob := float(layer["bob"])
		node.position = Vector2(x, sin(_time * 1.3) * bob if bob > 0.0 else 0.0)
	for ambience in _ambience:
		ambience.position.x = (focus_x - CENTER_X) * (1.0 - ambience.factor)
		ambience.advance(_time, delta, _excitement)


## A torcida pula quando um golpe entra.
func cheer() -> void:
	_excitement = 1.0


func layer_count() -> int:
	return _layers.size()


func layer_offset(factor: float) -> float:
	for layer in _layers:
		if is_equal_approx(layer["factor"], factor):
			return (layer["node"] as Node2D).position.x
	return 0.0


func _load(stage: int, part: String) -> Texture2D:
	var path := LAYER_DIR % [stage, part]
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## Cor lisa além da imagem (a da linha `row` dela), para zoom e tremor nunca mostrarem vazio.
func _add_fill(texture: Texture2D, row: int, area: Rect2) -> void:
	var color := Color(0.03, 0.05, 0.1)
	if texture != null:
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		color = image.get_pixel(1, mini(row, image.get_height() - 1))
	var fill := Polygon2D.new()
	fill.polygon = PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end,
			Vector2(area.position.x, area.end.y)])
	fill.color = color
	add_child(fill)


func _add_texture(texture: Texture2D, factor: float, drift: float = 0.0, bob: float = 0.0, parent: Node2D = null) -> void:
	if texture == null:
		return
	var node := Node2D.new()
	# Camadas que derivam ou passam na frente são repetidas para os lados.
	var copies := [-1, 0, 1] if drift != 0.0 or factor > 1.0 else [0]
	node.draw.connect(func() -> void:
		for k: int in copies:
			node.draw_texture_rect(texture, Rect2(Vector2(CombatConfig.STAGE_LEFT + k * SIZE.x, 0.0), SIZE), false))
	(parent if parent != null else self).add_child(node)
	_layers.append({"node": node, "factor": factor, "drift": drift, "bob": bob})


func _add_ambience(stage: int, depth: StringName, factor: float, parent: Node2D = null) -> void:
	var ambience := StageAmbience.new()
	ambience.factor = factor
	if not ambience.setup(stage, depth, light, reduce):
		ambience.free()
		return
	(parent if parent != null else self).add_child(ambience)
	_ambience.append(ambience)
