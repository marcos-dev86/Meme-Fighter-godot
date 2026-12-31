extends TestCase
## Agachamento, levantar compartilhado, alturas dos golpes e dash com dano.

const STEP := 1.0 / 60.0
const FEET := 600.0


func _fighter(id: StringName, x: float, facing: int) -> FighterModel:
	var fighter := FighterModel.new(CombatLibrary.fighter(id))
	fighter.place(x, FEET, facing)
	return fighter


func _run(fighter: FighterModel, seconds: float) -> void:
	for i in int(ceil(seconds / STEP)):
		fighter.update(STEP)


func _crouched(id: StringName = &"dogge", x: float = 500.0, facing: int = 1) -> FighterModel:
	var fighter := _fighter(id, x, facing)
	fighter.set_crouch(true)
	_run(fighter, CombatConfig.CROUCH_START_TIME + STEP)
	return fighter


func test_crouch_lowers_the_hurtbox_and_keeps_the_feet() -> void:
	var fighter := _fighter(&"dogge", 500.0, 1)
	var standing := fighter.hurtbox()
	fighter.set_crouch(true)
	_run(fighter, CombatConfig.CROUCH_START_TIME + STEP)
	var low := fighter.hurtbox()
	check_near(low.size.y, standing.size.y * CombatConfig.CROUCH_HEIGHT_RATIO, 0.5, "área menor")
	check_near(low.end.y, standing.end.y, 0.01, "pés no mesmo lugar")
	check_eq(fighter.state, &"crouch", "estado agachado")
	fighter.set_crouch(false)
	check_eq(fighter.state, &"stand_up", "soltar usa o levantar")
	_run(fighter, CombatConfig.STAND_UP_TIME + STEP)
	check_near(fighter.hurtbox().size.y, standing.size.y, 0.01, "área restaurada")
	check_eq(fighter.state, &"idle", "de volta ao parado")


func test_crouch_walk_is_slower_and_keeps_the_posture() -> void:
	var fighter := _crouched()
	var x := fighter.position.x
	fighter.walk(-1, 1.0)
	check_near(x - fighter.position.x, fighter.speed * CombatConfig.CROUCH_SPEED_RATIO, 0.01, "anda devagar para trás")
	check_eq(fighter.state, &"crouch_walk", "caminhada agachada")
	fighter.stop_walking()
	check_eq(fighter.state, &"crouch", "para agachado")


func test_light_attack_while_crouched_is_a_low_kick() -> void:
	var fighter := _crouched()
	check(fighter.start_attack(CombatLibrary.attack(&"flash")), "aceita o golpe")
	check_eq(fighter.attack_id(), &"crouch_kick", "vira chute baixo")
	_run(fighter, 0.6)
	check(fighter.crouch.is_crouched() and fighter.attack == null, "continua agachado")
	var standing := _fighter(&"dogge", 500.0, 1)
	standing.start_attack(CombatLibrary.attack(&"flash"))
	check_eq(standing.attack_id(), &"flash", "em pé nada muda")


func test_strong_ultimate_and_shield_stand_up_first() -> void:
	for action: StringName in [&"strong", &"ultimate", &"shield"]:
		var fighter := _crouched()
		fighter.energy = CombatConfig.MAX_ENERGY
		if action == &"shield":
			fighter.set_shield(true)
		else:
			fighter.start_attack(CombatLibrary.attack(action))
			# Repetir o botão durante o levantar não duplica nada.
			fighter.start_attack(CombatLibrary.attack(action))
		check_eq(fighter.state, &"stand_up", "%s: mesmo levantar" % action)
		check_eq(fighter.crouch.pending, action, "%s: pedido guardado" % action)
		check(fighter.attack == null and not fighter.shielding, "%s: nada antes de ficar em pé" % action)
		_run(fighter, CombatConfig.STAND_UP_TIME + STEP)
		if action == &"shield":
			check(fighter.shielding, "escudo depois de levantar")
		else:
			check_eq(fighter.attack_id(), action, "%s depois de levantar" % action)


func test_hit_during_stand_up_cancels_the_request() -> void:
	var fighter := _crouched()
	fighter.start_attack(CombatLibrary.attack(&"strong"))
	fighter.take_hit(5.0)
	_run(fighter, 1.0)
	check(fighter.attack == null and fighter.crouch.pending == &"", "pedido antigo não executa")


func test_high_passes_over_mid_and_low_still_hit() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for case: Array in [[&"flash", false], [&"strong", true], [&"crouch_kick", true]]:
		var attacker := _fighter(&"dogge", 400.0, 1)
		var defender := _crouched(&"gadigago", 520.0, -1)
		attacker.attack = AttackState.new(CombatLibrary.attack(case[0]))
		attacker.attack.phase = AttackState.ACTIVE
		var result := CombatResolver.resolve(attacker, defender, rng)
		check_eq(result != null, case[1], "%s contra agachado" % case[0])
	var high := _fighter(&"dogge", 400.0, 1)
	high.attack = AttackState.new(CombatLibrary.attack(&"flash"))
	high.attack.phase = AttackState.ACTIVE
	check(CombatResolver.resolve(high, _fighter(&"gadigago", 520.0, -1), rng) != null, "flash acerta quem está em pé")


func test_dash_speed_follows_walk_speed() -> void:
	for id: StringName in CombatLibrary.FIGHTER_IDS:
		var fighter := FighterModel.new(CombatLibrary.fighter(id))
		check_near(fighter.speed / fighter.def.speed, fighter.dash_speed / fighter.def.dash_speed, 0.0001, "%s: mesmo fator" % id)
		check(fighter.dash_speed > fighter.speed * 2.0, "%s: dash bem mais rápido" % id)


func test_dash_deals_small_damage_once() -> void:
	var attacker := _fighter(&"dogge", 400.0, 1)
	var defender := _fighter(&"gadigago", 560.0, -1)
	attacker.start_dash(1)
	var hits := 0
	for i in 30:
		attacker.update(STEP)
		ArenaRules.separate(attacker, defender)
		if CombatResolver.resolve_dash(attacker, defender) != null:
			hits += 1
	check_eq(hits, 1, "um único dano por dash")
	check_near(defender.max_health - defender.health, defender.max_health * CombatConfig.DASH_DAMAGE_RATIO, 0.01, "2% da vida")
	check(defender.hitstun <= 0.0, "não interrompe o alvo")
	defender.invulnerable = 1.0
	attacker.dash_cooldown = 0.0
	attacker.start_dash(1)
	attacker.update(STEP)
	check(CombatResolver.resolve_dash(attacker, defender) == null, "respeita invulnerabilidade")


func test_story_bosses_do_not_crouch() -> void:
	for id in CombatLibrary.STORY_BOSSES:
		var boss := _fighter(id, 300.0, 1)
		boss.set_crouch(true)
		check(boss.crouch.stance == CrouchState.Stance.STAND, "%s fica em pé" % id)


func test_every_fighter_has_the_new_frames() -> void:
	for id: StringName in CombatLibrary.FIGHTER_IDS:
		if CombatLibrary.is_story_boss(id):
			continue
		var frames := FighterSprites.load_for(id).frames
		for pair: Array in [[&"crouch_start", 2], [&"crouch", 2], [&"crouch_walk", 4], [&"crouch_kick", 3], [&"stand_up", 2], [&"dash_end", 1]]:
			check_eq(frames.get_frame_count(pair[0]) if frames.has_animation(pair[0]) else 0, pair[1], "%s: %s" % [id, pair[0]])
		check(frames.get_frame_count(&"dash") >= 6, "%s: dash com mais quadros" % id)
