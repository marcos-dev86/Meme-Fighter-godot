class_name ArenaRules
extends RefCounted
## Regras de posição entre os dois lutadores.


## Como no KOF, ninguém sai da tela: quem se afastou neste passo devolve o excesso.
static func leash(first: FighterModel, second: FighterModel, before: Vector2) -> void:
	var half_widths := (first.def.draw_width + second.def.draw_width) * 0.5
	var limit := minf(CombatConfig.MAX_SEPARATION, CombatConfig.MAX_EXTENT - half_widths)
	var gap := (second.position.x + second.def.draw_width * 0.5) - (first.position.x + first.def.draw_width * 0.5)
	var excess := absf(gap) - limit
	if excess <= 0.0:
		return
	var side := signf(gap)
	var away_first := maxf(0.0, (before.x - first.position.x) * side)
	var away_second := maxf(0.0, (second.position.x - before.y) * side)
	var total := away_first + away_second
	var share := away_first / total if total > 0.0 else 0.5
	first.position.x += side * excess * share
	second.position.x -= side * excess * (1.0 - share)


## Os corpos não se atravessam (só conta a sobreposição horizontal, como no protótipo).
static func separate(first_fighter: FighterModel, second_fighter: FighterModel) -> void:
	var first := first_fighter.hurtbox()
	var second := second_fighter.hurtbox()
	var overlap := minf(first.end.x, second.end.x) - maxf(first.position.x, second.position.x)
	if overlap <= 0.0:
		return
	var push := overlap * 0.5 + CombatConfig.SEPARATION_MARGIN
	var side := -1.0 if first_fighter.position.x < second_fighter.position.x else 1.0
	first_fighter.position.x += side * push
	second_fighter.position.x -= side * push
