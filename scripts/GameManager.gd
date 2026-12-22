extends Node
## Autoload global que controla el turno, puntaje, generación de pedidos y eventos del juego.

signal score_changed(new_score: int, delta: int, reason: String)
signal combo_changed(streak: int, multiplier: float)
signal floating_text_requested(world_pos: Vector3, text: String, color: Color)
signal delivery_celebrated(world_pos: Vector3, combo: int)
signal time_changed(time_left: float)
signal orders_updated(orders: Array[Dictionary])
signal order_completed(order: Dictionary, points: int)
signal order_expired(order: Dictionary)
signal delivery_failed(reason: String)
signal food_burnt(world_pos: Vector3)
signal sfx_requested(sfx_name: String)
signal music_setting_changed(enabled: bool)
signal shift_started()
signal shift_ended(summary: Dictionary)

enum Difficulty {
	RELAXED,
	NORMAL,
	BURNOUT,
}

const SAVE_PATH: String = "user://burnout_save.cfg"
const SHIFT_DURATION: float = 120.0
const MAX_ACTIVE_ORDERS: int = 4
const ORDER_SPAWN_MIN: float = 10.0
const ORDER_SPAWN_MAX: float = 12.0
const ORDER_PATIENCE: float = 35.0

const DIFFICULTY_CONFIG: Dictionary = {
	Difficulty.RELAXED: {
		"label": "Tranquilo",
		"spawn_min": 12.0,
		"spawn_max": 15.0,
		"patience_mult": 1.35,
		"points_mult": 1.0,
	},
	Difficulty.NORMAL: {
		"label": "Normal",
		"spawn_min": 10.0,
		"spawn_max": 12.0,
		"patience_mult": 1.0,
		"points_mult": 1.0,
	},
	Difficulty.BURNOUT: {
		"label": "¡Burnout!",
		"spawn_min": 6.5,
		"spawn_max": 8.5,
		"patience_mult": 0.8,
		"points_mult": 1.25,
	},
}

const POINTS_DELIVERY_BASE: int = 100
const POINTS_DELIVERY_MAX_BONUS: int = 50
const PENALTY_WRONG_DELIVERY: int = -25
const PENALTY_EXPIRED_ORDER: int = -50

var score: int = 0
var best_score: int = 0
var best_scores: Dictionary = {
	Difficulty.RELAXED: 0,
	Difficulty.NORMAL: 0,
	Difficulty.BURNOUT: 0,
}
var difficulty: Difficulty = Difficulty.NORMAL
var combo_streak: int = 0
var best_combo: int = 0
var time_left: float = SHIFT_DURATION
var is_shift_active: bool = false
var master_volume: float = 0.85
var is_muted: bool = false
var music_enabled: bool = true

var active_orders: Array[Dictionary] = []
var orders_delivered: int = 0
var orders_missed: int = 0
var items_burnt: int = 0
var wrong_deliveries: int = 0

var _next_order_id: int = 1
var _spawn_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_ensure_input_map()
	_load_save_data()
	set_master_volume(master_volume)


func _process(delta: float) -> void:
	if not is_shift_active:
		return

	time_left = maxf(0.0, time_left - delta)
	time_changed.emit(time_left)

	if time_left <= 0.0:
		_finish_shift()
		return

	# Actualizar paciencia de cada pedido activo
	var expired_indices: Array[int] = []
	for i: int in range(active_orders.size()):
		var order: Dictionary = active_orders[i]
		order["time_left"] = float(order["time_left"]) - delta
		if float(order["time_left"]) <= 0.0:
			expired_indices.append(i)

	if not expired_indices.is_empty():
		expired_indices.reverse()
		for idx: int in expired_indices:
			var expired: Dictionary = active_orders[idx]
			active_orders.remove_at(idx)
			orders_missed += 1
			_reset_combo()
			_add_score(PENALTY_EXPIRED_ORDER, "Pedido perdido")
			order_expired.emit(expired)
			play_sfx("error")
		orders_updated.emit(active_orders)

	# Generación periódica de pedidos según dificultad (máximo 4 activos)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		if active_orders.size() < MAX_ACTIVE_ORDERS:
			_spawn_order()
		var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
		_spawn_timer = _rng.randf_range(float(cfg["spawn_min"]), float(cfg["spawn_max"]))


func start_shift() -> void:
	score = 0
	combo_streak = 0
	best_combo = 0
	time_left = SHIFT_DURATION
	is_shift_active = true
	active_orders.clear()
	orders_delivered = 0
	orders_missed = 0
	items_burnt = 0
	wrong_deliveries = 0
	_next_order_id = 1

	shift_started.emit()
	score_changed.emit(score, 0, "")
	combo_changed.emit(0, 1.0)
	time_changed.emit(time_left)

	# Generar un primer pedido inmediatamente para arrancar el ritmo
	_spawn_order()
	var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
	_spawn_timer = _rng.randf_range(float(cfg["spawn_min"]), float(cfg["spawn_max"]))


func restart_shift() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func start_game_scene() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")


func go_to_main_menu() -> void:
	get_tree().paused = false
	is_shift_active = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_audio_settings()
	_save_data()


func set_muted(muted: bool) -> void:
	is_muted = muted
	_apply_audio_settings()
	_save_data()


func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	music_setting_changed.emit(enabled)
	_save_data()


func set_difficulty(new_diff: Difficulty) -> void:
	difficulty = new_diff
	best_score = int(best_scores.get(difficulty, 0))


func get_best_score_for(diff: Difficulty) -> int:
	return int(best_scores.get(diff, 0))


func get_difficulty_label() -> String:
	return String(DIFFICULTY_CONFIG[difficulty]["label"])


func _apply_audio_settings() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx < 0:
		bus_idx = 0
	var silent: bool = is_muted or master_volume <= 0.001
	AudioServer.set_bus_mute(bus_idx, silent)
	if not silent:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(master_volume))


func try_deliver(recipe_id: String, world_pos: Vector3 = Vector3.ZERO) -> bool:
	if not is_shift_active:
		return false

	# Buscar el pedido más antiguo que coincida con la receta
	for i: int in range(active_orders.size()):
		var order: Dictionary = active_orders[i]
		if String(order["recipe"]) == recipe_id:
			var remaining_ratio: float = clampf(
				float(order["time_left"]) / float(order["max_time"]),
				0.0,
				1.0
			)
			var base_pts: int = int(order.get("base_points", POINTS_DELIVERY_BASE))
			var time_bonus: int = int(round(remaining_ratio * float(POINTS_DELIVERY_MAX_BONUS)))

			combo_streak += 1
			best_combo = maxi(best_combo, combo_streak)
			var mult: float = get_combo_multiplier() * float(DIFFICULTY_CONFIG[difficulty]["points_mult"])
			var total_points: int = int(round(float(base_pts + time_bonus) * mult))

			active_orders.remove_at(i)
			orders_delivered += 1
			_add_score(total_points, "¡Entrega perfecta!")
			combo_changed.emit(combo_streak, mult)
			order_completed.emit(order, total_points)
			orders_updated.emit(active_orders)
			play_sfx("bell")

			if world_pos != Vector3.ZERO:
				var popup_txt: String = "+%d PTS" % total_points
				if combo_streak >= 2:
					popup_txt += "  (x%d!)" % combo_streak
				floating_text_requested.emit(world_pos + Vector3(0, 1.85, 0), popup_txt, Color(0.32, 1.0, 0.45, 1.0))
				delivery_celebrated.emit(world_pos + Vector3(0, 1.35, 0), combo_streak)

			if active_orders.is_empty():
				_spawn_timer = minf(_spawn_timer, 2.2)
			return true

	penalize_wrong_delivery("No hay pedido para ese plato", world_pos)
	return false


func get_combo_multiplier() -> float:
	if combo_streak >= 4:
		return 2.0
	if combo_streak == 3:
		return 1.5
	if combo_streak == 2:
		return 1.25
	return 1.0


func _reset_combo() -> void:
	if combo_streak > 0:
		combo_streak = 0
		combo_changed.emit(0, 1.0)


func penalize_wrong_delivery(reason: String, world_pos: Vector3 = Vector3.ZERO) -> void:
	if not is_shift_active:
		return
	wrong_deliveries += 1
	_reset_combo()
	_add_score(PENALTY_WRONG_DELIVERY, reason)
	delivery_failed.emit(reason)
	if world_pos != Vector3.ZERO:
		floating_text_requested.emit(world_pos + Vector3(0, 1.75, 0), "%d PTS" % PENALTY_WRONG_DELIVERY, Color(1.0, 0.3, 0.25, 1.0))
	play_sfx("error")


func notify_food_burnt(world_pos: Vector3) -> void:
	items_burnt += 1
	_reset_combo()
	food_burnt.emit(world_pos)
	floating_text_requested.emit(world_pos + Vector3(0, 1.75, 0), "¡QUEMADA!", Color(1.0, 0.32, 0.2, 1.0))
	play_sfx("error")


func play_sfx(sfx_name: String) -> void:
	sfx_requested.emit(sfx_name)


func _spawn_order() -> void:
	var recipe_pool: Array[Dictionary] = [
		{
			"recipe": "BURGER",
			"label": "Clásica",
			"ingredients": ["bun", "meat_cooked"],
			"base_points": 100,
			"patience": ORDER_PATIENCE,
		},
		{
			"recipe": "CHEESEBURGER",
			"label": "Con Queso",
			"ingredients": ["bun", "meat_cooked", "cheese"],
			"base_points": 140,
			"patience": ORDER_PATIENCE + 5.0,
		},
		{
			"recipe": "SODA",
			"label": "Refresco",
			"ingredients": ["soda"],
			"base_points": 70,
			"patience": 24.0,
		},
	]

	# El primer pedido siempre es una Hamburguesa Clásica; luego mezcla dinámica de las 3 recetas
	var pick: Dictionary
	if _next_order_id == 1:
		pick = recipe_pool[0]
	else:
		var roll: float = _rng.randf()
		if roll < 0.42:
			pick = recipe_pool[0]
		elif roll < 0.78:
			pick = recipe_pool[1]
		else:
			pick = recipe_pool[2]

	var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
	var pat: float = float(pick["patience"]) * float(cfg["patience_mult"])
	var order: Dictionary = {
		"id": _next_order_id,
		"recipe": pick["recipe"],
		"label": pick["label"],
		"ingredients": pick["ingredients"],
		"base_points": pick["base_points"],
		"time_left": pat,
		"max_time": pat,
	}
	_next_order_id += 1
	active_orders.append(order)
	orders_updated.emit(active_orders)


func _add_score(delta: int, reason: String) -> void:
	score += delta
	score_changed.emit(score, delta, reason)


func _finish_shift() -> void:
	is_shift_active = false
	var prev_best: int = int(best_scores.get(difficulty, 0))
	if score > prev_best:
		best_scores[difficulty] = score
		_save_data()
	best_score = int(best_scores.get(difficulty, 0))
	play_sfx("shift_end")
	var summary: Dictionary = {
		"score": score,
		"best_score": best_score,
		"difficulty_label": get_difficulty_label(),
		"orders_delivered": orders_delivered,
		"orders_missed": orders_missed,
		"items_burnt": items_burnt,
		"wrong_deliveries": wrong_deliveries,
		"best_combo": best_combo,
	}
	shift_ended.emit(summary)


func _save_data() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("audio", "volume", master_volume)
	cfg.set_value("audio", "muted", is_muted)
	cfg.set_value("audio", "music", music_enabled)
	cfg.set_value("scores", "relaxed", int(best_scores.get(Difficulty.RELAXED, 0)))
	cfg.set_value("scores", "normal", int(best_scores.get(Difficulty.NORMAL, 0)))
	cfg.set_value("scores", "burnout", int(best_scores.get(Difficulty.BURNOUT, 0)))
	cfg.save(SAVE_PATH)


func _load_save_data() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = float(cfg.get_value("audio", "volume", 0.85))
	is_muted = bool(cfg.get_value("audio", "muted", false))
	music_enabled = bool(cfg.get_value("audio", "music", true))
	best_scores[Difficulty.RELAXED] = int(cfg.get_value("scores", "relaxed", 0))
	best_scores[Difficulty.NORMAL] = int(cfg.get_value("scores", "normal", 0))
	best_scores[Difficulty.BURNOUT] = int(cfg.get_value("scores", "burnout", 0))
	best_score = int(best_scores.get(difficulty, 0))


func _ensure_input_map() -> void:
	var bindings: Dictionary = {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E, KEY_SPACE],
		"pause": [KEY_ESCAPE, KEY_P],
		"switch_camera": [KEY_C, KEY_TAB],
		"dash": [KEY_SHIFT],
	}
	for action_name: String in bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var keys: Array = bindings[action_name]
		if InputMap.action_get_events(action_name).is_empty():
			for key_code: int in keys:
				var ev: InputEventKey = InputEventKey.new()
				ev.keycode = key_code as Key
				ev.physical_keycode = key_code as Key
				InputMap.action_add_event(action_name, ev)

	var mouse_bindings: Dictionary = {
		"pick_up": MOUSE_BUTTON_LEFT,
		"place_down": MOUSE_BUTTON_RIGHT,
		"dash": MOUSE_BUTTON_RIGHT,
	}
	for action_name: String in mouse_bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			var mev: InputEventMouseButton = InputEventMouseButton.new()
			mev.button_index = mouse_bindings[action_name] as MouseButton
			InputMap.action_add_event(action_name, mev)
