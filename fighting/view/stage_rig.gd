class_name StageRig
extends RefCounted
## Junta cenário e câmera da luta, para a tela de batalha só montar e atualizar.

const CAMERA_CONFIG := "res://data/stages/stage_camera.tres"

var arena := ArenaView.new()
var camera: StageCamera
var _feet_y := 600.0


func setup(stage: int, reduce: bool, light: bool) -> void:
	arena.light = light
	arena.reduce = reduce
	arena.setup(stage)
	camera = StageCamera.new(load(CAMERA_CONFIG) as StageCameraConfig)
	_feet_y = CombatConfig.feet_y(stage)


func bind(sim: BattleSim) -> void:
	sim.hit_landed.connect(func(_result: HitResult) -> void: arena.cheer())
	camera.snap(_body(sim.fighters[0]), _body(sim.fighters[1]), _feet_y)


## Enquadra, soma os efeitos de golpe/nocaute por cima e move as camadas.
func apply(sim: BattleSim, director: CameraDirector, world: Node2D, real_delta: float) -> void:
	camera.step(real_delta, _body(sim.fighters[0]), _body(sim.fighters[1]), _feet_y)
	director.base = camera.transform()
	world.transform = director.world_transform()
	arena.follow(camera.focus_x, real_delta)


static func _body(fighter: FighterModel) -> Rect2:
	return Rect2(fighter.position, Vector2(fighter.def.draw_width, fighter.height()))
