class_name CareerVenueStages
extends Node3D
## Controla la evolución física y visual del local en Modo Carrera (Etapa 0 Puestico Callejero -> Etapa 4 Imperio Michelin ★★★)
## además de animar al personal contratado (Sous-Chef, Mesero Runner) y al Crítico Gastronómico.

const TEX_DIRT: Texture2D = preload("res://assets/textures/career_floor_dirt.jpg")
const TEX_WOOD_DECK: Texture2D = preload("res://assets/textures/career_floor_wood_deck.jpg")
const TEX_MARBLE_GOLD: Texture2D = preload("res://assets/textures/career_floor_marble_gold.jpg")

const MDL_STALL_CANOPY: PackedScene = preload("res://assets/models/career_stall_canopy.glb")
const MDL_WOOD_FENCE: PackedScene = preload("res://assets/models/career_wood_fence.glb")
const MDL_EXPANSION_SIGN: PackedScene = preload("res://assets/models/career_expansion_sign.glb")
const MDL_PLASTIC_STOOLS: PackedScene = preload("res://assets/models/career_plastic_stools.glb")
const MDL_PICNIC_UMBRELLA: PackedScene = preload("res://assets/models/career_picnic_umbrella.glb")
const MDL_FOODTRUCK_FACADE: PackedScene = preload("res://assets/models/career_foodtruck_facade.glb")
const MDL_PERGOLA: PackedScene = preload("res://assets/models/career_pergola.glb")
const MDL_PASTRY_CASE: PackedScene = preload("res://assets/models/career_pastry_case.glb")
const MDL_RED_CARPET: PackedScene = preload("res://assets/models/career_red_carpet.glb")
const MDL_FOUNTAIN: PackedScene = preload("res://assets/models/career_fountain.glb")
const MDL_MARQUEE: PackedScene = preload("res://assets/models/career_marquee_sign.glb")
const MDL_MICHELIN: PackedScene = preload("res://assets/models/career_michelin_plaque.glb")

const MDL_CRITIC: PackedScene = preload("res://assets/models/career_char_critic.glb")
const MDL_WAITER: PackedScene = preload("res://assets/models/career_char_waiter.glb")
const MDL_SOUSCHEF: PackedScene = preload("res://assets/models/career_char_souschef.glb")
const MDL_CUST1: PackedScene = preload("res://assets/models/rest_customer_1.glb")
const MDL_CUST2: PackedScene = preload("res://assets/models/rest_customer_2.glb")
const MDL_SCOOTER: PackedScene = preload("res://assets/models/city_scooter.glb")

var _time: float = 0.0
var _animated_chars: Array[Dictionary] = []
var _waiter_node: Node3D = null
var _waiter_delivery_timer: float = 0.0
var _island_prep: Station = null
var _delivery_station: Station = null


func apply_career_venue(
	restaurant_env: Node3D,
	walls_and_decor: Node3D,
	floor_inner: MeshInstance3D,
	stations: Array[Station],
	island_prep: Station,
	delivery_station: Station
) -> void:
	_island_prep = island_prep
	_delivery_station = delivery_station

	var stage: int = GameManager.get_career_stage()
	var has_pergola: bool = GameManager.has_career_upgrade("patio_pergola") or stage >= 3
	var has_fountain: bool = GameManager.has_career_upgrade("luxury_fountain") or stage >= 4
	var has_gala: bool = GameManager.has_career_upgrade("michelin_gala") or stage >= 4

	# 1. Transformar el suelo de la cocina según la etapa del negocio!
	if floor_inner != null:
		if stage <= 1:
			_apply_floor_texture(floor_inner, TEX_WOOD_DECK, Vector3(3.0, 2.2, 1.0), Color(0.86, 0.78, 0.68, 1.0))
		elif has_gala:
			_apply_floor_texture(floor_inner, TEX_MARBLE_GOLD, Vector3(3.2, 2.5, 1.0), Color(0.92, 0.90, 0.85, 1.0))
		# Etapas 2 y 3 mantienen el clásico suelo ajedrezado rojo/crema de Main.tscn

	# 2. Actualizar estilo de mesones a Mármol y Nogal en Etapa 4 / Gala Michelin!
	if has_gala:
		for st: Station in stations:
			if st.station_type == Station.StationType.COUNTER:
				st.set_luxury_counter_style(true)

	# 3. Controlar paredes/decoración de cocina y restaurante según etapa
	if stage == 0:
		# ETAPA 0: Puestico Callejero humilde — ocultar salón, paredes lujosas y decoraciones avanzadas
		if restaurant_env != null:
			restaurant_env.visible = false
		_set_kitchen_walls_stage(walls_and_decor, 0)
		_build_stage_0_street_stall()
	elif stage == 1:
		# ETAPA 1: Food Truck & Patio Picnic — terreno lateral con mesas picnic con sombrillas
		if restaurant_env != null:
			restaurant_env.visible = false
		_set_kitchen_walls_stage(walls_and_decor, 1)
		_build_stage_1_food_truck()
	elif stage == 2:
		# ETAPA 2: Diner del Barrio — cocina completa + barra + patio frontal, lote derecho aún sin cabinas
		if restaurant_env != null:
			restaurant_env.visible = true
			_trim_restaurant_for_stage_2(restaurant_env)
		_set_kitchen_walls_stage(walls_and_decor, 2)
		_build_stage_2_diner_extras()
	else:
		# ETAPA 3 y 4: Restaurante completo + Pérgola, Vitrina, Scooter, Crítico, y Lujo Michelin en Etapa 4!
		if restaurant_env != null:
			restaurant_env.visible = true
		_set_kitchen_walls_stage(walls_and_decor, stage)
		if has_pergola:
			_build_pergola_and_pastry()
		if stage >= 3:
			_build_stage_3_bistro_life()
		if has_fountain:
			_build_luxury_fountain()
		if has_gala:
			_build_stage_4_michelin_gala()

	# 4. Personal contratado físicamente presente en tu cocina!
	if GameManager.has_career_upgrade("staff_souschef"):
		var sc: Node3D = _spawn_prop(MDL_SOUSCHEF, Vector3(0.5, 0.0, -1.72), Vector3(0, 0, 0), 0.85)
		_register_char(sc, "souschef")
	if GameManager.has_career_upgrade("staff_waiter"):
		_waiter_node = _spawn_prop(MDL_WAITER, Vector3(1.75, 0.0, -0.35), Vector3(0, PI * 0.5, 0), 0.85)
		_register_char(_waiter_node, "waiter")


func _process(delta: float) -> void:
	_time += delta

	# Animar personajes especiales (Sous-Chef, Mesero, Crítico, clientes del puestico/picnic)
	for entry: Dictionary in _animated_chars:
		var root: Node3D = entry["node"] as Node3D
		if not is_instance_valid(root):
			continue
		var phase: float = float(entry["phase"])
		var role: String = String(entry["role"])
		var body: Node3D = entry["body"] as Node3D
		var head: Node3D = entry["head"] as Node3D
		var hr: Node3D = entry["hand_r"] as Node3D

		if role == "souschef":
			if body != null:
				body.position.y = float(entry["body_y"]) + absf(sin(_time * 6.0)) * 0.03
			if hr != null:
				hr.rotation.x = sin(_time * 12.0) * 0.45
		elif role == "waiter":
			if body != null:
				body.position.y = float(entry["body_y"]) + absf(sin(_time * 4.2)) * 0.03
			if head != null:
				head.rotation.y = sin(_time * 1.8) * 0.25
		elif role == "critic":
			if head != null:
				head.rotation.y = sin(_time * 1.4 + phase) * 0.30
			if hr != null:
				hr.rotation.x = sin(_time * 5.0) * 0.18
		else:
			root.position.y = float(entry["base_y"]) + sin(_time * 2.5 + phase) * 0.022
			root.rotation.z = sin(_time * 1.8 + phase) * 0.04

	# IA real del Mesero / Runner: entrega platos terminados que el jugador deje sobre la Isla Central!
	if GameManager.is_shift_active and GameManager.is_career_mode() and GameManager.has_career_upgrade("staff_waiter"):
		if is_instance_valid(_island_prep) and _island_prep.current_item != null:
			var rid: String = _island_prep.current_item.get_recipe_id()
			if rid != "" and _has_active_order(rid):
				_waiter_delivery_timer += delta
				if _waiter_delivery_timer >= 1.1:
					_waiter_delivery_timer = 0.0
					var dish: FoodItem = _island_prep.take_item()
					if dish != null:
						var del_pos: Vector3 = _delivery_station.global_position if is_instance_valid(_delivery_station) else _island_prep.global_position
						GameManager.try_deliver(rid, del_pos)
						GameManager.floating_text_requested.emit(_island_prep.global_position + Vector3(0, 1.5, 0), "¡Mesero entregó!", Color(0.55, 0.94, 1.0, 1.0))
						dish.queue_free()
			else:
				_waiter_delivery_timer = 0.0
		else:
			_waiter_delivery_timer = 0.0


func _has_active_order(recipe_id: String) -> bool:
	for ord: Dictionary in GameManager.active_orders:
		if String(ord.get("recipe", "")) == recipe_id:
			return true
	return false


func _apply_floor_texture(floor_mesh: MeshInstance3D, tex: Texture2D, uv_sc: Vector3, tint: Color) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = tex
	mat.roughness = 0.84
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat.uv1_scale = uv_sc
	floor_mesh.material_override = mat


func _set_kitchen_walls_stage(walls_root: Node3D, stage: int) -> void:
	if walls_root == null:
		return
	var hide_in_stall: Array[String] = [
		"BackWallUpper", "BackWallLower", "BackWallDado", "BackWallTrim",
		"RightWallUpper", "RightWallLower", "RightWallDado", "RightWallTrim",
		"DecorHood", "DecorDoor", "DecorWindow", "DecorPanRack", "DecorClock", "DecorSpiceShelf", "DecorLampBack", "DecorPlantCorner"
	]
	for child: Node in walls_root.get_children():
		if not (child is Node3D):
			continue
		var n3: Node3D = child as Node3D
		if stage == 0:
			n3.visible = not hide_in_stall.has(child.name)
		elif stage == 1:
			n3.visible = child.name != "DecorHood" and child.name != "DecorPanRack"
		else:
			n3.visible = true


func _trim_restaurant_for_stage_2(rest_env: Node3D) -> void:
	# En Etapa 2 (Diner inicial) mostramos la barra + patio, pero aún no las cabinas de lujo ni rockola
	var hide_stage2: Array[String] = ["BoothBack", "BoothSide", "Jukebox", "HostRegister", "DiningLamp1", "DiningLamp2"]
	var furn: Node = rest_env.get_node_or_null("Furniture")
	if furn != null:
		for c: Node in furn.get_children():
			if c is Node3D and hide_stage2.has(c.name):
				(c as Node3D).visible = false
	var cust: Node = rest_env.get_node_or_null("Customers")
	if cust != null:
		for c: Node in cust.get_children():
			if c is Node3D and (c.name == "CustomerBooth1" or c.name == "CustomerBooth2" or c.name == "CustomerVipBooth"):
				(c as Node3D).visible = false


func _build_stage_0_street_stall() -> void:
	# Lote de tierra/cemento alrededor del puestico + vallas de madera + cartel "EXPANSION"
	_spawn_ground_plane(Vector3(7.0, 0.002, 0.65), Vector2(6.0, 7.8), TEX_DIRT, Vector3(2.2, 2.8, 1.0))
	_spawn_ground_plane(Vector3(1.7, 0.001, 5.2), Vector2(16.6, 4.2), TEX_DIRT, Vector3(4.2, 1.6, 1.0))
	_spawn_ground_plane(Vector3(-5.45, 0.001, 0.5), Vector2(2.6, 7.4), TEX_DIRT, Vector3(1.2, 2.6, 1.0))

	# Dos toldos de lona rústica detrás de la fila principal de la cocina
	_spawn_prop(MDL_STALL_CANOPY, Vector3(-2.1, 0.0, -3.55), Vector3(0, 0, 0), 1.05)
	_spawn_prop(MDL_STALL_CANOPY, Vector3(1.7, 0.0, -3.55), Vector3(0, 0, 0), 1.05)

	# Valla rústica de madera cerrando el lote vacío de futura expansión (derecha)
	_spawn_prop(MDL_WOOD_FENCE, Vector3(5.6, 0.0, -2.8), Vector3(0, 0, 0), 1.0)
	_spawn_prop(MDL_WOOD_FENCE, Vector3(8.2, 0.0, -2.8), Vector3(0, 0, 0), 1.0)
	_spawn_prop(MDL_WOOD_FENCE, Vector3(9.5, 0.0, -1.2), Vector3(0, PI * 0.5, 0), 1.0)
	_spawn_prop(MDL_WOOD_FENCE, Vector3(9.5, 0.0, 1.4), Vector3(0, PI * 0.5, 0), 1.0)

	# Cartel de madera "EXPANSION" en el lote vacío + banquitos plásticos + cajas de madera
	_spawn_prop(MDL_EXPANSION_SIGN, Vector3(6.8, 0.0, 0.4), Vector3(0, -0.25, 0), 1.15)
	_spawn_prop(MDL_PLASTIC_STOOLS, Vector3(-1.4, 0.0, 4.3), Vector3(0, 0.2, 0), 1.05)
	_spawn_prop(MDL_PLASTIC_STOOLS, Vector3(2.2, 0.0, 4.5), Vector3(0, -0.4, 0), 1.05)

	# 2 vecinos curiosos esperando en tu puestico humilde
	var c1: Node3D = _spawn_prop(MDL_CUST1, Vector3(-1.8, 0.0, 4.9), Vector3(0, PI, 0), 0.92)
	var c2: Node3D = _spawn_prop(MDL_CUST2, Vector3(1.8, 0.0, 5.1), Vector3(0, PI, 0), 0.92)
	_register_char(c1, "guest")
	_register_char(c2, "guest")


func _build_stage_1_food_truck() -> void:
	# Suelo de madera + patio de adoquín/tierra limpio con 2 mesas picnic con sombrillas
	_spawn_ground_plane(Vector3(7.0, 0.002, 0.65), Vector2(6.0, 7.8), TEX_WOOD_DECK, Vector3(2.4, 3.0, 1.0))
	_spawn_ground_plane(Vector3(1.7, 0.001, 5.2), Vector2(16.6, 4.2), TEX_DIRT, Vector3(4.2, 1.6, 1.0))

	# Fachada superior estilo Food Truck en la pared trasera
	_spawn_prop(MDL_FOODTRUCK_FACADE, Vector3(0.0, 0.0, -3.15), Vector3(0, 0, 0), 1.05)

	# 2 Mesas de Picnic con sombrillas a rayas en el patio lateral y frontal
	_spawn_prop(MDL_PICNIC_UMBRELLA, Vector3(6.8, 0.0, -0.2), Vector3(0, 0.25, 0), 1.05)
	_spawn_prop(MDL_PICNIC_UMBRELLA, Vector3(0.4, 0.0, 5.0), Vector3(0, 0.0, 0), 1.05)
	_spawn_prop(MDL_EXPANSION_SIGN, Vector3(7.6, 0.0, 3.0), Vector3(0, -0.35, 0), 1.0)
	_spawn_prop(MDL_WOOD_FENCE, Vector3(9.5, 0.0, -1.0), Vector3(0, PI * 0.5, 0), 1.0)

	# 3 clientes disfrutando en el picnic
	_register_char(_spawn_prop(MDL_CUST1, Vector3(6.8, 0.0, 0.65), Vector3(0, PI, 0), 0.92), "guest")
	_register_char(_spawn_prop(MDL_CUST2, Vector3(0.4, 0.0, 5.75), Vector3(0, PI, 0), 0.92), "guest")
	_register_char(_spawn_prop(MDL_CUST1, Vector3(-0.2, 0.0, 4.25), Vector3(0, 0, 0), 0.92), "guest")


func _build_stage_2_diner_extras() -> void:
	# En Etapa 2, la parte derecha aún tiene un letrero de futura expansión del salón
	_spawn_prop(MDL_EXPANSION_SIGN, Vector3(7.8, 0.0, 0.2), Vector3(0, -0.4, 0), 0.95)
	_spawn_prop(MDL_PICNIC_UMBRELLA, Vector3(7.6, 0.0, -1.6), Vector3(0, 0.0, 0), 0.92)


func _build_pergola_and_pastry() -> void:
	# Pérgola iluminada con enredaderas cubriendo las mesas del patio frontal
	_spawn_prop(MDL_PERGOLA, Vector3(0.3, 0.0, 4.75), Vector3(0, 0, 0), 1.12)
	# Vitrina iluminada de postres junto a la entrada del salón
	_spawn_prop(MDL_PASTRY_CASE, Vector3(6.6, 0.0, 3.3), Vector3(0, 0, 0), 0.95)


func _build_stage_3_bistro_life() -> void:
	# Scooter repartidora estacionada afuera + Crítico Gastronómico visitando la terraza!
	_spawn_prop(MDL_SCOOTER, Vector3(10.3, 0.0, 5.2), Vector3(0, -0.55, 0), 0.95)
	var critic: Node3D = _spawn_prop(MDL_CRITIC, Vector3(4.5, 0.0, 5.15), Vector3(0, -0.45, 0), 0.95)
	_register_char(critic, "critic")


func _build_luxury_fountain() -> void:
	# Fuente de piedra ornamental con agua turquesa en la esquina suroeste del patio (despejada!)
	_spawn_prop(MDL_FOUNTAIN, Vector3(-5.2, 0.0, 5.0), Vector3(0, 0, 0), 0.95)


func _build_stage_4_michelin_gala() -> void:
	# Cartel luminoso cálido en el techo con 3 estrellas doradas
	_spawn_prop(MDL_MARQUEE, Vector3(0.0, 2.68, -3.14), Vector3(0, 0, 0), 1.05)
	# Alfombra roja + postes dorados frente a la entrada del restaurante
	_spawn_prop(MDL_RED_CARPET, Vector3(8.1, 0.0, 5.55), Vector3(0, 0, 0), 1.0)
	# Placa dorada 3 Estrellas Michelin en la pared de la cocina
	_spawn_prop(MDL_MICHELIN, Vector3(0.5, 1.95, -2.98), Vector3(0, 0, 0), 0.85)


func _spawn_ground_plane(pos: Vector3, sz: Vector2, tex: Texture2D, uv_sc: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = sz
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.84, 0.78, 0.72, 1.0)
	mat.albedo_texture = tex
	mat.roughness = 0.88
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat.uv1_scale = uv_sc
	pm.material = mat
	mi.mesh = pm
	mi.position = pos
	add_child(mi)
	return mi


func _spawn_prop(scene: PackedScene, pos: Vector3, rot: Vector3, sc: float = 1.0) -> Node3D:
	var inst: Node3D = scene.instantiate() as Node3D
	inst.position = pos
	inst.rotation = rot
	inst.scale = Vector3(sc, sc, sc)
	add_child(inst)
	return inst


func _register_char(node: Node3D, role: String) -> void:
	if node == null:
		return
	var body: Node3D = node.find_child("BodyRoot", true, false) as Node3D
	_animated_chars.append({
		"node": node,
		"role": role,
		"base_y": node.position.y,
		"body": body,
		"body_y": body.position.y if body != null else 0.0,
		"head": node.find_child("HeadGroup", true, false) as Node3D,
		"hand_r": node.find_child("HandR", true, false) as Node3D,
		"phase": randf() * TAU,
	})
