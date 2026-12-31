class_name CombatResolver
extends RefCounted
## Colisão entre hitbox e hurtbox e aplicação do golpe (checkHit do protótipo).
## Usa Rect2 para resolver no mesmo passo em que o golpe fica ativo.


## Devolve null quando não houve contato. Cada golpe acerta no máximo uma vez.
static func resolve(attacker: FighterModel, defender: FighterModel, rng: RandomNumberGenerator) -> HitResult:
	if attacker.attack == null or attacker.attack.has_hit or not _touches(attacker.hitbox(defender), defender):
		return null
	attacker.attack.has_hit = true
	return _land(attacker, defender, attacker.attack.def, attacker.hitbox(defender), attacker.facing, rng)


## Encostão do dash: no máximo um por dash, pequeno e sem contar como golpe de combo.
static func resolve_dash(attacker: FighterModel, defender: FighterModel) -> HitResult:
	if not attacker.dash_contact or attacker.dash_hit or attacker.is_ko or defender.is_ko or defender.invulnerable > 0.0:
		return null
	var box := attacker.hurtbox()
	if attacker.dash_direction > 0:
		box.size.x += CombatConfig.DASH_CONTACT_REACH
	else:
		box = box.grow_side(SIDE_LEFT, CombatConfig.DASH_CONTACT_REACH)
	if not box.intersects(defender.hurtbox()):
		return null
	attacker.dash_hit = true
	var result := HitResult.new()
	result.attack_id = &"dash"
	result.blocked = defender.would_block()
	result.kind = &"block" if result.blocked else &"normal"
	result.direction = attacker.dash_direction
	result.defender_max_health = defender.max_health
	var hurt := defender.hurtbox()
	result.point = Vector2(hurt.get_center().x - attacker.dash_direction * hurt.size.x * 0.4, hurt.get_center().y)
	result.number_point = Vector2(hurt.get_center().x, maxf(110.0, hurt.position.y - 8.0))
	result.dealt = defender.take_chip(defender.max_health * CombatConfig.DASH_DAMAGE_RATIO)
	result.dodged = defender.perks.dodged
	if not result.dodged:
		defender.react(0.3, result.direction)
	return result


## Mesmo golpe, mas vindo de um projétil que já saiu da mão.
static func resolve_shot(shot: Projectile, attacker: FighterModel, defender: FighterModel, rng: RandomNumberGenerator) -> HitResult:
	if shot.has_hit or not _touches(shot.hitbox(), defender):
		return null
	shot.has_hit = true
	return _land(attacker, defender, shot.def, shot.hitbox(), shot.direction, rng)


static func _touches(box: Rect2, defender: FighterModel) -> bool:
	return (not defender.is_ko and box.size != Vector2.ZERO and box.intersects(defender.hurtbox())
		and defender.invulnerable <= 0.0)


static func _land(attacker: FighterModel, defender: FighterModel, def: AttackDef, box: Rect2, direction: int, rng: RandomNumberGenerator) -> HitResult:
	var hurt := defender.hurtbox()
	var base := attacker.attack_damage(def.id) * attacker.damage_dealt_mult
	if def.id == &"ultimate":
		base *= defender.perks.ult_taken_mult
	var chance := CombatConfig.CRIT_CHANCE + attacker.perks.crit_bonus
	var rolled: Dictionary = DamageRoll.roll(base, def.damage_spread, chance, CombatConfig.CRIT_MULT, rng)

	var result := HitResult.new()
	result.attack_id = def.id
	result.blocked = defender.would_block()
	result.direction = direction
	result.defender_max_health = defender.max_health
	result.point = Vector2(box.get_center().x, box.get_center().y if def.level == &"low" else hurt.get_center().y - 40.0)
	result.number_point = Vector2(hurt.get_center().x, maxf(110.0, hurt.position.y - 8.0))
	result.kind = _kind_of(result.blocked, def.id, bool(rolled["crit"]))

	attacker.gain_energy(def.energy_gain * attacker.perks.energy_gain_mult)
	result.dealt = defender.take_hit(float(rolled["damage"]))
	if defender.perks.dodged:
		result.dodged = true
		return result
	if not attacker.is_ko:
		attacker.health = minf(attacker.max_health, attacker.health + result.dealt * attacker.perks.lifesteal)
	defender.react(HitTuning.react_power(result.kind), direction)
	if not result.blocked and not defender.is_ko:
		_roll_status(attacker, defender, def.id, result, rng)
	return result


static func _kind_of(blocked: bool, attack_id: StringName, crit: bool) -> StringName:
	if blocked:
		return &"block"
	if attack_id == &"ultimate":
		return &"ult"
	if crit:
		return &"crit"
	return &"strong" if attack_id == &"strong" else &"normal"


static func _roll_status(attacker: FighterModel, defender: FighterModel, attack_id: StringName, result: HitResult, rng: RandomNumberGenerator) -> void:
	for proc in attacker.status_procs:
		var on: Array = proc["on"]
		# O chute baixo é a variação agachada do golpe rápido: herda os efeitos dele.
		if not on.has(&"flash" if attack_id == &"crouch_kick" else attack_id):
			continue
		if rng.randf() >= minf(1.0, float(proc["chance"]) * attacker.status_chance_mult):
			continue
		var kind: StringName = proc["kind"]
		if defender.apply_status(kind, float(proc["time"])):
			if kind == &"burn":
				defender.status.burn_mult = maxf(1.0, attacker.perks.burn_dot_mult)
			result.applied_status.append(kind)
