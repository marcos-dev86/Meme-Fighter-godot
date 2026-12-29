class_name StoryData
extends RefCounted
## Dados das campanhas extraídos do projeto de referência (data/*.json).

const LANGUAGES: Array[String] = ["pt", "en", "es", "fr", "ja"]

static var _cache: Dictionary = {}


static func _json(file: String) -> Dictionary:
	if not _cache.has(file):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
		_cache[file] = parsed if parsed is Dictionary else {}
	return _cache[file]


## Conteúdo de um dos arquivos extraídos (data/<nome>.json), lido uma vez só.
static func table(file: String) -> Dictionary:
	return _json(file)


static func roster() -> Array:
	return _json("story_characters").get("roster", [])


static func order() -> Array:
	return _json("story_characters").get("order", [])


static func character(id: String) -> Dictionary:
	return (_json("story_characters").get("characters", {}) as Dictionary).get(id, {})


## Missões de caminho só existem depois da escolha correspondente, que depende do mundo aberto (getMissionList).
static func missions(id: String) -> Array:
	return (_json("missions").get(id, []) as Array).filter(func(mission: Dictionary) -> bool: return not bool(mission.get("branch", false)))


## Texto no idioma pedido, com o português de reserva.
static func pick(value: Variant, language: String) -> String:
	if value is Dictionary:
		var table: Dictionary = value
		return str(table.get(language, table.get("pt", "")))
	return str(value) if value != null else ""


static func secret_revealed(mission: Dictionary, done: Array) -> bool:
	if not bool(mission.get("secret", false)):
		return true
	return done.has(str(mission.get("id", "")))


## Uma entrada por missão com os estados "done", "available" e "current".
## A atual é a primeira disponível que não seja opcional (getCurrentMissionId).
static func mission_states(id: String, done: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var current := -1
	var fallback := -1
	var list := missions(id)
	# a missão final só abre quando todas as outras obrigatórias estiverem concluídas (isMissionAvailable)
	var all_done := list.all(func(other: Dictionary) -> bool: return bool(other.get("final", false)) or bool(other.get("optional", false)) or done.has(str(other["id"])))
	for mission: Dictionary in list:
		var is_done := done.has(str(mission["id"]))
		var available := not is_done
		if bool(mission.get("final", false)):
			available = available and all_done
		else:
			for required: Variant in mission.get("requires", []):
				if not done.has(str(required)):
					available = false
		if available:
			fallback = result.size() if fallback < 0 else fallback
			if current < 0 and not bool(mission.get("optional", false)):
				current = result.size()
		result.append({"def": mission, "done": is_done, "available": available, "current": false})
	current = current if current >= 0 else fallback
	if current >= 0:
		result[current]["current"] = true
	return result
