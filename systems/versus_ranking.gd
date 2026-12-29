class_name VersusRanking
extends RefCounted
## Ranking local do Versus (versusRankingRules.ts). Só partidas livres: nunca treino, história, chefe ou torre.

const DEFAULT_PATH := "user://versus_ranking.json"
const RECENT_MAX := 10
const CPU_HISTORY_MAX := 12
const DIFFICULTIES: Array[String] = ["beginner", "easy", "medium", "hard", "hardcore"]

static var path := DEFAULT_PATH


static func empty() -> Dictionary:
	return {"fighters": {}, "best_streak": 0, "fastest_win": 0, "streak": 0, "recent": [], "cpu_history": []}


static func load_data() -> Dictionary:
	var data := empty()
	if not FileAccess.file_exists(path):
		return data
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		var loaded: Dictionary = parsed
		for key: String in data:
			if typeof(loaded.get(key)) == typeof(data[key]) or (data[key] is int and loaded.get(key) is float):
				data[key] = loaded[key]
	return data


static func save_data(data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))


static func clear() -> void:
	save_data(empty())


static func _record_of(data: Dictionary, id: String) -> Dictionary:
	var fighters: Dictionary = data["fighters"]
	if not fighters.has(id):
		fighters[id] = {"wins": 0, "losses": 0, "perfect": 0}
	return fighters[id]


## Contra a CPU só o lado humano entra na tabela; entre pessoas contam os dois.
static func record(data: Dictionary, p1: String, p2: String, cpu: bool, difficulty: String, p1_won: bool, rounds_lost: int, seconds: float) -> Dictionary:
	if cpu:
		var mine := _record_of(data, p1)
		if p1_won:
			mine["wins"] = int(mine["wins"]) + 1
			if rounds_lost == 0:
				mine["perfect"] = int(mine["perfect"]) + 1
		else:
			mine["losses"] = int(mine["losses"]) + 1
		var history: Array = data["cpu_history"]
		history.append({"won": p1_won, "difficulty": difficulty})
		while history.size() > CPU_HISTORY_MAX:
			history.pop_front()
		data["streak"] = int(data["streak"]) + 1 if p1_won else 0
		data["best_streak"] = maxi(int(data["best_streak"]), int(data["streak"]))
	else:
		var winner := _record_of(data, p1 if p1_won else p2)
		winner["wins"] = int(winner["wins"]) + 1
		if rounds_lost == 0:
			winner["perfect"] = int(winner["perfect"]) + 1
		var loser := _record_of(data, p2 if p1_won else p1)
		loser["losses"] = int(loser["losses"]) + 1
	var human_won := not cpu or p1_won
	if human_won and seconds >= 1.0 and (int(data["fastest_win"]) == 0 or int(seconds) < int(data["fastest_win"])):
		data["fastest_win"] = int(seconds)
	var recent: Array = data["recent"]
	recent.append({"p1": p1, "p2": p2, "cpu": cpu, "p1_won": p1_won, "seconds": int(seconds)})
	while recent.size() > RECENT_MAX:
		recent.pop_front()
	return data


## Mais vitórias primeiro; empate pelo aproveitamento, vitórias perfeitas e nome.
static func rank(data: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var fighters: Dictionary = data["fighters"]
	for id: String in fighters:
		var entry: Dictionary = fighters[id]
		var wins := int(entry.get("wins", 0))
		var losses := int(entry.get("losses", 0))
		if wins + losses > 0:
			rows.append({"id": id, "wins": wins, "losses": losses, "perfect": int(entry.get("perfect", 0)), "rate": roundi(wins * 100.0 / (wins + losses))})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		for key: String in ["wins", "rate", "perfect"]:
			if a[key] != b[key]:
				return a[key] > b[key]
		return str(a["id"]) < str(b["id"]))
	return rows


static func total_matches(data: Dictionary) -> int:
	var wins := 0
	var losses := 0
	for entry: Dictionary in (data["fighters"] as Dictionary).values():
		wins += int(entry.get("wins", 0))
		losses += int(entry.get("losses", 0))
	var humans := (data["recent"] as Array).filter(func(match_log: Dictionary) -> bool: return not bool(match_log.get("cpu", true))).size()
	return maxi(wins, wins + losses - humans)


## Dica de dificuldade adaptativa: só sugere. Vazio quando não há sequência suficiente no nível atual.
static func hint(history: Array, current: String) -> Dictionary:
	var wins := 0
	var losses := 0
	for index in range(history.size() - 1, -1, -1):
		var entry: Dictionary = history[index]
		if str(entry.get("difficulty", "")) != current:
			break
		if bool(entry.get("won", false)):
			if losses > 0:
				break
			wins += 1
		else:
			if wins > 0:
				break
			losses += 1
	var level := DIFFICULTIES.find(current)
	if losses >= 3 and level > 0:
		return {"key": "hint_easier", "suggested": DIFFICULTIES[level - 1], "streak": losses}
	if wins >= 4 and level >= 0 and level < DIFFICULTIES.size() - 1:
		return {"key": "hint_harder", "suggested": DIFFICULTIES[level + 1], "streak": wins}
	return {}
