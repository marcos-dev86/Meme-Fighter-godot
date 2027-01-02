class_name CombatConfig
extends RefCounted
## Constantes do combate, portadas do protótipo (Fighter.ts e BattleScreen.tsx).
## Velocidades e gravidade estão em "pixels por quadro de 60 Hz", como no original;
## a simulação multiplica por frame_scale = delta * 60.

const ARENA_SIZE := Vector2(1280, 720)
## Limites de movimento (onde os lutadores andam). A tela mostra 1280 por vez; a câmera acompanha.
const BOUND_LEFT := -320.0
const BOUND_RIGHT := 1600.0
## Largura visual do cenário: maior que a área de movimento, para nunca aparecer borda.
const STAGE_LEFT := -640.0
const STAGE_RIGHT := 1920.0
## Distância máxima entre os centros e largura máxima ocupada pelos dois (cabem no zoom mínimo).
const MAX_SEPARATION := 1150.0
const MAX_EXTENT := 1500.0
const SPAWN_P1_X := 200.0
const SPAWN_P2_X := 900.0

const GRAVITY := 0.8
const JUMP_POWER := 15.0
const HURTBOX_WIDTH_RATIO := 0.625
const HURTBOX_OFFSET_RATIO := 0.1875
const SEPARATION_MARGIN := 3.0

## Um só fator para caminhada e dash: acelerar um sempre acelera o outro na mesma proporção.
const MOVE_SPEED_MULT := 1.25
## Dano do dash: fração da vida máxima do alvo, uma vez por dash e sem interromper o alvo.
const DASH_DAMAGE_RATIO := 0.02
const DASH_CONTACT_REACH := 14.0
## Bloquear um dash gasta só esta fração do custo do escudo.
const DASH_BLOCK_COST_SCALE := 0.25
## Quadro de frenagem depois do dash: só aparência, não trava nenhum comando.
const DASH_RECOVERY_VISUAL := 0.16
const CROUCH_START_TIME := 0.08
const STAND_UP_TIME := 0.12
## Altura da área vulnerável agachado, em relação a em pé.
const CROUCH_HEIGHT_RATIO := 0.62
const CROUCH_SPEED_RATIO := 0.45
## Golpe alto: termina nesta altura do atacante, mas sempre alcança o alvo em pé.
const HIGH_HIT_FLOOR := 0.7
const HIGH_HIT_TARGET := 0.75
const LOW_HIT_HEIGHT := 0.25
## Força do pulo duplo em relação ao primeiro (só Versus).
const AIR_JUMP_RATIO := 0.85
const DASH_DURATION := 0.18
const DASH_COOLDOWN := 0.26
const DOUBLE_TAP_WINDOW := 0.3

const MAX_ENERGY := 100.0
const CHARGE_PER_SECOND := 90.0
const SHIELD_COST := 20.0
const SHIELD_REDUCTION := 0.8
const BLOCK_HITSTUN := 0.12
const HITSTUN_BASE := 0.22
const HITSTUN_PER_DAMAGE := 0.012

const BURN_DPS := 4.5
const POISON_DPS := 2.4
const FREEZE_SPEED := 0.45

const HIT_FLASH_TIME := 0.13
const HIT_REACT_TIME := 0.17
const WALK_FRAME_TIME := 0.12

const CRIT_CHANCE := 0.05
const CRIT_MULT := 1.75
const CRIT_CHANCE_CAP := 0.9

const PHASE2_HEALTH_RATIO := 0.5
const PHASE2_INVULN := 1.1

const INTRO_TIME := 1.4
## Parte final da introdução em que o letreiro troca de "ROUND" para "LUTEM!".
const FIGHT_CALL_TIME := 0.52
const ROUND_END_TIME := 1.8
const FINAL_ROUND_TIE_BREAK := 5


## Altura dos pés em cada cenário (stages.ts).
static func feet_y(stage: int) -> float:
	match stage:
		2:
			return 670.0
		3:
			return 630.0
		8:
			return 612.0
	return 600.0
