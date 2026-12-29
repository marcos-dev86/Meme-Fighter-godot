class_name ProgressView
extends RefCounted
## PROGRESSO (ProgressScreen.tsx): total ponderado e uma linha por categoria.
## Categorias que dependem do mundo aberto aparecem zeradas até ele existir na Godot.

## [id, ícone, peso] na ordem do original (progressState.ts).
const ROWS: Array[Array] = [
	["missions", "scroll", 20], ["secret", "exclaim", 4], ["bosses", "fire", 8], ["tower", "tower", 5], ["skills", "sparkle", 4],
	["map", "map", 6], ["npcs", "bubble", 7], ["chests", "gift", 6], ["islands", "boat", 4], ["buildings", "house", 3],
	["level", "arrow_up", 10], ["points", "fist", 5], ["shop", "cart", 3], ["casino", "dice", 3], ["cosmetics", "crown", 3],
	["monsters", "skull", 5], ["ending", "trophy", 2],
]


static func values(profile: Node, character: String, done: Array) -> Dictionary:
	var main_total := 0
	var main_done := 0
	var secret_total := 0
	var secret_done := 0
	for mission: Dictionary in StoryData.missions(character):
		var finished := done.has(str(mission["id"]))
		if bool(mission.get("secret", false)):
			secret_total += 1
			secret_done += 1 if finished else 0
		else:
			main_total += 1
			main_done += 1 if finished else 0
	var sets: Dictionary = profile.call("get_value", "sets")
	return {
		"missions": [main_done, main_total], "secret": [secret_done, secret_total],
		"bosses": [(sets.get("bosses", []) as Array).size(), BossTable.BOSSES.size()],
		"tower": [mini(int(profile.call("get_stat", "tower_best")), 25), 25], "skills": [0, 25], "map": [0, 100],
		"npcs": [0, 59], "chests": [0, 38], "islands": [mini((sets.get("islands", []) as Array).size(), 8), 8], "buildings": [0, 23],
		"level": [clampi(int(profile.call("get_stat", "level")), 1, 99), 99], "points": [0, 100], "shop": [0, 55],
		"casino": [0, 5], "cosmetics": [mini(int(profile.call("get_stat", "cosmetics")), 19), 19], "monsters": [0, 300], "ending": [0, 1],
	}


static func percent(data: Dictionary) -> int:
	var weights := 0.0
	var sum := 0.0
	var complete := true
	for row in ROWS:
		var pair: Array = data[row[0]]
		if int(pair[1]) <= 0:
			continue
		var ratio := minf(1.0, float(pair[0]) / float(pair[1]))
		complete = complete and ratio >= 1.0
		weights += float(row[2])
		sum += ratio * float(row[2])
	if weights <= 0.0:
		return 0
	return 100 if complete else mini(99, floori(sum * 100.0 / weights))


static func build(parent: Node, translate: Callable, data: Dictionary, list_height: float) -> void:
	var total := percent(data)
	var header := Ui.row(parent, 16)
	Ui.text(header, str(translate.call("progress_title")), 20, Ui.GOLD, 800)
	Ui.text(header, "%d%%" % total, 22, Color.WHITE, 800)
	var track := Ui.bar(parent, total / 100.0, Color("4ade80"), 12.0)
	track.custom_minimum_size.x = 520
	var scroller := Ui.scroll(parent, "ProgressScroll")
	scroller.custom_minimum_size = Vector2(520, list_height)
	var list := Ui.column(scroller, 6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for row in ROWS:
		var pair: Array = data[row[0]]
		var ratio := minf(1.0, float(pair[0]) / float(pair[1])) if int(pair[1]) > 0 else 1.0
		var done := ratio >= 1.0
		var frame := Ui.panel(list, Ui.box(Color(10.0 / 255.0, 10.0 / 255.0, 18.0 / 255.0, 0.6), Color(0.61, 0.91, 0.61, 0.6) if done else Color(1, 0.843, 0, 0.25), 1, 8, 10.0, 5.0))
		var line := Ui.row(frame, 10)
		var icon := "res://assets/icons/%s.png" % ("check" if done else row[1])
		Ui.image(line, icon, Vector2(20, 20))
		var middle := Ui.column(line, 3)
		middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var top := Ui.row(middle, 8)
		var label := Ui.text(top, str(translate.call("progress_" + str(row[0]))), 13, Color.WHITE, 700)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var count := "%d%%" % roundi(ratio * 100.0) if row[0] == "map" else "%d/%d" % [int(pair[0]), int(pair[1])]
		Ui.text(top, count, 12, Ui.GOLD, 800)
		Ui.bar(middle, ratio, Color("4ade80") if done else Ui.P1, 6.0)
		Ui.text(line, "%d%%" % int(row[2]), 10, Color(1, 1, 1, 0.55), 700).custom_minimum_size.x = 28
