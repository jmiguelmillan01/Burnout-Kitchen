class_name Station
extends StaticBody3D
## Estación interactiva de cocina: mesones, dispensadores, plancha, tabla de picar, freidora, horno, cafetera, licuadora, entrega y basura.

enum StationType {
	COUNTER,
	DISPENSER_BUN,
	DISPENSER_MEAT,
	DISPENSER_PLATE,
	GRILL,
	DELIVERY,
	TRASH,
	DISPENSER_CHEESE,
	DISPENSER_SODA,
	CHOPPING_BOARD,
	FRYER,
	OVEN,
	COFFEE_MACHINE,
	BLENDER,
	SINK,
	DISPENSER_LETTUCE,
	DISPENSER_TOMATO,
	DISPENSER_POTATO,
	DISPENSER_SAUSAGE,
	DISPENSER_HOTDOG_BUN,
	DISPENSER_DOUGH,
	DISPENSER_PEPPERONI,
}

const FOOD_ITEM_SCENE: PackedScene = preload("res://scenes/FoodItem.tscn")
const STATION_MODELS: Dictionary = {
	StationType.COUNTER: preload("res://assets/models/counter_base.glb"),
	StationType.DISPENSER_BUN: preload("res://assets/models/dispenser_bun.glb"),
	StationType.DISPENSER_MEAT: preload("res://assets/models/dispenser_meat.glb"),
	StationType.DISPENSER_PLATE: preload("res://assets/models/dispenser_plate.glb"),
	StationType.GRILL: preload("res://assets/models/grill_station.glb"),
	StationType.DELIVERY: preload("res://assets/models/delivery_window.glb"),
	StationType.TRASH: preload("res://assets/models/trash_bin.glb"),
	StationType.DISPENSER_CHEESE: preload("res://assets/models/dispenser_cheese.glb"),
	StationType.DISPENSER_SODA: preload("res://assets/models/dispenser_soda.glb"),
	StationType.CHOPPING_BOARD: preload("res://assets/models/chopping_board_station.glb"),
	StationType.FRYER: preload("res://assets/models/fryer_station.glb"),
	StationType.OVEN: preload("res://assets/models/pizza_oven.glb"),
	StationType.COFFEE_MACHINE: preload("res://assets/models/coffee_machine.glb"),
	StationType.BLENDER: preload("res://assets/models/blender_station.glb"),
	StationType.SINK: preload("res://assets/models/sink_station.glb"),
	StationType.DISPENSER_LETTUCE: preload("res://assets/models/dispenser_lettuce.glb"),
	StationType.DISPENSER_TOMATO: preload("res://assets/models/dispenser_tomato.glb"),
	StationType.DISPENSER_POTATO: preload("res://assets/models/dispenser_potato.glb"),
	StationType.DISPENSER_SAUSAGE: preload("res://assets/models/dispenser_sausage.glb"),
	StationType.DISPENSER_HOTDOG_BUN: preload("res://assets/models/dispenser_hotdog_bun.glb"),
	StationType.DISPENSER_DOUGH: preload("res://assets/models/dispenser_dough.glb"),
	StationType.DISPENSER_PEPPERONI: preload("res://assets/models/dispenser_pepperoni.glb"),
}

const LUXURY_COUNTER_MODEL: PackedScene = preload("res://assets/models/career_counter_luxury.glb")

const COOK_TIME: float = 4.0
const BURN_TIME: float = 8.0
const OVEN_COOK_TIME: float = 5.0
const OVEN_BURN_TIME: float = 9.5

@export var station_type: StationType = StationType.COUNTER

var current_item: FoodItem = null
var _brew_active: bool = false
var _brew_progress: float = 0.0
var _brew_duration: float = 2.5
var _alert_beep_timer: float = 0.0
var _blink_accum: float = 0.0
var _is_highlighted: bool = false
var _highlight_material: StandardMaterial3D = null
var _bar_fill_material: StandardMaterial3D = null
var _smoke_material: StandardMaterial3D = null
var _arrow_material: StandardMaterial3D = null
var _guide_base_y: float = 1.85
var _guide_time: float = 0.0
var _burnt_auto_clean_timer: float = 0.0
var _auto_chop_timer: float = 0.0
var _use_luxury_counter: bool = false

@onready var visuals: Node3D = $Visuals
@onready var highlight_mesh: MeshInstance3D = $HighlightMesh
@onready var place_point: Marker3D = $PlacePoint
@onready var station_label: Label3D = $StationLabel
@onready var action_hint_label: Label3D = $ActionHintLabel
@onready var guide_arrow: Node3D = $GuideArrow
@onready var arrow_head: MeshInstance3D = $GuideArrow/ArrowHead
@onready var arrow_stem: MeshInstance3D = $GuideArrow/ArrowStem
@onready var progress_root: Node3D = $ProgressRoot
@onready var progress_fill: MeshInstance3D = $ProgressRoot/BarFill
@onready var status_label: Label3D = $ProgressRoot/StatusLabel
@onready var smoke_particles: CPUParticles3D = $SmokeParticles
@onready var sizzle_player: AudioStreamPlayer3D = $SizzlePlayer


func _ready() -> void:
	_setup_station_appearance()
	_setup_progress_bar()
	highlight_mesh.visible = false
	action_hint_label.visible = false
	guide_arrow.visible = false
	progress_root.visible = false
	smoke_particles.emitting = false


func set_luxury_counter_style(enabled: bool) -> void:
	_use_luxury_counter = enabled
	if is_node_ready() and station_type == StationType.COUNTER:
		_setup_station_appearance()


func set_station_type(new_type: StationType) -> void:
	station_type = new_type
	_brew_active = false
	_brew_progress = 0.0
	if current_item != null:
		current_item.queue_free()
		current_item = null
	if is_node_ready():
		_stop_active_feedback()
		_setup_station_appearance()


func _process(delta: float) -> void:
	if progress_root.visible:
		var cam: Camera3D = get_viewport().get_camera_3d()
		if cam != null:
			progress_root.look_at(cam.global_position, Vector3.UP)
			progress_root.rotate_y(PI)

	if guide_arrow.visible:
		_guide_time += delta * 5.2
		guide_arrow.position.y = _guide_base_y + sin(_guide_time) * 0.14
		guide_arrow.rotation.y += delta * 2.4

	if not GameManager.is_shift_active:
		if sizzle_player.playing:
			sizzle_player.stop()
		return

	match station_type:
		StationType.GRILL:
			if current_item != null and (current_item.item_type == FoodItem.ItemType.MEAT or current_item.item_type == FoodItem.ItemType.SAUSAGE):
				_process_timed_cooking(delta, COOK_TIME, BURN_TIME, "Asando...", false)
			else:
				_stop_active_feedback()
		StationType.FRYER:
			if current_item != null and (current_item.item_type == FoodItem.ItemType.POTATO or current_item.item_type == FoodItem.ItemType.FRIES):
				_process_timed_cooking(delta, COOK_TIME, BURN_TIME, "Friendo...", true)
			else:
				_stop_active_feedback()
		StationType.OVEN:
			if current_item != null and _is_pizza_item(current_item):
				_process_timed_cooking(delta, OVEN_COOK_TIME, OVEN_BURN_TIME, "Horneando...", false)
			else:
				_stop_active_feedback()
		StationType.CHOPPING_BOARD:
			if GameManager.is_career_mode() and GameManager.has_career_upgrade("staff_souschef") and current_item != null and current_item.cook_state == FoodItem.CookState.RAW and current_item.can_be_chopped():
				_auto_chop_timer += delta
				progress_root.visible = true
				var ratio: float = clampf(_auto_chop_timer / 1.4, 0.0, 1.0)
				current_item.chop_progress = maxf(current_item.chop_progress, ratio)
				_update_bar(current_item.chop_progress, Color(0.38, 0.84, 0.96, 1.0), "Sous-Chef picando...")
				if current_item.chop_progress >= 0.99:
					_auto_chop_timer = 0.0
					current_item.set_cook_state(FoodItem.CookState.CHOPPED)
					current_item.play_pop_tween()
					_update_bar(1.0, Color(0.28, 0.9, 0.36, 1.0), "¡Picado!")
					GameManager.play_sfx("cooked")
			else:
				_auto_chop_timer = 0.0
		StationType.COFFEE_MACHINE, StationType.BLENDER:
			if _brew_active:
				_process_brewing(delta)


func set_highlighted(enabled: bool) -> void:
	_is_highlighted = enabled
	highlight_mesh.visible = enabled
	if not enabled:
		action_hint_label.visible = false
	if enabled and _highlight_material != null:
		_highlight_material.albedo_color = Color(1.0, 0.86, 0.28, 0.28)
		_highlight_material.emission = Color(1.0, 0.82, 0.22, 1.0)


func set_guide_active(active: bool, arrow_color: Color = Color(1.0, 0.84, 0.16, 1.0)) -> void:
	guide_arrow.visible = active
	if active and _arrow_material != null:
		_arrow_material.albedo_color = arrow_color


func update_action_hint(player: Player) -> void:
	if not _is_highlighted or player == null:
		action_hint_label.visible = false
		return

	var hint_text: String = ""
	var hint_color: Color = Color(1.0, 0.96, 0.65, 1.0)
	var held: FoodItem = player.held_item

	match station_type:
		StationType.DISPENSER_MEAT:
			if held == null: hint_text = "[Clic Izq] Coger Carne"
		StationType.DISPENSER_BUN:
			if held == null: hint_text = "[Clic Izq] Coger Pan"
			elif _can_quick_add(held, FoodItem.ItemType.BUN):
				hint_text = "[Clic Izq] Añadir Pan al Plato"
				hint_color = Color(0.55, 1.0, 0.58, 1.0)
		StationType.DISPENSER_PLATE:
			if held == null: hint_text = "[Clic Izq] Coger Plato"
		StationType.DISPENSER_CHEESE:
			if held == null: hint_text = "[Clic Izq] Coger Queso"
			elif _can_quick_add(held, FoodItem.ItemType.CHEESE):
				hint_text = "[Clic Izq] Añadir Queso"
				hint_color = Color(1.0, 0.88, 0.32, 1.0)
		StationType.DISPENSER_SODA:
			if held == null:
				hint_text = "[Clic Izq] Servir Refresco"
				hint_color = Color(0.55, 0.92, 1.0, 1.0)
		StationType.DISPENSER_LETTUCE:
			if held == null: hint_text = "[Clic Izq] Coger Lechuga"
		StationType.DISPENSER_TOMATO:
			if held == null: hint_text = "[Clic Izq] Coger Tomate"
		StationType.DISPENSER_POTATO:
			if held == null: hint_text = "[Clic Izq] Coger Papa"
		StationType.DISPENSER_SAUSAGE:
			if held == null: hint_text = "[Clic Izq] Coger Salchicha"
		StationType.DISPENSER_HOTDOG_BUN:
			if held == null: hint_text = "[Clic Izq] Coger Pan Hot Dog"
			elif _can_quick_add(held, FoodItem.ItemType.HOTDOG_BUN):
				hint_text = "[Clic Izq] Añadir Pan Hot Dog"
				hint_color = Color(0.55, 1.0, 0.58, 1.0)
		StationType.DISPENSER_DOUGH:
			if held == null: hint_text = "[Clic Izq] Coger Masa de Pizza"
		StationType.DISPENSER_PEPPERONI:
			if held == null: hint_text = "[Clic Izq] Coger Pepperoni"
			elif _can_quick_add(held, FoodItem.ItemType.PEPPERONI):
				hint_text = "[Clic Izq] Añadir Pepperoni a Pizza"
				hint_color = Color(1.0, 0.65, 0.45, 1.0)

		StationType.COUNTER:
			if held != null and current_item == null:
				hint_text = "[Clic Izq] Dejar aquí"
			elif held == null and current_item != null:
				hint_text = "[Clic Izq] Coger %s" % current_item.get_display_name()
			elif held != null and current_item != null:
				if current_item.can_accept_ingredient(held):
					hint_text = "[Clic Izq] Combinar en %s" % current_item.get_display_name()
					hint_color = Color(0.55, 1.0, 0.58, 1.0)
				elif held.can_accept_ingredient(current_item):
					hint_text = "[Clic Izq] Añadir a tu Plato"
					hint_color = Color(0.55, 1.0, 0.58, 1.0)

		StationType.CHOPPING_BOARD:
			if current_item == null and held != null and held.can_be_chopped():
				hint_text = "[Clic Izq] Poner para Picar"
				hint_color = Color(1.0, 0.85, 0.35, 1.0)
			elif current_item != null:
				if current_item.cook_state == FoodItem.CookState.RAW:
					hint_text = "[Clic Izq] ¡PICAR! (%d%%)" % int(current_item.chop_progress * 100.0)
					hint_color = Color(1.0, 0.78, 0.25, 1.0)
				elif held == null:
					hint_text = "[Clic Izq] Coger %s" % current_item.get_display_name()
					hint_color = Color(0.45, 1.0, 0.48, 1.0)
				elif held.can_accept_ingredient(current_item):
					hint_text = "[Clic Izq] Añadir %s" % current_item.get_display_name()
					hint_color = Color(0.45, 1.0, 0.48, 1.0)

		StationType.GRILL:
			if current_item == null and held != null and held.can_be_grilled():
				hint_text = "[Clic Izq] Asar en Plancha (4s)"
				hint_color = Color(1.0, 0.78, 0.35, 1.0)
			elif current_item != null:
				if held == null:
					if current_item.cook_state == FoodItem.CookState.COOKED:
						hint_text = "[Clic Izq] ¡Sacar %s!" % current_item.get_display_name()
						hint_color = Color(0.45, 1.0, 0.48, 1.0)
					elif current_item.cook_state == FoodItem.CookState.BURNT:
						hint_text = "[Clic Izq] Sacar Quemada"
						hint_color = Color(1.0, 0.38, 0.34, 1.0)
					else:
						hint_text = "Asando... ([Clic Izq] Sacar)"
				elif held.can_accept_ingredient(current_item):
					hint_text = "[Clic Izq] ¡Emplatar!"
					hint_color = Color(0.45, 1.0, 0.48, 1.0)

		StationType.FRYER:
			if current_item == null and held != null and held.can_be_fried():
				hint_text = "[Clic Izq] Freír Papas (4s)"
				hint_color = Color(1.0, 0.82, 0.28, 1.0)
			elif current_item != null and held == null:
				if current_item.item_type == FoodItem.ItemType.FRIES and current_item.cook_state == FoodItem.CookState.COOKED:
					hint_text = "[Clic Izq] ¡Sacar Papas Listas!"
					hint_color = Color(0.45, 1.0, 0.48, 1.0)
				elif current_item.cook_state == FoodItem.CookState.BURNT:
					hint_text = "[Clic Izq] Sacar Quemadas"
					hint_color = Color(1.0, 0.38, 0.34, 1.0)
				else:
					hint_text = "Friendo... ([Clic Izq] Sacar)"

		StationType.OVEN:
			if current_item == null and held != null and held.can_be_baked():
				hint_text = "[Clic Izq] Hornear Pizza (5s)"
				hint_color = Color(1.0, 0.7, 0.25, 1.0)
			elif current_item != null and held == null:
				if current_item.cook_state == FoodItem.CookState.COOKED:
					hint_text = "[Clic Izq] ¡Sacar Pizza Lista!"
					hint_color = Color(0.45, 1.0, 0.48, 1.0)
				elif current_item.cook_state == FoodItem.CookState.BURNT:
					hint_text = "[Clic Izq] Sacar Pizza Quemada"
					hint_color = Color(1.0, 0.38, 0.34, 1.0)
				else:
					hint_text = "Horneando... ([Clic Izq] Sacar)"

		StationType.COFFEE_MACHINE:
			if _brew_active:
				hint_text = "Preparando Café..."
			elif current_item != null and held == null:
				hint_text = "[Clic Izq] Coger Café Listo"
				hint_color = Color(0.45, 1.0, 0.48, 1.0)
			elif current_item == null and held == null:
				hint_text = "[Clic Izq] Preparar Café (2.5s)"
				hint_color = Color(0.96, 0.8, 0.5, 1.0)

		StationType.BLENDER:
			if _brew_active:
				hint_text = "Licuando Malteada..."
			elif current_item != null and held == null:
				hint_text = "[Clic Izq] Coger Malteada Lista"
				hint_color = Color(1.0, 0.72, 0.85, 1.0)
			elif current_item == null and held == null:
				hint_text = "[Clic Izq] Licuar Malteada (3s)"
				hint_color = Color(1.0, 0.72, 0.85, 1.0)

		StationType.DELIVERY:
			if held != null:
				if held.get_recipe_id() != "":
					hint_text = "[Clic Izq] ¡ENTREGAR %s!" % held.get_display_name().to_upper()
					hint_color = Color(0.38, 1.0, 0.48, 1.0)
				else:
					hint_text = "Falta terminar la receta"
					hint_color = Color(1.0, 0.5, 0.4, 1.0)

		StationType.TRASH:
			if held != null:
				hint_text = "[Clic Izq] Tirar a la Basura"
				hint_color = Color(1.0, 0.48, 0.38, 1.0)

	action_hint_label.visible = hint_text != ""
	action_hint_label.text = hint_text
	action_hint_label.modulate = hint_color


func interact(player: Player) -> bool:
	if interact_pickup(player):
		return true
	return interact_place(player)


func interact_pickup(player: Player) -> bool:
	match station_type:
		StationType.DISPENSER_BUN: return _handle_dispenser(player, FoodItem.ItemType.BUN)
		StationType.DISPENSER_MEAT: return _handle_dispenser(player, FoodItem.ItemType.MEAT)
		StationType.DISPENSER_PLATE: return _handle_dispenser(player, FoodItem.ItemType.PLATE)
		StationType.DISPENSER_CHEESE: return _handle_dispenser(player, FoodItem.ItemType.CHEESE)
		StationType.DISPENSER_SODA: return _handle_dispenser(player, FoodItem.ItemType.SODA)
		StationType.DISPENSER_LETTUCE: return _handle_dispenser(player, FoodItem.ItemType.LETTUCE)
		StationType.DISPENSER_TOMATO: return _handle_dispenser(player, FoodItem.ItemType.TOMATO)
		StationType.DISPENSER_POTATO: return _handle_dispenser(player, FoodItem.ItemType.POTATO)
		StationType.DISPENSER_SAUSAGE: return _handle_dispenser(player, FoodItem.ItemType.SAUSAGE)
		StationType.DISPENSER_HOTDOG_BUN: return _handle_dispenser(player, FoodItem.ItemType.HOTDOG_BUN)
		StationType.DISPENSER_DOUGH: return _handle_dispenser(player, FoodItem.ItemType.DOUGH)
		StationType.DISPENSER_PEPPERONI: return _handle_dispenser(player, FoodItem.ItemType.PEPPERONI)
		StationType.COUNTER: return _handle_counter_pickup(player)
		StationType.CHOPPING_BOARD: return _handle_chopping_action(player)
		StationType.GRILL: return _handle_cooker_pickup(player)
		StationType.FRYER: return _handle_cooker_pickup(player)
		StationType.OVEN: return _handle_cooker_pickup(player)
		StationType.COFFEE_MACHINE: return _handle_brew_station(player, FoodItem.ItemType.COFFEE, 2.5)
		StationType.BLENDER: return _handle_brew_station(player, FoodItem.ItemType.MILKSHAKE, 3.0)
	return false


func interact_place(player: Player) -> bool:
	match station_type:
		StationType.COUNTER: return _handle_counter_place(player)
		StationType.CHOPPING_BOARD: return _handle_chopping_place(player)
		StationType.GRILL: return _handle_grill_place(player)
		StationType.FRYER: return _handle_fryer_place(player)
		StationType.OVEN: return _handle_oven_place(player)
		StationType.DELIVERY: return _handle_delivery(player)
		StationType.TRASH: return _handle_trash(player)
	return false


func place_item(item: FoodItem) -> void:
	if item == null:
		return
	current_item = item
	if item.get_parent() != place_point:
		if item.get_parent() != null:
			item.get_parent().remove_child(item)
		place_point.add_child(item)
	item.position = Vector3.ZERO
	item.rotation = Vector3.ZERO
	item.play_pop_tween()


func take_item() -> FoodItem:
	var item: FoodItem = current_item
	current_item = null
	if item != null and item.get_parent() == place_point:
		place_point.remove_child(item)
	_stop_active_feedback()
	return item


func _can_quick_add(held: FoodItem, dispense_type: FoodItem.ItemType) -> bool:
	if held == null:
		return false
	if dispense_type == FoodItem.ItemType.BUN and (held.item_type == FoodItem.ItemType.PLATE or held.item_type == FoodItem.ItemType.SALAD) and not held.has_bun and not held.has_hotdog_bun and not held.has_cooked_sausage:
		return true
	if dispense_type == FoodItem.ItemType.HOTDOG_BUN and held.item_type == FoodItem.ItemType.PLATE and not held.has_hotdog_bun and not held.has_bun and not held.has_cooked_meat and not held.has_lettuce and not held.has_tomato and not held.has_cheese:
		return true
	if dispense_type == FoodItem.ItemType.CHEESE and not held.has_cheese and (held.item_type == FoodItem.ItemType.PLATE or held.item_type == FoodItem.ItemType.BURGER or held.item_type == FoodItem.ItemType.SALAD or held.item_type == FoodItem.ItemType.DOUGH):
		return not (held.has_hotdog_bun or held.has_cooked_sausage)
	if dispense_type == FoodItem.ItemType.PEPPERONI and held.item_type == FoodItem.ItemType.DOUGH and not held.has_pepperoni and not held.has_tomato:
		return true
	return false


func _handle_dispenser(player: Player, dispense_type: FoodItem.ItemType) -> bool:
	if player.held_item == null:
		var item: FoodItem = FOOD_ITEM_SCENE.instantiate() as FoodItem
		item.setup(dispense_type, FoodItem.CookState.RAW)
		player.pick_up_item(item)
		GameManager.play_sfx("pickup")
		_play_station_bounce()
		return true
	elif _can_quick_add(player.held_item, dispense_type):
		var temp_item: FoodItem = FOOD_ITEM_SCENE.instantiate() as FoodItem
		temp_item.setup(dispense_type, FoodItem.CookState.RAW)
		if player.held_item.add_ingredient(temp_item):
			player.notify_held_item_updated()
			GameManager.play_sfx("cooked" if player.held_item.get_recipe_id() != "" else "pickup")
			_play_station_bounce()
			temp_item.queue_free()
			return true
		temp_item.queue_free()
	return false


func _handle_counter_pickup(player: Player) -> bool:
	if current_item == null:
		return false
	if player.held_item == null:
		player.pick_up_item(take_item())
		GameManager.play_sfx("pickup")
		return true
	if player.held_item.can_accept_ingredient(current_item):
		var on_counter: FoodItem = take_item()
		if player.held_item.add_ingredient(on_counter):
			on_counter.queue_free()
			player.notify_held_item_updated()
			GameManager.play_sfx("cooked" if player.held_item.get_recipe_id() != "" else "pickup")
			return true
	return false


func _handle_counter_place(player: Player) -> bool:
	if player.held_item == null:
		return false
	if current_item == null:
		place_item(player.release_item())
		GameManager.play_sfx("pickup")
		return true
	if current_item.can_accept_ingredient(player.held_item):
		var held: FoodItem = player.release_item()
		if current_item.add_ingredient(held):
			held.queue_free()
			GameManager.play_sfx("cooked" if current_item.get_recipe_id() != "" else "pickup")
			return true
	return false


func _handle_chopping_place(player: Player) -> bool:
	if current_item != null or player.held_item == null:
		return false
	if player.held_item.can_be_chopped():
		place_item(player.release_item())
		progress_root.visible = true
		_update_bar(current_item.chop_progress, Color(0.96, 0.78, 0.2, 1.0), "¡Picar! (Clic)")
		GameManager.play_sfx("pickup")
		return true
	return false


func _handle_chopping_action(player: Player) -> bool:
	if current_item == null:
		return false

	# Si está crudo en la tabla, cada clic lo pica (3 clics normal / 2 clics con Cuchillo de Maestro)
	if current_item.cook_state == FoodItem.CookState.RAW and current_item.can_be_chopped():
		current_item.chop_progress = minf(1.0, current_item.chop_progress + GameManager.get_effective_chop_step())
		GameManager.play_sfx("chop")
		_play_station_bounce()
		current_item.play_pop_tween()
		progress_root.visible = true
		if current_item.chop_progress >= 0.99:
			current_item.set_cook_state(FoodItem.CookState.CHOPPED)
			_update_bar(1.0, Color(0.28, 0.9, 0.36, 1.0), "¡Picado!")
			GameManager.play_sfx("cooked")
		else:
			_update_bar(current_item.chop_progress, Color(0.96, 0.78, 0.2, 1.0), "Picando...")
		return true

	# Ya picado: recoger con manos vacías o combinar directo en plato/masa
	if player.held_item == null:
		player.pick_up_item(take_item())
		GameManager.play_sfx("pickup")
		return true
	if player.held_item.can_accept_ingredient(current_item):
		var chopped: FoodItem = take_item()
		if player.held_item.add_ingredient(chopped):
			chopped.queue_free()
			player.notify_held_item_updated()
			GameManager.play_sfx("cooked" if player.held_item.get_recipe_id() != "" else "pickup")
			return true
	return false


func _handle_cooker_pickup(player: Player) -> bool:
	if current_item == null:
		return false
	if player.held_item == null:
		player.pick_up_item(take_item())
		GameManager.play_sfx("pickup")
		return true
	if player.held_item.can_accept_ingredient(current_item):
		var cooked_item: FoodItem = take_item()
		if player.held_item.add_ingredient(cooked_item):
			cooked_item.queue_free()
			player.notify_held_item_updated()
			GameManager.play_sfx("cooked" if player.held_item.get_recipe_id() != "" else "pickup")
			return true
	return false


func _handle_grill_place(player: Player) -> bool:
	if current_item != null or player.held_item == null:
		return false
	if player.held_item.can_be_grilled():
		place_item(player.release_item())
		_alert_beep_timer = 0.0
		_blink_accum = 0.0
		GameManager.play_sfx("pickup")
		_start_active_feedback()
		return true
	return false


func _handle_fryer_place(player: Player) -> bool:
	if current_item != null or player.held_item == null:
		return false
	if player.held_item.can_be_fried():
		place_item(player.release_item())
		_alert_beep_timer = 0.0
		_blink_accum = 0.0
		GameManager.play_sfx("pickup")
		_start_active_feedback()
		return true
	return false


func _handle_oven_place(player: Player) -> bool:
	if current_item != null or player.held_item == null:
		return false
	if player.held_item.can_be_baked():
		place_item(player.release_item())
		_alert_beep_timer = 0.0
		_blink_accum = 0.0
		GameManager.play_sfx("pickup")
		_start_active_feedback()
		return true
	return false


func _handle_brew_station(player: Player, _result_type: FoodItem.ItemType, duration: float) -> bool:
	if player.held_item != null:
		return false
	if current_item != null:
		player.pick_up_item(take_item())
		GameManager.play_sfx("pickup")
		return true
	if not _brew_active:
		_brew_active = true
		_brew_progress = 0.0
		_brew_duration = duration
		progress_root.visible = true
		smoke_particles.emitting = true
		GameManager.play_sfx("pickup")
		_play_station_bounce()
		return true
	return false


func _process_brewing(delta: float) -> void:
	_brew_progress += delta * GameManager.get_effective_cook_speed()
	var ratio: float = clampf(_brew_progress / _brew_duration, 0.0, 1.0)
	var is_coffee: bool = station_type == StationType.COFFEE_MACHINE
	_update_bar(ratio, Color(0.45, 0.85, 0.95, 1.0), "Preparando..." if is_coffee else "Licuando...")
	if ratio >= 1.0:
		_brew_active = false
		smoke_particles.emitting = false
		progress_root.visible = false
		var cup: FoodItem = FOOD_ITEM_SCENE.instantiate() as FoodItem
		cup.setup(FoodItem.ItemType.COFFEE if is_coffee else FoodItem.ItemType.MILKSHAKE, FoodItem.CookState.COOKED)
		place_item(cup)
		GameManager.play_sfx("cooked")


func _handle_delivery(player: Player) -> bool:
	if player.held_item == null:
		return false

	var delivered: FoodItem = player.release_item()
	var recipe_id: String = delivered.get_recipe_id()
	if recipe_id != "":
		var matched: bool = GameManager.try_deliver(recipe_id, global_position)
		_flash_feedback(Color(0.24, 0.92, 0.36, 0.65) if matched else Color(0.95, 0.22, 0.22, 0.65))
	elif delivered.is_burnt():
		GameManager.penalize_wrong_delivery("¡Entregaste comida quemada!", global_position)
		_flash_feedback(Color(0.95, 0.22, 0.22, 0.65))
	else:
		GameManager.penalize_wrong_delivery("¡Plato incompleto!", global_position)
		_flash_feedback(Color(0.95, 0.22, 0.22, 0.65))

	delivered.queue_free()
	_play_station_bounce()
	return true


func _handle_trash(player: Player) -> bool:
	if player.held_item == null:
		return false
	var discarded: FoodItem = player.release_item()
	discarded.queue_free()
	GameManager.play_sfx("trash")
	_play_station_bounce()
	return true


func _is_pizza_item(item: FoodItem) -> bool:
	return (
		item.item_type == FoodItem.ItemType.PIZZA_RAW_MARGHERITA
		or item.item_type == FoodItem.ItemType.PIZZA_RAW_PEPPERONI
		or item.item_type == FoodItem.ItemType.PIZZA_MARGHERITA
		or item.item_type == FoodItem.ItemType.PIZZA_PEPPERONI
	)


func _start_active_feedback() -> void:
	progress_root.visible = true
	smoke_particles.emitting = true
	if not sizzle_player.playing:
		sizzle_player.play()


func _stop_active_feedback() -> void:
	progress_root.visible = false
	smoke_particles.emitting = false
	if sizzle_player.playing:
		sizzle_player.stop()


func _process_timed_cooking(delta: float, cook_t: float, burn_t: float, label_cooking: String, is_fryer: bool) -> void:
	if not progress_root.visible:
		_start_active_feedback()
	if not sizzle_player.playing:
		sizzle_player.play()

	if current_item.cook_state == FoodItem.CookState.BURNT:
		_update_bar(1.0, Color(0.15, 0.12, 0.12, 1.0), "QUEMADA")
		status_label.modulate = Color(1.0, 0.25, 0.25, 1.0)
		if _smoke_material != null:
			_smoke_material.albedo_color = Color(0.1, 0.1, 0.1, 0.8)
		if GameManager.is_career_mode() and GameManager.has_career_upgrade("staff_cleaner"):
			_burnt_auto_clean_timer += delta
			if _burnt_auto_clean_timer >= 2.0:
				_burnt_auto_clean_timer = 0.0
				var burnt_item: FoodItem = take_item()
				if burnt_item != null:
					burnt_item.queue_free()
				GameManager.play_sfx("trash")
				GameManager.floating_text_requested.emit(global_position + Vector3(0, 1.8, 0), "¡Limpiado!", Color(0.55, 0.92, 1.0, 1.0))
		return
	_burnt_auto_clean_timer = 0.0

	var step: float = delta * GameManager.get_effective_cook_speed()
	var eff_burn_t: float = burn_t + GameManager.get_effective_burn_bonus()
	if GameManager.current_mode == GameManager.GameMode.ZEN and current_item.cook_progress >= cook_t:
		current_item.cook_progress = cook_t + 0.05
	else:
		current_item.cook_progress += step
	var progress: float = current_item.cook_progress

	if progress < cook_t:
		var ratio: float = clampf(progress / cook_t, 0.0, 1.0)
		var bar_color: Color = Color(0.25, 0.85, 0.35, 1.0).lerp(Color(0.95, 0.78, 0.2, 1.0), ratio)
		_update_bar(ratio, bar_color, label_cooking)
		status_label.modulate = Color(1.0, 0.96, 0.82, 1.0)
		if _smoke_material != null:
			_smoke_material.albedo_color = Color(0.92, 0.92, 0.92, 0.45)

	elif progress < eff_burn_t:
		# Transformar al estado cocido justo al superar cook_t
		var just_finished: bool = false
		if is_fryer and current_item.item_type == FoodItem.ItemType.POTATO:
			current_item.item_type = FoodItem.ItemType.FRIES
			current_item.set_cook_state(FoodItem.CookState.COOKED)
			just_finished = true
		elif current_item.item_type == FoodItem.ItemType.PIZZA_RAW_MARGHERITA:
			current_item.item_type = FoodItem.ItemType.PIZZA_MARGHERITA
			current_item.set_cook_state(FoodItem.CookState.COOKED)
			just_finished = true
		elif current_item.item_type == FoodItem.ItemType.PIZZA_RAW_PEPPERONI:
			current_item.item_type = FoodItem.ItemType.PIZZA_PEPPERONI
			current_item.set_cook_state(FoodItem.CookState.COOKED)
			just_finished = true
		elif current_item.cook_state == FoodItem.CookState.RAW:
			current_item.set_cook_state(FoodItem.CookState.COOKED)
			just_finished = true

		if just_finished:
			current_item.play_pop_tween()
			GameManager.play_sfx("cooked")

		if GameManager.current_mode == GameManager.GameMode.ZEN:
			_update_bar(1.0, Color(0.28, 0.9, 0.36, 1.0), "¡LISTA! (Zen)")
			status_label.modulate = Color(0.4, 1.0, 0.48, 1.0)
			return

		var burn_ratio: float = clampf((progress - cook_t) / (eff_burn_t - cook_t), 0.0, 1.0)
		_blink_accum += delta * (7.0 + burn_ratio * 10.0)
		var flash_on: bool = sin(_blink_accum) > 0.0
		var warn_color: Color = Color(1.0, 0.22, 0.15, 1.0) if flash_on else Color(1.0, 0.72, 0.15, 1.0)
		_update_bar(1.0 - burn_ratio, warn_color, "¡LISTA!" if burn_ratio < 0.45 else "¡SE QUEMA!")
		status_label.modulate = warn_color

		if _smoke_material != null:
			_smoke_material.albedo_color = Color(0.45, 0.38, 0.35, 0.65)

		_alert_beep_timer -= delta
		if _alert_beep_timer <= 0.0:
			GameManager.play_sfx("alert")
			_alert_beep_timer = 0.95 if burn_ratio < 0.6 else 0.5

	else:
		if current_item.cook_state != FoodItem.CookState.BURNT:
			current_item.set_cook_state(FoodItem.CookState.BURNT)
			current_item.play_pop_tween()
			GameManager.notify_food_burnt(global_position)
			_flash_feedback(Color(0.92, 0.18, 0.12, 0.65))
		_update_bar(1.0, Color(0.15, 0.12, 0.12, 1.0), "QUEMADA")


func _update_bar(fill_ratio: float, color: Color, text: String) -> void:
	var clamped: float = clampf(fill_ratio, 0.02, 1.0)
	var full_width: float = 0.76
	progress_fill.scale.x = clamped
	progress_fill.position.x = -full_width * 0.5 * (1.0 - clamped)
	if _bar_fill_material != null:
		_bar_fill_material.albedo_color = color
		_bar_fill_material.emission = color
	status_label.text = text


func _setup_progress_bar() -> void:
	_bar_fill_material = StandardMaterial3D.new()
	_bar_fill_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bar_fill_material.albedo_color = Color(0.25, 0.85, 0.35, 1.0)
	_bar_fill_material.emission_enabled = true
	_bar_fill_material.emission = Color(0.25, 0.85, 0.35, 1.0)
	progress_fill.material_override = _bar_fill_material

	_smoke_material = StandardMaterial3D.new()
	_smoke_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_smoke_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_smoke_material.albedo_color = Color(0.92, 0.92, 0.92, 0.45)
	if smoke_particles.mesh != null:
		var mesh_copy: Mesh = smoke_particles.mesh.duplicate() as Mesh
		mesh_copy.surface_set_material(0, _smoke_material)
		smoke_particles.mesh = mesh_copy

	_arrow_material = StandardMaterial3D.new()
	_arrow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_arrow_material.albedo_color = Color(1.0, 0.84, 0.16, 1.0)
	arrow_head.material_override = _arrow_material
	arrow_stem.material_override = _arrow_material


func _setup_station_appearance() -> void:
	for child: Node in visuals.get_children():
		child.queue_free()

	if STATION_MODELS.has(station_type):
		var model_scene: PackedScene = LUXURY_COUNTER_MODEL if (_use_luxury_counter and station_type == StationType.COUNTER) else (STATION_MODELS[station_type] as PackedScene)
		var model_inst: Node = model_scene.instantiate()
		visuals.add_child(model_inst)

	_highlight_material = StandardMaterial3D.new()
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.albedo_color = Color(1.0, 0.86, 0.28, 0.28)
	_highlight_material.emission_enabled = true
	_highlight_material.emission = Color(1.0, 0.82, 0.22, 1.0)
	_highlight_material.emission_energy_multiplier = 0.85
	highlight_mesh.material_override = _highlight_material
	highlight_mesh.scale = Vector3.ONE

	station_label.visible = true
	station_label.position.y = 1.24
	action_hint_label.position.y = 1.54
	_guide_base_y = 1.88
	place_point.position = Vector3(0.0, 0.905, 0.0)

	match station_type:
		StationType.COUNTER:
			station_label.visible = false
			action_hint_label.position.y = 1.38
			_guide_base_y = 1.72
		StationType.DISPENSER_BUN: station_label.text = "PAN"
		StationType.DISPENSER_MEAT: station_label.text = "CARNE"
		StationType.DISPENSER_PLATE: station_label.text = "PLATOS"
		StationType.DISPENSER_CHEESE: station_label.text = "QUESO"
		StationType.DISPENSER_LETTUCE: station_label.text = "LECHUGA"
		StationType.DISPENSER_TOMATO: station_label.text = "TOMATE"
		StationType.DISPENSER_POTATO: station_label.text = "PAPAS"
		StationType.DISPENSER_SAUSAGE: station_label.text = "SALCHICHA"
		StationType.DISPENSER_HOTDOG_BUN: station_label.text = "PAN DOG"
		StationType.DISPENSER_DOUGH: station_label.text = "MASA"
		StationType.DISPENSER_PEPPERONI: station_label.text = "PEPPERONI"
		StationType.DISPENSER_SODA:
			station_label.text = "BEBIDAS"
			station_label.position.y = 1.66
			action_hint_label.position.y = 1.98
			_guide_base_y = 2.25
		StationType.CHOPPING_BOARD:
			station_label.text = "PICAR"
			place_point.position = Vector3(-0.04, 0.945, 0.06)
		StationType.GRILL:
			station_label.text = "PLANCHA"
			station_label.position.y = 1.28
			action_hint_label.position.y = 1.98
			_guide_base_y = 2.15
			place_point.position.y = 0.92
		StationType.FRYER:
			station_label.text = "FREIDORA"
			station_label.position.y = 1.34
			action_hint_label.position.y = 2.02
			_guide_base_y = 2.2
			place_point.position.y = 0.94
		StationType.OVEN:
			station_label.text = "HORNO"
			station_label.position.y = 1.82
			action_hint_label.position.y = 2.16
			_guide_base_y = 2.42
			place_point.position = Vector3(0.0, 0.98, 0.25)
		StationType.COFFEE_MACHINE:
			station_label.text = "CAFÉ"
			station_label.position.y = 1.78
			action_hint_label.position.y = 2.08
			_guide_base_y = 2.32
			place_point.position = Vector3(0.24, 0.91, 0.16)
		StationType.BLENDER:
			station_label.text = "MALTEADAS"
			station_label.position.y = 1.72
			action_hint_label.position.y = 2.02
			_guide_base_y = 2.28
			place_point.position = Vector3(0.0, 0.91, 0.26)
		StationType.DELIVERY:
			station_label.text = "ENTREGA"
			station_label.position.y = 2.02
			action_hint_label.position.y = 2.34
			_guide_base_y = 2.58
		StationType.TRASH:
			station_label.text = "BASURA"
			station_label.position.y = 1.22
			highlight_mesh.scale = Vector3(0.8, 1.0, 0.8)
		StationType.SINK:
			station_label.text = "FREGADERO"


func _flash_feedback(flash_color: Color) -> void:
	if _highlight_material == null:
		return
	highlight_mesh.visible = true
	_highlight_material.albedo_color = flash_color
	_highlight_material.emission = Color(flash_color.r, flash_color.g, flash_color.b, 1.0)
	var tw: Tween = create_tween()
	tw.tween_interval(0.32)
	tw.tween_callback(func() -> void:
		if _is_highlighted:
			_highlight_material.albedo_color = Color(1.0, 0.86, 0.28, 0.28)
			_highlight_material.emission = Color(1.0, 0.82, 0.22, 1.0)
			highlight_mesh.visible = true
		else:
			highlight_mesh.visible = false
	)


func _play_station_bounce() -> void:
	visuals.scale = Vector3(1.06, 0.94, 1.06)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.18)
