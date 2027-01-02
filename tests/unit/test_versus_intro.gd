extends TestCase
## Abertura do Versus: conversa própria para cada confronto e cena que termina ou é pulada.

const STEP := 1.0 / 60.0


func test_every_matchup_has_its_own_lines() -> void:
	var seen := {}
	var count := 0
	for i in VersusDialogues.roster().size():
		for j in range(i, VersusDialogues.roster().size()):
			var a := VersusDialogues.roster()[i]
			var b := VersusDialogues.roster()[j]
			var lines := VersusDialogues.lines_for(a, b, "pt")
			count += 1
			check(lines.size() >= 3, "%s x %s tem conversa" % [a, b])
			var sides := {}
			for line in lines:
				sides[line["side"]] = true
				check(not seen.has(line["text"]), "fala repetida: %s" % line["text"])
				check(str(line["text"]).length() <= 90, "cabe na caixa: %s" % line["text"])
				seen[line["text"]] = true
			check_eq(sides.size(), 2, "%s x %s: os dois falam" % [a, b])
	check_eq(count, 105, "91 confrontos e 14 espelhos")
	for id: StringName in CombatLibrary.FIGHTER_IDS:
		check_eq(VersusDialogues.roster().has(id), not CombatLibrary.is_story_boss(id), "%s no elenco" % id)


func test_sides_follow_the_chosen_players() -> void:
	var first := VersusDialogues.lines_for(&"dogge", &"dogking", "pt")
	var swapped := VersusDialogues.lines_for(&"dogking", &"dogge", "pt")
	check_eq(first[0]["side"] + swapped[0]["side"], 1, "quem fala é o mesmo personagem")
	check(first[0]["text"] != VersusDialogues.lines_for(&"dogge", &"dogking", "en")[0]["text"], "tem inglês")


func test_every_fighter_has_a_voice_and_face_frames() -> void:
	for id in VersusDialogues.roster():
		check(VersusDialogues.cast(id).has("wave") and VoiceBlips.blip(id).data.size() > 0, "%s tem som de fala" % id)
		check_eq(FighterSprites.load_for(id).frame_count(&"face"), 7, "%s tem as expressões" % id)


func test_battle_waits_for_the_intro_and_starts_after_skip() -> void:
	var screen := (load("res://screens/battle/battle_screen.tscn") as PackedScene).instantiate() as BattleScreen
	var names: Array[String] = ["A", "B"]
	screen.configure(BattleSetup.new(), func(key: String) -> String: return key, "pt", names)
	screen.play_intro = true
	Engine.get_main_loop().root.add_child(screen)
	if not screen.is_node_ready():
		screen._ready()
	check(screen.intro_playing(), "cena começa")
	var timer := screen.sim.time_left
	for i in 60:
		screen.advance(STEP)
	check(screen.intro_playing() and screen.sim.time_left == timer, "luta parada durante a cena")
	for i in 3000:
		if not screen.intro_playing():
			break
		screen.advance(STEP)
	check(not screen.intro_playing(), "termina sozinha")
	screen.free()


func test_dialogue_box_uses_the_menu_icon() -> void:
	for id in VersusDialogues.roster():
		check(ResourceLoader.exists(VersusCutscene.ICON % id), "%s tem ícone" % id)
