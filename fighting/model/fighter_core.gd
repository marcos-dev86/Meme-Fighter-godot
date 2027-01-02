class_name FighterCore
extends FighterBody
## Dados do lutador e o que acontece quando ele apanha. Os comandos ficam em FighterModel.

signal damaged(amount: float, blocked: bool)
signal knocked_out
signal ability_used(ability: StringName)

var state: StringName = &"idle"
var state_time := 0.0

var health := 100.0
var max_health := 100.0
var energy := 0.0
var rounds_won := 0
var is_ko := false

var speed := 4.0
var dash_speed := 16.0
var flash_damage := 10.0
var strong_damage := 15.0
var ultimate_damage := 30.0
var shield_cost := CombatConfig.SHIELD_COST
var damage_dealt_mult := 1.0
var damage_taken_mult := 1.0
var status_chance_mult := 1.0
var status_procs: Array[Dictionary] = []
var status := FighterStatus.new()

var shielding := false
var charging := false
var attack: AttackState = null
var hitstun := 0.0
var invulnerable := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var dash_direction := 1
var phase := 1
var base_procs: Array[Dictionary] = []
var perks := FighterPerks.new()
var crouch := CrouchState.new()
## Pulo duplo e dash aéreo: só o Versus liga (ver air_moves.gd).
var air := AirMoves.new()
## Botões segurados que só valem quando o lutador terminar de levantar.
var shield_wanted := false
var charge_wanted := false
var dash_hit := false
## Verdadeiro no passo em que o dash moveu o corpo (só então ele encosta com dano).
var dash_contact := false
var dash_recover := 0.0


func is_energy_full() -> bool:
	return energy >= CombatConfig.MAX_ENERGY


func set_state(next: StringName) -> void:
	if state != next:
		state = next
		state_time = 0.0


func gain_energy(amount: float) -> void:
	if not def.no_energy:
		energy = minf(CombatConfig.MAX_ENERGY, energy + amount)


func would_block() -> bool:
	return shielding and energy >= shield_cost


## Aplica um golpe. Devolve o dano que realmente saiu da vida.
func take_hit(damage: float) -> float:
	perks.dodged = false
	if is_ko or invulnerable > 0.0:
		return 0.0
	var blocked := would_block()
	if not blocked and perks.roll_dodge():
		ability_used.emit(perks.ability)
		return 0.0
	var amount := damage
	hit_flash = CombatConfig.HIT_FLASH_TIME
	hit_flash_power = 0.45 if blocked else 1.0
	if blocked:
		amount = damage * (1.0 - CombatConfig.SHIELD_REDUCTION)
		energy -= shield_cost
		hitstun = CombatConfig.BLOCK_HITSTUN
		health = minf(max_health, health + max_health * perks.block_heal)
		gain_energy(perks.block_energy)
	else:
		attack = null
		dash_time = 0.0
		charging = false
		shielding = false
		hitstun = CombatConfig.HITSTUN_BASE + damage * CombatConfig.HITSTUN_PER_DAMAGE
		crouch.reset()
		set_state(&"hurt")
	var before := health
	health = maxf(0.0, health - amount * damage_taken_mult)
	var dealt := before - health
	damaged.emit(dealt, blocked)
	_check_knockout()
	return dealt


## Encostão do dash: tira pouca vida e não interrompe o que o alvo está fazendo.
func take_chip(damage: float) -> float:
	perks.dodged = false
	if is_ko or invulnerable > 0.0:
		return 0.0
	var blocked := would_block()
	if not blocked and perks.roll_dodge():
		ability_used.emit(perks.ability)
		return 0.0
	var amount := damage
	hit_flash = CombatConfig.HIT_FLASH_TIME
	hit_flash_power = 0.45
	if blocked:
		amount = damage * (1.0 - CombatConfig.SHIELD_REDUCTION)
		energy -= shield_cost * CombatConfig.DASH_BLOCK_COST_SCALE
	var before := health
	health = maxf(0.0, health - amount * damage_taken_mult)
	var dealt := before - health
	damaged.emit(dealt, blocked)
	_check_knockout()
	return dealt


func apply_status(kind: StringName, seconds: float) -> bool:
	if is_ko or not status.apply(kind, seconds):
		return false
	if kind == &"stun":
		attack = null
		dash_time = 0.0
		charging = false
		shielding = false
		crouch.reset()
		set_state(&"idle")
	return true


func _tick_status(delta: float) -> void:
	if is_ko:
		return
	var dps := status.tick(delta)
	if dps > 0.0 and invulnerable <= 0.0:
		health = maxf(0.0, health - dps * delta)
		_check_knockout()


func _check_knockout() -> void:
	if not is_ko:
		perks.survive(self)
	if health <= 0.0 and not is_ko:
		is_ko = true
		shielding = false
		charging = false
		attack = null
		crouch.reset()
		set_state(&"ko")
		knocked_out.emit()
