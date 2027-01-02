extends TestCase
## Escudo: folha do GIF, fases do efeito, impacto só em bloqueio e ordem com o levantar.

const STEP := 1.0 / 60.0
const BODY := Vector2(150, 220)


func _run(fx: ShieldFx, seconds: float, on: bool) -> void:
	for i in int(ceil(seconds / STEP)):
		fx.advance(STEP, on, true, BODY, 1)


func test_sheet_keeps_every_gif_frame() -> void:
	var size := ShieldFx.SHEET.get_size()
	check_eq(size, Vector2(1280, 128), "10 quadros de 128 px")


func test_forms_stays_and_breaks() -> void:
	var fx := ShieldFx.new()
	check_eq(fx.phase, ShieldFx.Phase.OFF, "começa desligado")
	fx.advance(STEP, true, true, BODY, 1)
	check_eq(fx.phase, ShieldFx.Phase.FORMING, "forma")
	_run(fx, ShieldFx.FORM_TIME, true)
	check_eq(fx.phase, ShieldFx.Phase.ACTIVE, "fica ativo")
	fx.advance(STEP, false, true, BODY, 1)
	check_eq(fx.phase, ShieldFx.Phase.BREAKING, "dissipa")
	_run(fx, ShieldFx.BREAK_TIME, false)
	check_eq(fx.phase, ShieldFx.Phase.OFF, "desliga")
	fx.free()


func test_impact_fades_by_itself() -> void:
	var fx := ShieldFx.new()
	_run(fx, 0.3, true)
	fx.impact(Vector2(90, -120))
	check(fx.impact_left > 0.0, "reage ao bloqueio")
	_run(fx, ShieldFx.IMPACT_TIME + STEP, true)
	check_near(fx.impact_left, 0.0, 0.001, "não repete sem novo contato")
	fx.free()


func test_crouched_shield_appears_only_after_standing() -> void:
	var fighter := FighterModel.new(CombatLibrary.fighter(&"dogge"))
	fighter.place(400.0, 600.0, 1)
	fighter.energy = CombatConfig.MAX_ENERGY
	var view := FighterView.new()
	view.setup(fighter)
	fighter.set_crouch(true)
	for i in 8:
		fighter.update(STEP)
		view.sync(STEP, STEP)
	fighter.set_shield(true)
	fighter.update(STEP)
	view.sync(STEP, STEP)
	check_eq(view.shield_phase(), ShieldFx.Phase.OFF, "ainda levantando")
	for i in 10:
		fighter.update(STEP)
		view.sync(STEP, STEP)
	check(view.shield_phase() != ShieldFx.Phase.OFF, "aparece em pé")
	check(fighter.would_block(), "defesa vale")
	view.free()


func test_dash_effects_burst_and_fade() -> void:
	var fighter := FighterModel.new(CombatLibrary.fighter(&"dogge"))
	fighter.place(400.0, 600.0, 1)
	var view := FighterView.new()
	view.setup(fighter)
	check_eq(view.dash_particle_count(), 0, "sem efeito parado")
	fighter.start_dash(1)
	view.sync(STEP, STEP)
	var at_start := view.dash_particle_count()
	check(at_start > 0, "estouro no arranque")
	for i in 14:
		fighter.update(STEP)
		view.sync(STEP, STEP)
	check(view.dash_particle_count() > at_start, "espalha na saída")
	for i in 90:
		fighter.update(STEP)
		view.sync(STEP, STEP)
	check_eq(view.dash_particle_count(), 0, "some sozinho")
	view.free()
