class_name CombatLibrary
extends RefCounted
## Acesso único aos recursos de personagens e golpes.

const FIGHTER_IDS: Array[StringName] = [
	&"dogge", &"gadigago", &"orc", &"soldier", &"dogking", &"tank", &"ninja", &"mystic",
	&"green_dragon", &"ice_dragon", &"shadow_dragon", &"troll_face", &"cara_tranquilo",
	&"sahur", &"sahur_god", &"sahur_evil", &"poseidon", &"sea_beast",
]


## Chefes do modo história: não agacham nem têm os quadros de agachamento e arranque.
const STORY_BOSSES: Array[StringName] = [&"green_dragon", &"ice_dragon", &"shadow_dragon", &"sea_beast"]


static func is_story_boss(id: StringName) -> bool:
	return STORY_BOSSES.has(id)


static func fighter(id: StringName) -> FighterDef:
	var safe: StringName = id if FIGHTER_IDS.has(id) else &"dogge"
	return load("res://data/fighters/%s.tres" % safe) as FighterDef


static func attack(id: StringName) -> AttackDef:
	return load("res://data/attacks/%s.tres" % id) as AttackDef
