extends TestCase
## Pulo duplo e dash aéreo: valem no Versus e em mais nenhum modo.

const STEP := 1.0 / 60.0


func _sim(setup: BattleSetup) -> BattleSim:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var sim := BattleSim.new(setup, Vector2.ONE, rng)
	sim.start()
	return sim


func _airborne(enabled: bool) -> FighterModel:
	var fighter := FighterModel.new(CombatLibrary.fighter(&"dogge"))
	fighter.air.enabled = enabled
	fighter.place(400.0, 600.0, 1)
	fighter.jump()
	for i in 14:
		fighter.update(STEP)
	return fighter


func test_only_versus_turns_air_moves_on() -> void:
	var versus := BattleSetup.new()
	check(versus.is_versus(), "luta livre é Versus")
	check(_sim(versus).fighters[0].air.enabled and _sim(versus).fighters[1].air.enabled, "os dois lados")
	for kind: StringName in [BattleSetup.QUEST, BattleSetup.TOWER]:
		var other := BattleSetup.new()
		other.kind = kind
		check(not other.is_versus() and not _sim(other).fighters[0].air.enabled, "%s não tem" % kind)
	var training := BattleSetup.new()
	training.training = true
	check(not _sim(training).fighters[0].air.enabled, "treino não tem")


func test_double_jump_once_per_flight() -> void:
	var fighter := _airborne(true)
	var falling := fighter.velocity_y
	check(fighter.jump(), "segundo pulo")
	check(fighter.velocity_y < falling, "ganha impulso")
	check(not fighter.jump(), "sem terceiro")
	for i in 120:
		fighter.update(STEP)
	check(fighter.grounded and fighter.jump(), "volta depois de pousar")
	check(fighter.air.can_jump(), "e o segundo também")


func test_air_dash_flies_level_once() -> void:
	var fighter := _airborne(true)
	var height := fighter.position.y
	var x := fighter.position.x
	check(fighter.start_dash(1), "dash no ar")
	for i in 6:
		fighter.update(STEP)
	check_near(fighter.position.y, height, 0.01, "voa reto")
	check(fighter.position.x > x + 80.0, "avança")
	for i in 20:
		fighter.update(STEP)
	check(fighter.position.y > height, "depois cai")
	fighter.dash_cooldown = 0.0
	check(not fighter.start_dash(1), "um por voo")


func test_other_modes_keep_the_old_movement() -> void:
	var fighter := _airborne(false)
	var speed := fighter.velocity_y
	check(not fighter.jump() and fighter.velocity_y == speed, "sem pulo duplo")
	check(not fighter.start_dash(1), "sem dash aéreo")
