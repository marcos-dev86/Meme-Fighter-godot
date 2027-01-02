class_name FighterModel
extends FighterCore
## Simulação de um lutador, sem nós: posição, estados, golpes, defesa, energia e vida.
## Porte de Fighter.ts. "x" é a borda esquerda da largura de desenho e "y" é o topo.


func _init(fighter_def: FighterDef, aspect: float = 1.0, hp_mult: float = 1.0, dmg_mult: float = 1.0) -> void:
	def = fighter_def
	idle_aspect = maxf(aspect, 0.05)
	max_health = def.max_health * hp_mult
	health = max_health
	speed = def.speed * CombatConfig.MOVE_SPEED_MULT
	dash_speed = def.dash_speed * CombatConfig.MOVE_SPEED_MULT
	flash_damage = def.flash_damage * dmg_mult
	strong_damage = def.strong_damage * dmg_mult
	ultimate_damage = def.ultimate_damage * dmg_mult
	shield_cost = def.shield_cost
	status.immune = def.status_immunities.duplicate()
	status.duration_mult = def.status_duration_mult
	status_procs = def.status_procs.duplicate(true)
	energy = CombatConfig.MAX_ENERGY if def.no_energy else 0.0


## Vazio (tamanho zero) fora da fase ativa. A faixa vertical depende da altura do golpe.
func hitbox(target: FighterBody = null) -> Rect2:
	if attack == null or attack.phase != AttackState.ACTIVE or attack.def.projectile:
		return Rect2()
	var hurt := hurtbox()
	var x: float = hurt.end.x if facing == 1 else hurt.position.x - attack.def.reach
	var feet_y := position.y + height()
	var top := position.y - attack.def.rise
	var bottom := feet_y
	match attack.def.level:
		&"high":
			var floor_height := height() * CombatConfig.HIGH_HIT_FLOOR
			if target != null:
				floor_height = minf(floor_height, target.height() * CombatConfig.HIGH_HIT_TARGET)
			bottom = feet_y - floor_height
		&"low":
			top = feet_y - height() * CombatConfig.LOW_HIT_HEIGHT
	return Rect2(x, top, attack.def.reach, bottom - top)


func hurt_height_ratio() -> float:
	return crouch.height_ratio()


func attack_id() -> StringName:
	return attack.def.id if attack != null else &""


func attack_damage(id: StringName) -> float:
	match id:
		&"flash", &"crouch_kick":
			return flash_damage
		&"strong":
			return strong_damage
		&"ultimate":
			return ultimate_damage
	return 0.0


func can_act() -> bool:
	return (not is_ko and not shielding and not charging and hitstun <= 0.0 and attack == null
		and dash_time <= 0.0 and not crouch.is_rising() and not status.has(&"stun"))


func can_dash() -> bool:
	return can_act() and (grounded or air.can_dash()) and dash_cooldown <= 0.0 and not status.has(&"freeze")


func walk(direction: int, frame_scale: float) -> void:
	if not can_act() or direction == 0:
		return
	var slow: float = CombatConfig.FREEZE_SPEED if status.has(&"freeze") else 1.0
	var low := crouch.is_crouched()
	if low:
		slow *= CombatConfig.CROUCH_SPEED_RATIO
	position.x += float(direction) * speed * slow * frame_scale
	facing = 1 if direction > 0 else -1
	set_state(&"crouch_walk" if low else &"walk")


func stop_walking() -> void:
	if can_act() and state == &"walk":
		set_state(&"idle")
	elif can_act() and state == &"crouch_walk":
		set_state(&"crouch")


## Botão "para baixo" segurado. Soltar pede o mesmo levantar das demais ações.
func set_crouch(held: bool) -> void:
	if is_ko:
		return
	if held and can_crouch() and crouch.stance == CrouchState.Stance.STAND and grounded and can_act():
		crouch.lower()
		set_state(&"crouch")
	elif not held and crouch.is_crouched() and attack == null:
		request_stand(CrouchState.IDLE)


func can_crouch() -> bool:
	return not CombatLibrary.is_story_boss(def.id)


## Entrada única para levantar e depois agir. Devolve false se o lutador já está em pé.
func request_stand(action: StringName) -> bool:
	if not crouch.rise(action):
		return false
	set_state(&"stand_up")
	return true


## Pode pedir uma ação que exige ficar em pé (mesmo no meio do levantar).
func _can_queue() -> bool:
	return (crouch.stance != CrouchState.Stance.STAND and attack == null and not is_ko
		and hitstun <= 0.0 and not status.has(&"stun"))


func _finish_stand(action: StringName) -> void:
	set_state(&"idle")
	match action:
		&"strong", &"ultimate":
			start_attack(CombatLibrary.attack(action))
		&"jump":
			jump()
		&"dash_left":
			start_dash(-1)
		&"dash_right":
			start_dash(1)
		&"shield":
			set_shield(shield_wanted)
		&"charge":
			set_charge(charge_wanted)


func jump() -> bool:
	if _can_queue():
		return request_stand(&"jump")
	if not grounded:
		return _air_jump()
	if not can_act():
		return false
	velocity_y = -CombatConfig.JUMP_POWER
	grounded = false
	return true


## Segundo pulo no ar (só Versus).
func _air_jump() -> bool:
	if not air.can_jump() or not can_act():
		return false
	air.jump_used = true
	velocity_y = -CombatConfig.JUMP_POWER * CombatConfig.AIR_JUMP_RATIO
	return true


func start_dash(direction: int) -> bool:
	if _can_queue():
		if dash_cooldown > 0.0 or status.has(&"freeze"):
			return false
		return request_stand(&"dash_right" if direction >= 0 else &"dash_left")
	if not can_dash():
		return false
	if not grounded:
		air.dash_used = true
		velocity_y = 0.0
	dash_hit = false
	dash_time = CombatConfig.DASH_DURATION
	dash_cooldown = CombatConfig.DASH_COOLDOWN * perks.dash_cooldown_mult
	dash_direction = 1 if direction >= 0 else -1
	set_state(&"dash")
	return true


func start_attack(attack_def: AttackDef) -> bool:
	if _can_queue():
		# Golpe rápido agachado vira chute baixo, sem levantar.
		if attack_def.id == &"flash":
			if not (crouch.is_crouched() and can_act()):
				return false
			attack_def = CombatLibrary.attack(&"crouch_kick")
		elif attack_def.id != &"crouch_kick":
			if attack_def.id == &"ultimate" and not def.no_energy and not is_energy_full():
				return false
			return request_stand(attack_def.id)
	if not can_act():
		return false
	if attack_def.id == &"ultimate" and not def.no_energy:
		if not is_energy_full():
			return false
		energy = 0.0
	attack = AttackState.new(attack_def)
	# O SUPER usa o estado "dash" no original; aqui ele tem nome próprio para a animação.
	set_state(attack_def.id)
	return true


func set_shield(held: bool) -> void:
	shield_wanted = held
	if held and not shielding and _can_queue():
		request_stand(&"shield")
	elif held and not shielding and can_act():
		shielding = true
		set_state(&"shield")
	elif not held and shielding:
		shielding = false
		if not is_ko and hitstun <= 0.0:
			set_state(&"idle")


func set_charge(held: bool) -> void:
	charge_wanted = held
	if held and not charging and _can_queue() and not def.no_energy:
		request_stand(&"charge")
	elif held and not charging and can_act() and not def.no_energy:
		charging = true
		set_state(&"charge")
	elif not held and charging:
		charging = false
		if not is_ko and hitstun <= 0.0:
			set_state(&"idle")


## Volta ao começo de um round. Bônus de itens usados continuam (como no protótipo).
func reset_for_round(spawn_x: float, feet_y: float, look: int) -> void:
	if phase == 2:
		PhaseTwo.revert(self)
	health = max_health
	energy = CombatConfig.MAX_ENERGY if def.no_energy else perks.start_energy
	is_ko = false
	shielding = false
	charging = false
	attack = null
	status.clear()
	hitstun = 0.0
	invulnerable = 0.0
	dash_time = 0.0
	dash_cooldown = 0.0
	dash_recover = 0.0
	dash_contact = false
	crouch.reset()
	air.land()
	hit_flash = 0.0
	react_time = 0.0
	react_power = 0.0
	place(spawn_x, feet_y, look)
	set_state(&"idle")
	state_time = 0.0


func update(delta: float) -> void:
	var frame_scale := delta * 60.0
	state_time += delta
	if charging:
		gain_energy(CombatConfig.CHARGE_PER_SECOND * perks.energy_gain_mult * delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	tick_visuals(delta)
	_tick_status(delta)
	if hitstun > 0.0:
		hitstun = maxf(0.0, hitstun - delta)
		if hitstun <= 0.0 and not is_ko and not shielding:
			set_state(&"idle")
	# Dash aéreo (só Versus): voa reto, sem gravidade, enquanto dura.
	if dash_time > 0.0 and not grounded:
		velocity_y = 0.0
	else:
		_apply_gravity(frame_scale)
	if grounded:
		air.land()
	dash_contact = false
	dash_recover = maxf(0.0, dash_recover - delta)
	if is_ko:
		return
	var ready := crouch.tick(delta)
	if ready != &"":
		_finish_stand(ready)
	if dash_time > 0.0:
		dash_contact = true
		position.x += float(dash_direction) * dash_speed * frame_scale
		dash_time -= delta
		if dash_time <= 0.0001:
			dash_time = 0.0
			if hitstun <= 0.0 and not shielding and attack == null:
				set_state(&"idle")
				dash_recover = CombatConfig.DASH_RECOVERY_VISUAL
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if attack != null and attack.advance(delta):
		attack = null
		set_state(&"crouch" if crouch.is_crouched() else &"idle")
