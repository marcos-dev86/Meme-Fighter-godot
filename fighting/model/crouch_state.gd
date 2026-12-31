class_name CrouchState
extends RefCounted
## Postura do lutador e a transição ÚNICA de levantar.
## Gancho, SUPER, escudo, dash, pulo, aura e soltar o botão passam todos por rise();
## o pedido fica guardado e tick() o devolve quando o lutador termina de ficar em pé.

enum Stance { STAND, LOWERING, LOW, RISING }

## Pedido de quem só soltou o botão: qualquer ação real toma o lugar dele.
const IDLE := &"idle"

var stance := Stance.STAND
var time := 0.0
var pending: StringName = &""


func is_crouched() -> bool:
	return stance == Stance.LOWERING or stance == Stance.LOW


func is_rising() -> bool:
	return stance == Stance.RISING


func lower() -> void:
	stance = Stance.LOWERING
	time = 0.0
	pending = &""


## Começa (ou aproveita) o levantar. Só o primeiro pedido de ação vale: nada executa duas vezes.
func rise(action: StringName) -> bool:
	if stance == Stance.STAND:
		return false
	if stance != Stance.RISING:
		# Quem solta no meio da descida sobe só o quanto desceu.
		var done := time / CombatConfig.CROUCH_START_TIME if stance == Stance.LOWERING else 1.0
		time = CombatConfig.STAND_UP_TIME * (1.0 - clampf(done, 0.0, 1.0))
		stance = Stance.RISING
		pending = action
		return true
	if pending == IDLE:
		pending = action
		return true
	return false


## Devolve o pedido pendente no passo em que o lutador fica em pé; senão, vazio.
func tick(delta: float) -> StringName:
	match stance:
		Stance.LOWERING:
			time += delta
			if time >= CombatConfig.CROUCH_START_TIME:
				stance = Stance.LOW
				time = 0.0
		Stance.RISING:
			time += delta
			if time >= CombatConfig.STAND_UP_TIME - 0.0001:
				var ready := pending
				reset()
				return ready
	return &""


## Fração da altura em pé que a área vulnerável ocupa agora.
func height_ratio() -> float:
	match stance:
		Stance.LOWERING:
			return lerpf(1.0, CombatConfig.CROUCH_HEIGHT_RATIO, clampf(time / CombatConfig.CROUCH_START_TIME, 0.0, 1.0))
		Stance.LOW:
			return CombatConfig.CROUCH_HEIGHT_RATIO
		Stance.RISING:
			return lerpf(CombatConfig.CROUCH_HEIGHT_RATIO, 1.0, clampf(time / CombatConfig.STAND_UP_TIME, 0.0, 1.0))
	return 1.0


func progress() -> float:
	var total := CombatConfig.STAND_UP_TIME if stance == Stance.RISING else CombatConfig.CROUCH_START_TIME
	return clampf(time / total, 0.0, 1.0)


func reset() -> void:
	stance = Stance.STAND
	time = 0.0
	pending = &""
