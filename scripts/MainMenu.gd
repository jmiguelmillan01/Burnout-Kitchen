extends Node3D
## Menú Principal de Burnout Kitchen: escena 3D viva de fondo + menú principal, Cómo Jugar y Opciones.

const SFX_CLICK: AudioStream = preload("res://assets/audio/pickup.wav")
const SFX_BELL: AudioStream = preload("res://assets/audio/bell.wav")

var _time: float = 0.0
var _cam_base_pos: Vector3 = Vector3.ZERO
var _confirm_reset_career: bool = false
var _career_shop_filter: String = "all"

@onready var camera: Camera3D = $Camera3D
@onready var chef_showcase: Node3D = $Diorama/ChefShowcase
@onready var hero_burger: FoodItem = $Diorama/HeroBurger
@onready var title_box: Control = $MenuCanvas/Root/LeftColumn/TitleBox
@onready var career_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/CareerButton
@onready var career_summary_label: Label = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/CareerSummaryPill/CareerSummaryLabel
@onready var play_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/PlayButton
@onready var quick_summary_label: Label = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/QuickSummaryPill/QuickSummaryLabel
@onready var how_to_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/UtilityRow/HowToPlayButton
@onready var options_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/UtilityRow/OptionsButton
@onready var quit_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/QuitButton
@onready var mute_button: Button = $MenuCanvas/Root/MuteButton

# Pantalla dedicada de Modo Carrera (Mi Negocio + Tienda de Expansión + % Avance)
@onready var career_hub_overlay: ColorRect = $MenuCanvas/Root/CareerHubOverlay
@onready var career_title_label: Label = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/HeaderRow/TitleLabel
@onready var career_cash_label: Label = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/HeaderRow/CashPill/CashLabel
@onready var career_progress_label: Label = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ProgressBox/ProgVBox/ProgressLabel
@onready var career_progress_bar: ProgressBar = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ProgressBox/ProgVBox/ProgressBar
@onready var career_shop_hint: Label = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopHint
@onready var tab_all_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopTabsRow/TabAllBtn
@onready var tab_menu_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopTabsRow/TabMenuBtn
@onready var tab_venue_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopTabsRow/TabVenueBtn
@onready var tab_staff_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopTabsRow/TabStaffBtn
@onready var career_shop_grid: GridContainer = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/ShopScroll/ShopGrid
@onready var career_back_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/CareerActionsRow/BackCareerBtn
@onready var career_reset_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/CareerActionsRow/ResetCareerBtn
@onready var career_start_btn: Button = $MenuCanvas/Root/CareerHubOverlay/Center/Card/VBox/CareerActionsRow/StartCareerDayBtn

# Pantalla dedicada de selección de partida (Restaurante + Modo + Dificultad)
@onready var play_setup_overlay: ColorRect = $MenuCanvas/Root/PlaySetupOverlay
@onready var lvl_1_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/LevelsRow/Lvl1Btn
@onready var lvl_2_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/LevelsRow/Lvl2Btn
@onready var lvl_3_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/LevelsRow/Lvl3Btn
@onready var lvl_4_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/LevelsRow/Lvl4Btn
@onready var level_desc_label: Label = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/LevelDescLabel
@onready var mode_classic_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModesRow/ModeClassicBtn
@onready var mode_survival_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModesRow/ModeSurvivalBtn
@onready var mode_rush_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModesRow/ModeRushBtn
@onready var mode_chaos_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModesRow/ModeChaosBtn
@onready var mode_zen_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModesRow/ModeZenBtn
@onready var mode_desc_label: Label = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ModeDescLabel
@onready var diff_relaxed_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/DifficultyRow/DiffRelaxedBtn
@onready var diff_normal_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/DifficultyRow/DiffNormalBtn
@onready var diff_burnout_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/DifficultyRow/DiffBurnoutBtn
@onready var record_label: Label = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/RecordPill/RecordLabel
@onready var back_setup_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ActionsRow/BackFromSetupButton
@onready var start_shift_btn: Button = $MenuCanvas/Root/PlaySetupOverlay/Center/Card/VBox/ActionsRow/StartShiftButton

@onready var how_to_overlay: ColorRect = $MenuCanvas/Root/HowToPlayOverlay
@onready var how_to_close_btn: Button = $MenuCanvas/Root/HowToPlayOverlay/Center/Card/VBox/CloseHowToButton

@onready var options_overlay: ColorRect = $MenuCanvas/Root/OptionsOverlay
@onready var volume_slider: HSlider = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/VolumeRow/VolumeSlider
@onready var volume_value_label: Label = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/VolumeRow/VolumeValueLabel
@onready var mute_check: CheckButton = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/MuteCheck
@onready var music_check: CheckButton = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/MusicCheck
@onready var fullscreen_check: CheckButton = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/FullscreenCheck
@onready var test_sound_btn: Button = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/TestSoundButton
@onready var options_close_btn: Button = $MenuCanvas/Root/OptionsOverlay/Center/Card/VBox/CloseOptionsButton

@onready var sfx_player: AudioStreamPlayer = $SfxPlayer


func _ready() -> void:
	get_tree().paused = false
	_cam_base_pos = camera.position

	# Configurar la hamburguesa heroica del escaparate
	hero_burger.setup(FoodItem.ItemType.BURGER_DELUXE, FoodItem.CookState.COOKED)

	career_hub_overlay.visible = false
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false

	# Estilo personalizado para la barra de avance de Campaña
	var prog_bg: StyleBoxFlat = StyleBoxFlat.new()
	prog_bg.bg_color = Color(0.84, 0.77, 0.65, 1.0)
	prog_bg.set_corner_radius_all(8)
	prog_bg.set_border_width_all(2)
	prog_bg.border_color = Color(0.5, 0.34, 0.18, 1.0)
	career_progress_bar.add_theme_stylebox_override("background", prog_bg)
	var prog_fill: StyleBoxFlat = StyleBoxFlat.new()
	prog_fill.bg_color = Color(0.22, 0.74, 0.28, 1.0)
	prog_fill.set_corner_radius_all(7)
	career_progress_bar.add_theme_stylebox_override("fill", prog_fill)

	# Sincronizar controles de audio y pantalla
	volume_slider.value = GameManager.master_volume * 100.0
	volume_value_label.text = "%d%%" % int(round(GameManager.master_volume * 100.0))
	mute_check.button_pressed = GameManager.is_muted
	music_check.button_pressed = GameManager.music_enabled
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_update_mute_button_text()
	_refresh_difficulty_ui()
	_refresh_career_ui()

	# Conectar botones principales
	career_button.pressed.connect(_on_career_pressed)
	career_back_btn.pressed.connect(_on_close_modals)
	career_reset_btn.pressed.connect(_on_reset_career_pressed)
	career_start_btn.pressed.connect(_on_start_career_day_pressed)
	tab_all_btn.pressed.connect(_on_shop_filter.bind("all"))
	tab_menu_btn.pressed.connect(_on_shop_filter.bind("menu"))
	tab_venue_btn.pressed.connect(_on_shop_filter.bind("venue"))
	tab_staff_btn.pressed.connect(_on_shop_filter.bind("staff"))
	play_button.pressed.connect(_on_play_pressed)
	lvl_1_btn.pressed.connect(_on_select_level.bind(1))
	lvl_2_btn.pressed.connect(_on_select_level.bind(2))
	lvl_3_btn.pressed.connect(_on_select_level.bind(3))
	lvl_4_btn.pressed.connect(_on_select_level.bind(4))
	mode_classic_btn.pressed.connect(_on_select_mode.bind(GameManager.GameMode.CLASSIC))
	mode_survival_btn.pressed.connect(_on_select_mode.bind(GameManager.GameMode.SURVIVAL))
	mode_rush_btn.pressed.connect(_on_select_mode.bind(GameManager.GameMode.TIME_ATTACK))
	mode_chaos_btn.pressed.connect(_on_select_mode.bind(GameManager.GameMode.CHAOS))
	mode_zen_btn.pressed.connect(_on_select_mode.bind(GameManager.GameMode.ZEN))
	diff_relaxed_btn.pressed.connect(_on_select_difficulty.bind(GameManager.Difficulty.RELAXED))
	diff_normal_btn.pressed.connect(_on_select_difficulty.bind(GameManager.Difficulty.NORMAL))
	diff_burnout_btn.pressed.connect(_on_select_difficulty.bind(GameManager.Difficulty.BURNOUT))
	how_to_button.pressed.connect(_on_how_to_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	mute_button.pressed.connect(_on_quick_mute_pressed)

	# Conectar modales
	back_setup_btn.pressed.connect(_on_close_modals)
	start_shift_btn.pressed.connect(_on_start_shift_pressed)
	how_to_close_btn.pressed.connect(_on_close_modals)
	options_close_btn.pressed.connect(_on_close_modals)
	volume_slider.value_changed.connect(_on_volume_changed)
	mute_check.toggled.connect(_on_mute_toggled)
	music_check.toggled.connect(_on_music_toggled)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	test_sound_btn.pressed.connect(_on_test_sound_pressed)

	# Animación sutil al pasar el ratón por los botones
	for btn: Button in [career_button, play_button, how_to_button, options_button, quit_button]:
		btn.mouse_entered.connect(_play_click)

	if GameManager.open_career_hub_on_menu:
		GameManager.open_career_hub_on_menu = false
		_on_career_pressed()
	else:
		career_button.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	# Respiración suave de cámara sobre el diorama 3D
	camera.position.x = _cam_base_pos.x + sin(_time * 0.45) * 0.14
	camera.position.y = _cam_base_pos.y + cos(_time * 0.6) * 0.06
	# El chef se balancea alegremente y la hamburguesa gira lentamente
	chef_showcase.position.y = absf(sin(_time * 3.0)) * 0.035
	hero_burger.rotation.y += delta * 0.75
	# Ligero pulso en el título
	title_box.position.y = sin(_time * 2.2) * 3.5


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if career_hub_overlay.visible or play_setup_overlay.visible or how_to_overlay.visible or options_overlay.visible:
			_on_close_modals()
			get_viewport().set_input_as_handled()


func _on_career_pressed() -> void:
	_play_click()
	_confirm_reset_career = false
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false
	career_hub_overlay.visible = true
	_refresh_career_ui()
	career_start_btn.grab_focus()


func _on_start_career_day_pressed() -> void:
	_play_bell()
	GameManager.set_mode(GameManager.GameMode.CAREER)
	GameManager.start_game_scene()


func _on_reset_career_pressed() -> void:
	if not _confirm_reset_career:
		_confirm_reset_career = true
		career_reset_btn.text = "¿Seguro? Clic otra vez"
		_play_click()
		return
	_confirm_reset_career = false
	GameManager.reset_career()
	_play_click()
	_refresh_career_ui()


func _on_shop_filter(filter_id: String) -> void:
	_play_click()
	_career_shop_filter = filter_id
	_refresh_career_ui()


func _on_buy_career_upgrade(upgrade_id: String) -> void:
	var prev_stage: int = GameManager.get_career_stage()
	if GameManager.buy_career_upgrade(upgrade_id):
		_play_bell()
		var new_stage: int = GameManager.get_career_stage()
		_refresh_career_ui()
		if new_stage > prev_stage:
			career_shop_hint.text = "★ ¡AMPLIASTE TU LOCAL A ETAPA %d/5: %s! ¡Abre el día para verlo!" % [new_stage + 1, GameManager.get_career_rank_title().to_upper()]
	else:
		_play_click()
		_refresh_career_ui()


func _refresh_career_ui() -> void:
	var pct: int = GameManager.get_career_progress_percent()
	var stage: int = GameManager.get_career_stage()
	var rank: String = GameManager.get_career_rank_title()
	var total_u: int = GameManager.CAREER_UPGRADES.size()
	var owned_u: int = GameManager.career_unlocked.size()
	var quota: int = GameManager.get_career_daily_quota()

	tab_all_btn.button_pressed = _career_shop_filter == "all"
	tab_menu_btn.button_pressed = _career_shop_filter == "menu"
	tab_venue_btn.button_pressed = _career_shop_filter == "venue"
	tab_staff_btn.button_pressed = _career_shop_filter == "staff"

	career_summary_label.text = "Día %d  •  Avance: %d%%  •  $%d  (%s)" % [GameManager.career_day, pct, GameManager.career_cash, rank]
	career_title_label.text = "MI NEGOCIO  —  DÍA %d  (%s)" % [GameManager.career_day, rank]
	career_cash_label.text = "Caja: $%d  •  Vendidos: %d" % [GameManager.career_cash, GameManager.career_total_delivered]
	career_progress_label.text = "Avance de Campaña: %d%%  (%d / %d)  •  Local Etapa %d / 5" % [pct, owned_u, total_u, stage + 1]
	career_progress_bar.value = float(pct)
	career_shop_hint.text = "Local actual: Etapa %d/5 (%s) — ¡Tu restaurante crece físicamente al 15%%, 40%%, 70%% y 95%%!" % [stage + 1, rank]
	career_reset_btn.text = "Reiniciar Carrera" if not _confirm_reset_career else "¿Seguro? Clic otra vez"
	career_start_btn.text = "▶  ABRIR DÍA %d  (Meta: %d pedidos)" % [GameManager.career_day, quota]

	# Reconstruir tarjetas de la Tienda de Expansión según filtro
	for child: Node in career_shop_grid.get_children():
		child.queue_free()

	for upg: Dictionary in GameManager.CAREER_UPGRADES:
		var cat: String = String(upg["category"])
		if _career_shop_filter == "menu" and cat != "menu":
			continue
		if _career_shop_filter == "venue" and cat != "venue":
			continue
		if _career_shop_filter == "staff" and (cat != "staff" and cat != "upgrade"):
			continue

		var uid: String = String(upg["id"])
		var owned: bool = GameManager.has_career_upgrade(uid)
		var chk: Dictionary = GameManager.can_buy_career_upgrade(uid)
		var can_buy: bool = bool(chk["ok"])
		var btn_text: String = String(chk["reason"])

		var item_panel: PanelContainer = PanelContainer.new()
		item_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var p_style: StyleBoxFlat = StyleBoxFlat.new()
		if owned:
			p_style.bg_color = Color(0.88, 0.95, 0.84, 1.0)
			p_style.border_color = Color(0.24, 0.62, 0.28, 1.0)
		elif can_buy:
			p_style.bg_color = Color(1.0, 0.96, 0.84, 1.0)
			p_style.border_color = Color(0.88, 0.48, 0.12, 1.0)
		else:
			p_style.bg_color = Color(0.92, 0.87, 0.78, 0.95)
			p_style.border_color = Color(0.62, 0.50, 0.36, 1.0)
		p_style.set_border_width_all(2)
		p_style.set_corner_radius_all(10)
		p_style.content_margin_left = 12
		p_style.content_margin_right = 12
		p_style.content_margin_top = 8
		p_style.content_margin_bottom = 8
		item_panel.add_theme_stylebox_override("panel", p_style)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		item_panel.add_child(vb)

		var top: HBoxContainer = HBoxContainer.new()
		vb.add_child(top)

		var name_lbl: Label = Label.new()
		var cat_tag: String = "[MENÚ] "
		if cat == "venue":
			cat_tag = "[LOCAL] "
		elif cat == "staff":
			cat_tag = "[PERSONAL] "
		elif cat == "upgrade":
			cat_tag = "[CHEF] "
		name_lbl.text = cat_tag + String(upg["name"])
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", Color(0.22, 0.12, 0.05, 1.0))
		top.add_child(name_lbl)

		var price_lbl: Label = Label.new()
		price_lbl.text = "✓" if owned else ("$%d" % int(upg["cost"]))
		price_lbl.add_theme_font_size_override("font_size", 15)
		price_lbl.add_theme_color_override("font_color", Color(0.14, 0.56, 0.2, 1.0) if (owned or can_buy) else Color(0.55, 0.25, 0.14, 1.0))
		top.add_child(price_lbl)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = String(upg["desc"])
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.36, 0.24, 0.14, 1.0))
		vb.add_child(desc_lbl)

		var buy_btn: Button = Button.new()
		buy_btn.custom_minimum_size = Vector2(0, 32)
		buy_btn.text = "✓ COMPRADO" if owned else btn_text
		buy_btn.disabled = owned or not can_buy
		buy_btn.add_theme_font_size_override("font_size", 13)
		var b_style: StyleBoxFlat = StyleBoxFlat.new()
		if owned:
			b_style.bg_color = Color(0.28, 0.66, 0.32, 0.9)
		elif can_buy:
			b_style.bg_color = Color(0.90, 0.34, 0.12, 1.0)
		else:
			b_style.bg_color = Color(0.74, 0.68, 0.58, 0.9)
		b_style.set_corner_radius_all(8)
		buy_btn.add_theme_stylebox_override("normal", b_style)
		buy_btn.add_theme_stylebox_override("hover", b_style)
		buy_btn.add_theme_stylebox_override("pressed", b_style)
		buy_btn.add_theme_stylebox_override("disabled", b_style)
		var txt_col: Color = Color(1, 1, 1, 1) if (owned or can_buy) else Color(0.32, 0.22, 0.14, 1.0)
		buy_btn.add_theme_color_override("font_color", txt_col)
		buy_btn.add_theme_color_override("font_hover_color", txt_col)
		buy_btn.add_theme_color_override("font_disabled_color", txt_col)
		buy_btn.pressed.connect(_on_buy_career_upgrade.bind(uid))
		vb.add_child(buy_btn)

		career_shop_grid.add_child(item_panel)


func _on_play_pressed() -> void:
	_play_click()
	if GameManager.is_career_mode():
		GameManager.set_mode(GameManager.GameMode.CLASSIC)
	career_hub_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false
	play_setup_overlay.visible = true
	_refresh_difficulty_ui()
	start_shift_btn.grab_focus()


func _on_start_shift_pressed() -> void:
	_play_bell()
	GameManager.start_game_scene()


func _on_how_to_pressed() -> void:
	_play_click()
	career_hub_overlay.visible = false
	play_setup_overlay.visible = false
	options_overlay.visible = false
	how_to_overlay.visible = true
	how_to_close_btn.grab_focus()


func _on_options_pressed() -> void:
	_play_click()
	career_hub_overlay.visible = false
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = true
	options_close_btn.grab_focus()


func _on_quit_pressed() -> void:
	_play_click()
	get_tree().quit()


func _on_close_modals() -> void:
	_play_click()
	_confirm_reset_career = false
	career_hub_overlay.visible = false
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false
	career_button.grab_focus()


func _on_quick_mute_pressed() -> void:
	GameManager.set_muted(not GameManager.is_muted)
	mute_check.set_pressed_no_signal(GameManager.is_muted)
	_update_mute_button_text()
	if not GameManager.is_muted:
		_play_click()


func _on_volume_changed(val: float) -> void:
	GameManager.set_master_volume(val / 100.0)
	volume_value_label.text = "%d%%" % int(round(val))
	_update_mute_button_text()


func _on_mute_toggled(toggled_on: bool) -> void:
	GameManager.set_muted(toggled_on)
	_update_mute_button_text()


func _on_music_toggled(toggled_on: bool) -> void:
	_play_click()
	GameManager.set_music_enabled(toggled_on)


func _on_select_level(level_id: int) -> void:
	_play_click()
	GameManager.set_level(level_id)
	_refresh_difficulty_ui()


func _on_select_mode(mode: GameManager.GameMode) -> void:
	_play_click()
	GameManager.set_mode(mode)
	_refresh_difficulty_ui()


func _on_select_difficulty(diff: GameManager.Difficulty) -> void:
	_play_click()
	GameManager.set_difficulty(diff)
	_refresh_difficulty_ui()


func _refresh_difficulty_ui() -> void:
	lvl_1_btn.button_pressed = GameManager.current_level == 1
	lvl_2_btn.button_pressed = GameManager.current_level == 2
	lvl_3_btn.button_pressed = GameManager.current_level == 3
	lvl_4_btn.button_pressed = GameManager.current_level == 4
	mode_classic_btn.button_pressed = GameManager.current_mode == GameManager.GameMode.CLASSIC
	mode_survival_btn.button_pressed = GameManager.current_mode == GameManager.GameMode.SURVIVAL
	mode_rush_btn.button_pressed = GameManager.current_mode == GameManager.GameMode.TIME_ATTACK
	mode_chaos_btn.button_pressed = GameManager.current_mode == GameManager.GameMode.CHAOS
	mode_zen_btn.button_pressed = GameManager.current_mode == GameManager.GameMode.ZEN
	diff_relaxed_btn.button_pressed = GameManager.difficulty == GameManager.Difficulty.RELAXED
	diff_normal_btn.button_pressed = GameManager.difficulty == GameManager.Difficulty.NORMAL
	diff_burnout_btn.button_pressed = GameManager.difficulty == GameManager.Difficulty.BURNOUT
	var lvl: Dictionary = GameManager.get_level_info()
	var m_info: Dictionary = GameManager.get_mode_info()
	var best: int = GameManager.get_best_score_for_mode_and_level(GameManager.current_mode, GameManager.current_level)
	level_desc_label.text = "%s — %s" % [String(lvl["name"]), String(lvl["subtitle"])]
	mode_desc_label.text = "%s  %s" % [String(m_info["icon"]), String(m_info["subtitle"])]
	quick_summary_label.text = "%s  •  %s  •  %s" % [String(lvl["name"]), String(m_info["name"]), GameManager.get_difficulty_label()]
	if GameManager.current_mode == GameManager.GameMode.ZEN:
		record_label.text = "∞ Modo Práctica Libre en %s" % String(lvl["name"])
	else:
		record_label.text = "★ Récord %s (%s): %d PTS" % [String(m_info["name"]), String(lvl["name"]), best]


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	_play_click()
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _on_test_sound_pressed() -> void:
	_play_bell()


func _update_mute_button_text() -> void:
	var muted: bool = GameManager.is_muted or GameManager.master_volume <= 0.001
	mute_button.text = "🔇 Silenciado" if muted else "🔊 Sonido ON"


func _play_click() -> void:
	sfx_player.stream = SFX_CLICK
	sfx_player.pitch_scale = randf_range(0.96, 1.06)
	sfx_player.play()


func _play_bell() -> void:
	sfx_player.stream = SFX_BELL
	sfx_player.pitch_scale = 1.0
	sfx_player.play()
