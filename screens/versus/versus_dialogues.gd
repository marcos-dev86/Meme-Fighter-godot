class_name VersusDialogues
extends RefCounted
## Falas de abertura do Versus: uma conversa própria para cada confronto (data/versus_dialogues.json).
## Textos em pt e en; os demais idiomas mostram o inglês.

const PATH := "res://data/versus_dialogues.json"
## Voz e jeito de entrar de cada lutador.
const CAST_PATH := "res://data/versus_cast.json"
## Letra do arquivo -> jeito de atuar na cena.
const MOODS: Dictionary = {"n": &"neutral", "s": &"smile", "m": &"smirk", "g": &"shout", "c": &"calm", "p": &"power", "d": &"guard"}

static var _data: Dictionary = {}
static var _cast: Dictionary = {}
static var _roster: Array[StringName] = []


## Lutadores do Versus, na ordem usada nas chaves "a+b" do arquivo (a da biblioteca, sem chefes).
static func roster() -> Array[StringName]:
	if _roster.is_empty():
		for id: StringName in CombatLibrary.FIGHTER_IDS:
			if not CombatLibrary.is_story_boss(id):
				_roster.append(id)
	return _roster


static func cast(id: StringName) -> Dictionary:
	if _cast.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAST_PATH))
		_cast = parsed if parsed is Dictionary else {}
	return _cast.get(String(id), {})


static func _load() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_data = parsed if parsed is Dictionary else {}
	return _data


static func key_for(first: StringName, second: StringName) -> String:
	var a := roster().find(first)
	var b := roster().find(second)
	if a < 0 or b < 0:
		return ""
	return "%s+%s" % [first, second] if a <= b else "%s+%s" % [second, first]


## Falas na ordem da cena: {side: 0 (P1) ou 1 (P2), mood, text}. Vazio se não há conversa para o par.
static func lines_for(first: StringName, second: StringName, language: String) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var key := key_for(first, second)
	# A chave está na ordem do elenco: se o P1 é o segundo dela, os lados se invertem.
	var swapped := roster().find(first) > roster().find(second)
	for raw: Array in _load().get(key, []):
		var side := int(str(raw[0]).left(1))
		if swapped:
			side = 1 - side
		lines.append({"side": side, "mood": MOODS.get(str(raw[0]).substr(1), &"neutral"),
				"text": str(raw[1] if language.begins_with("pt") else raw[2])})
	return lines
