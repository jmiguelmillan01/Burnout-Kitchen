class_name HUD
extends CanvasLayer
## Interfaz en partida: comandas con iconos 2D, reloj/puntaje, objeto en mano, cámara, Menú de Pausa y Fin de Turno.

signal camera_cycle_requested()

const ICONS: Dictionary = {
	"plate": preload("res://assets/ui/icons/icon_plate.png"),
	"bun": preload("res://assets/ui/icons/icon_bun.png"),
	"meat_raw": preload("res://assets/ui/icons/icon_meat_raw.png"),
	"meat_cooked": preload("res://assets/ui/icons/icon_meat_cooked.png"),
	"meat_burnt": preload("res://assets/ui/icons/icon_meat_burnt.png"),
	"burger": preload("res://assets/ui/icons/icon_burger.png"),
	"burger_deluxe": preload("res://assets/ui/icons/icon_burger_deluxe.png"),
	"cheese": preload("res://assets/ui/icons/icon_cheese.png"),
	"soda": preload("res://assets/ui/icons/icon_soda.png"),
	"lettuce": preload("res://assets/ui/icons/icon_lettuce.png"),
	"tomato": preload("res://assets/ui/icons/icon_tomato.png"),
	"potato": preload("res://assets/ui/icons/icon_potato.png"),
	"fries_raw": preload("res://assets/ui/icons/icon_fries_raw.png"),
	"fries": preload("res://assets/ui/icons/icon_fries.png"),
	"sausage": preload("res://assets/ui/icons/icon_sausage.png"),
	"hotdog_bun": preload("res://assets/ui/icons/icon_hotdog_bun.png"),
	"hotdog": preload("res://assets/ui/icons/icon_hotdog.png"),
	"salad": preload("res://assets/ui/icons/icon_salad.png"),
	"dough": preload("res://assets/ui/icons/icon_dough.png"),
	"pepperoni": preload("res://assets/ui/icons/icon_pepperoni.png"),
	"pizza_margherita": preload("res://assets/ui/icons/icon_pizza_margherita.png"),
	"pizza_pepperoni": preload("res://assets/ui/icons/icon_pizza_pepperoni.png"),
	"coffee": preload("res://assets/ui/icons/icon_coffee.png"),
	"milkshake": preload("res://assets/ui/icons/icon_milkshake.png"),
	"flame": preload("res://assets/ui/icons/icon_flame.png"),
	"bell": preload("res://assets/ui/icons/icon_bell.png"),
	"timer": preload("res://assets/ui/icons/icon_timer.png"),
}

const SFX_CLICK: AudioStream = preload("res://assets/audio/pickup.wav")

var _order_cards: Dictionary = {}
var _toast_tween: Tween = null
var _is_paused: bool = false

@onready var orders_container: HBoxContainer = $RootControl/TopBar/OrdersContainer
@onready var timer_label: Label = $RootControl/TopBar/RightStats/SignsRow/ClockBadge/ClockHBox/TimerLabel
@onready var score_label: Label = $RootControl/TopBar/RightStats/SignsRow/ScoreBadge/ScoreHBox/ScoreLabel
@onready var pause_hud_btn: Button = $RootControl/TopBar/RightStats/QuickButtonsRow/PauseHudButton
@onready var camera_hud_btn: Button = $RootControl/TopBar/RightStats/QuickButtonsRow/CameraHudButton
@onready var mode_status_badge: PanelContainer = $RootControl/TopBar/RightStats/ModeStatusBadge
@onready var mode_status_label: Label = $RootControl/TopBar/RightStats/ModeStatusBadge/ModeStatusLabel
@onready var combo_badge: PanelContainer = $RootControl/TopBar/RightStats/ComboBadge
@onready var combo_label: Label = $RootControl/TopBar/RightStats/ComboBadge/ComboLabel
@onready var chaos_banner: PanelContainer = $RootControl/ChaosBanner
@onready var chaos_label: Label = $RootControl/ChaosBanner/ChaosLabel
@onready var toast_label: Label = $RootControl/ToastLabel
@onready var held_item_icon: TextureRect = $RootControl/HeldItemBadge/HeldHBox/HeldIcon
@onready var held_item_label: Label = $RootControl/HeldItemBadge/HeldHBox/HeldItemLabel

# Menú de pausa
@onready var pause_overlay: ColorRect = $RootControl/PauseOverlay
@onready var resume_button: Button = $RootControl/PauseOverlay/Center/ClipboardOuter/ClipboardPaper/PauseVBox/ResumeButton
@onready var restart_pause_button: Button = $RootControl/PauseOverlay/Center/ClipboardOuter/ClipboardPaper/PauseVBox/RestartButton
@onready var pause_volume_slider: HSlider = $RootControl/PauseOverlay/Center/ClipboardOuter/ClipboardPaper/PauseVBox/VolumeBox/VolumeRow/VolumeSlider
@onready var pause_volume_label: Label = $RootControl/PauseOverlay/Center/ClipboardOuter/ClipboardPaper/PauseVBox/VolumeBox/VolumeRow/VolumePercent
@onready var main_menu_pause_button: Button = $RootControl/PauseOverlay/Center/ClipboardOuter/ClipboardPaper/PauseVBox/MainMenuButton

# Pantalla de fin de turno
@onready var end_shift_overlay: ColorRect = $RootControl/EndShiftOverlay
@onready var stars_label: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/StarsLabel
@onready var delivered_value: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ReceiptPaper/ReceiptVBox/RowDelivered/Value
@onready var missed_value: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ReceiptPaper/ReceiptVBox/RowMissed/Value
@onready var burnt_value: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ReceiptPaper/ReceiptVBox/RowBurnt/Value
@onready var best_score_label: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ReceiptPaper/ReceiptVBox/BestScoreLabel
@onready var final_score_label: Label = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/FinalScoreBox/FinalScoreLabel
@onready var retry_button: Button = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ButtonsRow/RetryButton
@onready var end_menu_button: Button = $RootControl/EndShiftOverlay/CenterContainer/EndBoard/EndVBox/ButtonsRow/MenuButton

@onready var ui_sfx: AudioStreamPlayer = $UiSfxPlayer


func _ready() -> void:
	pause_overlay.visible = false
	end_shift_overlay.visible = false
	combo_badge.visible = false
	mode_status_badge.visible = false
	chaos_banner.visible = false
	toast_label.modulate.a = 0.0
	held_item_icon.visible = false

	pause_volume_slider.value = GameManager.master_volume * 100.0
	pause_volume_label.text = "%d%%" % int(round(GameManager.master_volume * 100.0))

	GameManager.score_changed.connect(_on_score_changed)
	GameManager.combo_changed.connect(_on_combo_changed)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.orders_updated.connect(_on_orders_updated)
	GameManager.order_completed.connect(_on_order_completed)
	GameManager.order_expired.connect(_on_order_expired)
	GameManager.delivery_failed.connect(_on_delivery_failed)
	GameManager.food_burnt.connect(_on_food_burnt)
	GameManager.shift_started.connect(_on_shift_started)
	GameManager.shift_ended.connect(_on_shift_ended)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.wave_changed.connect(_on_wave_changed)
	GameManager.chaos_event_changed.connect(_on_chaos_event_changed)

	pause_hud_btn.pressed.connect(_on_toggle_pause)
	camera_hud_btn.pressed.connect(_on_camera_button_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	restart_pause_button.pressed.connect(_on_retry_pressed)
	main_menu_pause_button.pressed.connect(_on_main_menu_pressed)
	pause_volume_slider.value_changed.connect(_on_pause_volume_changed)

	retry_button.pressed.connect(_on_retry_pressed)
	end_menu_button.pressed.connect(_on_main_menu_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if end_shift_overlay.visible:
			return
		_on_toggle_pause()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _is_paused or not GameManager.is_shift_active:
		return

	for order: Dictionary in GameManager.active_orders:
		var order_id: int = int(order["id"])
		if not _order_cards.has(order_id):
			continue
		var card_info: Dictionary = _order_cards[order_id]
		var bar: ProgressBar = card_info["bar"] as ProgressBar
		var fill_style: StyleBoxFlat = card_info["fill_style"] as StyleBoxFlat
		var ratio: float = clampf(float(order["time_left"]) / float(order["max_time"]), 0.0, 1.0)
		bar.value = ratio * 100.0

		if ratio > 0.55:
			fill_style.bg_color = Color(0.24, 0.78, 0.34, 1.0)
		elif ratio > 0.25:
			fill_style.bg_color = Color(0.95, 0.72, 0.16, 1.0)
		else:
			var pulse: float = 0.72 + 0.28 * sin(Time.get_ticks_msec() * 0.015)
			fill_style.bg_color = Color(0.95 * pulse, 0.18, 0.16, 1.0)


func set_held_item(item_label: String, icon_key: String) -> void:
	held_item_label.text = item_label
	if icon_key != "" and ICONS.has(icon_key):
		held_item_icon.texture = ICONS[icon_key] as Texture2D
		held_item_icon.visible = true
	else:
		held_item_icon.visible = false


func set_camera_mode_text(mode_name: String) -> void:
	camera_hud_btn.text = "📷 %s (C)" % mode_name


func show_camera_toast(message: String) -> void:
	_show_toast(message, Color(0.98, 0.9, 0.55, 1.0))


func _on_camera_button_pressed() -> void:
	if not _is_paused:
		camera_cycle_requested.emit()


func _on_toggle_pause() -> void:
	_play_ui_click()
	_set_paused(not _is_paused)


func _on_resume_pressed() -> void:
	_play_ui_click()
	_set_paused(false)


func _set_paused(paused: bool) -> void:
	_is_paused = paused
	get_tree().paused = paused
	pause_overlay.visible = paused
	if paused:
		pause_volume_slider.set_value_no_signal(GameManager.master_volume * 100.0)
		pause_volume_label.text = "%d%%" % int(round(GameManager.master_volume * 100.0))
		resume_button.grab_focus()


func _on_pause_volume_changed(val: float) -> void:
	GameManager.set_master_volume(val / 100.0)
	if val > 0.0 and GameManager.is_muted:
		GameManager.set_muted(false)
	pause_volume_label.text = "%d%%" % int(round(val))


func _on_main_menu_pressed() -> void:
	_play_ui_click()
	_is_paused = false
	GameManager.go_to_main_menu()


func _on_shift_started() -> void:
	_set_paused(false)
	end_shift_overlay.visible = false
	chaos_banner.visible = false
	score_label.text = "$0" if GameManager.is_career_mode() else "0 PTS"
	timer_label.modulate = Color.WHITE
	_refresh_mode_status_badge()
	_rebuild_order_cards(GameManager.active_orders)


func _refresh_mode_status_badge() -> void:
	match GameManager.current_mode:
		GameManager.GameMode.CLASSIC:
			mode_status_badge.visible = false
		GameManager.GameMode.SURVIVAL:
			mode_status_badge.visible = true
			var hearts: String = "♥ ".repeat(GameManager.lives) + "♡ ".repeat(maxi(0, GameManager.SURVIVAL_MAX_LIVES - GameManager.lives))
			mode_status_label.text = "%s •  Oleada %d" % [hearts.strip_edges(), GameManager.current_wave]
		GameManager.GameMode.TIME_ATTACK:
			mode_status_badge.visible = true
			mode_status_label.text = "⏱ RUSH (+8s / entrega)"
		GameManager.GameMode.CHAOS:
			mode_status_badge.visible = true
			mode_status_label.text = "⚡ MODO CAOS"
		GameManager.GameMode.ZEN:
			mode_status_badge.visible = true
			mode_status_label.text = "∞ MODO ZEN (Sin estrés)"
		GameManager.GameMode.CAREER:
			mode_status_badge.visible = true
			var q: int = GameManager.get_career_daily_quota()
			var done: int = GameManager.orders_delivered
			var pct: int = GameManager.get_career_progress_percent()
			var ok_mark: String = "✓ " if done >= q else ""
			mode_status_label.text = "Día %d  •  %sMeta: %d/%d  •  Avance %d%%" % [GameManager.career_day, ok_mark, done, q, pct]


func _on_lives_changed(_lives: int, _max_lives: int) -> void:
	_refresh_mode_status_badge()
	if GameManager.current_mode == GameManager.GameMode.SURVIVAL:
		mode_status_badge.scale = Vector2(1.18, 1.18)
		var tw: Tween = create_tween()
		tw.tween_property(mode_status_badge, "scale", Vector2.ONE, 0.22)


func _on_wave_changed(wave: int) -> void:
	_refresh_mode_status_badge()
	if GameManager.current_mode == GameManager.GameMode.SURVIVAL and wave > 1:
		_show_toast("🔥 ¡OLEADA %d! Los clientes llegan más rápido" % wave, Color(1.0, 0.82, 0.24, 1.0))


func _on_chaos_event_changed(event_id: String, title: String, subtitle: String, time_left: float) -> void:
	if event_id == "":
		chaos_banner.visible = false
		return
	var was_hidden: bool = not chaos_banner.visible
	chaos_banner.visible = true
	chaos_label.text = "%s (%ds) — %s" % [title, int(ceil(time_left)), subtitle]
	if was_hidden:
		chaos_banner.scale = Vector2(1.14, 1.14)
		var tw: Tween = create_tween()
		tw.set_trans(Tween.TRANS_BACK)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(chaos_banner, "scale", Vector2.ONE, 0.25)


func _on_score_changed(new_score: int, delta: int, _reason: String) -> void:
	if GameManager.is_career_mode():
		score_label.text = "$%d" % maxi(0, GameManager.career_day_earned)
	else:
		score_label.text = "%d PTS" % new_score
	if delta != 0:
		score_label.scale = Vector2(1.18, 1.18)
		var tw: Tween = create_tween()
		tw.tween_property(score_label, "scale", Vector2.ONE, 0.2)


func _on_combo_changed(streak: int, multiplier: float) -> void:
	if streak < 2:
		combo_badge.visible = false
		return
	combo_badge.visible = true
	var bonus_pct: int = int(round((multiplier - 1.0) * 100.0))
	if streak >= 4:
		combo_label.text = "🔥🔥 ¡EN LLAMAS x%d! (+%d%%)" % [streak, bonus_pct]
	else:
		combo_label.text = "🔥 RACHA x%d (+%d%%)" % [streak, bonus_pct]
	combo_badge.scale = Vector2(1.22, 1.22)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(combo_badge, "scale", Vector2.ONE, 0.25)


func _on_time_changed(time_left: float) -> void:
	if GameManager.current_mode == GameManager.GameMode.ZEN:
		timer_label.text = "∞ ZEN"
		timer_label.modulate = Color(0.75, 1.0, 0.78, 1.0)
		return
	var total_sec: int = int(ceil(time_left)) if GameManager.is_timed_countdown_mode() else int(floor(time_left))
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60
	timer_label.text = "%02d:%02d" % [mins, secs]
	if GameManager.is_timed_countdown_mode() and time_left <= 15.0:
		var pulse: float = 0.65 + 0.35 * absf(sin(Time.get_ticks_msec() * 0.01))
		timer_label.modulate = Color(1.0, 0.32 * pulse, 0.26 * pulse, 1.0)
	else:
		timer_label.modulate = Color.WHITE


func _on_orders_updated(orders: Array[Dictionary]) -> void:
	_rebuild_order_cards(orders)


func _on_order_completed(_order: Dictionary, points: int) -> void:
	if GameManager.is_career_mode():
		_refresh_mode_status_badge()
		_show_toast("¡Pedido entregado! +$%d" % points, Color(0.28, 0.96, 0.42, 1.0))
	else:
		_show_toast("¡Pedido entregado! +%d pts" % points, Color(0.28, 0.96, 0.42, 1.0))


func _on_order_expired(_order: Dictionary) -> void:
	match GameManager.current_mode:
		GameManager.GameMode.TIME_ATTACK:
			_show_toast("¡Se agotó la paciencia! %d pts (-5s)" % GameManager.PENALTY_EXPIRED_ORDER, Color(1.0, 0.34, 0.3, 1.0))
		GameManager.GameMode.SURVIVAL:
			_show_toast("¡Se agotó la paciencia! -1 ♥ (%d pts)" % GameManager.PENALTY_EXPIRED_ORDER, Color(1.0, 0.34, 0.3, 1.0))
		GameManager.GameMode.CAREER:
			_show_toast("¡Cliente molesto! -$12", Color(1.0, 0.34, 0.3, 1.0))
		_:
			_show_toast("¡Se agotó la paciencia! %d pts" % GameManager.PENALTY_EXPIRED_ORDER, Color(1.0, 0.34, 0.3, 1.0))


func _on_delivery_failed(reason: String) -> void:
	if GameManager.current_mode == GameManager.GameMode.ZEN:
		_show_toast("%s (Modo Zen: sin penalización)" % reason, Color(0.95, 0.78, 0.32, 1.0))
	elif GameManager.current_mode == GameManager.GameMode.SURVIVAL:
		_show_toast("%s (-1 ♥ • %d pts)" % [reason, GameManager.PENALTY_WRONG_DELIVERY], Color(1.0, 0.38, 0.28, 1.0))
	elif GameManager.is_career_mode():
		_show_toast("%s (-$8)" % reason, Color(1.0, 0.38, 0.28, 1.0))
	else:
		_show_toast("%s (%d pts)" % [reason, GameManager.PENALTY_WRONG_DELIVERY], Color(1.0, 0.38, 0.28, 1.0))


func _on_food_burnt(_world_pos: Vector3) -> void:
	_show_toast("¡Se quemó la comida! Tírala a la basura.", Color(1.0, 0.56, 0.18, 1.0))


func _on_shift_ended(summary: Dictionary) -> void:
	_set_paused(false)
	delivered_value.text = "%d" % int(summary["orders_delivered"])
	missed_value.text = "%d" % int(summary["orders_missed"])
	burnt_value.text = "%d" % int(summary["items_burnt"])

	if bool(summary.get("is_career", false)):
		var quota_met: bool = bool(summary.get("career_quota_met", false))
		var day_num: int = int(summary.get("career_day", 1))
		var quota: int = int(summary.get("career_quota", 4))
		var earned: int = int(summary.get("career_day_earned", 0))
		var bonus: int = int(summary.get("career_quota_bonus", 0))
		var total_cash: int = int(summary.get("career_cash_total", 0))
		var pct: int = int(summary.get("career_progress_pct", 0))
		var rank: String = String(summary.get("career_rank", "Puesto Callejero"))
		var stars: int = 3 if (quota_met and int(summary["orders_missed"]) == 0) else (2 if quota_met else 1)
		stars_label.text = "★".repeat(stars) + "☆".repeat(3 - stars)
		var meta_txt: String = ("¡Día %d superado! Bono +$%d" % [day_num, bonus]) if quota_met else ("Meta %d/%d no alcanzada (conservas tus ganancias)" % [int(summary["orders_delivered"]), quota])
		best_score_label.text = "%s\nAvance Carrera: %d%% (%s)  •  Caja total: $%d" % [meta_txt, pct, rank, total_cash]
		final_score_label.text = "GANADO HOY: +$%d" % (earned + bonus)
		retry_button.text = "★  TIENDA / SIGUIENTE DÍA"
	else:
		var final_score: int = int(summary["score"])
		var stars: int = 0
		if final_score >= 900:
			stars = 3
		elif final_score >= 500:
			stars = 2
		elif final_score >= 200:
			stars = 1
		stars_label.text = "★".repeat(stars) + "☆".repeat(3 - stars)
		var lvl_name: String = String(summary.get("level_name", "Cocina"))
		var mode_name: String = String(summary.get("mode_name", "Clásico"))
		var streak_best: int = int(summary.get("best_combo", 0))
		var extra_wave: String = ("  •  Oleada %d" % int(summary.get("wave_reached", 1))) if GameManager.current_mode == GameManager.GameMode.SURVIVAL else ""
		best_score_label.text = "Récord %s (%s): %d PTS  •  Racha x%d%s" % [mode_name, lvl_name, int(summary["best_score"]), streak_best, extra_wave]
		final_score_label.text = "PUNTAJE FINAL: %d PTS" % final_score
		retry_button.text = "↻  REINTENTAR"

	end_shift_overlay.visible = true
	retry_button.grab_focus()


func _on_retry_pressed() -> void:
	_play_ui_click()
	_is_paused = false
	if GameManager.is_career_mode() and end_shift_overlay.visible:
		GameManager.open_career_hub_on_menu = true
		GameManager.go_to_main_menu()
		return
	GameManager.restart_shift()


func _rebuild_order_cards(orders: Array[Dictionary]) -> void:
	for child: Node in orders_container.get_children():
		child.queue_free()
	_order_cards.clear()

	for order: Dictionary in orders:
		var card: PanelContainer = _create_order_card(order)
		orders_container.add_child(card)


func _create_order_card(order: Dictionary) -> PanelContainer:
	var is_vip: bool = bool(order.get("is_vip", false))
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(162, 134)

	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color(1.0, 0.96, 0.78, 0.98) if is_vip else Color(0.98, 0.95, 0.87, 0.97)
	card_style.border_color = Color(0.95, 0.68, 0.08, 1.0) if is_vip else Color(0.42, 0.26, 0.14, 1.0)
	card_style.set_border_width_all(4 if is_vip else 3)
	card_style.border_width_bottom = 6 if is_vip else 5
	card_style.set_corner_radius_all(10)
	card_style.content_margin_left = 8
	card_style.content_margin_right = 8
	card_style.content_margin_top = 6
	card_style.content_margin_bottom = 8
	card_style.shadow_color = Color(0.1, 0.05, 0.02, 0.28)
	card_style.shadow_size = 5
	card_style.shadow_offset = Vector2(0, 3)
	card.add_theme_stylebox_override("panel", card_style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	# Pinza metálica (o corona VIP) arriba de la comanda
	var clip: Panel = Panel.new()
	clip.custom_minimum_size = Vector2(48, 10)
	clip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var clip_style: StyleBoxFlat = StyleBoxFlat.new()
	clip_style.bg_color = Color(0.98, 0.76, 0.16, 1.0) if is_vip else Color(0.64, 0.68, 0.72, 1.0)
	clip_style.border_color = Color(0.55, 0.34, 0.04, 1.0) if is_vip else Color(0.3, 0.33, 0.36, 1.0)
	clip_style.set_border_width_all(1)
	clip_style.set_corner_radius_all(4)
	clip.add_theme_stylebox_override("panel", clip_style)
	vbox.add_child(clip)

	# Encabezado: #ID / VIP + icono principal
	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_theme_constant_override("separation", 6)
	vbox.add_child(top_row)

	var id_lbl: Label = Label.new()
	id_lbl.text = "👑 VIP×2" if is_vip else ("#%d" % int(order["id"]))
	id_lbl.add_theme_font_size_override("font_size", 14 if is_vip else 15)
	id_lbl.add_theme_color_override("font_color", Color(0.76, 0.42, 0.02, 1.0) if is_vip else Color(0.44, 0.28, 0.16, 1.0))
	top_row.add_child(id_lbl)

	var icon_key: String = String(order.get("icon", "burger"))
	var main_tex: TextureRect = TextureRect.new()
	main_tex.texture = (ICONS.get(icon_key, ICONS["burger"])) as Texture2D
	main_tex.custom_minimum_size = Vector2(44, 44)
	main_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	main_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_row.add_child(main_tex)

	var name_lbl: Label = Label.new()
	name_lbl.text = String(order.get("label", "Clásica")) + (" (+15s)" if is_vip else "")
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(0.68, 0.32, 0.02, 1.0) if is_vip else Color(0.28, 0.16, 0.08, 1.0))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(name_lbl)

	# Fila de ingredientes dinámicos (escala compacta si hay 4-5 ingredientes)
	var ing_row: HBoxContainer = HBoxContainer.new()
	ing_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ing_row.add_theme_constant_override("separation", 2)
	vbox.add_child(ing_row)

	var ing_list: Array = order.get("ingredients", ["bun", "meat_cooked"])
	var ico_sz: int = 20 if ing_list.size() >= 4 else 24
	for idx: int in range(ing_list.size()):
		if idx > 0 and ing_list.size() <= 3:
			var plus_lbl: Label = Label.new()
			plus_lbl.text = "+"
			plus_lbl.add_theme_font_size_override("font_size", 13)
			plus_lbl.add_theme_color_override("font_color", Color(0.32, 0.2, 0.12, 1.0))
			ing_row.add_child(plus_lbl)
		var key: String = String(ing_list[idx])
		if ICONS.has(key):
			var ing_tex: TextureRect = TextureRect.new()
			ing_tex.texture = ICONS[key] as Texture2D
			ing_tex.custom_minimum_size = Vector2(ico_sz, ico_sz)
			ing_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ing_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ing_row.add_child(ing_tex)

	# Fila de paciencia: icono reloj + barra
	var bar_row: HBoxContainer = HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 5)
	vbox.add_child(bar_row)

	var timer_ico: TextureRect = TextureRect.new()
	timer_ico.texture = ICONS["timer"] as Texture2D
	timer_ico.custom_minimum_size = Vector2(18, 18)
	timer_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	timer_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bar_row.add_child(timer_ico)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = clampf(float(order["time_left"]) / float(order["max_time"]), 0.0, 1.0) * 100.0

	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.84, 0.78, 0.68, 1.0)
	bg_style.border_color = Color(0.42, 0.26, 0.14, 1.0)
	bg_style.set_border_width_all(1)
	bg_style.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg_style)

	var fill_style: StyleBoxFlat = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.24, 0.78, 0.34, 1.0)
	fill_style.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fill_style)
	bar_row.add_child(bar)

	_order_cards[int(order["id"])] = {
		"card": card,
		"bar": bar,
		"fill_style": fill_style,
	}
	return card


func _show_toast(message: String, color: Color) -> void:
	toast_label.text = message
	toast_label.modulate = Color(color.r, color.g, color.b, 1.0)
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.45)


func _play_ui_click() -> void:
	ui_sfx.stream = SFX_CLICK
	ui_sfx.pitch_scale = randf_range(0.96, 1.06)
	ui_sfx.play()
