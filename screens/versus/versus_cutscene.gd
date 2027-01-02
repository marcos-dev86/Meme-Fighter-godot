class_name VersusCutscene
extends RefCounted
## Abertura do Versus, encenada com os lutadores e o cenário reais enquanto a simulação espera:
## entradas, câmera que fecha em quem fala (com boca e gestos) e o choque final.

signal finished

enum Phase { ENTER, TALK, CLASH, DONE }

const ENTER_TIME := 2.1
const CLASH_TIME := 1.35
const CLASH_HIT := 0.5
const CHARS_PER_SECOND := 36.0
## Altura na tela do corpo de quem fala, e quanto a câmera pode passar do chão desenhado.
const FRAMED_HEIGHT := 400.0
const BELOW_FLOOR := 110.0
## Toques logo no começo são sobra do menu e ficam de fora.
const INPUT_GRACE := 0.35
const ICON := "res://assets/avatars/%s.png"
## Som de chegada (os arquivos já existem em assets/audio/sfx).
const ARRIVALS: Dictionary = {&"run": &"wind", &"drop": &"landing", &"smoke": &"teleport", &"pop": &"dodge",
	&"descend": &"heal", &"rise": &"earth"}
## Quadros da animação "face": [neutra, boca, séria, boca, orgulhosa, boca, grito].
const FACE_POSES: Dictionary = {&"calm": 0, &"smile": 0, &"neutral": 1, &"shout": 1, &"smirk": 2}
const SHOUT_FRAME := 6

var lines: Array[Dictionary] = []
var phase := Phase.ENTER
var time := 0.0
var line := -1
var overlay := CutsceneOverlay.new()

var _views: Array[FighterView] = []
var _names: Array[String] = []
var _world: Node2D
var _stage: StageRig
var _audio: BattleAudio
var _hidden: Array[CanvasItem] = []
var _reduce := false
var _chars := 0.0
var _pause := 0.0
var _hold := 0.0
var _blip_at := 0
var _age := 0.0
var _landed: Array[bool] = [false, false]
var _zoom := 0.9
var _focus := Vector2(640, 720)
var _anchor := Vector2(640, 720)
var _shake := 0.0
var _rng := RandomNumberGenerator.new()


## `hidden` são HUD, combos e narrador: somem durante a cena e voltam no fim.
func setup(views: Array[FighterView], names: Array[String], world: Node2D, stage: StageRig, audio: BattleAudio,
		hidden: Array[CanvasItem], script: Array[Dictionary]) -> void:
	_views = views
	_names = names
	_world = world
	_stage = stage
	_audio = audio
	_hidden = hidden
	lines = script
	_focus.x = stage.camera.focus_x
	_rng.seed = 11


func start(parent: Control, skip_label: String, hint: String, reduce: bool) -> void:
	_reduce = reduce
	overlay.reduce = reduce
	overlay.setup(skip_label, hint)
	overlay.title_left = _names[0]
	overlay.title_right = _names[1]
	overlay.skip_pressed.connect(skip)
	parent.add_child(overlay)
	for node in _hidden:
		node.visible = false
	_audio.set_duck(0.45)
	for view in _views:
		view.cue = &"idle"
		view.cue_alpha = 0.0
	step(0.0)


## Botões: golpe/pulo/confirmar passam a fala; pausa/voltar pulam a cena.
func handle(event: InputEvent) -> void:
	if event.is_echo() or _age < INPUT_GRACE:
		return
	if event.is_action_pressed(InputActions.PAUSE) or event.is_action_pressed("ui_cancel"):
		skip()
		return
	var pressed := event.is_action_pressed("ui_accept")
	for prefix: String in ["p1_", "p2_", "solo_"]:
		for action: String in ["attack_light", "attack_heavy", "jump"]:
			pressed = pressed or (InputMap.has_action(prefix + action) and event.is_action_pressed(prefix + action))
	if event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	if pressed:
		advance_line()


## Completa o texto que está sendo escrito ou passa para a próxima fala.
func advance_line() -> void:
	match phase:
		Phase.ENTER:
			_next_line()
		Phase.TALK:
			if int(_chars) < _length():
				_chars = float(_length())
			else:
				_next_line()


func skip() -> void:
	if phase == Phase.DONE:
		return
	phase = Phase.DONE
	for view in _views:
		view.clear_cue()
	for node in _hidden:
		node.visible = true
	_audio.set_duck(1.0)
	if overlay.get_parent() != null:
		overlay.get_parent().remove_child(overlay)
	overlay.queue_free()
	finished.emit()


func step(delta: float) -> void:
	if phase == Phase.DONE:
		return
	time += delta
	_age += delta
	_audio.idle(delta)
	_shake = maxf(0.0, _shake - delta * 40.0)
	match phase:
		Phase.ENTER:
			_step_enter(delta)
		Phase.TALK:
			_step_talk(delta)
		Phase.CLASH:
			_step_clash(delta)
	if phase == Phase.DONE:
		return
	overlay.step(delta)
	for view in _views:
		view.sync(delta, delta)


func _step_enter(delta: float) -> void:
	overlay.bars = minf(1.0, time / 0.35)
	overlay.title = clampf((time - 0.75) / 0.4, 0.0, 1.0) if time < ENTER_TIME - 0.2 else maxf(0.0, (ENTER_TIME - time) / 0.2)
	for side in 2:
		_enter_actor(side, clampf((time - 0.15 - side * 0.45) / 0.8, 0.0, 1.0))
	_camera(delta, _stage.camera.zoom * (0.93 + 0.07 * minf(1.0, time / ENTER_TIME)),
			Vector2(_stage.camera.focus_x, 720), Vector2(640, 720), 3.0)
	if time >= ENTER_TIME:
		_next_line()


func _enter_actor(side: int, k: float) -> void:
	var view := _views[side]
	var toward := float(view.model.facing)
	var offset := Vector2.ZERO
	var scale := Vector2.ONE
	var alpha := 1.0 if k > 0.0 else 0.0
	var pose := &"idle"
	var style := StringName(str(VersusDialogues.cast(view.model.def.id).get("entrance", "walk")))
	var left := pow(1.0 - k, 2.0)
	match style:
		&"run", &"walk":
			offset.x = -toward * (560.0 if style == &"run" else 420.0) * (left if style == &"run" else 1.0 - k)
			pose = &"walk" if k < 1.0 else &"idle"
		&"drop":
			offset.y = -640.0 * (1.0 - k * k)
		&"descend":
			offset.y = -300.0 * left
			alpha = minf(1.0, k * 1.6)
		&"smoke":
			alpha = 1.0 if k > 0.55 else 0.0
		&"pop":
			var grow := 0.0 if k < 0.4 else minf(1.0, (k - 0.4) / 0.6)
			scale = Vector2.ONE * (grow + sin(grow * PI) * 0.3)
		&"rise":
			scale = Vector2(1.0 + left * 0.35, maxf(0.02, 1.0 - left))
	# Momento de "chegada": poeira, faíscas e, para quem cai, o chão treme.
	var arrive := 0.55 if style == &"smoke" else (0.4 if style == &"pop" else 0.98)
	if k >= arrive and not _landed[side]:
		_landed[side] = true
		if style != &"walk":
			view.burst()
			_audio.play(ARRIVALS.get(style, &"landing"), 0.5)
		if style == &"drop":
			_shake = 14.0
	view.cue = pose
	view.cue_frame = int(time * 10.0)
	view.cue_offset = offset
	view.cue_scale = scale
	view.cue_alpha = alpha


func _next_line() -> void:
	line += 1
	if line >= lines.size():
		phase = Phase.CLASH
		time = 0.0
		overlay.hide_line()
		return
	phase = Phase.TALK
	time = 0.0
	_chars = 0.0
	_pause = 0.18
	_blip_at = 0
	overlay.title = 0.0
	overlay.bars = 1.0
	var side: int = lines[line]["side"]
	overlay.show_line(side, _names[side], _icon(side), str(lines[line]["text"]))
	for view in _views:
		view.cue_alpha = 1.0
		view.cue_scale = Vector2.ONE
		view.cue_offset = Vector2.ZERO


## O mesmo ícone do perfil e da seleção do Versus.
func _icon(side: int) -> Texture2D:
	var path := ICON % _views[side].model.def.id
	return load(path) as Texture2D if ResourceLoader.exists(path) else _views[side].sprites.portrait


func _length() -> int:
	return str(lines[line]["text"]).length()


func _step_talk(delta: float) -> void:
	var data := lines[line]
	var side: int = data["side"]
	var mood: StringName = data["mood"]
	var text := str(data["text"])
	_type(delta, text, _views[side].model.def.id)
	var typing := int(_chars) < text.length()
	overlay.reveal(int(_chars))
	_act(side, mood, typing)
	_listen(1 - side, mood)
	overlay.speed_lines = move_toward(overlay.speed_lines, 0.7 if mood == &"shout" else 0.0, delta * 5.0)
	var view := _views[side]
	# Corpo inteiro entre a faixa de cima e a caixa de fala.
	var tall := view.body_height()
	var zoom := clampf(FRAMED_HEIGHT / tall, 1.5, 2.5) * (1.0 + 0.03 * minf(time, 2.5) / 2.5)
	var center := view.model.feet() + Vector2(view.model.facing * 24.0, -tall * 0.5)
	_camera(delta, zoom, center, Vector2(470.0 if side == 0 else 810.0, 300.0), 8.0)
	if not typing:
		_hold += delta
		if _hold >= 0.75 + text.length() * 0.018:
			_next_line()
	else:
		_hold = 0.0


## Texto aos poucos, com respiro na pontuação e um bipe a cada duas letras.
func _type(delta: float, text: String, id: StringName) -> void:
	if _pause > 0.0:
		_pause -= delta
		return
	var before := int(_chars)
	_chars = minf(text.length(), _chars + delta * CHARS_PER_SECOND)
	for i in range(before, int(_chars)):
		var letter := text[i]
		if letter in ".!?…" and i < text.length() - 1 and text[i + 1] == " ":
			_pause = 0.24
			_chars = i + 1
			return
		if letter in ",;:":
			_pause = 0.1
		elif letter != " " and i >= _blip_at:
			_blip_at = i + 2
			AudioBus.play_sfx(VoiceBlips.blip(id), -13.0, _rng.randf_range(0.94, 1.07))


func _act(side: int, mood: StringName, typing: bool) -> void:
	var view := _views[side]
	var toward := float(view.model.facing)
	var open := 1 if typing and _pause <= 0.0 and int(time * 11.0) % 2 == 0 else 0
	var offset := Vector2(0, -sin(PI * minf(1.0, time / 0.24)) * 12.0)
	var scale := Vector2.ONE
	view.cue = &"face"
	view.cue_frame = int(FACE_POSES.get(mood, 0)) * 2 + open
	match mood:
		&"shout":
			offset.x = toward * 30.0 * minf(1.0, time / 0.15)
			if typing:
				view.cue_frame = SHOUT_FRAME if open == 1 else 3
				if not _reduce:
					offset.x += sin(time * 60.0) * 2.5
					_shake = maxf(_shake, 3.0)
		&"smirk":
			offset.x = toward * 10.0 * minf(1.0, time / 0.4)
		&"smile":
			offset.y -= absf(sin(time * 7.0)) * 7.0 if typing else 0.0
		&"calm":
			scale.y = 1.0 + sin(time * 2.2) * 0.012
		&"power":
			view.cue = &"charge"
			view.cue_frame = int(time * 10.0)
		&"guard":
			view.cue = &"guard"
			view.cue_frame = int(time * 8.0)
	view.cue_offset = offset
	view.cue_scale = scale


## Quem ouve encara; um grito o empurra um pouco para trás.
func _listen(side: int, mood: StringName) -> void:
	var view := _views[side]
	view.cue = &"face"
	view.cue_frame = 2 if mood in [&"shout", &"neutral"] else 0
	var back := -view.model.facing * 14.0 * minf(1.0, time / 0.2) if mood == &"shout" else 0.0
	view.cue_offset = Vector2(back, 0)
	view.cue_scale = Vector2(1.0, 1.0 + sin(time * 2.6) * 0.008)


func _step_clash(delta: float) -> void:
	var rush := 1.0 - pow(1.0 - clampf(time / CLASH_HIT, 0.0, 1.0), 3.0)
	var leave := clampf((time - (CLASH_TIME - 0.35)) / 0.35, 0.0, 1.0)
	for view in _views:
		view.cue = &"charge" if time < CLASH_TIME - 0.3 else &"idle"
		view.cue_frame = int(time * 12.0)
		view.cue_offset = Vector2(view.model.facing * 70.0 * rush * (1.0 - leave), 0)
		view.cue_scale = Vector2.ONE
	if time >= CLASH_HIT and time - delta < CLASH_HIT:
		overlay.flash = 1.0
		_shake = 24.0
		_audio.play(&"hit_heavy")
		_audio.play(&"thunder", 0.7)
		for view in _views:
			view.burst()
	var hit := clampf((time - CLASH_HIT) / 0.16, 0.0, 1.0) if time >= CLASH_HIT else 0.0
	overlay.slam = hit * (1.0 - leave)
	overlay.speed_lines = rush * (1.0 - leave)
	overlay.bars = 1.0 - leave
	_camera(delta, _stage.camera.zoom * (1.0 + 0.14 * rush * (1.0 - leave)),
			Vector2(_stage.camera.focus_x, 720), Vector2(640, 720), 7.0 + leave * 10.0)
	if time >= CLASH_TIME:
		skip()


func _camera(delta: float, zoom: float, focus: Vector2, anchor: Vector2, speed: float) -> void:
	var weight := 1.0 - exp(-speed * delta)
	_zoom = lerpf(_zoom, zoom, weight)
	_focus = _focus.lerp(focus, weight)
	_anchor = _anchor.lerp(anchor, weight)
	var shown := _focus
	# Nunca mostra fora do cenário; abaixo do desenho há só a extensão do chão.
	shown.x = clampf(shown.x, CombatConfig.STAGE_LEFT + _anchor.x / _zoom,
			CombatConfig.STAGE_RIGHT - (CombatConfig.ARENA_SIZE.x - _anchor.x) / _zoom)
	shown.y = minf(shown.y, CombatConfig.ARENA_SIZE.y + BELOW_FLOOR - (CombatConfig.ARENA_SIZE.y - _anchor.y) / _zoom)
	var shake := Vector2.ZERO
	if not _reduce and _shake > 0.0:
		shake = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * _shake
	_world.transform = Transform2D(Vector2(_zoom, 0), Vector2(0, _zoom), _anchor - shown * _zoom + shake)
	_stage.arena.follow(shown.x + (CombatConfig.ARENA_SIZE.x * 0.5 - _anchor.x) / _zoom, delta)
