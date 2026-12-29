class_name WorldSaves
extends RefCounted
## Mundos do Modo História gravados no aparelho (saveState.ts) e compra de espaços extras (accountConfig.ts).

const DEFAULT_PATH := "user://worlds.json"
const FREE_SLOTS := 3
const START_COINS := 40
const NAME_MAX := 18
## Preço de cada espaço comprado, do 4º ao 20º.
const SLOT_PRICES: Array[int] = [125, 150, 175, 200, 250, 300, 350, 400, 450, 500, 600, 700, 800, 900, 1000, 1100, 1200]

static var path := DEFAULT_PATH


static func load_data() -> Dictionary:
	var data := {"slots": {}, "extra": 0}
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			var loaded: Dictionary = parsed
			if loaded.get("slots") is Dictionary:
				data["slots"] = loaded["slots"]
			data["extra"] = clampi(int(loaded.get("extra", 0)), 0, SLOT_PRICES.size())
	return data


static func _write(data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	return true


static func total_slots(data: Dictionary) -> int:
	return FREE_SLOTS + int(data["extra"])


## Preço do próximo espaço; -1 quando todos já foram comprados.
static func next_price(data: Dictionary) -> int:
	var extra := int(data["extra"])
	return SLOT_PRICES[extra] if extra < SLOT_PRICES.size() else -1


static func first_empty(data: Dictionary) -> int:
	var slots: Dictionary = data["slots"]
	for index in total_slots(data):
		if not slots.has(str(index)):
			return index
	return -1


static func world(slot: int) -> Dictionary:
	return (load_data()["slots"] as Dictionary).get(str(slot), {})


static func create(slot: int, world_name: String, difficulty: String, character: String) -> bool:
	var data := load_data()
	var now := int(Time.get_unix_time_from_system())
	var clean := world_name.strip_edges().left(NAME_MAX)
	(data["slots"] as Dictionary)[str(slot)] = {
		"name": clean if not clean.is_empty() else "Meu Mundo", "difficulty": difficulty, "character": character,
		"coins": START_COINS, "xp": 0, "play_time": 0, "created_at": now, "saved_at": now, "missions_done": [],
	}
	return _write(data)


static func update(slot: int, changes: Dictionary) -> bool:
	var data := load_data()
	var slots: Dictionary = data["slots"]
	if not slots.has(str(slot)):
		return false
	var entry: Dictionary = slots[str(slot)]
	entry.merge(changes, true)
	entry["name"] = str(entry["name"]).strip_edges().left(NAME_MAX)
	if str(entry["name"]).is_empty():
		entry["name"] = "Meu Mundo"
	entry["saved_at"] = int(Time.get_unix_time_from_system())
	return _write(data)


static func add_play_time(slot: int, seconds: int) -> void:
	var entry := world(slot)
	if not entry.is_empty() and seconds > 0:
		update(slot, {"play_time": int(entry.get("play_time", 0)) + seconds})


static func delete(slot: int) -> bool:
	var data := load_data()
	(data["slots"] as Dictionary).erase(str(slot))
	return _write(data)


## `profile` é o ProfileData. Devolve "bought", "poor" ou "max".
static func buy_slot(profile: Node) -> String:
	var data := load_data()
	var price := next_price(data)
	if price < 0:
		return "max"
	if not bool(profile.call("spend_diamonds", price)):
		return "poor"
	data["extra"] = int(data["extra"]) + 1
	_write(data)
	return "bought"


## Conclui uma missão uma única vez e entrega a recompensa dela ao mundo.
static func complete_mission(slot: int, mission: Dictionary) -> bool:
	var entry := world(slot)
	if entry.is_empty():
		return false
	var done: Array = entry.get("missions_done", [])
	var id := str(mission.get("id", ""))
	if id.is_empty() or done.has(id):
		return false
	done.append(id)
	var reward: Dictionary = mission.get("reward", (mission.get("objective", {}) as Dictionary).get("reward", {}))
	return update(slot, {"missions_done": done, "coins": int(entry.get("coins", 0)) + int(reward.get("coins", 0)), "xp": int(entry.get("xp", 0)) + int(reward.get("xp", 0))})
