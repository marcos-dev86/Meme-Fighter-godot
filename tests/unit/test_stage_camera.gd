extends TestCase
## Câmera de luta, limites do cenário e camadas de Parallax.

const FEET := 600.0


func _body(x: float, y: float = 370.0, width: float = 150.0) -> Rect2:
	return Rect2(x, y, width, FEET - y)


func _settle(camera: StageCamera, first: Rect2, second: Rect2) -> void:
	for i in 240:
		camera.step(1.0 / 60.0, first, second, FEET)


func test_zoom_follows_distance() -> void:
	var camera := StageCamera.new()
	_settle(camera, _body(565), _body(765))
	check_near(camera.zoom, camera.config.zoom_max, 0.02, "perto aproxima")
	_settle(camera, _body(215), _body(915))
	check_near(camera.zoom, 1.0, 0.02, "distância inicial é o enquadramento padrão")
	_settle(camera, _body(0), _body(1150))
	check_near(camera.zoom, camera.config.zoom_min, 0.02, "longe afasta")


func test_both_fighters_stay_visible_everywhere() -> void:
	var camera := StageCamera.new()
	var cases := [
		[CombatConfig.BOUND_LEFT, CombatConfig.BOUND_LEFT + 200.0],
		[CombatConfig.BOUND_RIGHT - 400.0, CombatConfig.BOUND_RIGHT - 150.0],
		[CombatConfig.BOUND_LEFT, CombatConfig.BOUND_LEFT + 1150.0],
		[450.0, 1600.0 - 150.0],
	]
	for case: Array in cases:
		var first := _body(case[0])
		var second := _body(case[1])
		_settle(camera, first, second)
		var seen := camera.visible_rect()
		check(seen.position.x <= first.position.x and seen.end.x >= second.end.x, "os dois visíveis em %s" % [case])
		check(seen.position.x >= CombatConfig.STAGE_LEFT - 0.5 and seen.end.x <= CombatConfig.STAGE_RIGHT + 0.5, "sem sair do cenário")


func test_floor_stays_anchored_and_jump_raises_a_little() -> void:
	var camera := StageCamera.new()
	_settle(camera, _body(200), _body(900))
	check_near(camera.visible_rect().end.y, 720.0, 0.5, "base presa no chão")
	_settle(camera, _body(600, 90.0), _body(700))
	var seen := camera.visible_rect()
	check(camera.rise > 0.0 and camera.rise <= camera.config.max_rise, "sobe pouco no pulo")
	check(seen.position.y <= 90.0, "cabeça de quem pula aparece")
	check(seen.end.y >= FEET + 20.0, "os pés no chão continuam visíveis")


func test_still_fighters_do_not_oscillate() -> void:
	var camera := StageCamera.new()
	_settle(camera, _body(300), _body(800))
	var zoom := camera.zoom
	var focus := camera.focus_x
	for i in 120:
		# Tremida de 2 px, como o balanço da pose parada.
		camera.step(1.0 / 60.0, _body(300.0 + float(i % 2) * 2.0), _body(800), FEET)
	check_near(camera.zoom, zoom, 0.003, "zoom estável")
	check_near(camera.focus_x, focus, 2.0, "foco estável")


func test_fighters_cannot_leave_each_others_screen() -> void:
	var first := FighterModel.new(CombatLibrary.fighter(&"dogge"))
	var second := FighterModel.new(CombatLibrary.fighter(&"gadigago"))
	first.place(0.0, FEET, 1)
	second.place(1100.0, FEET, -1)
	var before := Vector2(first.position.x, second.position.x)
	first.position.x -= 300.0
	ArenaRules.leash(first, second, before)
	check(absf(second.position.x - first.position.x) <= CombatConfig.MAX_SEPARATION + first.def.draw_width, "distância limitada")
	check_near(second.position.x, 1100.0, 0.01, "quem ficou parado não é arrastado")


func test_every_stage_has_wide_layers() -> void:
	for stage in range(1, 14):
		var sky := "res://assets/stage-layers/stage%d/sky.png" % stage
		check(ResourceLoader.exists(sky), "cenário %d tem camadas" % stage)
		var texture := load(sky) as Texture2D
		check_eq(texture.get_size(), Vector2(640, 180), "largura 4x no cenário %d" % stage)


func test_parallax_layers_move_at_different_speeds() -> void:
	var arena := ArenaView.new()
	arena.setup(1)
	arena.follow(1000.0, 0.016)
	check_near(arena.layer_offset(1.0), 0.0, 0.01, "chão anda com o mundo")
	check(arena.layer_offset(0.32) > arena.layer_offset(0.62), "fundo distante se desloca menos na tela")
	arena.foreground.free()
	arena.free()
