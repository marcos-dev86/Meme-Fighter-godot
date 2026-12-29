class_name TowerRanking
extends RefCounted
## Ranking local das melhores subidas da Torre (towerState.ts).

const DEFAULT_PATH := "user://tower_ranking.json"
const MAX_ENTRIES := 10

static var path := DEFAULT_PATH


static func load_entries() -> Array:
	if not FileAccess.file_exists(path):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Array else []


## Cada subida ocupa uma linha só, atualizada a cada andar vencido.
static func cleared(run_id: String, player: String, level: int, floor_number: int) -> void:
	var entries := load_entries()
	entries = entries.filter(func(entry: Dictionary) -> bool: return str(entry.get("run", "")) != run_id)
	entries.append({"run": run_id, "name": player, "level": level, "floor": floor_number, "at": int(Time.get_unix_time_from_system())})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["floor"]) != int(b["floor"]):
			return int(a["floor"]) > int(b["floor"])
		return int(a["at"]) < int(b["at"]))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(entries.slice(0, MAX_ENTRIES)))
