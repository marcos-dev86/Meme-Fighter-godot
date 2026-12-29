extends TestCase
## Regras portadas do projeto de referência: ranking do Versus, mundos salvos, compra de lutador e grade de seleção.

var _profile: Node
var _old_config := ""
var _old_data: Dictionary = {}


func before_each() -> void:
	WorldSaves.path = "user://test_worlds.json"
	VersusRanking.path = "user://test_ranking.json"
	for path: String in [WorldSaves.path, VersusRanking.path, "user://test_profile_rules.cfg"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	_profile = autoload_node("ProfileData")
	_old_config = str(_profile.get("config_path"))
	_old_data = (_profile.get("data") as Dictionary).duplicate(true)
	_profile.set("config_path", "user://test_profile_rules.cfg")


func after_each() -> void:
	WorldSaves.path = WorldSaves.DEFAULT_PATH
	VersusRanking.path = VersusRanking.DEFAULT_PATH
	_profile.set("data", _old_data)
	_profile.set("config_path", _old_config)


func test_ranking_counts_only_the_human_side_against_the_cpu() -> void:
	var data := VersusRanking.record(VersusRanking.empty(), "dogge", "orc", true, "medium", true, 0, 31.4)
	VersusRanking.save_data(data)
	var rows := VersusRanking.rank(VersusRanking.load_data())
	check_eq(rows.size(), 1, "só o jogador entra na tabela")
	check_eq(int(rows[0]["perfect"]), 1, "vitória perfeita")
	check_eq(int(VersusRanking.load_data()["fastest_win"]), 31, "vitória mais rápida")


func test_difficulty_hint_needs_a_streak_on_the_same_level() -> void:
	var history: Array = []
	for i in 3:
		history.append({"won": false, "difficulty": "medium"})
	check_eq(str(VersusRanking.hint(history, "medium").get("suggested", "")), "easy", "três derrotas sugerem nível menor")
	check(VersusRanking.hint(history, "hard").is_empty(), "outro nível não conta")


func test_world_is_saved_and_mission_reward_is_given_once() -> void:
	check(WorldSaves.create(0, "  Ilha  ", "hard", "dogge"), "mundo criado")
	check_eq(str(WorldSaves.world(0)["name"]), "Ilha", "nome sem espaços nas pontas")
	var mission: Dictionary = StoryData.missions("dogge")[0]
	check(WorldSaves.complete_mission(0, mission), "primeira conclusão")
	check(not WorldSaves.complete_mission(0, mission), "sem recompensa repetida")
	var states := StoryData.mission_states("dogge", WorldSaves.world(0)["missions_done"])
	check(bool(states[0]["done"]), "missão concluída")
	check(bool(states[1]["current"]), "a seguinte vira a atual")
	check(WorldSaves.delete(0), "apagado")
	check(WorldSaves.world(0).is_empty(), "espaço livre")


func test_extra_world_slot_costs_diamonds() -> void:
	(_profile.get("data") as Dictionary)["diamonds"] = 124
	check_eq(WorldSaves.buy_slot(_profile), "poor", "faltando um diamante")
	(_profile.get("data") as Dictionary)["diamonds"] = 125
	check_eq(WorldSaves.buy_slot(_profile), "bought", "quarto espaço custa 125")
	check_eq(WorldSaves.next_price(WorldSaves.load_data()), 150, "o seguinte custa 150")


func test_fighter_is_earned_first_and_bought_later() -> void:
	var data: Dictionary = _profile.get("data")
	data["fighters_unlocked"] = ["dogge", "gadigago"]
	data["fighters_earned"] = []
	data["diamonds"] = 500
	check_eq(str(_profile.call("buy_fighter", "orc", 25)), "locked", "sem liberar não há compra")
	check(bool(_profile.call("earn_fighter", "orc")), "liberado na história")
	check(not bool(_profile.call("is_fighter_unlocked", "orc")), "ainda não é jogável")
	check_eq(str(_profile.call("buy_fighter", "orc", 25)), "purchased", "comprado")
	check(bool(_profile.call("is_fighter_unlocked", "orc")), "jogável")


func test_grid_cursor_wraps_inside_the_edges() -> void:
	check_eq(FighterGrid.move_cursor(3, 1, 0, 14, 4), 0, "volta ao começo da linha")
	check_eq(FighterGrid.move_cursor(13, 0, 1, 14, 4), 1, "da última linha para a primeira")


func test_final_mission_waits_for_every_other_one() -> void:
	var list := StoryData.missions("dogge")
	check_eq(list.size(), 100, "missões de caminho ficam de fora até a escolha")
	var opened := StoryData.mission_states("dogge", []).filter(func(state: Dictionary) -> bool: return bool((state["def"] as Dictionary).get("final", false)) and bool(state["available"]))
	check(opened.is_empty(), "final bloqueada no começo")


func test_tower_climb_keeps_one_ranking_line() -> void:
	TowerRanking.path = "user://test_tower.json"
	if FileAccess.file_exists(TowerRanking.path):
		DirAccess.remove_absolute(TowerRanking.path)
	TowerRanking.cleared("a", "Ana", 1, 1)
	TowerRanking.cleared("a", "Ana", 1, 2)
	TowerRanking.cleared("b", "Bia", 1, 5)
	var entries := TowerRanking.load_entries()
	check_eq(entries.size(), 2, "uma linha por subida")
	check_eq(str(entries[0]["name"]), "Bia", "andar mais alto primeiro")
	check_eq(int(entries[1]["floor"]), 2, "a subida guarda o melhor andar")
	TowerRanking.path = TowerRanking.DEFAULT_PATH
