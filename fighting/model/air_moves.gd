class_name AirMoves
extends RefCounted
## PULO DUPLO e DASH AÉREO: EXCLUSIVOS DO MODO VERSUS.
## Nasce desligado. Só BattleSim o liga, e só quando BattleSetup.is_versus() é verdadeiro.
## Não ligar em missão, torre, rival, chefe, treino nem mundo: ver docs/ARCHITECTURE.md.

var enabled := false
## Um de cada por voo; voltam ao tocar o chão.
var jump_used := false
var dash_used := false


func can_jump() -> bool:
	return enabled and not jump_used


func can_dash() -> bool:
	return enabled and not dash_used


func land() -> void:
	jump_used = false
	dash_used = false
