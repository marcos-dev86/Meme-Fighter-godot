extends Control

const GOLD := Color(1.0, 0.843, 0.0)
const GOLD_LIGHT := Color(1.0, 0.914, 0.659)
const PANEL := Color(0.025, 0.031, 0.094, 0.88)
const PANEL_SOFT := Color(0.035, 0.04, 0.11, 0.76)
const BLUE := Color(0.42, 0.59, 1.0)
const GREEN := Color(0.30, 0.86, 0.46)
const LANGUAGES := ["pt", "en", "es", "fr", "ja"]
const LANGUAGE_LABELS := {
	"pt": "Português (BR)", "en": "English", "es": "Español", "fr": "Français", "ja": "日本語"
}
const SCREEN_SCENES := {
	"home": "sunset", "play": "battle", "options": "ice", "status": "cave",
	"progress": "sea", "versus": "duel", "slots": "tree", "missions": "city",
	"skills": "lava", "tower": "trio", "inventory": "shadow", "profile": "trio",
	"tutorial": "battle", "controls": "ice", "exit": "sunset", "ranking": "duel",
	"cutscene": "battle"
}
const FIGHTERS := [
	"dogge", "gadigago", "orc", "soldier", "dogking", "tank", "ninja", "poseidon",
	"mystic", "green_dragon", "ice_dragon", "shadow_dragon", "troll_face", "cara_tranquilo",
	"sahur", "sahur_god", "sahur_evil"
]
const ProfileBackgroundEffectScript: Script = preload("res://scripts/profile_background_effect.gd")
const ProfileFrameEffectScript: Script = preload("res://scripts/profile_frame_effect.gd")
const FIGHTER_NAMES := {
	"dogge": "DOGGE", "gadigago": "GADIGAGO", "orc": "ORC", "soldier": "SOLDADO",
	"dogking": "REI DOS CÃES", "tank": "TANK", "ninja": "SOMBRA", "poseidon": "KUROSHIO",
	"mystic": "ENCAPUZADO", "green_dragon": "DRAGÃO DA FLORESTA", "ice_dragon": "DRAGÃO DO GELO",
	"shadow_dragon": "DRAGÃO SOMBRIO", "troll_face": "TROLL FACE", "cara_tranquilo": "CARA TRANQUILO",
	"sahur": "TOCÃO", "sahur_god": "SAHUR GOD", "sahur_evil": "SAHUR EVIL"
}
## A pedido do autor, para testar: no Versus todos os jogáveis ficam liberados.
## Campanha, Torre e loja continuam cobrando os desbloqueios. Volte para false antes de publicar.
const VERSUS_ALL_FIGHTERS := true
## Chefes do modo história: não são jogáveis no Versus.
const STORY_BOSSES: Array[String] = ["green_dragon", "ice_dragon", "shadow_dragon", "sea_beast"]
const STAGE_COUNT := 13
const STAGE_NAMES := ["Montanhas", "Vila", "Rio Outonal", "Vulcão", "Neve", "Trevas", "Ilha Misteriosa", "Cassino", "Floresta", "Acampamento", "Praia", "Caverna", "Mar Aberto"]
const BATTLE_SCENE: PackedScene = preload("res://screens/battle/battle_screen.tscn")
const SAMPLE_ITEMS := ["w_sword", "banana", "pot_r_m", "w_shield", "mushroom", "w_hammer", "cherries", "w_dagger"]
const PROFILE_AVATAR_PRICES := {
	"dogge": 0, "gadigago": 0, "orc": 25, "soldier": 25, "dogking": 30, "tank": 25,
	"ninja": 30, "mystic": 30, "green_dragon": 30, "ice_dragon": 30, "shadow_dragon": 35,
	"troll_face": 25, "cara_tranquilo": 25, "sahur": 25, "sahur_god": 40, "sahur_evil": 40,
	"poseidon": 40, "sea_beast": 35, "npc_bento": 8, "npc_marina": 8, "npc_croupier": 12,
	"npc_maximilian": 8, "npc_iracema": 8, "npc_zeca": 8, "npc_barqueiro": 8,
	"npc_mercador_gelo": 8, "npc_iara": 8, "npc_brasa": 10, "npc_rocha": 10,
	"npc_guardiao_pedra": 10, "npc_npc_padrao": 8, "npc_garoto_sombrio": 10,
	"npc_turista": 8, "npc_toinho": 8, "npc_mercador_noturno": 8, "npc_cantora_chuva": 8,
	"npc_pipoca": 8, "npc_mestre_guilda": 10, "npc_eremita": 10, "npc_madame_dourada": 12,
	"npc_silvana": 12, "npc_tico": 12, "npc_moai": 20, "npc_footman": 12,
	"npc_tank_dog": 12, "npc_espinho": 12, "npc_violeta": 12, "npc_gemada": 12,
	"npc_polen": 12, "npc_penumbra": 12, "npc_azulao": 15, "npc_vermelhao": 15,
	"npc_rei_dourado": 25, "npc_corvao": 15, "npc_gato_arco_iris": 20,
	"npc_gato_bocao": 20, "npc_shiba_manso": 15, "npc_bebe_risonho": 20, "npc_seis_sete": 20
}
const PROFILE_BACKGROUNDS := [
	{"id": "solid_gold", "color": "#C79A3C", "colors": ["#C79A3C"], "price": 0, "kind": "solid"},
	{"id": "solid_red", "color": "#B33A3A", "colors": ["#B33A3A"], "price": 0, "kind": "solid"},
	{"id": "solid_orange", "color": "#D9772B", "colors": ["#D9772B"], "price": 0, "kind": "solid"},
	{"id": "solid_green", "color": "#3E9B4F", "colors": ["#3E9B4F"], "price": 0, "kind": "solid"},
	{"id": "solid_teal", "color": "#2A9D9D", "colors": ["#2A9D9D"], "price": 0, "kind": "solid"},
	{"id": "solid_blue", "color": "#3A6FC4", "colors": ["#3A6FC4"], "price": 0, "kind": "solid"},
	{"id": "solid_violet", "color": "#7B4FC4", "colors": ["#7B4FC4"], "price": 0, "kind": "solid"},
	{"id": "solid_pink", "color": "#D56AA5", "colors": ["#D56AA5"], "price": 0, "kind": "solid"},
	{"id": "solid_gray", "color": "#6B6F78", "colors": ["#6B6F78"], "price": 0, "kind": "solid"},
	{"id": "solid_dark", "color": "#22242B", "colors": ["#22242B"], "price": 0, "kind": "solid"},
	{"id": "fx_sunset", "color": "#FF8A3C", "colors": ["#FF8A3C", "#C2306B", "#3B1C6B"], "price": 20, "kind": "gradient"},
	{"id": "fx_ocean", "color": "#2AB5E8", "colors": ["#2AB5E8", "#1B5FA8", "#0B2A5C"], "price": 20, "kind": "gradient"},
	{"id": "fx_stars", "color": "#0B1030", "colors": ["#0B1030", "#FFFFFF", "#FFE08A"], "price": 35, "kind": "stars"},
	{"id": "fx_matrix", "color": "#04130A", "colors": ["#04130A", "#37E26B", "#B6FFCB"], "price": 35, "kind": "rain"},
	{"id": "fx_aurora", "color": "#08122B", "colors": ["#08122B", "#35E0A1", "#7B5CFF"], "price": 60, "kind": "aurora"},
	{"id": "fx_pulse", "color": "#2A0A1A", "colors": ["#2A0A1A", "#FF4D6D", "#FFB3C1"], "price": 60, "kind": "pulse"},
	{"id": "fx_rainbow", "color": "#762C9D", "colors": ["#FF4D4D", "#FFC21A", "#45D34A", "#3A9BFF", "#B05CFF"], "price": 100, "kind": "rainbow"}
]
const PROFILE_FRAMES := [
	{"id": "frame_default", "color": "#3A2A12", "colors": ["#3A2A12"], "price": 0, "kind": "plain"},
	{"id": "frame_silver", "color": "#D8DCE3", "colors": ["#D8DCE3"], "price": 10, "kind": "solid"},
	{"id": "frame_gold", "color": "#FFC21A", "colors": ["#FFC21A"], "price": 20, "kind": "solid"},
	{"id": "frame_double", "color": "#FFC21A", "colors": ["#FFC21A", "#3A2A12"], "price": 35, "kind": "double"},
	{"id": "frame_pixel", "color": "#4DA6FF", "colors": ["#4DA6FF", "#1B3F73"], "price": 35, "kind": "pixel"},
	{"id": "frame_neon", "color": "#37E2FF", "colors": ["#37E2FF"], "price": 60, "kind": "glow"},
	{"id": "frame_fire", "color": "#FF6A1A", "colors": ["#FF6A1A"], "price": 60, "kind": "glow"},
	{"id": "frame_rainbow", "color": "#FF4D4D", "colors": ["#FF4D4D", "#FFC21A", "#45D34A", "#3A9BFF", "#B05CFF"], "price": 100, "kind": "rainbow"}
]

var i18n: Dictionary = {}
var achievement_catalog: Dictionary = {}
var lang := "pt"
var page := "home"
var navigation_stack: Array[String] = []
var option_page := "hub"
var status_page := "hub"
var versus_step := "mode"
var versus_mode := "cpu"
var training_mode := false
var selected_character := "dogge"
var rival_character := "gadigago"
var selected_stage := 1
var selected_slot := 0
## -2 = lista de mundos, -1 = novo, 0 ou mais = editando aquele espaço.
var world_form := -2
var world_tab := "general"
var world_selecting := false
var world_buy_confirm := false
var world_message := ""
var world_error := false
var new_world_name := ""
var new_world_difficulty := "medium"
var new_world_character := "dogge"
var world_session := 0
var missions_tab := "story"
var ranking_confirm := false
var versus_items_on := true
var versus_rerolls := 1
var selected_skill_id := ""
var tower_run_id := ""
var _scroll_memory: Dictionary = {}
var _splash: VersusSplash = null
var world_pause := false
## Luta pedida pela tela atual (nula: Versus com as escolhas atuais) e a tela em andamento.
var pending_setup: BattleSetup = null
var battle_screen: BattleScreen = null
var versus_offer: Array[StringName] = []
var versus_picks: Array[StringName] = []
var tutorial_step := 0
var ending_step := 0
var cutscene_step := 0
var profile_tab := "info"
var achievement_filter := "all"
var profile_look_category := "fighters"
var profile_look_pick: Dictionary = {}
var profile_look_message := ""
var versus_pick_side := 1
var versus_cursor := "dogge"
var versus_armed := false
var versus_locked_p1 := "dogge"
var selected_inventory := "w_sword"
var selected_skill := 0
var options_values := {
	"master": 1.0, "music": 0.8, "ambient": 0.7, "sfx": 0.9,
	"fullscreen": false, "vsync": true,
	"autosave": true, "tips": true, "light": false, "reduce_fx": false,
	"fight_tutorial": true, "weather": true, "waves": true, "night": true,
	"cutscenes": false, "haptics": true
}
var world_actions := ["INVENTÁRIO", "MISSÕES", "STATUS", "OPÇÕES"]

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n.json"))
	if parsed is Dictionary:
		i18n = parsed.get("strings", {})
	_load_achievement_catalog()
	lang = str(Settings.get_value("game", "language"))
	_sync_options_from_settings()
	get_viewport().size_changed.connect(_render)
	Ui.feedback = _setup_button_feedback
	var toast := AchievementToast.new()
	toast.describe = _describe_achievement
	add_child(toast)
	_render()
	if page == "home" and ProfileData.get_stat("nick_set") == 0:
		_show_nickname_dialog(true)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode
	if key == KEY_ESCAPE:
		if page == "battle":
			return # A própria tela de luta cuida da pausa.
		elif page == "world":
			_toggle_pause()
		elif page != "home":
			_go_back()
		else:
			return
		get_viewport().set_input_as_handled()
		return

func _sync_options_from_settings() -> void:
	options_values["master"] = Settings.get_value("audio", "master")
	options_values["music"] = Settings.get_value("audio", "music")
	options_values["ambient"] = Settings.get_value("audio", "ambient")
	options_values["sfx"] = Settings.get_value("audio", "sfx")
	for key: String in ["autosave", "tips", "light", "reduce_fx", "fight_tutorial", "weather", "waves", "night", "cutscenes", "haptics"]:
		var setting_key := {"light": "light_mode", "reduce_fx": "reduce_fx", "fight_tutorial": "fight_tutorial", "weather": "weather", "waves": "waves", "night": "night", "cutscenes": "cutscenes"}.get(key, key)
		options_values[key] = Settings.get_value("game", setting_key)
	options_values["autosave_interval"] = Settings.get_value("game", "autosave_interval")
	options_values["combo_preset"] = Settings.get_value("game", "combo_preset")
	options_values["fullscreen"] = Settings.get_value("video", "fullscreen")
	options_values["vsync"] = Settings.get_value("video", "vsync")
	options_values["show_fps"] = Settings.get_value("video", "show_fps")

func _t(key: String, replacements: Dictionary = {}) -> String:
	var table: Dictionary = i18n.get(lang, {})
	var fallback: Dictionary = i18n.get("pt", {})
	var value := str(table.get(key, fallback.get(key, key)))
	for k: String in replacements.keys():
		value = value.replace("{" + str(k) + "}", str(replacements[k]))
	return value

func _render() -> void:
	# A luta continua viva quando a janela muda de tamanho; a tela "VS" também.
	if page == "battle" and battle_screen != null and battle_screen.get_parent() == self:
		return
	if _splash != null and _splash.is_inside_tree() and page == "versus":
		return
	_splash = null
	battle_screen = null
	_track_world_time()
	MenuAudio.page_changed(page)
	var focused := get_viewport().gui_get_focus_owner()
	var focused_name := String(focused.name) if focused != null and is_ancestor_of(focused) else ""
	_remember_scroll(self)
	var scene := str(SCREEN_SCENES.get(page, "sunset"))
	var rail := page in ["home", "play", "options", "progress", "exit"] or (page == "status" and status_page == "hub")
	var backdrop_key := "%s:%s" % [scene, not rail]
	var backdrop: ArtBackdrop = null
	for child: Node in get_children():
		if child is AchievementToast:
			continue
		if child is ArtBackdrop and (child as ArtBackdrop).key == backdrop_key and not page in ["world", "battle", "ending", "cutscene"]:
			backdrop = child as ArtBackdrop
			continue
		remove_child(child)
		child.queue_free()
	if page == "world":
		_draw_world()
		call_deferred("_focus_first_control")
		return
	if page == "battle":
		_open_battle()
		return
	if page == "ending":
		_draw_ending()
		call_deferred("_focus_first_control")
		return
	if page == "cutscene":
		_draw_cutscene()
		call_deferred("_focus_first_control")
		return

	if backdrop == null:
		_draw_background(scene, not rail)
	match page:
		"versus": _draw_versus()
		"slots": _draw_slots()
		"profile": _draw_profile()
		"tower": TowerView.build(self, _t, ProfileData.get_stat("tower_best"), _start_tower_run)
		"skills": _draw_skill_tree()
		"status":
			if status_page == "hub":
				_draw_status_hub(_make_content(true))
			else:
				_draw_status_page()
		"ranking": VersusViews.ranking(self, FIGHTER_NAMES, ranking_confirm)
		"missions": _draw_missions()
		_:
			var content := _make_content(rail)
			match page:
				"home": _draw_home(content)
				"play": _draw_play(content)
				"options": _draw_options(content)
				"controls": _draw_controls(content)
				"inventory": _draw_inventory(content)
				"progress": _draw_progress(content)
				"tutorial": _draw_tutorial(content)
				"exit": _draw_exit(content)
	_add_back_button()
	GemHud.attach(self, int(ProfileData.get_value("diamonds")))
	_restore_scroll.call_deferred()
	_restore_focus.call_deferred(focused_name)

func _exit_tree() -> void:
	Ui.release()

func _screen_id() -> String:
	return "|".join([page, versus_step, profile_tab, achievement_filter, missions_tab, option_page, status_page, str(world_form), world_tab])

func _remember_scroll(node: Node) -> void:
	for child: Node in node.get_children():
		if child is ScrollContainer and child.has_meta("keep_scroll") and child.has_meta("screen"):
			_scroll_memory["%s/%s" % [child.get_meta("screen"), child.name]] = (child as ScrollContainer).scroll_vertical
		_remember_scroll(child)

func _restore_scroll() -> void:
	var screen := _screen_id()
	var scrollers: Array[Node] = find_children("*", "ScrollContainer", true, false)
	for node: Node in scrollers:
		node.set_meta("screen", screen)
	await get_tree().process_frame
	for node: Node in scrollers:
		if is_instance_valid(node):
			(node as ScrollContainer).scroll_vertical = int(_scroll_memory.get("%s/%s" % [screen, node.name], 0))

## Depois de reconstruir, o foco volta ao mesmo botão; sem ele, vai ao primeiro.
func _restore_focus(node_name: String) -> void:
	if not node_name.is_empty() and not node_name.begins_with("@"):
		var same := find_child(node_name, true, false) as Button
		if same != null and not same.disabled and same.is_inside_tree():
			same.grab_focus()
			return
	_focus_first_control()

func _track_world_time() -> void:
	if page == "world" and world_session == 0:
		world_session = Time.get_ticks_msec()
	elif page != "world" and world_session != 0:
		WorldSaves.add_play_time(selected_slot, int((Time.get_ticks_msec() - world_session) / 1000))
		world_session = 0

func _focus_first_control() -> void:
	# Todas as telas ficam utilizáveis só com teclado/controle, sem exigir clique inicial.
	if page == "versus" and versus_step == "characters":
		var fighter_button := find_child("Fighter_" + versus_cursor, true, false) as Button
		if fighter_button != null and not fighter_button.disabled:
			fighter_button.grab_focus()
			return
	var first := _find_focusable_control(self)
	if first != null:
		first.grab_focus()

func _find_focusable_control(node: Node) -> Control:
	for child: Node in node.get_children():
		if child is Control:
			var candidate := child as Control
			if candidate.focus_mode != Control.FOCUS_NONE:
				if candidate is BaseButton and (candidate as BaseButton).disabled:
					pass
				else:
					return candidate
		var nested := _find_focusable_control(child)
		if nested != null:
			return nested
	return null

func _draw_background(scene: String, dim: bool) -> void:
	var backdrop := ArtBackdrop.new()
	add_child(backdrop)
	backdrop.setup(scene, dim, bool(options_values.get("light", false)) or bool(options_values.get("reduce_fx", false)))

func _make_content(rail: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.anchor_left = 0.0 if rail else 0.045
	box.anchor_right = 0.0 if rail else 0.955
	if rail:
		box.offset_left = 24.0
		var wide := page == "progress" or (page == "options" and option_page != "hub")
		box.offset_right = 24.0 + (540.0 if wide else 270.0)
	box.anchor_top = 0.014
	box.anchor_bottom = 0.90
	box.add_theme_constant_override("separation", 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(box)
	return box

func _make_panel(parent: Control, background: Color = PANEL, border: Color = Color(1, 0.843, 0, 0.52), padding: int = 14) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.set_content_margin(SIDE_LEFT, padding)
	style.set_content_margin(SIDE_RIGHT, padding)
	style.set_content_margin(SIDE_TOP, padding)
	style.set_content_margin(SIDE_BOTTOM, padding)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(box)
	return box

func _title(parent: Control, text: String, size: int = 21, color: Color = GOLD) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("outline_size", 1)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _label(parent: Control, text: String, size: int = 14, color: Color = Color.WHITE, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable, variant: String = "primary", width: float = 260.0, height: float = 48.0) -> Button:
	var face := Color(1.0, 0.80, 0.235)
	var shade := Color(0.725, 0.51, 0.04)
	var ink := Color(0.29, 0.18, 0.0)
	if variant == "ghost":
		face = Color(1.0, 0.91, 0.66)
		shade = Color(0.78, 0.60, 0.24)
		ink = Color(0.35, 0.24, 0.06)
	elif variant == "danger":
		face = Color(1.0, 0.54, 0.40)
		shade = Color(0.76, 0.26, 0.10)
		ink = Color(0.29, 0.07, 0.0)
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", ink)
	b.add_theme_color_override("font_hover_color", ink)
	b.add_theme_color_override("font_pressed_color", ink)
	b.add_theme_color_override("font_focus_color", ink)
	b.add_theme_color_override("font_hover_pressed_color", ink)
	b.add_theme_color_override("font_disabled_color", Color(ink, 0.45))
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.18))
	b.add_theme_constant_override("outline_size", 1)
	var normal := _button_style(face, shade)
	var hover := _button_style(face.lightened(0.07), shade)
	var pressed := _button_style(face.darkened(0.05), shade.darkened(0.1))
	var disabled := _button_style(Color(face, 0.42), Color(shade, 0.42))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	_setup_button_feedback(b)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _button_style(face: Color, shade: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = face
	sb.border_color = Color(0.04, 0.035, 0.03, 0.88)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.shadow_color = shade
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 4)
	sb.set_content_margin(SIDE_LEFT, 30)
	sb.set_content_margin(SIDE_RIGHT, 30)
	sb.set_content_margin(SIDE_TOP, 14)
	sb.set_content_margin(SIDE_BOTTOM, 14)
	return sb

func _button_sound(button: Button) -> void:
	# os retratos da seleção têm os próprios sons (FighterSelect)
	if String(button.name).begins_with("Fighter_"):
		return
	MenuAudio.sfx("ui_back" if String(button.name) in ["Back", "FormBack", "Close", "BackToP1", "NickCancel", "BuyNo"] else "ui_confirm")

func _setup_button_feedback(button: Button) -> void:
	button.pressed.connect(_button_sound.bind(button))
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.set_meta("mf_pointer_inside", false)
	button.set_meta("mf_keyboard_focused", false)
	button.set_meta("mf_feedback_active", false)
	button.mouse_entered.connect(_set_button_pointer_state.bind(button, true))
	button.mouse_exited.connect(_set_button_pointer_state.bind(button, false))
	button.focus_entered.connect(_set_button_focus_state.bind(button, true))
	button.focus_exited.connect(_set_button_focus_state.bind(button, false))

func _set_button_pointer_state(button: Button, is_inside: bool) -> void:
	if not is_instance_valid(button):
		return
	button.set_meta("mf_pointer_inside", is_inside)
	_refresh_button_feedback(button)

func _set_button_focus_state(button: Button, has_focus: bool) -> void:
	if not is_instance_valid(button):
		return
	button.set_meta("mf_keyboard_focused", has_focus)
	_refresh_button_feedback(button)

func _refresh_button_feedback(button: Button) -> void:
	var is_active := bool(button.get_meta("mf_pointer_inside", false)) or bool(button.get_meta("mf_keyboard_focused", false))
	var was_active := bool(button.get_meta("mf_feedback_active", false))
	if is_active == was_active:
		return
	button.set_meta("mf_feedback_active", is_active)

	var loop_tween := (button.get_meta("mf_feedback_tween") if button.has_meta("mf_feedback_tween") else null) as Tween
	if loop_tween != null and loop_tween.is_running():
		loop_tween.kill()
	button.remove_meta("mf_feedback_tween")

	var settle_tween := (button.get_meta("mf_feedback_settle_tween") if button.has_meta("mf_feedback_settle_tween") else null) as Tween
	if settle_tween != null and settle_tween.is_running():
		settle_tween.kill()
	button.remove_meta("mf_feedback_settle_tween")

	# offset_transform só move o desenho: o container continua dono da posição do botão.
	# (Guardar "position" antes do layout assentar jogava o botão focado para fora da tela.)
	button.offset_transform_enabled = true
	button.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	if is_active:
		var tween := button.create_tween()
		tween.set_loops()
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -7.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.045, 1.045), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.set_parallel(false)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -10.0), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.06, 1.06), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(false)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -7.0), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.045, 1.045), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		button.set_meta("mf_feedback_tween", tween)
	else:
		var tween := button.create_tween()
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_position", Vector2.ZERO, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "offset_transform_scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		button.set_meta("mf_feedback_settle_tween", tween)

func _hbox(parent: Control, gap: int = 10) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	return row

func _scroll(parent: Control, height: float = 390.0) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, height)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 7)
	sc.add_child(body)
	return body

func _image(parent: Control, path: String, width: float, height: float, rounded: bool = false) -> TextureRect:
	var image := TextureRect.new()
	if ResourceLoader.exists(path):
		image.texture = load(path)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(width, height)
	image.size = Vector2(width, height)
	image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image

func _progress(parent: Control, label_text: String, value: float, color: Color = GREEN, suffix: String = "") -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	parent.add_child(row)
	var top := _hbox(row, 8)
	_label(top, label_text, 12, Color.WHITE)
	_label(top, "%d%%%s" % [roundi(value * 100.0), suffix], 12, GOLD, true)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = clampf(value, 0, 1) * 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 9)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.12)
	bg.set_corner_radius_all(5)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)

func _add_back_button() -> void:
	if page == "home" or page == "world" or page == "battle":
		return
	var back := Button.new()
	back.text = _t("back")
	back.name = "Back"
	back.custom_minimum_size = Vector2(108, 42)
	back.add_theme_font_override("font", Ui.font(800))
	back.position = Vector2(24, get_viewport_rect().size.y - 66)
	back.z_index = 30
	back.add_theme_font_size_override("font_size", 14)
	back.add_theme_color_override("font_color", GOLD)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.07, 0.60)
	style.border_color = Color(1.0, 0.843, 0.0, 0.70)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin(SIDE_LEFT, 18)
	style.set_content_margin(SIDE_RIGHT, 18)
	back.add_theme_stylebox_override("normal", style)
	back.add_theme_stylebox_override("hover", style)
	back.add_theme_stylebox_override("pressed", style)
	_setup_button_feedback(back)
	back.pressed.connect(_go_back)
	add_child(back)

func _go_back() -> void:
	if _splash != null:
		return
	if page == "versus" and versus_step == "characters":
		versus_pick_side = 1
		versus_armed = false
	if page == "options" and option_page != "hub":
		option_page = "hub"
	elif page == "status" and status_page != "hub":
		status_page = "hub"
	elif page == "versus" and versus_step != "mode":
		if versus_step == "difficulty":
			versus_step = "mode"
		elif versus_step == "characters":
			versus_step = "difficulty" if versus_mode == "cpu" and not training_mode else "mode"
		elif versus_step == "stage":
			versus_step = "characters"
		else:
			versus_step = "stage"
	elif page == "slots" and world_selecting:
		world_selecting = false
	elif page == "slots" and world_form != -2:
		world_form = -2
	elif not navigation_stack.is_empty():
		page = navigation_stack.pop_back()
		world_pause = false
	else:
		page = "home"
	_render()

func _goto(target: String) -> void:
	if target == "home":
		navigation_stack.clear()
	elif page != target:
		navigation_stack.append(page)
	page = target
	world_pause = false
	if target == "options": option_page = "hub"
	if target == "ranking": ranking_confirm = false
	if target == "slots":
		world_form = -2
		world_selecting = false
		world_buy_confirm = false
		world_message = ""
	if target == "status": status_page = "hub"
	if target == "versus":
		versus_step = "characters" if training_mode else "mode"
		versus_pick_side = 1
		versus_cursor = selected_character
		versus_armed = false
		_prepare_versus_cursor()
	if target == "tutorial": tutorial_step = 0
	if target == "ending": ending_step = 0
	_render()

func _set_and_render(field: String, value: Variant) -> void:
	set(field, value)
	_render()

func _set_fields(values: Dictionary, destination: String = "") -> void:
	for field: String in values.keys():
		set(str(field), values[field])
	if destination.is_empty():
		_render()
	else:
		_goto(destination)

func _set_option_and_render(key: String, value: Variant) -> void:
	options_values[key] = value
	_persist_option(key, value)
	_render()

func _persist_option(key: String, value: Variant) -> void:
	var map := {
		"master": ["audio", "master"], "music": ["audio", "music"], "ambient": ["audio", "ambient"], "sfx": ["audio", "sfx"],
		"autosave": ["game", "autosave"], "autosave_interval": ["game", "autosave_interval"],
		"tips": ["game", "tips"], "light": ["game", "light_mode"], "reduce_fx": ["game", "reduce_fx"],
		"fight_tutorial": ["game", "fight_tutorial"], "weather": ["game", "weather"],
		"waves": ["game", "waves"], "night": ["game", "night"], "cutscenes": ["game", "cutscenes"],
		"haptics": ["game", "haptics"], "combo_preset": ["game", "combo_preset"],
		"fullscreen": ["video", "fullscreen"], "vsync": ["video", "vsync"], "show_fps": ["video", "show_fps"]
	}
	if not map.has(key):
		return
	var target: Array = map[key]
	Settings.set_value(str(target[0]), str(target[1]), value)
	Settings.save()
	if key in ["fullscreen", "vsync"]:
		Settings.apply_video()

func _change_language(code: String) -> void:
	if code != lang:
		ProfileData.add_stat("lang_changes", 1)
	lang = code
	Settings.set_value("game", "language", code)
	Settings.save()
	_render()

func _toggle_option(key: String) -> void:
	options_values[key] = not bool(options_values.get(key, false))
	_persist_option(key, options_values[key])
	if key == "show_fps":
		PerfOverlay.set_overlay_visible(bool(options_values[key]))
	_render()

func _select_fighter(id: String, first: bool) -> void:
	if first:
		selected_character = id
	else:
		rival_character = id
	_render()

func _choose_versus_mode(mode: String) -> void:
	versus_mode = mode
	versus_pick_side = 1
	versus_cursor = selected_character
	versus_armed = false
	_prepare_versus_cursor()
	versus_step = "difficulty" if mode == "cpu" else "characters"
	_render()

func _prepare_versus_cursor() -> void:
	var available := _versus_pickable_fighters()
	if available.is_empty():
		return
	if not available.has(versus_cursor):
		versus_cursor = available[0]

func _toggle_item(id: StringName) -> void:
	if versus_picks.has(id):
		versus_picks.erase(id)
	else:
		if versus_picks.size() >= ItemTable.PICK_COUNT:
			versus_picks.pop_front()
		versus_picks.append(id)
	_render()

func _toggle_versus_items() -> void:
	versus_items_on = not versus_items_on
	_render()

func _draw_item_offer() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	versus_offer = BattleItems.draw_offer(rng)
	versus_picks.clear()

func _reroll_items() -> void:
	if versus_rerolls <= 0:
		return
	versus_rerolls -= 1
	_draw_item_offer()
	_render()

func _open_item_step() -> void:
	versus_rerolls = 1
	versus_items_on = true
	_draw_item_offer()
	_set_and_render("versus_step", "items")

func _tutorial_previous() -> void:
	tutorial_step = max(0, tutorial_step - 1)
	_render()

func _tutorial_next() -> void:
	if tutorial_step >= 9:
		_goto("world")
	else:
		tutorial_step += 1
		_render()

func _toggle_pause() -> void:
	world_pause = not world_pause
	_render()

func _pause_resume() -> void:
	world_pause = false
	_render()

func _advance_ending() -> void:
	if ending_step >= 4:
		_goto("home")
	else:
		ending_step += 1
		_render()

func _advance_cutscene() -> void:
	if cutscene_step >= 3:
		_goto("home")
	else:
		cutscene_step += 1
		_render()

func _draw_home(parent: VBoxContainer) -> void:
	_image(parent, "res://assets/images/game-logo-gold.png", 104, 104)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 13)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(actions)
	_button(actions, _t("home_play"), func(): _goto("play"))
	_button(actions, _t("home_profile"), func(): _goto("profile"), "ghost")
	_button(actions, _t("home_options"), func(): _goto("options"))

func _draw_play(parent: VBoxContainer) -> void:
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 11)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(actions)
	_button(actions, _t("play_versus"), func(): _set_fields({"training_mode": false}, "versus"))
	_button(actions, _t("play_story"), func(): _set_fields({"new_world_mode": false}, "slots"))
	_button(actions, _t("play_training"), func(): _set_fields({"training_mode": true, "versus_mode": "cpu", "versus_step": "characters"}, "versus"), "ghost")
	_button(actions, _t("tut_button"), func(): _goto("tutorial"), "ghost")

func _draw_options(parent: VBoxContainer) -> void:
	_sync_options_from_settings()
	var title_key := "options_title"
	match option_page:
		"sound": title_key = "opt_cat_sound"
		"game": title_key = "opt_cat_game"
		"controls": title_key = "opt_cat_controls"
		"language": title_key = "options_language"
		"video": title_key = "opt_cat_video"
		"cutscenes": title_key = "opt_cat_cutscenes"
	_title(parent, _t(title_key), 22)
	if option_page == "hub":
		var hub := VBoxContainer.new()
		hub.custom_minimum_size = Vector2(300, 0)
		hub.add_theme_constant_override("separation", 8)
		hub.alignment = BoxContainer.ALIGNMENT_CENTER
		parent.add_child(hub)
		for entry: Array in [["sound", "opt_cat_sound"], ["video", "opt_cat_video"], ["game", "opt_cat_game"], ["controls", "opt_cat_controls"], ["language", "options_language"], ["cutscenes", "opt_cat_cutscenes"]]:
			var page_id: String = entry[0]
			_button(hub, _t(entry[1]), func(): _set_and_render("option_page", page_id), "primary", 220, 40)
		return

	var panel := _make_panel(parent, Color(0.025, 0.031, 0.094, 0.82), Color(1, 0.843, 0, 0.38), 16)
	panel.custom_minimum_size = Vector2(0, 360)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.custom_minimum_size.x = 360
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 11)
	scroll.add_child(content)
	match option_page:
		"sound":
			_label(content, "AJUSTE OS NÍVEIS DE ÁUDIO", 11, GOLD_LIGHT)
			_add_slider(content, _t("opt_master"), "master")
			_add_slider(content, _t("opt_music"), "music")
			_add_slider(content, _t("opt_ambient"), "ambient")
			_add_slider(content, _t("opt_sfx"), "sfx")
		"game":
			_add_toggle(content, _t("options_autosave"), "autosave")
			_label(content, _t("options_autosave_note"), 10, Color(0.82, 0.85, 0.92))
			var interval := _hbox(content, 7)
			_label(interval, _t("options_autosave_every"), 11, GOLD)
			for seconds: int in [15, 30, 60]:
				_button(interval, "%ds" % seconds, func(): _set_option_and_render("autosave_interval", seconds), "primary" if int(options_values.get("autosave_interval", 30)) == seconds else "ghost", 66, 32)
			for entry: Array in [["opt_tips", "tips"], ["opt_light_mode", "light"], ["opt_reduce_fx", "reduce_fx"], ["opt_fight_tutorial", "fight_tutorial"], ["opt_weather_particles", "weather"], ["opt_wave_anim", "waves"], ["opt_night_dark", "night"], ["opt_short_cutscenes", "cutscenes"]]:
				_add_toggle(content, _t(entry[0]), entry[1])
				if _has_key(str(entry[0]) + "_note"):
					_label(content, _t(str(entry[0]) + "_note"), 10, Color(0.82, 0.85, 0.92))
			var combo := _hbox(content, 8)
			_label(combo, _t("opt_combo_fx"), 11, GOLD_LIGHT)
			var preset := int(options_values.get("combo_preset", ComboManager.DEFAULT_PRESET))
			var preset_name := _t("combo_preset_%d" % preset) if preset > ComboManager.OFF else "OFF"
			_button(combo, preset_name, func(): _set_option_and_render("combo_preset", ComboManager.next_preset(preset)), "ghost", 250, 32)
		"video":
			_label(content, _t("opt_video_note"), 10, Color(0.82, 0.85, 0.92))
			_add_toggle(content, _t("opt_fullscreen"), "fullscreen")
			_add_toggle(content, _t("opt_vsync"), "vsync")
			_add_toggle(content, _t("opt_perf_meter"), "show_fps")
		"controls":
			_draw_key_map(content)
		"language":
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			content.add_child(grid)
			for code: String in LANGUAGES:
				var label: String = str(LANGUAGE_LABELS.get(code, code)) + ("  ✓" if code == lang else "")
				_button(grid, label, func(): _change_language(code), "primary" if code == lang else "ghost", 165, 42)
		"cutscenes":
			_label(content, _t("cutscenes_note"), 11, Color(0.88, 0.9, 1.0))
			for idx in range(4):
				_button(content, ["INTRODUÇÃO", "O RIVAL", "CHEFE", "FINAL"][idx], func(): _open_cutscene(idx), "ghost", 270, 38)

func _add_slider(parent: Control, label_text: String, key: String) -> void:
	_label(parent, label_text, 13, GOLD)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = float(options_values.get(key, 0.75))
	slider.custom_minimum_size = Vector2(300, 24)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float):
		options_values[key] = value
		_persist_option(key, value))
	parent.add_child(slider)

func _add_toggle(parent: Control, label_text: String, key: String) -> void:
	var row := _hbox(parent, 8)
	_label(row, label_text, 12, Color.WHITE)
	var state := bool(options_values.get(key, false))
	_button(row, _t("opt_on") if state else _t("opt_off"), func(): _toggle_option(key), "primary" if state else "ghost", 112, 34)

func _open_cutscene(index: int) -> void:
	cutscene_step = index
	_goto("cutscene")

func _draw_slots() -> void:
	var diamonds := int(ProfileData.get_value("diamonds"))
	if world_selecting:
		_draw_character_select()
	elif world_form == -2:
		WorldViews.list(self, diamonds, world_buy_confirm, world_message)
	else:
		var character := new_world_character
		if world_form >= 0:
			character = str(WorldSaves.world(world_form).get("character", "dogge"))
		var unlocked := ProfileData.is_fighter_unlocked(character)
		WorldViews.form(self, world_form, world_tab, new_world_name, new_world_difficulty, character, unlocked, world_error, _unlock_hint(character))

func _open_world_form(slot: int) -> void:
	world_form = slot
	world_tab = "general"
	world_error = false
	var entry := WorldSaves.world(slot) if slot >= 0 else {}
	new_world_name = str(entry.get("name", ""))
	new_world_difficulty = str(entry.get("difficulty", "medium"))
	if slot < 0:
		new_world_character = "dogge"
	_render()

func _close_world_form() -> void:
	world_form = -2
	_render()

func _submit_world_form() -> void:
	if world_form >= 0:
		world_error = not WorldSaves.update(world_form, {"name": new_world_name, "difficulty": new_world_difficulty})
		if not world_error:
			world_form = -2
		_render()
		return
	var slot := WorldSaves.first_empty(WorldSaves.load_data())
	if slot < 0 or not ProfileData.is_fighter_unlocked(new_world_character):
		return
	if not WorldSaves.create(slot, new_world_name, new_world_difficulty, new_world_character):
		world_error = true
		_render()
		return
	ProfileData.add_stat("worlds", 1)
	ProfileData.add_stat("worlds_created", 1)
	world_form = -2
	selected_slot = slot
	selected_character = new_world_character
	tutorial_step = 0
	_goto("tutorial")

func _play_world(slot: int) -> void:
	var entry := WorldSaves.world(slot)
	if entry.is_empty():
		return
	selected_slot = slot
	selected_character = str(entry.get("character", "dogge"))
	_goto("world")

func _delete_world(slot: int) -> void:
	WorldSaves.delete(slot)
	world_form = -2
	_render()

func _ask_world_slot() -> void:
	var price := WorldSaves.next_price(WorldSaves.load_data())
	var balance := int(ProfileData.get_value("diamonds"))
	if price < 0:
		return
	if balance < price:
		world_message = _t("slots_buy_poor", {"missing": price - balance})
	else:
		world_message = ""
		world_buy_confirm = true
	_render()

func _buy_world_slot() -> void:
	var result := WorldSaves.buy_slot(ProfileData)
	world_buy_confirm = false
	world_message = _t("slots_buy_done") if result == "bought" else _t("slots_buy_max" if result == "max" else "slots_buy_title")
	_render()

func _show_friends_notice() -> void:
	world_message = _t("worlds_friends_unavailable")
	_render()

## Como liberar o personagem: chefe, andar da Torre ou, já liberado, o preço em diamantes.
func _unlock_hint(id: String) -> String:
	for entry: Dictionary in StoryData.roster():
		if str(entry["id"]) != id:
			continue
		var rule: Variant = entry.get("unlock")
		if not ProfileData.is_fighter_earned(id) and rule is Dictionary:
			if str(rule.get("kind", "")) == "boss":
				return _t("char_unlock_boss", {"boss": BossTable.find(str(rule.get("bossId", ""))).get("name", rule.get("bossId", ""))})
			if str(rule.get("kind", "")) == "tower":
				return _t("char_unlock_tower", {"floor": int(rule.get("floor", 10))})
		return _t("char_unlock_buy", {"price": int(entry.get("price", 0))})
	return ""

func _draw_character_select() -> void:
	var select := FighterSelect.new()
	var order := StoryData.order()
	var entries: Array = StoryData.roster().duplicate()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return order.find(a["id"]) < order.find(b["id"]))
	select.roster = entries
	select.names = FIGHTER_NAMES
	select.tr_key = _t
	select.single = true
	select.title_text = _t("char_select_title")
	select.tag_text = _t("char_select_tag")
	select.pool = func(_side: int) -> Array: return entries.map(func(e: Dictionary) -> String: return str(e["id"])).filter(ProfileData.is_fighter_unlocked)
	select.detail = func(id: String, parent: Control) -> void:
		CharacterPanel.build(parent, _t, lang, id, not ProfileData.is_fighter_unlocked(id), _unlock_hint(id), 200.0)
	select.chosen.connect(func(id: String, _second: String) -> void:
		new_world_character = id
		world_selecting = false
		_render(), CONNECT_DEFERRED)
	Ui.stage(self).add_child(select)
	select.open(new_world_character, new_world_character, true)

func _make_mini_card(parent: Control, width: float, height: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, height)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.025, 0.03, 0.09, 0.84)
	sb.border_color = Color(1, 0.843, 0, 0.42)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin(SIDE_LEFT, 8)
	sb.set_content_margin(SIDE_RIGHT, 8)
	sb.set_content_margin(SIDE_TOP, 10)
	sb.set_content_margin(SIDE_BOTTOM, 10)
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	return col

func _draw_versus() -> void:
	match versus_step:
		"mode": VersusViews.mode(self)
		"difficulty": VersusViews.difficulty(self, str(options_values.get("difficulty", "medium")))
		"characters": _draw_fighter_select()
		"stage": VersusViews.stage_select(self, selected_stage, STAGE_COUNT, STAGE_NAMES)
		"items":
			if versus_offer.is_empty():
				_draw_item_offer()
			VersusViews.items(self, versus_offer, versus_picks, versus_items_on, versus_rerolls, lang)

func _draw_fighter_select() -> void:
	var select := FighterSelect.new()
	select.roster = StoryData.roster()
	select.names = FIGHTER_NAMES
	select.tr_key = _t
	select.pool = _pool_for_side
	select.cpu = versus_mode == "cpu" or training_mode
	select.side = versus_pick_side
	select.locked_p1 = versus_locked_p1 if versus_pick_side == 2 else ""
	select.moved.connect(func(side: int, id: String, armed: bool, locked: String) -> void:
		versus_pick_side = side
		versus_cursor = id
		versus_armed = armed
		if not locked.is_empty():
			versus_locked_p1 = locked)
	select.chosen.connect(_on_versus_chosen, CONNECT_DEFERRED)
	Ui.stage(self).add_child(select)
	select.open(versus_cursor, rival_character, versus_armed)

func _pool_for_side(side: int) -> Array[String]:
	var current := versus_pick_side
	versus_pick_side = side
	var list := _versus_pickable_fighters()
	versus_pick_side = current
	return list

func _on_versus_chosen(p1: String, p2: String) -> void:
	selected_character = p1
	rival_character = p2
	versus_locked_p1 = p1
	versus_pick_side = 1
	versus_cursor = p1
	versus_armed = false
	_set_and_render("versus_step", "stage")

func _show_versus_splash() -> void:
	if _splash != null:
		return
	var cpu := versus_mode == "cpu" or training_mode
	var stage_key := "stage_name_%d" % selected_stage
	var stage_label := _t(stage_key) if _has_key(stage_key) else str(STAGE_NAMES[selected_stage - 1])
	_splash = VersusSplash.new()
	add_child(_splash)
	_splash.setup(versus_locked_p1, rival_character, str(FIGHTER_NAMES.get(versus_locked_p1, "")), str(FIGHTER_NAMES.get(rival_character, "")),
		"CPU" if cpu else "P2", selected_stage, stage_label.to_upper(), _t("vs_skip"))
	_splash.done.connect(func() -> void:
		_splash = null
		_start_versus(versus_items_on), CONNECT_DEFERRED)

func _reset_ranking() -> void:
	if ranking_confirm:
		VersusRanking.clear()
	ranking_confirm = not ranking_confirm
	_render()

## Só as partidas livres do Versus entram no ranking.
## Partidas livres vão para o ranking do Versus; andares vencidos, para o da Torre.
func _on_match_recorded(_earned: Dictionary) -> void:
	if battle_screen == null or pending_setup == null:
		return
	var sim := battle_screen.sim
	if pending_setup.kind == BattleSetup.TOWER:
		if sim.match_won_by_player():
			TowerRanking.cleared(tower_run_id, str(ProfileData.get_value("nick")), maxi(1, ProfileData.get_stat("level")), pending_setup.floor_number)
		return
	if pending_setup.kind != BattleSetup.FREE or pending_setup.training:
		return
	var data := VersusRanking.record(VersusRanking.load_data(), String(pending_setup.player_id), String(pending_setup.opponent_id), pending_setup.opponent_is_cpu,
		String(pending_setup.difficulty), sim.match_won_by_player(), sim.tally.rounds_lost(), sim.tally.fight_time)
	VersusRanking.save_data(data)

func _versus_pickable_fighters() -> Array[String]:
	var result: Array[String] = []
	var requires_unlock := versus_pick_side == 1 or versus_mode != "cpu"
	requires_unlock = requires_unlock and not VERSUS_ALL_FIGHTERS
	for fighter_id: String in FIGHTERS:
		if fighter_id in STORY_BOSSES:
			continue
		if requires_unlock and not ProfileData.is_fighter_unlocked(fighter_id):
			continue
		result.append(fighter_id)
	return result

func _fighter_asset_path(fighter_id: String, pose: String) -> String:
	var sprite_path := "res://assets/sprites-v2/%s/%s.png" % [fighter_id, pose]
	if ResourceLoader.exists(sprite_path):
		return sprite_path
	var avatar_path := "res://assets/avatars/%s.png" % fighter_id
	if ResourceLoader.exists(avatar_path):
		return avatar_path
	return "res://assets/images/game-logo-gold.png"

func _has_key(key: String) -> bool:
	var p: Dictionary = i18n.get("pt", {})
	return p.has(key)

func _draw_inventory(parent: VBoxContainer) -> void:
	_title(parent, _t("inventory_title"), 21)
	_label(parent, _t("prototype_preview"), 10, GOLD_LIGHT, true)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 10)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	for item_id: String in SAMPLE_ITEMS:
		var card := _make_mini_card(grid, 118, 106)
		var image_path := "res://assets/items/%s.png" % item_id
		if not ResourceLoader.exists(image_path):
			image_path = "res://assets/icons/%s.png" % item_id
		_image(card, image_path, 42, 42)
		_button(card, item_id.to_upper(), func(): _set_and_render("selected_inventory", item_id), "primary" if selected_inventory == item_id else "ghost", 104, 30)
	var detail := _make_panel(parent, PANEL_SOFT, BLUE, 8)
	_label(detail, selected_inventory.to_upper(), 13, GOLD, true)
	_label(detail, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)


func _draw_missions() -> void:
	var world := WorldSaves.world(selected_slot)
	var character := str(world.get("character", selected_character))
	var done: Array = world.get("missions_done", [])
	var total := ProgressView.percent(ProgressView.values(ProfileData, character, done))
	var list := MissionsView.shell(self, character, done, missions_tab, not world.is_empty(), total)
	if missions_tab == "story":
		MissionsView.story(self, list, character, done, lang)
	else:
		_draw_challenges(list)

## Desafios de chefe e revanche do rival, que já existiam na versão Godot.
func _draw_challenges(parent: VBoxContainer) -> void:
	var rival := _hbox(parent, 10)
	_image(rival, _fighter_asset_path("gadigago", "portrait"), 48, 56)
	_button(rival, _t("rival_challenge_button"), func(): _start_rival(), "primary", 260, 42)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	parent.add_child(grid)
	var beaten: Array = (ProfileData.get_value("sets") as Dictionary).get("bosses", [])
	for boss: Dictionary in BossTable.BOSSES:
		var id := str(boss["id"])
		var cell := _make_mini_card(grid, 166, 138)
		_image(cell, _fighter_asset_path(str(boss["fighter"]), "portrait"), 64, 72)
		_label(cell, ("✔ " if beaten.has(id) else "") + str(boss["name"]), 10, GOLD_LIGHT, true)
		_button(cell, _t("boss_challenge"), func(): _start_boss(id), "ghost", 150, 30)

func _describe_achievement(id: String) -> Dictionary:
	var definition: Dictionary = achievement_catalog.get(id, {})
	if definition.is_empty():
		return {"title": id}
	var rarity := str(definition.get("rarity", "common"))
	return {"head": _t("ach_toast"), "rarity": _rarity_label(rarity), "color": _achievement_rarity_color(rarity),
		"title": _achievement_title(definition), "description": _achievement_description(definition)}

func _draw_progress(parent: VBoxContainer) -> void:
	var world := WorldSaves.world(selected_slot)
	var data := ProgressView.values(ProfileData, str(world.get("character", selected_character)), world.get("missions_done", []))
	ProgressView.build(parent, _t, data, get_viewport_rect().size.y - 265.0)

## "STATUS": coluna lateral com as quatro opções (StatusScreen.tsx).
func _draw_status_hub(parent: VBoxContainer) -> void:
	var head := Ui.row(parent, 12)
	var title := Ui.text(head, _t("status_title"), 22, GOLD, 900)
	title.add_theme_font_override("font", Ui.font(900, 2))
	var points := Ui.text(head, "0 %s" % _t("upgrade_points_abbr"), 12, Color.WHITE, 900)
	points.add_theme_stylebox_override("normal", Ui.box(Color(1, 0.843, 0, 0.16), Color.TRANSPARENT, 0, 6, 8.0, 1.0))
	points.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for entry: Array in [["character", "status_character"], ["skills", "status_skills"], ["power", "status_power"], ["look", "status_visual"]]:
		Ui.button(parent, _t(entry[1]), _set_and_render.bind("status_page", entry[0]), "primary", 260.0, false, "Status_" + str(entry[0]))

func _draw_status_page() -> void:
	if status_page == "skills":
		_draw_skill_tree()
		return
	var column := Ui.column(Ui.stage(self), 8)
	var card := Ui.panel(column, Ui.box(Ui.DARK, Color(1, 0.843, 0, 0.4), 2, 12, 14.0, 12.0))
	card.custom_minimum_size.x = 460
	match status_page:
		"character":
			var character := str(WorldSaves.world(selected_slot).get("character", selected_character))
			var scroller := Ui.scroll(card, "StatusScroll")
			scroller.custom_minimum_size.y = minf(520.0, get_viewport_rect().size.y - 130.0)
			CharacterPanel.build(scroller, _t, lang, character, false, "", 430.0)
		"look":
			var box := Ui.column(card, 8)
			_draw_profile_badge(box, 96)
			Ui.button(box, _t("profile_tab_look"), _set_fields.bind({"profile_tab": "look"}, "profile"), "primary", 260.0, false, "OpenLook")
		_:
			var box := Ui.column(card, 8)
			Ui.text(box, _t("power_title"), 16, GOLD, 900, true)
			Ui.paragraph(box, _t("power_subtitle"), 11, Color("e4e8f5"), 400, true)
			Ui.paragraph(box, _t("prototype_pending"), 11, Color("9fe8ff"), 700, true)

func _draw_skill_tree() -> void:
	var character := str(WorldSaves.world(selected_slot).get("character", selected_character))
	SkillTreeView.build(self, _t, lang, character, selected_skill_id, func(id: String) -> void: _set_and_render("selected_skill_id", id))

## Uma subida começa no primeiro andar escolhido e segue até a derrota ou a saída.
func _start_tower_run(floor_number: int) -> void:
	tower_run_id = "%d-%d" % [int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
	_start_tower(floor_number)

func _draw_profile() -> void:
	var view := get_viewport_rect().size
	var width := minf(940.0, view.x - 24.0)
	var shell := HBoxContainer.new()
	shell.anchor_left = 0.5
	shell.anchor_right = 0.5
	shell.anchor_bottom = 1.0
	shell.offset_left = -width / 2.0
	shell.offset_right = width / 2.0
	shell.offset_top = 14.0
	shell.offset_bottom = -(Ui.BACK_RESERVE + 6.0)
	shell.add_theme_constant_override("separation", 10)
	add_child(shell)
	var side := Ui.panel(shell, Ui.box(Color(0.078, 0.055, 0.024, 0.86), Color(0.73, 0.51, 0.04), 2, 12, 10.0, 12.0))
	side.custom_minimum_size.x = 150
	var card := Ui.column(side, 6)
	_draw_profile_badge(card, 104)
	Ui.text(card, str(ProfileData.get_value("nick")), 17, Color.WHITE, 900, true).clip_text = true
	var edit := Ui.tile(card, Ui.box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 6, 6.0, 2.0), _show_nickname_dialog.bind(false), "EditNick")
	edit.text = "✎ " + _t("profile_nick_edit")
	edit.add_theme_font_override("font", Ui.font(800))
	edit.add_theme_font_size_override("font_size", 12)
	edit.add_theme_color_override("font_color", GOLD)
	edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var currency := Ui.row(card, 6)
	currency.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.image(currency, "res://assets/icons/gem.png", Vector2(22, 22))
	Ui.text(currency, str(ProfileData.get_value("diamonds")), 22, Color(0.55, 0.91, 1.0), 900)
	Ui.text(card, _t("profile_diamond_name"), 10, Color("d8cba4"), 700, true)

	var frame := Ui.panel(shell, Ui.box(Color(0.078, 0.055, 0.024, 0.80), Color(0.73, 0.51, 0.04), 2, 12, 2.0, 2.0))
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var main_column := Ui.column(frame, 0)
	var tabs := Ui.row(main_column, 0)
	for tab: String in ["info", "ach", "look"]:
		var on := profile_tab == tab
		var style := Ui.box(Ui.GOLD_FACE if on else Color.TRANSPARENT, Color(0.73, 0.51, 0.04, 0.6), 0, 8, 4.0, 7.0)
		style.border_width_bottom = 2
		var button := Ui.tile(tabs, style, _set_and_render.bind("profile_tab", tab), "ProfileTab_" + tab)
		button.text = _t("profile_tab_" + tab)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_override("font", Ui.font(900))
		button.add_theme_font_size_override("font_size", 13)
		for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
			button.add_theme_color_override(key, Color("2a1a00") if on else Color.WHITE)
	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side_name: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side_name, 10)
	main_column.add_child(margin)
	var content := Ui.column(margin, 8)
	match profile_tab:
		"info": _draw_profile_info(content)
		"ach": _draw_profile_achievements(content)
		"look": _draw_profile_look(content)

func _profile_scroll(parent: Control, scroll_name: String) -> VBoxContainer:
	var body := Ui.column(Ui.scroll(parent, scroll_name), 6)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return body

func _set_favorite(id: String) -> void:
	ProfileData.set_value("favorite", id)
	_render()

func _draw_profile_info(parent: Control) -> void:
	var body := _profile_scroll(parent, "InfoScroll")
	Ui.text(body, _t("profile_favorite"), 14, GOLD, 900)
	Ui.text(body, _t("profile_favorite_hint"), 11, Color("d8cba4"))
	var favorites := Ui.flow(body, 8)
	var current := str(ProfileData.get_value("favorite"))
	var ids: Array[String] = [""]
	for id: String in FIGHTERS:
		if ProfileData.is_fighter_unlocked(id):
			ids.append(id)
	for id in ids:
		var on := current == id
		var tile := Ui.tile(favorites, Ui.box(Color(1, 0.8, 0.18, 0.18) if on else Color(1, 1, 1, 0.05), GOLD if on else Color(1, 1, 1, 0.12), 2, 8), _set_favorite.bind(id), "Fav_" + id)
		tile.custom_minimum_size = Vector2(62, 72)
		var inner := Ui.fill_tile(tile, 3.0)
		if id.is_empty():
			Ui.paragraph(inner, _t("profile_favorite_none"), 10, Color("d8cba4"), 700, true)
		else:
			Ui.image(inner, "res://assets/avatars/%s.png" % id, Vector2(44, 44))
			var label := Ui.text(inner, str(FIGHTER_NAMES.get(id, id.to_upper())).capitalize(), 9, Color.WHITE, 700, true)
			label.clip_text = true
	Ui.text(body, _t("profile_stats"), 14, GOLD, 900)
	var stats := Ui.flow(body, 8)
	var sets: Dictionary = ProfileData.get_value("sets")
	var unlocked_fighters := FIGHTERS.filter(func(id: String) -> bool: return ProfileData.is_fighter_unlocked(id)).size()
	var roster_size := StoryData.roster().size()
	var entries: Array = [
		["stat_achievements", "%d/%d" % [ProfileData.unlocked_count(), achievement_catalog.size()]],
		["stat_level", str(maxi(1, ProfileData.get_stat("level")))],
		["stat_fights_won", str(ProfileData.get_stat("fights_won"))],
		["stat_versus_wins", str(ProfileData.get_stat("versus_wins"))],
		["stat_tower", str(ProfileData.get_stat("tower_best"))],
		["stat_bosses", "%d/%d" % [(sets.get("bosses", []) as Array).size(), BossTable.BOSSES.size()]],
		["stat_islands", "%d/8" % (sets.get("islands", []) as Array).size()],
		["stat_fighters", "%d/%d" % [mini(unlocked_fighters, roster_size), roster_size]],
		# 19 itens cosméticos existem no original (cosmeticDefs.ts)
		["stat_cosmetics", "%d/19" % ProfileData.get_stat("cosmetics")],
		["stat_worlds", str(ProfileData.get_stat("worlds"))],
		["stat_deaths", str(ProfileData.get_stat("deaths"))],
		["stat_revives", str(ProfileData.get_stat("revives"))],
		["stat_diamonds", str(ProfileData.get_stat("diamonds_earned"))],
	]
	for entry: Array in entries:
		var box := Ui.panel(stats, Ui.box(Color(1, 1, 1, 0.07), Color.TRANSPARENT, 0, 8, 8.0, 4.0))
		box.custom_minimum_size = Vector2(96, 44)
		var inner := Ui.column(box, 0)
		Ui.text(inner, str(entry[1]), 17, Color.WHITE, 900, true)
		Ui.text(inner, _t(entry[0]), 10, Color("cfc6a8"), 600, true)
	Ui.text(body, "%s %s" % [_t("profile_since"), str(ProfileData.get_value("created_at"))], 11, Color("b8b09a"))
	_draw_profile_highlights(body)

func _draw_profile_achievements(parent: Control) -> void:
	var total := achievement_catalog.size()
	var done := ProfileData.unlocked_count()
	var head := Ui.row(parent, 10)
	Ui.text(head, "%d/%d" % [done, total], 16, GOLD, 900)
	Ui.bar(head, float(done) / maxf(1.0, total), GOLD, 8.0)
	var filters := Ui.row(parent, 6)
	for filter_id: String in ["all", "done", "todo"]:
		Ui.chip(filters, _t("ach_filter_" + filter_id), achievement_filter == filter_id, _set_and_render.bind("achievement_filter", filter_id), GOLD, Ui.GOLD_FACE, Color("2a1a00"), "Filter_" + filter_id, 11)
	var list := _profile_scroll(parent, "AchScroll")
	var ids: Array = achievement_catalog.keys()
	var rank := {"common": 0, "uncommon": 1, "rare": 2, "epic": 3, "legendary": 4, "secret": 5}
	var order: Dictionary = {}
	for index in ids.size():
		order[ids[index]] = index
	ids.sort_custom(func(a: String, b: String) -> bool:
		var unlocked_a := ProfileData.is_achievement_unlocked(a)
		if unlocked_a != ProfileData.is_achievement_unlocked(b):
			return unlocked_a
		var rarity_a := int(rank.get(str(achievement_catalog[a].get("rarity", "common")), 0))
		var rarity_b := int(rank.get(str(achievement_catalog[b].get("rarity", "common")), 0))
		return rarity_a < rarity_b if rarity_a != rarity_b else int(order[a]) < int(order[b]))
	for id_value: Variant in ids:
		var id := str(id_value)
		var definition: Dictionary = achievement_catalog[id]
		var unlocked := ProfileData.is_achievement_unlocked(id)
		if (achievement_filter == "done" and not unlocked) or (achievement_filter == "todo" and unlocked):
			continue
		var secret := bool(definition.get("secret", false)) and not unlocked
		_draw_achievement_row(list, id, definition, unlocked, secret)

func _draw_achievement_row(list: VBoxContainer, id: String, definition: Dictionary, unlocked: bool, secret: bool) -> void:
	var rarity := str(definition.get("rarity", "common"))
	var color := _achievement_rarity_color(rarity)
	var style := Ui.box(Color(1, 1, 1, 0.08) if unlocked else Color(1, 1, 1, 0.04), color if unlocked else Color.TRANSPARENT, 2, 10, 8.0, 6.0)
	var card := Ui.panel(list, style)
	card.name = "Ach_" + id
	card.custom_minimum_size.y = 60
	var row := Ui.row(card, 10)
	var icon_box := Ui.panel(row, Ui.box(Color(0, 0, 0, 0.35), Color(color, 1.0 if unlocked else 0.5), 2, 8, 5.0, 5.0))
	icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if secret:
		Ui.text(icon_box, "?", 22, Color("b4b8c6"), 900, true).custom_minimum_size = Vector2(32, 32)
	else:
		var icon := Ui.image(icon_box, "res://assets/achievements/%s.png" % id, Vector2(32, 32))
		icon.modulate = Color.WHITE if unlocked else Color(0.55, 0.55, 0.6)
	var details := Ui.column(row, 1)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	var title_text := _t("ach_secret_title") if secret else _achievement_title(definition)
	Ui.text(details, title_text.to_upper(), 14, Color.WHITE if unlocked else Color("a9a69c"), 900).clip_text = true
	Ui.paragraph(details, _t("ach_secret_hint") if secret else _achievement_description(definition), 11, Color("d8cba4") if unlocked else Color("a9a69c"), 600)
	if not unlocked and not secret:
		var progress: Dictionary = ProfileData.get_achievement_progress(id)
		if not progress.is_empty():
			var line := Ui.row(details, 6)
			var target := maxi(1, int(progress.get("target", 1)))
			Ui.bar(line, float(progress.get("current", 0)) / target, color, 6.0)
			Ui.text(line, "%d/%d" % [int(progress.get("current", 0)), target], 10, Color("c9c4b4"), 800)
	var reward := Ui.column(row, 1)
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.text(reward, _rarity_label(rarity).capitalize(), 10, color, 900).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var gems := Ui.row(reward, 2)
	gems.alignment = BoxContainer.ALIGNMENT_END
	Ui.text(gems, "+%d" % _achievement_reward(rarity), 11, Color("8be9ff"), 900)
	Ui.image(gems, "res://assets/icons/gem.png", Vector2(14, 14))

func _draw_profile_look(parent: Control) -> void:
	var kind := str(profile_look_pick.get("kind", ""))
	var id := str(profile_look_pick.get("id", ""))
	var preview_avatar := id if kind == "avatar" else str(ProfileData.get_value("avatar"))
	var preview_background := id if kind == "background" else str(ProfileData.get_value("background"))
	var preview_frame := id if kind == "frame" else str(ProfileData.get_value("frame"))
	var head := Ui.row(parent, 12)
	_draw_profile_badge(head, 68, preview_avatar, preview_background, preview_frame)
	var intro := Ui.column(head, 1)
	intro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro.alignment = BoxContainer.ALIGNMENT_CENTER
	var balance := Ui.row(intro, 4)
	Ui.image(balance, "res://assets/icons/gem.png", Vector2(18, 18))
	Ui.text(balance, str(ProfileData.get_value("diamonds")), 16, Color.WHITE, 900)
	if not id.is_empty():
		Ui.text(intro, _profile_item_name(id).capitalize(), 13, Color.WHITE, 800)
	Ui.paragraph(intro, profile_look_message if not profile_look_message.is_empty() else _t("look_pick_hint"), 11, Color("d8cba4"))
	var action_label := _t("look_equip")
	var action_disabled := true
	var price := 0
	if not id.is_empty():
		if _profile_item_equipped(kind, id):
			action_label = _t("look_equipped")
		elif ProfileData.owns_profile_item(kind, id):
			action_disabled = false
		else:
			price = _profile_item_price(kind, id)
			action_label = "%s · %d 💎" % [_t("look_buy"), price]
			action_disabled = kind == "avatar" and _profile_avatar_locked(id)
			if action_disabled and profile_look_message.is_empty():
				Ui.paragraph(intro, _t("look_locked_fighter"), 11, Color("ff8c7a"), 700)
	var action := Ui.button(head, action_label, _profile_commit_pick, "primary", 110.0, true, "LookAction")
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.disabled = action_disabled
	parent.add_child(HSeparator.new())

	var body := _profile_scroll(parent, "LookScroll")
	var fighters := PROFILE_AVATAR_PRICES.keys().filter(func(key: String) -> bool: return not key.begins_with("npc_") and key != "sea_beast")
	var memes := PROFILE_AVATAR_PRICES.keys().filter(func(key: String) -> bool: return key.begins_with("npc_") or key == "sea_beast")
	for section: Array in [["look_icon", "look_icon_fighters_hint", fighters], ["look_icon_memes", "look_icon_memes_hint", memes]]:
		Ui.text(body, _t(section[0]), 14, GOLD, 900)
		Ui.paragraph(body, _t(section[1]), 11, Color("d8cba4"))
		var grid := Ui.flow(body, 8)
		for avatar_id: String in section[2]:
			if ResourceLoader.exists("res://assets/avatars/%s.png" % avatar_id):
				_add_profile_look_tile(grid, "avatar", avatar_id, "res://assets/avatars/%s.png" % avatar_id, _profile_avatar_price(avatar_id), _profile_avatar_locked(avatar_id))
	Ui.text(body, _t("look_bg"), 14, GOLD, 900)
	var backgrounds := Ui.flow(body, 8)
	for definition: Dictionary in PROFILE_BACKGROUNDS:
		_add_profile_look_tile(backgrounds, "background", str(definition.id), "", int(definition.price), false)
	Ui.text(body, _t("look_frame"), 14, GOLD, 900)
	var frames := Ui.flow(body, 8)
	for definition: Dictionary in PROFILE_FRAMES:
		_add_profile_look_tile(frames, "frame", str(definition.id), "", int(definition.price), false)

func _add_profile_look_tile(parent: Control, kind: String, id: String, image_path: String, price: int, locked: bool) -> void:
	var owned := ProfileData.owns_profile_item(kind, id)
	var equipped := _profile_item_equipped(kind, id)
	var selected := str(profile_look_pick.get("kind", "")) == kind and str(profile_look_pick.get("id", "")) == id
	var style := Ui.box(Color(1, 0.8, 0.18, 0.16) if equipped else Color.TRANSPARENT, Color.WHITE if selected else Color.TRANSPARENT, 2, 8)
	var tile := Ui.tile(parent, style, _profile_pick.bind(kind, id), "Look_%s_%s" % [kind, id])
	tile.custom_minimum_size = Vector2(66, 82)
	tile.tooltip_text = _profile_item_name(id)
	var inner := Ui.fill_tile(tile, 4.0)
	if kind == "avatar":
		var back := Ui.panel(inner, Ui.box(Color("c79a3c"), Color(0.23, 0.16, 0.07), 2, 10, 2.0, 2.0))
		back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var art := Ui.image(back, image_path, Vector2(48, 48))
		art.modulate = Color(0.45, 0.45, 0.5) if locked else Color.WHITE
	else:
		var holder := Ui.column(inner, 0)
		_draw_profile_badge(holder, 52, "", id if kind == "background" else "", id if kind == "frame" else "")
	var caption := Ui.row(inner, 2)
	caption.alignment = BoxContainer.ALIGNMENT_CENTER
	if equipped:
		Ui.text(caption, "✔", 11, Color.WHITE, 900)
	elif locked:
		Ui.image(caption, "res://assets/icons/lock.png", Vector2(13, 13))
	elif owned or price == 0:
		Ui.text(caption, _t("look_free"), 9, Color("d8cba4"), 800)
	else:
		Ui.text(caption, str(price), 10, Color.WHITE, 900)
		Ui.image(caption, "res://assets/icons/gem.png", Vector2(11, 11))
	_ignore_mouse(inner)

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		_ignore_mouse(child)


## Cartão próprio sobre fundo escuro (NicknameDialog.tsx); `first` é o primeiro acesso.
func _show_nickname_dialog(first: bool = false) -> void:
	var overlay := ColorRect.new()
	overlay.name = "NicknameDialog"
	overlay.color = Color(0, 0, 0, 0.78)
	overlay.z_index = 80
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card := Ui.panel(center, Ui.box(Color("2a1e0c"), Color("ffcd3c"), 3, 14, 22.0, 22.0))
	card.custom_minimum_size.x = 380
	var column := Ui.column(card, 8)
	Ui.text(column, _t("nick_first_title" if first else "nick_edit_title"), 22, GOLD, 900, true)
	Ui.paragraph(column, _t("nick_first_hint" if first else "nick_edit_hint"), 13, Color("e8d9b0"), 400, true)
	var edit := LineEdit.new()
	edit.text = "" if first else str(ProfileData.get_value("nick"))
	edit.placeholder_text = _t("nick_placeholder")
	edit.max_length = 14
	edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	edit.custom_minimum_size.y = 48
	edit.add_theme_font_size_override("font_size", 20)
	edit.add_theme_color_override("font_color", Color("3a2a12"))
	edit.add_theme_color_override("font_placeholder_color", Color("8a7a55"))
	edit.add_theme_color_override("caret_color", Color("3a2a12"))
	edit.add_theme_stylebox_override("normal", Ui.box(Color("fff7dc"), Color("b9820a"), 2, 8, 14.0, 8.0))
	column.add_child(edit)
	var submit := func() -> void:
		var nickname := edit.text.strip_edges()
		if nickname.is_empty():
			return
		ProfileData.set_value("nick", nickname)
		ProfileData.set_stat("nick_set", 1)
		overlay.queue_free()
		_render.call_deferred()
	edit.text_submitted.connect(func(_value: String) -> void: submit.call())
	var confirm := Ui.button(column, _t("nick_confirm"), submit, "primary", 260.0, false, "NickConfirm")
	confirm.disabled = edit.text.strip_edges().is_empty()
	edit.text_changed.connect(func(value: String) -> void: confirm.disabled = value.strip_edges().is_empty())
	if not first:
		Ui.button(column, _t("exit_cancel"), overlay.queue_free, "ghost", 260.0, false, "NickCancel")
	(func() -> void:
		if is_instance_valid(edit) and edit.is_inside_tree():
			edit.grab_focus()).call_deferred()

func _draw_profile_badge(parent: Control, size: float, avatar_override: String = "", background_override: String = "", frame_override: String = "") -> void:
	var frame_id := frame_override if not frame_override.is_empty() else str(ProfileData.get_value("frame"))
	var background_id := background_override if not background_override.is_empty() else str(ProfileData.get_value("background"))
	var avatar_id := avatar_override if not avatar_override.is_empty() else str(ProfileData.get_value("avatar"))
	var frame_def := _profile_find_definition(PROFILE_FRAMES, frame_id)
	var style := StyleBoxFlat.new()
	style.bg_color = _profile_background_color(background_id)
	style.border_color = Color(str(frame_def.get("color", "#3A2A12")))
	style.set_border_width_all(5 if str(frame_def.get("kind", "plain")) == "plain" else 6)
	style.set_corner_radius_all(0 if str(frame_def.get("kind", "plain")) == "pixel" else 12)
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(size, size)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_theme_stylebox_override("panel", style)
	parent.add_child(frame)
	var content := Control.new()
	content.custom_minimum_size = Vector2(size - 14, size - 14)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(content)
	var background_def := _profile_find_definition(PROFILE_BACKGROUNDS, background_id)
	var effect := Control.new()
	effect.set_script(ProfileBackgroundEffectScript)
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(effect)
	var effect_colors: Array[Color] = []
	for color_value: Variant in background_def.get("colors", [background_def.get("color", "#C79A3C")]):
		effect_colors.append(Color(str(color_value)))
	effect.call("configure", str(background_def.get("kind", "solid")), effect_colors)
	var avatar := TextureRect.new()
	var avatar_path := "res://assets/avatars/%s.png" % avatar_id
	if ResourceLoader.exists(avatar_path):
		avatar.texture = load(avatar_path)
	avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(avatar)
	var frame_kind := str(frame_def.get("kind", "plain"))
	var frame_colors: Array = frame_def.get("colors", [frame_def.get("color", "#3A2A12")])
	if frame_kind in ["glow", "rainbow"]:
		var frame_effect := Control.new()
		frame_effect.set_script(ProfileFrameEffectScript)
		frame_effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame_effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(frame_effect)
		var palette: Array[Color] = []
		for color_value: Variant in frame_colors:
			palette.append(Color(str(color_value)))
		frame_effect.call("configure", frame_kind, palette)
	if frame_kind in ["double", "pixel"] and frame_colors.size() > 1:
		var inner_frame := Panel.new()
		inner_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_frame.offset_left = 6
		inner_frame.offset_top = 6
		inner_frame.offset_right = -6
		inner_frame.offset_bottom = -6
		var inner_style := StyleBoxFlat.new()
		inner_style.bg_color = Color(0, 0, 0, 0)
		inner_style.border_color = Color(str(frame_colors[1]))
		inner_style.set_border_width_all(2)
		inner_style.set_corner_radius_all(0 if frame_kind == "pixel" else 8)
		inner_frame.add_theme_stylebox_override("panel", inner_style)
		inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(inner_frame)

func _profile_background_color(id: String) -> Color:
	var definition := _profile_find_definition(PROFILE_BACKGROUNDS, id)
	return Color(str(definition.get("color", "#C79A3C")))

func _profile_find_definition(definitions: Array, id: String) -> Dictionary:
	for definition: Variant in definitions:
		if definition is Dictionary and str(definition.get("id", "")) == id:
			return definition as Dictionary
	return {}

## Avatar de lutador pede o lutador liberado; o do Sea Beast, que não é jogável, pede o chefe vencido.
func _profile_avatar_locked(id: String) -> bool:
	if id == "sea_beast":
		return not (ProfileData.get_value("sets") as Dictionary).get("bosses", []).has("boss_sea_beast")
	return FIGHTERS.has(id) and not ProfileData.is_fighter_unlocked(id)

func _profile_avatar_price(id: String) -> int:
	return int(PROFILE_AVATAR_PRICES.get(id, 8))

func _profile_item_price(kind: String, id: String) -> int:
	if kind == "avatar":
		return _profile_avatar_price(id)
	var definition := _profile_find_definition(PROFILE_BACKGROUNDS if kind == "background" else PROFILE_FRAMES, id)
	return int(definition.get("price", 0))

func _profile_item_equipped(kind: String, id: String) -> bool:
	var field := "avatar" if kind == "avatar" else "background" if kind == "background" else "frame"
	return str(ProfileData.get_value(field)) == id

func _profile_item_name(id: String) -> String:
	if FIGHTER_NAMES.has(id):
		return str(FIGHTER_NAMES[id])
	return id.replace("npc_", "").replace("fx_", "").replace("solid_", "").replace("frame_", "").replace("_", " ").to_upper()

func _profile_pick(kind: String, id: String) -> void:
	profile_look_pick = {"kind": kind, "id": id}
	profile_look_message = ""
	_render()

func _profile_set_category(category: String) -> void:
	profile_look_category = category
	profile_look_pick.clear()
	profile_look_message = ""
	_render()

func _profile_commit_pick() -> void:
	if profile_look_pick.is_empty():
		return
	var kind := str(profile_look_pick.get("kind", ""))
	var id := str(profile_look_pick.get("id", ""))
	if kind == "avatar" and _profile_avatar_locked(id):
		profile_look_message = _t("look_locked_fighter")
		_render()
		return
	if ProfileData.owns_profile_item(kind, id):
		ProfileData.equip_profile_item(kind, id)
		profile_look_message = _t("look_equipped")
	else:
		var result := ProfileData.purchase_profile_item(kind, id, _profile_item_price(kind, id), kind == "avatar" and FIGHTERS.has(id))
		match result:
			"purchased":
				ProfileData.equip_profile_item(kind, id)
				profile_look_message = _t("look_bought")
			"poor": profile_look_message = _t("look_poor")
			"locked": profile_look_message = _t("look_locked_fighter")
			"owned":
				ProfileData.equip_profile_item(kind, id)
				profile_look_message = _t("look_equipped")
			_: profile_look_message = _t("look_pick_hint")
	_render()

func _draw_profile_highlights(parent: Control) -> void:
	var header := _hbox(parent, 8)
	_label(header, _t("profile_achievement_highlights"), 13, GOLD)
	_button(header, _t("profile_achievement_all"), func(): _set_and_render("profile_tab", "ach"), "ghost", 145, 30)
	var rank := {"common": 0, "uncommon": 1, "rare": 2, "epic": 3, "legendary": 4}
	var unlocked_ids: Array[String] = []
	for id_value: String in achievement_catalog.keys():
		var id := str(id_value)
		if ProfileData.is_achievement_unlocked(id):
			unlocked_ids.append(id)
	unlocked_ids.sort_custom(func(a: String, b: String) -> bool:
		var rarity_a := int(rank.get(str(achievement_catalog[a].get("rarity", "common")), 0))
		var rarity_b := int(rank.get(str(achievement_catalog[b].get("rarity", "common")), 0))
		return rarity_a > rarity_b if rarity_a != rarity_b else a < b
	)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	parent.add_child(grid)
	if unlocked_ids.is_empty():
		var empty := _label(grid, _t("profile_achievement_empty"), 10, Color(0.80, 0.82, 0.90))
		empty.custom_minimum_size = Vector2(0, 36)
		return
	for index in range(mini(4, unlocked_ids.size())):
		var id := unlocked_ids[index]
		var definition: Dictionary = achievement_catalog[id]
		var rarity := str(definition.get("rarity", "common"))
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(150, 64)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.text = _achievement_title(definition) + "\n" + _rarity_label(rarity)
		tile.tooltip_text = _achievement_description(definition)
		tile.add_theme_constant_override("icon_max_width", 36)
		var icon_path := "res://assets/achievements/%s.png" % id
		if ResourceLoader.exists(icon_path):
			tile.icon = load(icon_path)
		tile.add_theme_font_size_override("font_size", 8)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.045, 0.05, 0.12, 0.94)
		style.border_color = _achievement_rarity_color(rarity)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("normal", style)
		tile.add_theme_stylebox_override("hover", style)
		tile.add_theme_stylebox_override("pressed", style)
		_setup_button_feedback(tile)
		tile.pressed.connect(func(): _set_and_render("profile_tab", "ach"))
		grid.add_child(tile)

func _load_achievement_catalog() -> void:
	achievement_catalog.clear()
	var file := FileAccess.open("res://data/achievements.json", FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir data/achievements.json")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("data/achievements.json não contém um objeto JSON válido")
		return
	for definition: Variant in parsed.get("achievements", []):
		if definition is Dictionary and definition.has("id"):
			achievement_catalog[str(definition["id"])] = definition

func _achievement_title(definition: Dictionary) -> String:
	var title: Dictionary = definition.get("title", {})
	var fallback_language := "en" if lang in ["es", "fr", "ja"] else "pt"
	return str(title.get(lang, title.get(fallback_language, title.get("pt", definition.get("id", "CONQUISTA")))))

func _achievement_description(definition: Dictionary) -> String:
	var description: Dictionary = definition.get("description", {})
	var fallback_language := "en" if lang in ["es", "fr", "ja"] else "pt"
	return str(description.get(lang, description.get(fallback_language, description.get("pt", ""))))

func _achievement_rarity_color(rarity: String) -> Color:
	return {
		"common": Color("#b8c4d2"),
		"uncommon": Color("#62d18a"),
		"rare": Color("#5da9ff"),
		"epic": Color("#c17cff"),
		"legendary": Color("#ffd34e"),
		"secret": Color("#ff8066")
	}.get(rarity, Color("#b8c4d2"))

func _rarity_label(rarity: String) -> String:
	var labels := {
		"pt": {"common": "COMUM", "uncommon": "INCOMUM", "rare": "RARA", "epic": "ÉPICA", "legendary": "LENDÁRIA", "secret": "SECRETA"},
		"en": {"common": "COMMON", "uncommon": "UNCOMMON", "rare": "RARE", "epic": "EPIC", "legendary": "LEGENDARY", "secret": "SECRET"},
		"es": {"common": "COMÚN", "uncommon": "POCO COMÚN", "rare": "RARO", "epic": "ÉPICO", "legendary": "LEGENDARIO", "secret": "SECRETO"},
		"fr": {"common": "COMMUN", "uncommon": "INHABITUEL", "rare": "RARE", "epic": "ÉPIQUE", "legendary": "LÉGENDAIRE", "secret": "SECRET"},
		"ja": {"common": "一般", "uncommon": "珍しい", "rare": "レア", "epic": "エピック", "legendary": "伝説", "secret": "シークレット"}
	}
	var lang_labels: Dictionary = labels.get(lang, labels["pt"])
	return str(lang_labels.get(rarity, rarity.to_upper()))

func _achievement_reward(rarity: String) -> int:
	return int({"common": 1, "uncommon": 2, "rare": 5, "epic": 10, "legendary": 25, "secret": 50}.get(rarity, 1))

func _draw_controls(parent: VBoxContainer) -> void:
	var panel := _make_panel(parent, Color(0.04, 0.04, 0.09, 0.82), Color(1, 0.843, 0, 0.6), 22)
	_title(panel, _t("controls_title"), 19)
	_label(panel, _t("controls_world"), 14, Color.WHITE)
	_draw_key_map(panel)

func _draw_key_map(parent: Control) -> void:
	for section: String in ["solo", "p1", "p2", "pad"]:
		_label(parent, _t("keys_%s_title" % section), 12, GOLD)
		_label(parent, _t("keys_%s" % section), 11, Color.WHITE)

func _draw_tutorial(parent: VBoxContainer) -> void:
	var total := 10
	var header := _hbox(parent, 6)
	_label(header, "%s · %d/%d" % [_t("tut_title"), tutorial_step + 1, total], 13, GOLD)
	_button(header, _t("tut_skip"), func(): _goto("world"), "ghost", 165, 34)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.55), 18)
	var title := _title(panel, _t("tut_%d_t" % (tutorial_step + 1)), 21)
	var body := _scroll(panel, 250)
	if tutorial_step == 2:
		for key: String in ["jump", "flash", "shield", "strong", "super", "aura", "item"]:
			var row := _hbox(body, 10)
			_label(row, key.to_upper(), 11, GOLD, true)
			_label(row, _t("tut_btn_" + key), 12, Color.WHITE)
	else:
		var text := _t("tut_%d_b" % (tutorial_step + 1))
		for line: String in text.split("\n"):
			_label(body, "• " + line, 13, Color.WHITE)
	var dots := _hbox(panel, 5)
	for idx in range(total):
		_label(dots, "●" if idx == tutorial_step else "·", 13, GOLD if idx == tutorial_step else Color(1, 1, 1, 0.35), true)
	var footer := _hbox(panel, 12)
	if tutorial_step > 0:
		_button(footer, _t("tut_prev"), func(): _tutorial_previous(), "ghost", 175, 40)
	else:
		_label(footer, "", 10)
	var next_text := _t("tut_start") if tutorial_step == total - 1 else _t("tut_next")
	_button(footer, next_text, func(): _tutorial_next(), "primary", 190, 42)

func _draw_exit(parent: VBoxContainer) -> void:
	_title(parent, _t("exit_question"), 20, Color.WHITE)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	parent.add_child(actions)
	_button(actions, _t("exit_confirm"), func(): get_tree().quit(), "danger")
	_button(actions, _t("exit_cancel"), func(): _go_back(), "ghost")

func _draw_world() -> void:
	_draw_stage_background(2)
	_add_world_hud()
	_image(self, "res://assets/avatars/%s.png" % selected_character, 130, 130).position = Vector2(get_viewport_rect().size.x * 0.43, get_viewport_rect().size.y * 0.58)
	var pause := _button(self, "Ⅱ", func(): _toggle_pause(), "ghost", 64, 48)
	pause.position = Vector2(get_viewport_rect().size.x - 92, 20)
	if world_pause:
		_draw_pause_overlay()

func _add_world_hud() -> void:
	var size := get_viewport_rect().size
	var top := PanelContainer.new()
	top.position = Vector2(18, 16)
	top.size = Vector2(300, 120)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.015, 0.02, 0.06, 0.78)
	sb.border_color = Color(1, 0.843, 0, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	top.add_theme_stylebox_override("panel", sb)
	add_child(top)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	top.add_child(v)
	_label(v, FIGHTER_NAMES.get(selected_character, "DOGGE"), 15, GOLD)
	_progress(v, "HP", 0.78, Color(0.95, 0.24, 0.22))
	_progress(v, "ENERGIA", 0.46, GOLD)
	var mission := PanelContainer.new()
	mission.position = Vector2(size.x * 0.37, 18)
	mission.size = Vector2(340, 64)
	var ms := StyleBoxFlat.new()
	ms.bg_color = Color(0.015, 0.02, 0.06, 0.75)
	ms.border_color = Color(1, 0.843, 0, 0.35)
	ms.set_border_width_all(1)
	ms.set_corner_radius_all(8)
	mission.add_theme_stylebox_override("panel", ms)
	add_child(mission)
	_label(mission, _t("missions_title") + "  ·  " + _t("quest_rival_offer"), 11, Color.WHITE, true)
	var coins := _label(self, "◉ 120 MC", 16, GOLD)
	coins.position = Vector2(size.x - 180, 86)

func _draw_stage_background(index: int) -> void:
	var tex_path := "res://assets/legacy-art/stages/stage%d.webp" % index
	if not ResourceLoader.exists(tex_path): tex_path = "res://assets/scenes/scene_tree.webp"
	var bg := TextureRect.new()
	bg.texture = load(tex_path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.035, 0.14)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

func _draw_pause_overlay() -> void:
	var size := get_viewport_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.33
	panel.anchor_right = 0.67
	panel.anchor_top = 0.10
	panel.anchor_bottom = 0.9
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin(SIDE_LEFT, 14)
	sb.set_content_margin(SIDE_RIGHT, 14)
	sb.set_content_margin(SIDE_TOP, 14)
	sb.set_content_margin(SIDE_BOTTOM, 14)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	_title(col, _t("pause_title"), 20)
	_button(col, _t("pause_resume"), func(): _pause_resume())
	_button(col, _t("pause_options"), func(): _goto("options"), "ghost")
	_button(col, _t("pause_inventory"), func(): _goto("inventory"), "ghost")
	_button(col, _t("pause_missions"), func(): _goto("missions"), "ghost")
	_button(col, _t("pause_save"), func(): _goto("slots"), "ghost")
	_button(col, _t("pause_save_exit"), func(): _goto("home"), "danger")

func _start_versus(with_items: bool) -> void:
	var difficulty := StringName(str(options_values.get("difficulty", "medium")))
	var setup := BattleModes.versus(StringName(versus_locked_p1), StringName(rival_character), selected_stage, training_mode or versus_mode == "cpu", difficulty)
	setup.training = training_mode
	if with_items and not versus_offer.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var mine: Array[StringName] = versus_picks.duplicate()
		for item: StringName in versus_offer:
			if mine.size() < ItemTable.PICK_COUNT and not mine.has(item):
				mine.append(item)
		setup.player_items = mine
		setup.opponent_items = BattleItems.draw_offer(rng, ItemTable.PICK_COUNT)
	_start_battle(setup)

func _start_battle(setup: BattleSetup) -> void:
	if setup == null:
		return
	pending_setup = setup
	battle_screen = null
	_goto("battle")

func _open_battle() -> void:
	if pending_setup == null:
		var cpu := training_mode or versus_mode == "cpu"
		pending_setup = BattleModes.versus(StringName(selected_character), StringName(rival_character), selected_stage, cpu, StringName(str(options_values.get("difficulty", "medium"))))
		pending_setup.training = training_mode
	var setup := pending_setup
	var names: Array[String] = [
		str(FIGHTER_NAMES.get(String(setup.player_id), CombatLibrary.fighter(setup.player_id).display_name)),
		str(FIGHTER_NAMES.get(String(setup.opponent_id), CombatLibrary.fighter(setup.opponent_id).display_name)),
	]
	battle_screen = BATTLE_SCENE.instantiate() as BattleScreen
	battle_screen.configure(setup, _t, lang, names)
	battle_screen.play_intro = setup.is_versus()
	battle_screen.paused.connect(_on_battle_paused)
	battle_screen.match_recorded.connect(_on_match_recorded)
	battle_screen.finished.connect(_on_battle_finished, CONNECT_DEFERRED)
	add_child(battle_screen)

func _on_battle_paused() -> void:
	ProfileData.add_stat("pauses", 1)

func _on_battle_finished(action: StringName) -> void:
	if battle_screen == null:
		return
	var setup := pending_setup
	if action == &"rematch":
		_replace_battle(setup)
		return
	if action == &"next_floor":
		var health := minf(1.0, maxf(0.35, battle_screen.player_health_ratio() + 0.35))
		var next := BattleModes.tower(setup.player_id, setup.floor_number + 1, ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins"))
		next.player_hp_ratio = health
		_replace_battle(next)
		return
	var destination := "versus"
	if setup.kind == BattleSetup.TOWER:
		destination = "tower"
	elif setup.kind == BattleSetup.BOSS or setup.kind == BattleSetup.RIVAL:
		destination = "missions"
	_leave_battle(destination)

func _replace_battle(setup: BattleSetup) -> void:
	pending_setup = setup
	battle_screen = null
	_render()

## Volta sem deixar a luta no histórico do botão "voltar".
func _leave_battle(destination: String) -> void:
	pending_setup = null
	battle_screen = null
	if not navigation_stack.is_empty() and navigation_stack.back() == destination:
		navigation_stack.pop_back()
	page = destination
	if destination == "versus":
		versus_step = "characters" if training_mode else "mode"
		versus_pick_side = 1
		versus_cursor = versus_locked_p1
		versus_armed = false
		_prepare_versus_cursor()
	_render()

func _start_tower(floor_number: int) -> void:
	_start_battle(BattleModes.tower(StringName(selected_character), floor_number, ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins")))

func _start_boss(boss_id: String) -> void:
	_start_battle(BattleModes.boss(StringName(selected_character), boss_id))

func _start_rival() -> void:
	_start_battle(BattleModes.rival(StringName(selected_character), ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins")))

func _draw_ending() -> void:
	_draw_stage_background(1 if ending_step % 2 == 0 else 2)
	var size := get_viewport_rect().size

	for idx in range(5):
		var id: String = str(FIGHTERS[(idx + ending_step) % FIGHTERS.size()])
		var img := _image(self, "res://assets/avatars/%s.png" % id, 112, 112)
		img.position = Vector2(120 + idx * (size.x - 240) / 4.0, size.y - 185)

	var caption := _make_mini_card(self, size.x * 0.78, 80)
	caption.get_parent().position = Vector2(size.x * 0.11, 24)
	_title(caption, _t("ending_title") if _has_key("ending_title") else "MEME FIGHTER", 22)
	_label(caption, _t("ending_skip") if ending_step == 0 else _t("quest_final_victory"), 13, Color.WHITE, true)

	var next := _button(self, _t("ending_skip") if ending_step < 4 else _t("ending_back"), func(): _advance_ending(), "primary", 190, 42)
	next.position = Vector2(size.x * 0.5 - 95, size.y - 62)
func _draw_cutscene() -> void:
	_draw_background("battle", true)
	var size := get_viewport_rect().size
	var image := _image(self, "res://assets/avatars/%s.png" % ["dogge", "gadigago", "tank", "shadow_dragon"][cutscene_step % 4], 260, 260)
	image.position = Vector2(size.x * 0.39, size.y * 0.19)
	var panel := _make_mini_card(self, size.x * 0.82, 118)
	panel.get_parent().position = Vector2(size.x * 0.09, size.y - 154)
	_title(panel, ["INTRODUÇÃO", "O RIVAL", "CHEFE", "FINAL"][cutscene_step % 4], 18)
	_label(panel, _t("tut_1_b").split("\n")[0], 12, Color.WHITE, true)
	var next := _button(self, _t("tut_next"), func(): _advance_cutscene(), "ghost", 170, 38)
	next.position = Vector2(size.x - 205, 18)
