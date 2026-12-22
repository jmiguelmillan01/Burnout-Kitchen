extends Node
## Autoload global que controla los 4 niveles de cocina, catálogo de 11 recetas, pedidos VIP, puntaje, rachas y guardado.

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
signal lives_changed(lives: int, max_lives: int)
signal wave_changed(wave: int)
signal chaos_event_changed(event_id: String, title: String, subtitle: String, time_left: float)
signal career_updated()

enum Difficulty {
	RELAXED,
	NORMAL,
	BURNOUT,
}

enum GameMode {
	CLASSIC,
	SURVIVAL,
	TIME_ATTACK,
	CHAOS,
	ZEN,
	CAREER,
}

const MODE_CONFIG: Dictionary = {
	GameMode.CLASSIC: {
		"name": "Clásico",
		"icon": "★",
		"subtitle": "Turno de 2:00 min — Suma puntos y consigue 3 estrellas",
	},
	GameMode.SURVIVAL: {
		"name": "Infinito",
		"icon": "♥",
		"subtitle": "3 vidas y oleadas cada vez más rápidas sin límite de tiempo",
	},
	GameMode.TIME_ATTACK: {
		"name": "Rush",
		"icon": "⏱",
		"subtitle": "Empiezas con 45s — Cada entrega suma +8s (+16s VIP)",
	},
	GameMode.CHAOS: {
		"name": "Caos",
		"icon": "⚡",
		"subtitle": "Eventos sorpresa cada 22s: ¡Bus, Fuego x1.8, Hora Feliz y VIP!",
	},
	GameMode.ZEN: {
		"name": "Zen",
		"icon": "∞",
		"subtitle": "Sin reloj, sin quemados y sin penalizaciones — Practica a tu ritmo",
	},
	GameMode.CAREER: {
		"name": "Carrera",
		"icon": "★",
		"subtitle": "Empieza desde cero y construye tu imperio gastronómico día a día",
	},
}

const RECIPE_CASH: Dictionary = {
	"BURGER": 22,
	"SODA": 16,
	"CHEESEBURGER": 34,
	"HOTDOG": 32,
	"SALAD": 32,
	"FRIES": 38,
	"COFFEE": 26,
	"MILKSHAKE": 42,
	"BURGER_DELUXE": 58,
	"PIZZA_MARGHERITA": 62,
	"PIZZA_PEPPERONI": 68,
}

const CAREER_UPGRADES: Array[Dictionary] = [
	{
		"id": "soda",
		"name": "Máquina de Refrescos",
		"category": "menu",
		"cost": 350,
		"req_upgrade": "",
		"req_delivered": 5,
		"desc": "Instala BEBIDAS y desbloquea Refresco ($16 rápido).",
	},
	{
		"id": "cheese",
		"name": "Estación de Queso",
		"category": "menu",
		"cost": 500,
		"req_upgrade": "",
		"req_delivered": 10,
		"desc": "Instala QUESO y desbloquea Cheeseburger ($34).",
	},
	{
		"id": "grill2",
		"name": "Segunda Plancha",
		"category": "menu",
		"cost": 750,
		"req_upgrade": "",
		"req_delivered": 16,
		"desc": "Instala una 2ª PLANCHA para cocinar el doble.",
	},
	{
		"id": "veggies",
		"name": "Tabla de Picar + Verduras",
		"category": "menu",
		"cost": 1100,
		"req_upgrade": "cheese",
		"req_delivered": 24,
		"desc": "Instala PICAR, LECHUGA y TOMATE: Ensalada ($32) y Deluxe ($58).",
	},
	{
		"id": "fryer",
		"name": "Freidora + Papas",
		"category": "menu",
		"cost": 1450,
		"req_upgrade": "veggies",
		"req_delivered": 32,
		"desc": "Instala FREIDORA y PAPAS: Papas Fritas crujientes ($38).",
	},
	{
		"id": "hotdog",
		"name": "Estación Hot Dog",
		"category": "menu",
		"cost": 1700,
		"req_upgrade": "grill2",
		"req_delivered": 38,
		"desc": "Instala SALCHICHA y PAN DOG: Perro Caliente ($32).",
	},
	{
		"id": "coffee",
		"name": "Cafetera Espresso",
		"category": "menu",
		"cost": 2100,
		"req_upgrade": "soda",
		"req_delivered": 45,
		"desc": "Instala CAFETERA profesional: Café Espresso ($26).",
	},
	{
		"id": "pizza_oven",
		"name": "Horno de Pizza + Masa",
		"category": "menu",
		"cost": 2700,
		"req_upgrade": "veggies",
		"req_delivered": 55,
		"desc": "Instala HORNO y MASA: Pizza Margarita artesanal ($62).",
	},
	{
		"id": "pepperoni",
		"name": "Estación Pepperoni",
		"category": "menu",
		"cost": 1600,
		"req_upgrade": "pizza_oven",
		"req_delivered": 65,
		"desc": "Instala PEPPERONI en la isla: Pizza Pepperoni ($68).",
	},
	{
		"id": "milkshake",
		"name": "Licuadora de Malteadas",
		"category": "menu",
		"cost": 3200,
		"req_upgrade": "coffee",
		"req_delivered": 75,
		"desc": "Instala MALTEADAS: Malteada de Fresa ($42).",
	},
	{
		"id": "speed_1",
		"name": "Zapatillas Turbo",
		"category": "upgrade",
		"cost": 650,
		"req_upgrade": "",
		"req_delivered": 12,
		"desc": "+20% velocidad del chef y recarga de Dash 30% más rápida.",
	},
	{
		"id": "knife_pro",
		"name": "Cuchillo de Maestro",
		"category": "upgrade",
		"cost": 900,
		"req_upgrade": "veggies",
		"req_delivered": 28,
		"desc": "Picas vegetales y papas en solo 2 clics (en vez de 3).",
	},
	{
		"id": "heat_pro",
		"name": "Fuego de Precisión",
		"category": "upgrade",
		"cost": 1350,
		"req_upgrade": "grill2",
		"req_delivered": 36,
		"desc": "Cocinas 25% más rápido y la comida tarda +2.5s más en quemarse.",
	},
	{
		"id": "vip_marketing",
		"name": "Estrella Michelin & VIP",
		"category": "upgrade",
		"cost": 2400,
		"req_upgrade": "",
		"req_delivered": 60,
		"desc": "+25% ingresos por plato y atrae clientes VIP dorados (×2 $).",
	},
	{
		"id": "patio_pergola",
		"name": "Pérgola y Vitrina de Postres",
		"category": "venue",
		"cost": 1600,
		"req_upgrade": "veggies",
		"req_delivered": 34,
		"desc": "Instala pérgola con luces y vitrina de postres (+15% paciencia).",
	},
	{
		"id": "luxury_fountain",
		"name": "Fuente Ornamental y Jardín",
		"category": "venue",
		"cost": 2500,
		"req_upgrade": "patio_pergola",
		"req_delivered": 58,
		"desc": "Instala fuente de piedra en la terraza (-50% penalizaciones).",
	},
	{
		"id": "michelin_gala",
		"name": "Alfombra Roja, Mármol y ★★★",
		"category": "venue",
		"cost": 3600,
		"req_upgrade": "vip_marketing",
		"req_delivered": 80,
		"desc": "Remodela todo a lujo Michelin: mármol, cartel techo y +35% $.",
	},
	{
		"id": "staff_cleaner",
		"name": "Ayudante Anti-Incendios",
		"category": "staff",
		"cost": 1500,
		"req_upgrade": "grill2",
		"req_delivered": 30,
		"desc": "Retira automáticamente comida quemada olvidada en los fogones.",
	},
	{
		"id": "staff_souschef",
		"name": "Pinche Sous-Chef",
		"category": "staff",
		"cost": 2300,
		"req_upgrade": "knife_pro",
		"req_delivered": 48,
		"desc": "Trabaja junto a tu tabla y pica ingredientes automáticamente.",
	},
	{
		"id": "staff_waiter",
		"name": "Mesero / Runner",
		"category": "staff",
		"cost": 3100,
		"req_upgrade": "coffee",
		"req_delivered": 68,
		"desc": "Entrega automáticamente platos listos que dejes en la isla central.",
	},
]

const CHAOS_EVENTS: Array[Dictionary] = [
	{
		"id": "BUS_ARRIVED",
		"title": "🚌 ¡LLEGÓ UN AUTOBÚS!",
		"subtitle": "+3 pedidos de golpe en la barra",
		"duration": 9.0,
	},
	{
		"id": "TURBO_HEAT",
		"title": "🔥 ¡FUEGO AL MÁXIMO!",
		"subtitle": "Plancha, freidora y horno ×1.8 velocidad",
		"duration": 14.0,
	},
	{
		"id": "HAPPY_HOUR",
		"title": "✨ ¡HORA FELIZ ×2!",
		"subtitle": "Todos los platos valen el doble de puntos",
		"duration": 14.0,
	},
	{
		"id": "VIP_WAVE",
		"title": "👑 ¡LLUVIA DE CLIENTES VIP!",
		"subtitle": "Los próximos pedidos son VIP dorados",
		"duration": 14.0,
	},
]

const SAVE_PATH: String = "user://burnout_save.cfg"
const SHIFT_DURATION: float = 120.0
const RUSH_START_DURATION: float = 45.0
const RUSH_DELIVERY_BONUS: float = 8.0
const RUSH_VIP_BONUS: float = 16.0
const RUSH_EXPIRE_PENALTY: float = 5.0
const SURVIVAL_MAX_LIVES: int = 3
const MAX_ACTIVE_ORDERS: int = 4
const POINTS_DELIVERY_MAX_BONUS: int = 50
const PENALTY_WRONG_DELIVERY: int = -25
const PENALTY_EXPIRED_ORDER: int = -50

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
		"spawn_min": 9.5,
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

const RECIPE_CATALOG: Dictionary = {
	"BURGER": {
		"label": "Clásica",
		"icon": "burger",
		"ingredients": ["bun", "meat_cooked"],
		"base_points": 100,
		"patience": 35.0,
	},
	"CHEESEBURGER": {
		"label": "Con Queso",
		"icon": "burger",
		"ingredients": ["bun", "meat_cooked", "cheese"],
		"base_points": 140,
		"patience": 40.0,
	},
	"BURGER_DELUXE": {
		"label": "Deluxe",
		"icon": "burger_deluxe",
		"ingredients": ["bun", "meat_cooked", "cheese", "lettuce", "tomato"],
		"base_points": 220,
		"patience": 50.0,
	},
	"HOTDOG": {
		"label": "Hot Dog",
		"icon": "hotdog",
		"ingredients": ["hotdog_bun", "sausage"],
		"base_points": 115,
		"patience": 34.0,
	},
	"FRIES": {
		"label": "Papas Fritas",
		"icon": "fries",
		"ingredients": ["potato", "fries_raw"],
		"base_points": 140,
		"patience": 38.0,
	},
	"SALAD": {
		"label": "Ensalada",
		"icon": "salad",
		"ingredients": ["lettuce", "tomato"],
		"base_points": 125,
		"patience": 34.0,
	},
	"PIZZA_MARGHERITA": {
		"label": "Margarita",
		"icon": "pizza_margherita",
		"ingredients": ["dough", "cheese", "tomato"],
		"base_points": 215,
		"patience": 50.0,
	},
	"PIZZA_PEPPERONI": {
		"label": "Pepperoni",
		"icon": "pizza_pepperoni",
		"ingredients": ["dough", "cheese", "pepperoni"],
		"base_points": 235,
		"patience": 52.0,
	},
	"SODA": {
		"label": "Refresco",
		"icon": "soda",
		"ingredients": ["soda"],
		"base_points": 70,
		"patience": 24.0,
	},
	"COFFEE": {
		"label": "Espresso",
		"icon": "coffee",
		"ingredients": ["coffee"],
		"base_points": 85,
		"patience": 26.0,
	},
	"MILKSHAKE": {
		"label": "Malteada",
		"icon": "milkshake",
		"ingredients": ["milkshake"],
		"base_points": 115,
		"patience": 30.0,
	},
}

const LEVEL_CONFIG: Dictionary = {
	1: {
		"name": "1. Food Truck",
		"subtitle": "Hamburguesas + Refrescos",
		"recipes": ["BURGER", "CHEESEBURGER", "SODA"],
		"vip_chance": 0.0,
	},
	2: {
		"name": "2. Burger & Fries",
		"subtitle": "Deluxe, Papas, Hot Dog y Ensalada",
		"recipes": ["BURGER_DELUXE", "FRIES", "HOTDOG", "SALAD", "CHEESEBURGER"],
		"vip_chance": 0.12,
	},
	3: {
		"name": "3. Pizzería",
		"subtitle": "Horno de Pizzas, Ensalada y Café",
		"recipes": ["PIZZA_MARGHERITA", "PIZZA_PEPPERONI", "SALAD", "COFFEE"],
		"vip_chance": 0.16,
	},
	4: {
		"name": "4. Gran Bistró",
		"subtitle": "Caos Total + Malteadas + VIP",
		"recipes": ["BURGER_DELUXE", "FRIES", "PIZZA_PEPPERONI", "HOTDOG", "MILKSHAKE", "COFFEE", "SALAD"],
		"vip_chance": 0.22,
	},
}

var current_level: int = 1
var current_mode: GameMode = GameMode.CLASSIC
var score: int = 0
var best_score: int = 0
var level_best_scores: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0}
var mode_best_scores: Dictionary = {}
var difficulty: Difficulty = Difficulty.NORMAL
var combo_streak: int = 0
var best_combo: int = 0
var time_left: float = SHIFT_DURATION
var elapsed_time: float = 0.0
var is_shift_active: bool = false
var master_volume: float = 0.85
var is_muted: bool = false
var music_enabled: bool = true

# Estado de modos especiales
var lives: int = SURVIVAL_MAX_LIVES
var current_wave: int = 1
var cook_speed_multiplier: float = 1.0
var chaos_points_multiplier: float = 1.0
var active_chaos_event_id: String = ""
var _active_chaos_title: String = ""
var _active_chaos_subtitle: String = ""
var _chaos_event_time_left: float = 0.0
var _chaos_next_timer: float = 20.0
var _last_chaos_idx: int = -1

# Estado persistente del Modo Carrera (Tu Negocio)
var career_day: int = 1
var career_cash: int = 0
var career_total_delivered: int = 0
var career_total_earned: int = 0
var career_unlocked: Array[String] = []
var career_day_earned: int = 0
var career_day_quota_met: bool = false
var career_day_quota_bonus: int = 0
var open_career_hub_on_menu: bool = false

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

	elapsed_time += delta

	# Reloj según modo de juego
	if current_mode == GameMode.SURVIVAL:
		time_left = elapsed_time
		time_changed.emit(time_left)
	elif current_mode == GameMode.ZEN:
		time_left = elapsed_time
		time_changed.emit(time_left)
	else:
		time_left = maxf(0.0, time_left - delta)
		time_changed.emit(time_left)
		if time_left <= 0.0:
			_finish_shift()
			return

	# Eventos aleatorios en modo Caos
	if current_mode == GameMode.CHAOS:
		_process_chaos_events(delta)

	# Paciencia de pedidos (en modo Zen nunca expiran)
	if current_mode != GameMode.ZEN:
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
				if is_career_mode():
					var pen: int = 6 if has_career_upgrade("luxury_fountain") else 12
					career_day_earned = maxi(0, career_day_earned - pen)
					_add_score(-pen, "Pedido perdido")
				else:
					_add_score(PENALTY_EXPIRED_ORDER, "Pedido perdido")
				order_expired.emit(expired)
				play_sfx("error")
				if current_mode == GameMode.TIME_ATTACK:
					time_left = maxf(0.0, time_left - RUSH_EXPIRE_PENALTY)
					time_changed.emit(time_left)
					if time_left <= 0.0:
						_finish_shift()
						return
				elif current_mode == GameMode.SURVIVAL:
					_lose_survival_life()
					if not is_shift_active:
						return
			orders_updated.emit(active_orders)

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		if active_orders.size() < MAX_ACTIVE_ORDERS:
			_spawn_order()
		_spawn_timer = _get_next_spawn_interval()


func _get_next_spawn_interval() -> float:
	var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
	var base_min: float = float(cfg["spawn_min"])
	var base_max: float = float(cfg["spawn_max"])
	var mult: float = 1.0
	if current_mode == GameMode.SURVIVAL:
		mult = maxf(0.45, 1.0 - float(current_wave - 1) * 0.08)
	elif current_mode == GameMode.TIME_ATTACK:
		mult = 0.78
	elif current_mode == GameMode.ZEN:
		mult = 1.1
	elif current_mode == GameMode.CAREER:
		# A medida que suben los días y recetas, el restaurante se vuelve más concurrido
		mult = maxf(0.58, 1.02 - float(career_day - 1) * 0.04)
	return _rng.randf_range(base_min * mult, base_max * mult)


func _lose_survival_life() -> void:
	lives = maxi(0, lives - 1)
	lives_changed.emit(lives, SURVIVAL_MAX_LIVES)
	if lives <= 0:
		_finish_shift()


func _process_chaos_events(delta: float) -> void:
	if active_chaos_event_id != "":
		_chaos_event_time_left -= delta
		if _chaos_event_time_left <= 0.0:
			_clear_chaos_event()
		else:
			chaos_event_changed.emit(active_chaos_event_id, _active_chaos_title, _active_chaos_subtitle, _chaos_event_time_left)
		return

	_chaos_next_timer -= delta
	if _chaos_next_timer <= 0.0:
		_trigger_random_chaos_event()
		_chaos_next_timer = 22.0


func _trigger_random_chaos_event() -> void:
	var idx: int = _rng.randi_range(0, CHAOS_EVENTS.size() - 1)
	if idx == _last_chaos_idx:
		idx = (idx + 1) % CHAOS_EVENTS.size()
	_last_chaos_idx = idx

	var ev: Dictionary = CHAOS_EVENTS[idx]
	active_chaos_event_id = String(ev["id"])
	_active_chaos_title = String(ev["title"])
	_active_chaos_subtitle = String(ev["subtitle"])
	_chaos_event_time_left = float(ev["duration"])

	cook_speed_multiplier = 1.8 if active_chaos_event_id == "TURBO_HEAT" else 1.0
	chaos_points_multiplier = 2.0 if active_chaos_event_id == "HAPPY_HOUR" else 1.0

	if active_chaos_event_id == "BUS_ARRIVED":
		var spawned: int = 0
		while active_orders.size() < MAX_ACTIVE_ORDERS and spawned < 3:
			_spawn_order()
			spawned += 1
	elif active_chaos_event_id == "VIP_WAVE":
		if active_orders.size() < MAX_ACTIVE_ORDERS:
			_spawn_order()

	play_sfx("alert")
	chaos_event_changed.emit(active_chaos_event_id, _active_chaos_title, _active_chaos_subtitle, _chaos_event_time_left)


func _clear_chaos_event() -> void:
	active_chaos_event_id = ""
	_active_chaos_title = ""
	_active_chaos_subtitle = ""
	_chaos_event_time_left = 0.0
	cook_speed_multiplier = 1.0
	chaos_points_multiplier = 1.0
	chaos_event_changed.emit("", "", "", 0.0)


func start_shift() -> void:
	score = 0
	combo_streak = 0
	best_combo = 0
	elapsed_time = 0.0
	lives = SURVIVAL_MAX_LIVES
	current_wave = 1
	career_day_earned = 0
	career_day_quota_met = false
	career_day_quota_bonus = 0
	_clear_chaos_event()
	_chaos_next_timer = 18.0
	_last_chaos_idx = -1

	match current_mode:
		GameMode.TIME_ATTACK:
			time_left = RUSH_START_DURATION
		GameMode.SURVIVAL, GameMode.ZEN:
			time_left = 0.0
		_:
			time_left = SHIFT_DURATION

	is_shift_active = true
	active_orders.clear()
	orders_delivered = 0
	orders_missed = 0
	items_burnt = 0
	wrong_deliveries = 0
	_next_order_id = 1
	best_score = get_best_score_for_mode_and_level(current_mode, current_level)

	shift_started.emit()
	score_changed.emit(score, 0, "")
	combo_changed.emit(0, 1.0)
	lives_changed.emit(lives, SURVIVAL_MAX_LIVES)
	wave_changed.emit(current_wave)
	time_changed.emit(time_left)

	_spawn_order()
	_spawn_timer = _get_next_spawn_interval()


func set_mode(mode: GameMode) -> void:
	current_mode = mode
	best_score = get_best_score_for_mode_and_level(current_mode, current_level)


func get_mode_info(mode: int = -1) -> Dictionary:
	var m: GameMode = current_mode if mode < 0 else (mode as GameMode)
	return MODE_CONFIG.get(m, MODE_CONFIG[GameMode.CLASSIC]) as Dictionary


func get_best_score_for_mode_and_level(mode: GameMode, level_id: int) -> int:
	var key: String = "%d_%d" % [int(mode), level_id]
	if mode_best_scores.has(key):
		return int(mode_best_scores[key])
	if mode == GameMode.CLASSIC:
		return int(level_best_scores.get(level_id, 0))
	return 0


func is_timed_countdown_mode() -> bool:
	return current_mode == GameMode.CLASSIC or current_mode == GameMode.TIME_ATTACK or current_mode == GameMode.CHAOS or current_mode == GameMode.CAREER


func is_career_mode() -> bool:
	return current_mode == GameMode.CAREER


func has_career_upgrade(upgrade_id: String) -> bool:
	return career_unlocked.has(upgrade_id)


func get_career_progress_percent() -> int:
	if CAREER_UPGRADES.is_empty():
		return 0
	return int(round(float(career_unlocked.size()) / float(CAREER_UPGRADES.size()) * 100.0))


func get_career_stage() -> int:
	if has_career_upgrade("michelin_gala") or get_career_progress_percent() >= 95:
		return 4
	var pct: int = get_career_progress_percent()
	if pct >= 70:
		return 3
	if pct >= 40:
		return 2
	if pct >= 15:
		return 1
	return 0


func get_career_rank_title() -> String:
	match get_career_stage():
		4: return "Imperio Burnout ★★★"
		3: return "Bistró de Moda"
		2: return "Diner del Barrio"
		1: return "Food Truck & Patio"
		_: return "Puestico Callejero"


func get_career_daily_quota() -> int:
	return clampi(4 + (career_day - 1), 4, 12)


func get_career_recipes() -> Array[String]:
	var list: Array[String] = ["BURGER"]
	if has_career_upgrade("soda"):
		list.append("SODA")
	if has_career_upgrade("cheese"):
		list.append("CHEESEBURGER")
	if has_career_upgrade("veggies"):
		list.append("SALAD")
		if has_career_upgrade("cheese"):
			list.append("BURGER_DELUXE")
	if has_career_upgrade("fryer"):
		list.append("FRIES")
	if has_career_upgrade("hotdog"):
		list.append("HOTDOG")
	if has_career_upgrade("coffee"):
		list.append("COFFEE")
	if has_career_upgrade("pizza_oven"):
		list.append("PIZZA_MARGHERITA")
	if has_career_upgrade("pepperoni"):
		list.append("PIZZA_PEPPERONI")
	if has_career_upgrade("milkshake"):
		list.append("MILKSHAKE")
	return list


func can_buy_career_upgrade(upgrade_id: String) -> Dictionary:
	if has_career_upgrade(upgrade_id):
		return {"ok": false, "reason": "COMPRADO"}
	for upg: Dictionary in CAREER_UPGRADES:
		if String(upg["id"]) != upgrade_id:
			continue
		var req_upg: String = String(upg.get("req_upgrade", ""))
		if req_upg != "" and not has_career_upgrade(req_upg):
			var req_name: String = req_upg
			for r: Dictionary in CAREER_UPGRADES:
				if String(r["id"]) == req_upg:
					req_name = String(r["name"])
					break
			return {"ok": false, "reason": "Requiere: %s" % req_name}
		var req_del: int = int(upg.get("req_delivered", 0))
		if career_total_delivered < req_del:
			return {"ok": false, "reason": "Vende %d pedidos (%d/%d)" % [req_del, career_total_delivered, req_del]}
		var cost: int = int(upg["cost"])
		if career_cash < cost:
			return {"ok": false, "reason": "Faltan $%d" % (cost - career_cash)}
		return {"ok": true, "reason": "COMPRAR $%d" % cost}
	return {"ok": false, "reason": "No disponible"}


func buy_career_upgrade(upgrade_id: String) -> bool:
	var chk: Dictionary = can_buy_career_upgrade(upgrade_id)
	if not bool(chk["ok"]):
		play_sfx("error")
		return false
	for upg: Dictionary in CAREER_UPGRADES:
		if String(upg["id"]) == upgrade_id:
			career_cash -= int(upg["cost"])
			career_unlocked.append(upgrade_id)
			_save_data()
			career_updated.emit()
			play_sfx("bell")
			return true
	return false


func reset_career() -> void:
	career_day = 1
	career_cash = 0
	career_total_delivered = 0
	career_total_earned = 0
	career_unlocked.clear()
	career_day_earned = 0
	career_day_quota_met = false
	career_day_quota_bonus = 0
	_save_data()
	career_updated.emit()


func get_effective_cook_speed() -> float:
	var spd: float = cook_speed_multiplier
	if is_career_mode() and has_career_upgrade("heat_pro"):
		spd *= 1.25
	return spd


func get_effective_burn_bonus() -> float:
	if is_career_mode() and has_career_upgrade("heat_pro"):
		return 2.5
	return 0.0


func get_effective_chop_step() -> float:
	if is_career_mode() and has_career_upgrade("knife_pro"):
		return 0.51
	return 0.34


func get_effective_move_speed_mult() -> float:
	if is_career_mode() and has_career_upgrade("speed_1"):
		return 1.20
	return 1.0


func get_effective_dash_cooldown_mult() -> float:
	if is_career_mode() and has_career_upgrade("speed_1"):
		return 0.70
	return 1.0


func restart_shift() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func start_game_scene() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")


func go_to_main_menu() -> void:
	get_tree().paused = false
	is_shift_active = false
	_clear_chaos_event()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func set_level(level_id: int) -> void:
	current_level = clampi(level_id, 1, 4)
	best_score = get_best_score_for_mode_and_level(current_mode, current_level)


func get_level_info(level_id: int = -1) -> Dictionary:
	var lid: int = current_level if level_id < 0 else level_id
	return LEVEL_CONFIG.get(lid, LEVEL_CONFIG[1]) as Dictionary


func get_best_score_for_level(level_id: int) -> int:
	return int(level_best_scores.get(level_id, 0))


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

	for i: int in range(active_orders.size()):
		var order: Dictionary = active_orders[i]
		if String(order["recipe"]) == recipe_id:
			var remaining_ratio: float = clampf(
				float(order["time_left"]) / float(order["max_time"]),
				0.0,
				1.0
			)
			var base_pts: int = int(order.get("base_points", 100))
			var time_bonus: int = int(round(remaining_ratio * float(POINTS_DELIVERY_MAX_BONUS)))
			var is_vip: bool = bool(order.get("is_vip", false))

			combo_streak += 1
			best_combo = maxi(best_combo, combo_streak)
			var mult: float = get_combo_multiplier() * float(DIFFICULTY_CONFIG[difficulty]["points_mult"]) * chaos_points_multiplier
			var bonus_sec: float = 0.0
			if is_vip:
				mult *= 2.0
				if current_mode == GameMode.TIME_ATTACK:
					bonus_sec = RUSH_VIP_BONUS
				elif is_timed_countdown_mode():
					bonus_sec = 15.0
			elif current_mode == GameMode.TIME_ATTACK:
				bonus_sec = RUSH_DELIVERY_BONUS

			if bonus_sec > 0.0 and is_timed_countdown_mode():
				var cap: float = 99.0 if current_mode == GameMode.TIME_ATTACK else SHIFT_DURATION + 30.0
				time_left = minf(cap, time_left + bonus_sec)
				time_changed.emit(time_left)

			var total_points: int = int(round(float(base_pts + time_bonus) * mult))
			var cash_gained: int = 0
			if is_career_mode():
				var base_cash: int = int(RECIPE_CASH.get(recipe_id, 22))
				var tip_cash: int = int(round(remaining_ratio * 8.0))
				var career_mult: float = 1.0 + minf(0.6, float(combo_streak - 1) * 0.2)
				if has_career_upgrade("vip_marketing"):
					career_mult *= 1.25
				if has_career_upgrade("michelin_gala"):
					career_mult *= 1.35
				if is_vip:
					career_mult *= 2.0
				cash_gained = int(round(float(base_cash + tip_cash) * career_mult))
				career_day_earned += cash_gained
				career_total_delivered += 1
				total_points = cash_gained

			active_orders.remove_at(i)
			orders_delivered += 1
			if current_mode == GameMode.SURVIVAL:
				var new_wave: int = 1 + (orders_delivered / 4)
				if new_wave > current_wave:
					current_wave = new_wave
					wave_changed.emit(current_wave)
					play_sfx("cooked")

			_add_score(total_points, "¡VIP +%ds!" % int(bonus_sec) if is_vip and bonus_sec > 0.0 else "¡Entrega perfecta!")
			combo_changed.emit(combo_streak, get_combo_multiplier())
			order_completed.emit(order, total_points)
			orders_updated.emit(active_orders)
			play_sfx("bell")

			if world_pos != Vector3.ZERO:
				var popup_txt: String = ("+$%d" % cash_gained) if is_career_mode() else ("+%d PTS" % total_points)
				if is_vip and bonus_sec > 0.0:
					popup_txt = ("VIP +$%d (+%ds!)" % [cash_gained, int(bonus_sec)]) if is_career_mode() else ("👑 VIP +%d (+%ds!)" % [total_points, int(bonus_sec)])
				elif is_vip:
					popup_txt = ("VIP +$%d!" % cash_gained) if is_career_mode() else ("👑 VIP +%d!" % total_points)
				elif bonus_sec > 0.0:
					popup_txt = "+%d PTS (+%ds!)" % [total_points, int(bonus_sec)]
				elif combo_streak >= 2:
					popup_txt += "  (x%d!)" % combo_streak
				var pop_color: Color = Color(1.0, 0.88, 0.22, 1.0) if is_vip else Color(0.32, 1.0, 0.45, 1.0)
				floating_text_requested.emit(world_pos + Vector3(0, 1.85, 0), popup_txt, pop_color)
				delivery_celebrated.emit(world_pos + Vector3(0, 1.35, 0), combo_streak + (2 if is_vip else 0))

			if active_orders.is_empty():
				_spawn_timer = minf(_spawn_timer, 1.6)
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
	if current_mode == GameMode.ZEN:
		delivery_failed.emit(reason)
		play_sfx("error")
		return
	wrong_deliveries += 1
	_reset_combo()
	if is_career_mode():
		var wrong_pen: int = 4 if has_career_upgrade("luxury_fountain") else 8
		career_day_earned = maxi(0, career_day_earned - wrong_pen)
		_add_score(-wrong_pen, reason)
		delivery_failed.emit(reason)
		if world_pos != Vector3.ZERO:
			floating_text_requested.emit(world_pos + Vector3(0, 1.75, 0), "-$%d" % wrong_pen, Color(1.0, 0.3, 0.25, 1.0))
	else:
		_add_score(PENALTY_WRONG_DELIVERY, reason)
		delivery_failed.emit(reason)
		if world_pos != Vector3.ZERO:
			floating_text_requested.emit(world_pos + Vector3(0, 1.75, 0), "%d PTS" % PENALTY_WRONG_DELIVERY, Color(1.0, 0.3, 0.25, 1.0))
	play_sfx("error")
	if current_mode == GameMode.SURVIVAL:
		_lose_survival_life()


func notify_food_burnt(world_pos: Vector3) -> void:
	items_burnt += 1
	_reset_combo()
	food_burnt.emit(world_pos)
	floating_text_requested.emit(world_pos + Vector3(0, 1.75, 0), "¡QUEMADA!", Color(1.0, 0.32, 0.2, 1.0))
	play_sfx("error")


func play_sfx(sfx_name: String) -> void:
	sfx_requested.emit(sfx_name)


func _spawn_order() -> void:
	var lvl: Dictionary = get_level_info()
	var recipes: Array = get_career_recipes() if is_career_mode() else (lvl["recipes"] as Array)
	var recipe_id: String = String(recipes[0]) if _next_order_id == 1 else String(recipes[_rng.randi_range(0, recipes.size() - 1)])
	var rec: Dictionary = RECIPE_CATALOG[recipe_id] as Dictionary

	var vip_chance: float = float(lvl.get("vip_chance", 0.0))
	if is_career_mode():
		vip_chance = 0.24 if has_career_upgrade("vip_marketing") else (0.08 if career_day >= 5 else 0.0)
	elif current_mode == GameMode.CHAOS and active_chaos_event_id == "VIP_WAVE":
		vip_chance = 1.0
	elif current_mode == GameMode.TIME_ATTACK:
		vip_chance = maxf(vip_chance, 0.18)
	var is_vip: bool = _next_order_id >= 3 and _rng.randf() < vip_chance
	var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
	var wave_pat_mult: float = maxf(0.65, 1.0 - float(current_wave - 1) * 0.04) if current_mode == GameMode.SURVIVAL else 1.0
	if is_career_mode():
		wave_pat_mult = maxf(0.75, 1.0 - float(career_day - 1) * 0.02)
		if has_career_upgrade("patio_pergola"):
			wave_pat_mult *= 1.15
	var pat: float = float(rec["patience"]) * float(cfg["patience_mult"]) * wave_pat_mult * (0.85 if is_vip else 1.0)

	var order: Dictionary = {
		"id": _next_order_id,
		"recipe": recipe_id,
		"label": String(rec["label"]),
		"icon": String(rec["icon"]),
		"ingredients": rec["ingredients"],
		"base_points": int(rec["base_points"]),
		"is_vip": is_vip,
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
	_clear_chaos_event()
	var day_played: int = career_day
	var quota_target: int = get_career_daily_quota()
	if is_career_mode():
		career_day_quota_met = orders_delivered >= quota_target
		career_day_quota_bonus = (40 + day_played * 15) if career_day_quota_met else 0
		var net_cash: int = maxi(0, career_day_earned) + career_day_quota_bonus
		career_cash += net_cash
		career_total_earned += net_cash
		if career_day_quota_met:
			career_day += 1
		_save_data()
		career_updated.emit()
	else:
		var key: String = "%d_%d" % [int(current_mode), current_level]
		var prev_best: int = get_best_score_for_mode_and_level(current_mode, current_level)
		if score > prev_best and current_mode != GameMode.ZEN:
			mode_best_scores[key] = score
			if current_mode == GameMode.CLASSIC:
				level_best_scores[current_level] = score
			_save_data()
	best_score = get_best_score_for_mode_and_level(current_mode, current_level)
	play_sfx("shift_end")
	var summary: Dictionary = {
		"score": score,
		"best_score": best_score,
		"level_name": String(get_level_info()["name"]),
		"mode_name": String(get_mode_info()["name"]),
		"mode_icon": String(get_mode_info()["icon"]),
		"is_career": is_career_mode(),
		"career_day": day_played,
		"career_quota": quota_target,
		"career_quota_met": career_day_quota_met,
		"career_quota_bonus": career_day_quota_bonus,
		"career_day_earned": maxi(0, career_day_earned),
		"career_cash_total": career_cash,
		"career_progress_pct": get_career_progress_percent(),
		"career_rank": get_career_rank_title(),
		"wave_reached": current_wave,
		"elapsed_time": elapsed_time,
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
	for lid: int in [1, 2, 3, 4]:
		cfg.set_value("levels", "best_%d" % lid, int(level_best_scores.get(lid, 0)))
	for k: String in mode_best_scores.keys():
		cfg.set_value("modes", "best_%s" % k, int(mode_best_scores[k]))
	cfg.set_value("career", "day", career_day)
	cfg.set_value("career", "cash", career_cash)
	cfg.set_value("career", "total_delivered", career_total_delivered)
	cfg.set_value("career", "total_earned", career_total_earned)
	cfg.set_value("career", "unlocked", career_unlocked)
	cfg.save(SAVE_PATH)


func _load_save_data() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = float(cfg.get_value("audio", "volume", 0.85))
	is_muted = bool(cfg.get_value("audio", "muted", false))
	music_enabled = bool(cfg.get_value("audio", "music", true))
	for lid: int in [1, 2, 3, 4]:
		level_best_scores[lid] = int(cfg.get_value("levels", "best_%d" % lid, 0))
	if cfg.has_section("modes"):
		for key_name: String in cfg.get_section_keys("modes"):
			if key_name.begins_with("best_"):
				var mk: String = key_name.substr(5)
				mode_best_scores[mk] = int(cfg.get_value("modes", key_name, 0))
	if cfg.has_section("career"):
		career_day = maxi(1, int(cfg.get_value("career", "day", 1)))
		career_cash = maxi(0, int(cfg.get_value("career", "cash", 0)))
		career_total_delivered = maxi(0, int(cfg.get_value("career", "total_delivered", 0)))
		career_total_earned = maxi(0, int(cfg.get_value("career", "total_earned", 0)))
		var loaded_arr: Array = cfg.get_value("career", "unlocked", []) as Array
		career_unlocked.clear()
		for item: Variant in loaded_arr:
			career_unlocked.append(String(item))
	best_score = get_best_score_for_mode_and_level(current_mode, current_level)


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
