extends Node3D
## Escena principal: configura dinámicamente los 4 niveles de cocina, audio, cámara multi-vista, confeti y flecha guía.

enum CameraMode {
	FRONT_BISTRO,
	CLOSE_FOLLOW,
	TOP_DOWN,
	ISOMETRIC_DYNAMIC,
}

const CAMERA_MODE_NAMES: Array[String] = [
	"Frontal",
	"Seguimiento",
	"Cenital",
	"3/4 Isométrica",
]

const SFX_STREAMS: Dictionary = {
	"bell": preload("res://assets/audio/bell.wav"),
	"cooked": preload("res://assets/audio/cooked.wav"),
	"alert": preload("res://assets/audio/alert.wav"),
	"error": preload("res://assets/audio/error.wav"),
	"pickup": preload("res://assets/audio/pickup.wav"),
	"trash": preload("res://assets/audio/trash.wav"),
	"shift_end": preload("res://assets/audio/shift_end.wav"),
	"dash": preload("res://assets/audio/dash.wav"),
	"tick": preload("res://assets/audio/tick.wav"),
	"step": preload("res://assets/audio/step.wav"),
	"chop": preload("res://assets/audio/chop.wav"),
}
const MUSIC_STREAM: AudioStream = preload("res://assets/audio/music_kitchen.wav")
const STATION_SCENE: PackedScene = preload("res://scenes/Station.tscn")

var _camera_mode: CameraMode = CameraMode.FRONT_BISTRO
var _camera_zoom: float = 1.0
var _camera_smooth_pos: Vector3 = Vector3.ZERO
var _camera_smooth_look: Vector3 = Vector3.ZERO
var _camera_time: float = 0.0
var _shake_intensity: float = 0.0
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _music_player: AudioStreamPlayer = null
var _last_tick_second: int = -1
var _stations: Array[Station] = []

@onready var camera: Camera3D = $Camera3D
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var stations_root: Node3D = $Stations
@onready var restaurant_env: Node3D = $RestaurantEnvironment
@onready var walls_and_decor: Node3D = $WallsAndDecor
@onready var floor_inner: MeshInstance3D = $KitchenFloor/FloorInner


func _ready() -> void:
	_camera_smooth_pos = camera.position
	_camera_smooth_look = Vector3(0.1, 0.25, -0.15)

	for child: Node in stations_root.get_children():
		if child is Station:
			_stations.append(child as Station)

	if GameManager.is_career_mode():
		_apply_career_layout()
	else:
		_apply_level_layout(GameManager.current_level)

	for i: int in range(8):
		var asp: AudioStreamPlayer = AudioStreamPlayer.new()
		asp.volume_db = -3.0
		add_child(asp)
		_sfx_players.append(asp)

	_music_player = AudioStreamPlayer.new()
	_music_player.stream = MUSIC_STREAM
	_music_player.volume_db = -11.0
	add_child(_music_player)
	_music_player.finished.connect(_on_music_finished)

	player.held_item_changed.connect(hud.set_held_item)
	hud.camera_cycle_requested.connect(cycle_camera_mode)
	hud.set_camera_mode_text(CAMERA_MODE_NAMES[_camera_mode])

	GameManager.sfx_requested.connect(_on_sfx_requested)
	GameManager.music_setting_changed.connect(_on_music_setting_changed)
	GameManager.time_changed.connect(_on_time_changed_audio)
	GameManager.shift_ended.connect(_on_shift_ended_audio)
	GameManager.food_burnt.connect(_on_food_burnt)
	GameManager.order_expired.connect(_on_order_expired)
	GameManager.delivery_failed.connect(_on_delivery_failed)
	GameManager.floating_text_requested.connect(_spawn_floating_text)
	GameManager.delivery_celebrated.connect(_spawn_delivery_confetti)

	GameManager.start_shift()
	if GameManager.is_career_mode():
		hud.show_camera_toast("★ Día %d (%d%%)  •  %s" % [GameManager.career_day, GameManager.get_career_progress_percent(), GameManager.get_career_rank_title()])
	else:
		var m_info: Dictionary = GameManager.get_mode_info()
		hud.show_camera_toast("%s %s  •  %s" % [String(m_info["icon"]), String(m_info["name"]), String(GameManager.get_level_info()["name"])])
	if GameManager.music_enabled:
		_music_player.play()


func _apply_career_layout() -> void:
	# En Modo Carrera empiezas desde cero: solo 1 Plancha, Carne, Pan, Platos, Entrega y Basura.
	# Cada expansión comprada aparece físicamente en un mesón accesible (cero esquinas obligatorias).
	var starter_nodes: Array[String] = [
		"Grill_1", "DeliveryWindow", "DispenserMeat", "DispenserBun", "DispenserPlate", "TrashBin"
	]
	for st: Station in _stations:
		if not starter_nodes.has(st.name):
			st.set_station_type(Station.StationType.COUNTER)

	# Isla central de preparación (2 mesones centrales: Izquierdo siempre libre, Derecho = Pepperoni al desbloquear)
	var island_l: Station = STATION_SCENE.instantiate() as Station
	island_l.name = "Island_Prep"
	island_l.position = Vector3(-0.5, 0.0, -0.35)
	stations_root.add_child(island_l)
	island_l.set_station_type(Station.StationType.COUNTER)
	_stations.append(island_l)

	var island_r: Station = STATION_SCENE.instantiate() as Station
	island_r.name = "Island_Right"
	island_r.position = Vector3(0.5, 0.0, -0.35)
	stations_root.add_child(island_r)
	island_r.set_station_type(
		Station.StationType.DISPENSER_PEPPERONI if GameManager.has_career_upgrade("pepperoni") else Station.StationType.COUNTER
	)
	_stations.append(island_r)

	player.position = Vector3(0.0, 0.0, 1.05)

	var unlocks_map: Dictionary = {}
	if GameManager.has_career_upgrade("soda"):
		unlocks_map["DispenserSoda"] = Station.StationType.DISPENSER_SODA
	if GameManager.has_career_upgrade("cheese"):
		unlocks_map["DispenserCheese"] = Station.StationType.DISPENSER_CHEESE
	if GameManager.has_career_upgrade("grill2"):
		unlocks_map["Grill_2"] = Station.StationType.GRILL
	if GameManager.has_career_upgrade("veggies"):
		unlocks_map["Counter_T4"] = Station.StationType.CHOPPING_BOARD
		unlocks_map["Counter_B3"] = Station.StationType.DISPENSER_LETTUCE
		unlocks_map["Counter_B4"] = Station.StationType.DISPENSER_TOMATO
	if GameManager.has_career_upgrade("fryer"):
		unlocks_map["Counter_T3"] = Station.StationType.FRYER
		unlocks_map["Counter_B5"] = Station.StationType.DISPENSER_POTATO
	if GameManager.has_career_upgrade("hotdog"):
		unlocks_map["Counter_B1"] = Station.StationType.DISPENSER_SAUSAGE
		unlocks_map["Counter_B2"] = Station.StationType.DISPENSER_HOTDOG_BUN
	if GameManager.has_career_upgrade("coffee"):
		unlocks_map["Counter_R3"] = Station.StationType.COFFEE_MACHINE
	if GameManager.has_career_upgrade("pizza_oven"):
		unlocks_map["Counter_T5"] = Station.StationType.OVEN
		unlocks_map["Counter_L4"] = Station.StationType.DISPENSER_DOUGH
	if GameManager.has_career_upgrade("milkshake"):
		unlocks_map["Counter_B6"] = Station.StationType.BLENDER

	for node_name: String in unlocks_map.keys():
		var st: Station = stations_root.get_node_or_null(node_name) as Station
		if st != null:
			st.set_station_type(unlocks_map[node_name] as Station.StationType)

	# Aplicar evolución física del local (Etapa 0 Puestico -> Etapa 4 Imperio Michelin ★★★)
	var venue: CareerVenueStages = CareerVenueStages.new()
	venue.name = "CareerVenueStages"
	add_child(venue)
	var del_st: Station = stations_root.get_node_or_null("DeliveryWindow") as Station
	venue.apply_career_venue(restaurant_env, walls_and_decor, floor_inner, _stations, island_l, del_st)


func _apply_level_layout(level_id: int) -> void:
	# Mapa por nivel sobre las estaciones existentes del perímetro 8x6m
	var overrides: Dictionary = {}
	match level_id:
		1:
			# Nivel 1 — Food Truck Clásico (layout base de Main.tscn)
			pass
		2:
			# Nivel 2 — Burger & Fries Diner (Deluxe, Papas Fritas, Hot Dog, Ensalada)
			overrides = {
				"Counter_T3": Station.StationType.FRYER,
				"Counter_T5": Station.StationType.CHOPPING_BOARD,
				"Counter_L4": Station.StationType.DISPENSER_SAUSAGE,
				"DispenserSoda": Station.StationType.DISPENSER_POTATO,
				"Counter_R3": Station.StationType.CHOPPING_BOARD,
				"Counter_B1": Station.StationType.DISPENSER_HOTDOG_BUN,
				"Counter_B3": Station.StationType.DISPENSER_LETTUCE,
				"Counter_B5": Station.StationType.DISPENSER_TOMATO,
			}
		3:
			# Nivel 3 — Pizzería en Llamas (Hornos de Pizza, Ensalada y Café Espresso)
			overrides = {
				"Grill_1": Station.StationType.OVEN,
				"Grill_2": Station.StationType.OVEN,
				"Counter_T4": Station.StationType.CHOPPING_BOARD,
				"DispenserMeat": Station.StationType.DISPENSER_DOUGH,
				"DispenserBun": Station.StationType.DISPENSER_PEPPERONI,
				"Counter_L4": Station.StationType.DISPENSER_TOMATO,
				"DispenserSoda": Station.StationType.COFFEE_MACHINE,
				"Counter_R3": Station.StationType.SINK,
				"Counter_B2": Station.StationType.DISPENSER_LETTUCE,
				"Counter_B4": Station.StationType.CHOPPING_BOARD,
			}
		4:
			# Nivel 4 — Gran Bistró Caótico (Mix Total + Malteadas + Café + VIP; ninguna estación clave en esquina)
			overrides = {
				"Grill_2": Station.StationType.OVEN,
				"Counter_T3": Station.StationType.FRYER,
				"Counter_T4": Station.StationType.CHOPPING_BOARD,
				"Counter_L4": Station.StationType.DISPENSER_DOUGH,
				"DispenserSoda": Station.StationType.COFFEE_MACHINE,
				"Counter_R3": Station.StationType.DISPENSER_PEPPERONI,
				"Counter_B1": Station.StationType.DISPENSER_SAUSAGE,
				"Counter_B2": Station.StationType.DISPENSER_HOTDOG_BUN,
				"Counter_B3": Station.StationType.DISPENSER_LETTUCE,
				"Counter_B4": Station.StationType.DISPENSER_TOMATO,
				"Counter_B5": Station.StationType.DISPENSER_POTATO,
				"Counter_B6": Station.StationType.BLENDER,
			}

	for node_name: String in overrides.keys():
		var st: Station = stations_root.get_node_or_null(node_name) as Station
		if st != null:
			st.set_station_type(overrides[node_name] as Station.StationType)


func _unhandled_input(event: InputEvent) -> void:
	if not GameManager.is_shift_active:
		return
	if event.is_action_pressed("switch_camera"):
		cycle_camera_mode()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_camera_zoom = clampf(_camera_zoom - 0.06, 0.78, 1.22)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_camera_zoom = clampf(_camera_zoom + 0.06, 0.78, 1.22)


func cycle_camera_mode() -> void:
	_camera_mode = ((_camera_mode + 1) % CAMERA_MODE_NAMES.size()) as CameraMode
	_camera_zoom = 1.0
	var mode_name: String = CAMERA_MODE_NAMES[_camera_mode]
	hud.set_camera_mode_text(mode_name)
	hud.show_camera_toast("📷 Vista: %s" % mode_name)
	GameManager.play_sfx("pickup")


func _process(delta: float) -> void:
	_camera_time += delta
	_update_dynamic_camera(delta)
	_update_guided_arrow()


func _update_dynamic_camera(delta: float) -> void:
	var p_pos: Vector3 = player.global_position
	var p_fwd: Vector3 = -player.global_transform.basis.z
	p_fwd.y = 0.0
	if p_fwd.length_squared() > 0.001:
		p_fwd = p_fwd.normalized()

	var target_pos: Vector3
	var target_look: Vector3
	var target_fov: float = 36.0
	var follow_lerp: float = 5.5

	var breath: Vector3 = Vector3(sin(_camera_time * 0.7) * 0.08, cos(_camera_time * 0.9) * 0.05, 0.0)

	match _camera_mode:
		CameraMode.FRONT_BISTRO:
			var offset_front: Vector3 = Vector3(0.0, 7.1, 8.1) * _camera_zoom
			target_look = Vector3(p_pos.x * 0.32, 0.45, p_pos.z * 0.22 - 0.1)
			target_pos = target_look + offset_front + breath
			target_fov = 40.0
			follow_lerp = 5.5

		CameraMode.CLOSE_FOLLOW:
			var offset_close: Vector3 = Vector3(0.0, 4.7, 5.1) * _camera_zoom
			target_look = Vector3(p_pos.x, 0.72, p_pos.z) + p_fwd * 0.5
			target_pos = Vector3(p_pos.x, 0.0, p_pos.z) + offset_close + breath * 0.5
			target_fov = 44.0
			follow_lerp = 7.0

		CameraMode.TOP_DOWN:
			var offset_top: Vector3 = Vector3(0.0, 11.4, 2.3) * _camera_zoom
			target_look = Vector3(p_pos.x * 0.22, 0.2, p_pos.z * 0.22)
			target_pos = target_look + offset_top
			target_fov = 38.0
			follow_lerp = 5.5

		CameraMode.ISOMETRIC_DYNAMIC:
			var offset_base: Vector3 = Vector3(-7.4, 9.1, 8.4) * _camera_zoom
			target_look = Vector3(p_pos.x * 0.28 + 0.65, 0.35, p_pos.z * 0.28 + 0.15)
			target_pos = target_look + offset_base + breath
			target_fov = 38.0
			follow_lerp = 5.0

	var weight: float = clampf(delta * follow_lerp, 0.0, 1.0)
	_camera_smooth_pos = _camera_smooth_pos.lerp(target_pos, weight)
	_camera_smooth_look = _camera_smooth_look.lerp(target_look, clampf(delta * (follow_lerp + 1.5), 0.0, 1.0))
	camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 6.0, 0.0, 1.0))

	var shake_offset: Vector3 = Vector3.ZERO
	if _shake_intensity > 0.001:
		shake_offset = Vector3(
			randf_range(-_shake_intensity, _shake_intensity),
			randf_range(-_shake_intensity, _shake_intensity),
			0.0
		)
		_shake_intensity = maxf(0.0, _shake_intensity - delta * 1.1)

	camera.global_position = _camera_smooth_pos + shake_offset
	if camera.global_position.distance_squared_to(_camera_smooth_look) > 0.01:
		camera.look_at(_camera_smooth_look, Vector3.UP)


func _update_guided_arrow() -> void:
	var target_station: Station = null
	var target_color: Color = Color(1.0, 0.85, 0.18, 1.0)

	if GameManager.is_shift_active and not GameManager.active_orders.is_empty():
		var held: FoodItem = player.held_item
		var first_recipe: String = String(GameManager.active_orders[0].get("recipe", "BURGER"))

		# Cualquier estación caliente con comida lista para sacar antes de que se queme
		var ready_cooker: Station = _find_station(func(s: Station) -> bool:
			var is_hot: bool = s.station_type == Station.StationType.GRILL or s.station_type == Station.StationType.FRYER or s.station_type == Station.StationType.OVEN
			return is_hot and s.current_item != null and s.current_item.cook_state == FoodItem.CookState.COOKED
		)

		if held != null:
			if _has_active_recipe(held.get_recipe_id()):
				target_station = _find_station_by_type(Station.StationType.DELIVERY)
				target_color = Color(0.26, 0.94, 0.42, 1.0)
			elif held.is_burnt():
				target_station = _find_station_by_type(Station.StationType.TRASH)
				target_color = Color(1.0, 0.3, 0.24, 1.0)
			elif held.can_be_chopped():
				target_station = _find_station(func(s: Station) -> bool:
					return s.station_type == Station.StationType.CHOPPING_BOARD and s.current_item == null
				)
				target_color = Color(1.0, 0.82, 0.2, 1.0)
			elif held.can_be_grilled():
				target_station = _find_station(func(s: Station) -> bool:
					return s.station_type == Station.StationType.GRILL and s.current_item == null
				)
				target_color = Color(1.0, 0.62, 0.16, 1.0)
			elif held.can_be_fried():
				target_station = _find_station(func(s: Station) -> bool:
					return s.station_type == Station.StationType.FRYER and s.current_item == null
				)
				target_color = Color(1.0, 0.72, 0.16, 1.0)
			elif held.can_be_baked():
				target_station = _find_station(func(s: Station) -> bool:
					return s.station_type == Station.StationType.OVEN and s.current_item == null
				)
				target_color = Color(1.0, 0.52, 0.14, 1.0)
			elif held.item_type == FoodItem.ItemType.DOUGH:
				if not held.has_cheese:
					target_station = _find_station_by_type(Station.StationType.DISPENSER_CHEESE)
				elif first_recipe == "PIZZA_PEPPERONI":
					target_station = _find_station_by_type(Station.StationType.DISPENSER_PEPPERONI)
				else:
					target_station = _find_closest_empty_counter()
			elif held.item_type == FoodItem.ItemType.PLATE or held.item_type == FoodItem.ItemType.BURGER or held.item_type == FoodItem.ItemType.CHEESEBURGER:
				target_station = _find_station(func(s: Station) -> bool:
					return s.current_item != null and held.can_accept_ingredient(s.current_item)
				)
				if target_station == null:
					target_station = _find_closest_empty_counter()
			else:
				target_station = _find_station(func(s: Station) -> bool:
					return s.station_type == Station.StationType.COUNTER and s.current_item != null and s.current_item.can_accept_ingredient(held)
				)
				if target_station == null:
					target_station = _find_closest_empty_counter()
		else:
			var ready_dish: Station = _find_station(func(s: Station) -> bool:
				return s.current_item != null and _has_active_recipe(s.current_item.get_recipe_id())
			)
			var raw_on_board: Station = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.CHOPPING_BOARD and s.current_item != null and s.current_item.cook_state == FoodItem.CookState.RAW
			)
			var chopped_on_board: Station = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.CHOPPING_BOARD and s.current_item != null and s.current_item.cook_state == FoodItem.CookState.CHOPPED
			)
			var cooking_meat: bool = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.GRILL and s.current_item != null and s.current_item.item_type == FoodItem.ItemType.MEAT
			) != null
			var cooking_sausage: bool = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.GRILL and s.current_item != null and s.current_item.item_type == FoodItem.ItemType.SAUSAGE
			) != null
			var frying_fries: bool = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.FRYER and s.current_item != null
			) != null
			var baking_pizza: bool = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.OVEN and s.current_item != null
			) != null
			var dough_on_counter: Station = _find_station(func(s: Station) -> bool:
				return s.station_type == Station.StationType.COUNTER and s.current_item != null and s.current_item.item_type == FoodItem.ItemType.DOUGH
			)

			if ready_dish != null:
				target_station = ready_dish
				target_color = Color(0.26, 0.94, 0.42, 1.0)
			elif ready_cooker != null:
				target_station = ready_cooker
				target_color = Color(0.35, 0.96, 0.44, 1.0)
			elif raw_on_board != null:
				target_station = raw_on_board
				target_color = Color(1.0, 0.82, 0.2, 1.0)
			elif chopped_on_board != null:
				target_station = chopped_on_board
				target_color = Color(0.55, 0.96, 0.48, 1.0)
			elif dough_on_counter != null:
				if not dough_on_counter.current_item.has_cheese:
					target_station = _find_station_by_type(Station.StationType.DISPENSER_CHEESE)
				elif first_recipe == "PIZZA_PEPPERONI":
					target_station = _find_station_by_type(Station.StationType.DISPENSER_PEPPERONI)
				else:
					target_station = _find_station_by_type(Station.StationType.DISPENSER_TOMATO)
			else:
				match first_recipe:
					"SODA": target_station = _find_station_by_type(Station.StationType.DISPENSER_SODA)
					"COFFEE": target_station = _find_station_by_type(Station.StationType.COFFEE_MACHINE)
					"MILKSHAKE": target_station = _find_station_by_type(Station.StationType.BLENDER)
					"FRIES":
						target_station = _find_station_by_type(Station.StationType.FRYER) if frying_fries else _find_station_by_type(Station.StationType.DISPENSER_POTATO)
					"HOTDOG":
						target_station = _find_station_by_type(Station.StationType.DISPENSER_PLATE) if cooking_sausage else _find_station_by_type(Station.StationType.DISPENSER_SAUSAGE)
					"SALAD": target_station = _find_station_by_type(Station.StationType.DISPENSER_LETTUCE)
					"PIZZA_MARGHERITA", "PIZZA_PEPPERONI":
						target_station = _find_station_by_type(Station.StationType.OVEN) if baking_pizza else _find_station_by_type(Station.StationType.DISPENSER_DOUGH)
					_:
						target_station = _find_station_by_type(Station.StationType.DISPENSER_PLATE) if cooking_meat else _find_station_by_type(Station.StationType.DISPENSER_MEAT)

	for st: Station in _stations:
		st.set_guide_active(st == target_station, target_color)


func _find_station(predicate: Callable) -> Station:
	for st: Station in _stations:
		if predicate.call(st):
			return st
	return null


func _find_station_by_type(st_type: Station.StationType) -> Station:
	for st: Station in _stations:
		if st.station_type == st_type:
			return st
	return null


func _has_active_recipe(recipe_id: String) -> bool:
	if recipe_id == "":
		return false
	for ord: Dictionary in GameManager.active_orders:
		if String(ord.get("recipe", "")) == recipe_id:
			return true
	return false


func _find_closest_empty_counter() -> Station:
	var best: Station = null
	var best_dist: float = 999.0
	for st: Station in _stations:
		if st.station_type == Station.StationType.COUNTER and st.current_item == null:
			var d: float = st.global_position.distance_to(player.global_position)
			if d < best_dist:
				best_dist = d
				best = st
	return best


func _on_sfx_requested(sfx_name: String) -> void:
	if not SFX_STREAMS.has(sfx_name):
		return
	var asp: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	asp.stream = SFX_STREAMS[sfx_name] as AudioStream
	if sfx_name == "step":
		asp.volume_db = -10.0
		asp.pitch_scale = randf_range(0.88, 1.14)
	elif sfx_name == "pickup" or sfx_name == "chop":
		asp.volume_db = -3.0
		asp.pitch_scale = randf_range(0.92, 1.10)
	else:
		asp.volume_db = -3.0
		asp.pitch_scale = 1.0
	asp.play()


func _on_food_burnt(_world_pos: Vector3) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.22)


func _on_order_expired(_order: Dictionary) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.15)


func _on_delivery_failed(_reason: String) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.13)


func _on_music_finished() -> void:
	if GameManager.music_enabled and GameManager.is_shift_active and _music_player != null:
		_music_player.play()


func _on_music_setting_changed(enabled: bool) -> void:
	if _music_player == null:
		return
	if enabled and GameManager.is_shift_active:
		if not _music_player.playing:
			_music_player.play()
	else:
		_music_player.stop()


func _on_time_changed_audio(time_left: float) -> void:
	if not GameManager.is_timed_countdown_mode():
		if _music_player != null:
			var target_p: float = 1.0 + minf(0.14, float(GameManager.current_wave - 1) * 0.025) if GameManager.current_mode == GameManager.GameMode.SURVIVAL else 1.0
			_music_player.pitch_scale = lerpf(_music_player.pitch_scale, target_p, 0.05)
		return

	if _music_player != null:
		var target_pitch: float = 1.12 if time_left <= 15.0 else 1.0
		_music_player.pitch_scale = lerpf(_music_player.pitch_scale, target_pitch, 0.08)

	var sec: int = int(ceil(time_left))
	if sec <= 10 and sec > 0 and sec != _last_tick_second:
		_last_tick_second = sec
		_on_sfx_requested("tick")


func _on_shift_ended_audio(_summary: Dictionary) -> void:
	if _music_player != null:
		_music_player.stop()


func _spawn_floating_text(world_pos: Vector3, text: String, color: Color) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.text = text
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 44
	lbl.outline_size = 12
	lbl.modulate = color
	lbl.outline_modulate = Color(0.1, 0.05, 0.03, 1.0)
	lbl.no_depth_test = true
	add_child(lbl)
	lbl.global_position = world_pos
	lbl.scale = Vector3(0.4, 0.4, 0.4)

	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector3(1.15, 1.15, 1.15), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "global_position:y", world_pos.y + 1.05, 1.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.45).set_delay(0.6)
	tw.set_parallel(false)
	tw.tween_callback(lbl.queue_free)


func _spawn_delivery_confetti(world_pos: Vector3, combo: int) -> void:
	var particles: CPUParticles3D = CPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 0.92
	particles.amount = mini(14 + combo * 6, 36)
	particles.lifetime = 0.85
	particles.direction = Vector3(0, 1, 0)
	particles.spread = 55.0
	particles.gravity = Vector3(0, -5.5, 0)
	particles.initial_velocity_min = 2.4
	particles.initial_velocity_max = 4.6
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.3

	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(0.11, 0.11, 0.04)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.18, 1.0) if combo < 3 else Color(1.0, 0.45, 0.14, 1.0)
	mesh.material = mat
	particles.mesh = mesh

	add_child(particles)
	particles.global_position = world_pos
	particles.emitting = true

	var tw: Tween = create_tween()
	tw.tween_interval(1.2)
	tw.tween_callback(particles.queue_free)
