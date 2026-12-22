extends Node3D
## Menú Principal de Burnout Kitchen: escena 3D viva de fondo + menú principal, Cómo Jugar y Opciones.

const SFX_CLICK: AudioStream = preload("res://assets/audio/pickup.wav")
const SFX_BELL: AudioStream = preload("res://assets/audio/bell.wav")

var _time: float = 0.0
var _cam_base_pos: Vector3 = Vector3.ZERO

@onready var camera: Camera3D = $Camera3D
@onready var chef_showcase: Node3D = $Diorama/ChefShowcase
@onready var hero_burger: FoodItem = $Diorama/HeroBurger
@onready var title_box: Control = $MenuCanvas/Root/LeftColumn/TitleBox
@onready var play_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/PlayButton
@onready var quick_summary_label: Label = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/QuickSummaryPill/QuickSummaryLabel
@onready var how_to_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/HowToPlayButton
@onready var options_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/OptionsButton
@onready var quit_button: Button = $MenuCanvas/Root/LeftColumn/MenuBoard/BoardVBox/QuitButton
@onready var mute_button: Button = $MenuCanvas/Root/MuteButton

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

	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false

	# Sincronizar controles de audio y pantalla
	volume_slider.value = GameManager.master_volume * 100.0
	volume_value_label.text = "%d%%" % int(round(GameManager.master_volume * 100.0))
	mute_check.button_pressed = GameManager.is_muted
	music_check.button_pressed = GameManager.music_enabled
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_update_mute_button_text()
	_refresh_difficulty_ui()

	# Conectar botones principales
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
	for btn: Button in [play_button, how_to_button, options_button, quit_button]:
		btn.mouse_entered.connect(_play_click)

	play_button.grab_focus()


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
		if play_setup_overlay.visible or how_to_overlay.visible or options_overlay.visible:
			_on_close_modals()
			get_viewport().set_input_as_handled()


func _on_play_pressed() -> void:
	_play_click()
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
	play_setup_overlay.visible = false
	options_overlay.visible = false
	how_to_overlay.visible = true
	how_to_close_btn.grab_focus()


func _on_options_pressed() -> void:
	_play_click()
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = true
	options_close_btn.grab_focus()


func _on_quit_pressed() -> void:
	_play_click()
	get_tree().quit()


func _on_close_modals() -> void:
	_play_click()
	play_setup_overlay.visible = false
	how_to_overlay.visible = false
	options_overlay.visible = false
	play_button.grab_focus()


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
