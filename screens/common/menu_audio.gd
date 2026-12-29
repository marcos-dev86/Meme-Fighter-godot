class_name MenuAudio
extends RefCounted
## Música e sons dos menus (app/_layout.tsx e MenuButton.tsx). Usa o AudioBus do projeto.

## Faixa de Kevin MacLeod, já creditada na tela de Créditos.
const MENU_MUSIC := "res://assets/audio/music/comic_hero.mp3"
## Telas em que o original não troca a música que está tocando.
const OWN_MUSIC: Array[String] = ["world", "battle", "inventory", "missions", "progress", "status", "ending", "cutscene"]
const HOVER_GAP_MS := 60

static var _last_hover := 0


static func _bus() -> Node:
	if DisplayServer.get_name() == "headless":
		return null
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("AudioBus") if tree != null else null


static func sfx(id: String) -> void:
	var bus := _bus()
	if bus == null:
		return
	if id == "ui_hover":
		var now := Time.get_ticks_msec()
		if now - _last_hover < HOVER_GAP_MS:
			return
		_last_hover = now
	bus.call("play_sfx", load("res://assets/audio/sfx/%s.mp3" % id))


static func page_changed(page: String) -> void:
	var bus := _bus()
	if bus == null or OWN_MUSIC.has(page):
		return
	var stream := load(MENU_MUSIC) as AudioStreamMP3
	stream.loop = true
	bus.call("play_music", stream)
