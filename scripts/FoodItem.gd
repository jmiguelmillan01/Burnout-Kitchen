class_name FoodItem
extends Node3D
## Representa todos los ingredientes, estados de cocción/picado y platos apilables del juego.

enum ItemType {
	PLATE,
	BUN,
	MEAT,
	BURGER,
	CHEESE,
	SODA,
	CHEESEBURGER,
	LETTUCE,
	TOMATO,
	POTATO,
	FRIES,
	SAUSAGE,
	HOTDOG_BUN,
	HOTDOG,
	SALAD,
	BURGER_DELUXE,
	DOUGH,
	PEPPERONI,
	PIZZA_RAW_MARGHERITA,
	PIZZA_RAW_PEPPERONI,
	PIZZA_MARGHERITA,
	PIZZA_PEPPERONI,
	COFFEE,
	MILKSHAKE,
}

enum CookState {
	RAW,
	COOKED,
	BURNT,
	CHOPPED,
}

const MAT_MEAT_RAW: StandardMaterial3D = preload("res://assets/materials/mat_meat_raw.tres")
const MAT_MEAT_COOKED: StandardMaterial3D = preload("res://assets/materials/mat_meat_cooked.tres")
const MAT_MEAT_BURNT: StandardMaterial3D = preload("res://assets/materials/mat_meat_burnt.tres")

const MODELS: Dictionary = {
	"plate": preload("res://assets/models/plate.glb"),
	"bun_bottom": preload("res://assets/models/bun_bottom.glb"),
	"bun_top": preload("res://assets/models/bun_top.glb"),
	"meat": preload("res://assets/models/meat_patty.glb"),
	"cheese": preload("res://assets/models/cheese_slice.glb"),
	"garnish": preload("res://assets/models/burger_garnish.glb"),
	"soda": preload("res://assets/models/soda_cup.glb"),
	"lettuce_raw": preload("res://assets/models/lettuce_raw.glb"),
	"lettuce_chopped": preload("res://assets/models/lettuce_chopped.glb"),
	"tomato_raw": preload("res://assets/models/tomato_raw.glb"),
	"tomato_chopped": preload("res://assets/models/tomato_chopped.glb"),
	"potato_raw": preload("res://assets/models/potato_raw.glb"),
	"potato_chopped": preload("res://assets/models/potato_chopped.glb"),
	"fries": preload("res://assets/models/fries_cooked.glb"),
	"sausage": preload("res://assets/models/sausage.glb"),
	"hotdog_bun": preload("res://assets/models/hotdog_bun.glb"),
	"salad_bowl": preload("res://assets/models/salad_bowl.glb"),
	"pizza_dough": preload("res://assets/models/pizza_dough.glb"),
	"pepperoni": preload("res://assets/models/pepperoni.glb"),
	"pizza_raw_margherita": preload("res://assets/models/pizza_raw_margherita.glb"),
	"pizza_raw_pepperoni": preload("res://assets/models/pizza_raw_pepperoni.glb"),
	"pizza_cooked_margherita": preload("res://assets/models/pizza_cooked_margherita.glb"),
	"pizza_cooked_pepperoni": preload("res://assets/models/pizza_cooked_pepperoni.glb"),
	"coffee": preload("res://assets/models/coffee_cup.glb"),
	"milkshake": preload("res://assets/models/milkshake_cup.glb"),
}

@export var item_type: ItemType = ItemType.PLATE
@export var cook_state: CookState = CookState.RAW

var cook_progress: float = 0.0
var chop_progress: float = 0.0

var has_bun: bool = false
var has_cooked_meat: bool = false
var has_cheese: bool = false
var has_lettuce: bool = false
var has_tomato: bool = false
var has_hotdog_bun: bool = false
var has_cooked_sausage: bool = false
var has_pepperoni: bool = false

@onready var visuals: Node3D = $Visuals


func _ready() -> void:
	_sync_flags_from_type()
	update_visuals()


func setup(new_type: ItemType, new_cook_state: CookState = CookState.RAW) -> void:
	item_type = new_type
	cook_state = new_cook_state
	cook_progress = 0.0
	chop_progress = 0.0
	_sync_flags_from_type()
	if is_node_ready():
		update_visuals()


func set_cook_state(new_state: CookState) -> void:
	cook_state = new_state
	if is_node_ready():
		update_visuals()


func can_be_chopped() -> bool:
	return cook_state == CookState.RAW and (
		item_type == ItemType.LETTUCE
		or item_type == ItemType.TOMATO
		or item_type == ItemType.POTATO
	)


func can_be_grilled() -> bool:
	return cook_state == CookState.RAW and (
		item_type == ItemType.MEAT
		or item_type == ItemType.SAUSAGE
	)


func can_be_fried() -> bool:
	return item_type == ItemType.POTATO and cook_state == CookState.CHOPPED


func can_be_baked() -> bool:
	return cook_state == CookState.RAW and (
		item_type == ItemType.PIZZA_RAW_MARGHERITA
		or item_type == ItemType.PIZZA_RAW_PEPPERONI
	)


func can_accept_ingredient(other: FoodItem) -> bool:
	if other == null or other == self:
		return false

	# Ensamblado de masa de pizza (Masa + Queso + Tomate Picado o Pepperoni)
	if item_type == ItemType.DOUGH:
		if other.item_type == ItemType.CHEESE and not has_cheese:
			return true
		if other.item_type == ItemType.TOMATO and other.cook_state == CookState.CHOPPED and not has_tomato and not has_pepperoni:
			return true
		if other.item_type == ItemType.PEPPERONI and not has_pepperoni and not has_tomato:
			return true
		return false

	# Platos y platillos en proceso que aún aceptan ingredientes extra
	var is_plate_like: bool = (
		item_type == ItemType.PLATE
		or item_type == ItemType.BURGER
		or item_type == ItemType.CHEESEBURGER
		or item_type == ItemType.SALAD
	)
	if not is_plate_like:
		return false

	var has_hotdog_parts: bool = has_hotdog_bun or has_cooked_sausage
	var has_burger_or_salad_parts: bool = has_bun or has_cooked_meat or has_cheese or has_lettuce or has_tomato

	if other.item_type == ItemType.HOTDOG_BUN and not has_hotdog_bun and not has_burger_or_salad_parts:
		return true
	if other.item_type == ItemType.SAUSAGE and other.cook_state == CookState.COOKED and not has_cooked_sausage and not has_burger_or_salad_parts:
		return true

	if has_hotdog_parts:
		return false

	if other.item_type == ItemType.BUN and not has_bun:
		return true
	if other.item_type == ItemType.MEAT and other.cook_state == CookState.COOKED and not has_cooked_meat:
		return true
	if other.item_type == ItemType.CHEESE and not has_cheese:
		return true
	if other.item_type == ItemType.LETTUCE and other.cook_state == CookState.CHOPPED and not has_lettuce:
		return true
	if other.item_type == ItemType.TOMATO and other.cook_state == CookState.CHOPPED and not has_tomato:
		return true

	return false


func add_ingredient(other: FoodItem) -> bool:
	if not can_accept_ingredient(other):
		return false

	if item_type == ItemType.DOUGH:
		if other.item_type == ItemType.CHEESE:
			has_cheese = true
		elif other.item_type == ItemType.TOMATO:
			has_tomato = true
		elif other.item_type == ItemType.PEPPERONI:
			has_pepperoni = true

		if has_cheese and has_tomato:
			item_type = ItemType.PIZZA_RAW_MARGHERITA
			cook_state = CookState.RAW
		elif has_cheese and has_pepperoni:
			item_type = ItemType.PIZZA_RAW_PEPPERONI
			cook_state = CookState.RAW

		update_visuals()
		play_pop_tween()
		return true

	# Agregar ingrediente al plato
	match other.item_type:
		ItemType.BUN:
			has_bun = true
		ItemType.MEAT:
			has_cooked_meat = true
			cook_state = CookState.COOKED
		ItemType.CHEESE:
			has_cheese = true
		ItemType.LETTUCE:
			has_lettuce = true
		ItemType.TOMATO:
			has_tomato = true
		ItemType.HOTDOG_BUN:
			has_hotdog_bun = true
		ItemType.SAUSAGE:
			has_cooked_sausage = true
			cook_state = CookState.COOKED

	# Evaluar receta resultante
	if has_hotdog_bun and has_cooked_sausage:
		item_type = ItemType.HOTDOG
	elif has_bun and has_cooked_meat:
		if has_cheese and has_lettuce and has_tomato:
			item_type = ItemType.BURGER_DELUXE
		elif has_cheese and not has_lettuce and not has_tomato:
			item_type = ItemType.CHEESEBURGER
		elif not has_cheese and not has_lettuce and not has_tomato:
			item_type = ItemType.BURGER
		else:
			item_type = ItemType.PLATE
	elif has_lettuce and has_tomato and not has_bun and not has_cooked_meat and not has_cheese:
		item_type = ItemType.SALAD
	else:
		item_type = ItemType.PLATE

	update_visuals()
	play_pop_tween()
	return true


func get_recipe_id() -> String:
	if cook_state == CookState.BURNT:
		return ""
	match item_type:
		ItemType.BURGER:
			return "BURGER"
		ItemType.CHEESEBURGER:
			return "CHEESEBURGER"
		ItemType.BURGER_DELUXE:
			return "BURGER_DELUXE"
		ItemType.HOTDOG:
			return "HOTDOG"
		ItemType.FRIES:
			return "FRIES"
		ItemType.SALAD:
			return "SALAD"
		ItemType.PIZZA_MARGHERITA:
			return "PIZZA_MARGHERITA"
		ItemType.PIZZA_PEPPERONI:
			return "PIZZA_PEPPERONI"
		ItemType.SODA:
			return "SODA"
		ItemType.COFFEE:
			return "COFFEE"
		ItemType.MILKSHAKE:
			return "MILKSHAKE"
	return ""


func is_burnt() -> bool:
	return cook_state == CookState.BURNT


func get_display_name() -> String:
	if cook_state == CookState.BURNT:
		return "Comida quemada"
	match item_type:
		ItemType.PLATE:
			var parts: Array[String] = []
			if has_bun: parts.append("Pan")
			if has_cooked_meat: parts.append("Carne")
			if has_cheese: parts.append("Queso")
			if has_lettuce: parts.append("Lechuga")
			if has_tomato: parts.append("Tomate")
			if has_hotdog_bun: parts.append("Pan Dog")
			if has_cooked_sausage: parts.append("Salchicha")
			return "Plato limpio" if parts.is_empty() else "Plato + %s" % " + ".join(parts)
		ItemType.BUN: return "Pan"
		ItemType.CHEESE: return "Queso"
		ItemType.SODA: return "Refresco frío"
		ItemType.COFFEE: return "Café Espresso"
		ItemType.MILKSHAKE: return "Malteada Fresa"
		ItemType.MEAT:
			return "Carne cocida" if cook_state == CookState.COOKED else "Carne cruda"
		ItemType.SAUSAGE:
			return "Salchicha asada" if cook_state == CookState.COOKED else "Salchicha cruda"
		ItemType.HOTDOG_BUN: return "Pan Hot Dog"
		ItemType.LETTUCE:
			return "Lechuga picada" if cook_state == CookState.CHOPPED else "Lechuga cruda"
		ItemType.TOMATO:
			return "Tomate picado" if cook_state == CookState.CHOPPED else "Tomate crudo"
		ItemType.POTATO:
			return "Papas cortadas" if cook_state == CookState.CHOPPED else "Papa cruda"
		ItemType.FRIES: return "Papas Fritas"
		ItemType.BURGER: return "Hamburguesa Clásica"
		ItemType.CHEESEBURGER: return "Cheeseburger"
		ItemType.BURGER_DELUXE: return "Hamburguesa Deluxe"
		ItemType.HOTDOG: return "Perro Caliente"
		ItemType.SALAD: return "Ensalada Fresca"
		ItemType.DOUGH:
			var dp: Array[String] = []
			if has_cheese: dp.append("Queso")
			if has_tomato: dp.append("Tomate")
			if has_pepperoni: dp.append("Pepperoni")
			return "Masa de Pizza" if dp.is_empty() else "Masa + %s" % " + ".join(dp)
		ItemType.PEPPERONI: return "Pepperoni"
		ItemType.PIZZA_RAW_MARGHERITA: return "Pizza Margarita (cruda)"
		ItemType.PIZZA_RAW_PEPPERONI: return "Pizza Pepperoni (cruda)"
		ItemType.PIZZA_MARGHERITA: return "Pizza Margarita"
		ItemType.PIZZA_PEPPERONI: return "Pizza Pepperoni"
	return "Objeto"


func get_icon_key() -> String:
	if cook_state == CookState.BURNT:
		return "meat_burnt"
	match item_type:
		ItemType.PLATE:
			if has_hotdog_bun: return "hotdog_bun"
			if has_cooked_sausage: return "sausage"
			if has_bun: return "bun"
			if has_cooked_meat: return "meat_cooked"
			if has_cheese: return "cheese"
			if has_lettuce: return "lettuce"
			if has_tomato: return "tomato"
			return "plate"
		ItemType.BUN: return "bun"
		ItemType.CHEESE: return "cheese"
		ItemType.SODA: return "soda"
		ItemType.COFFEE: return "coffee"
		ItemType.MILKSHAKE: return "milkshake"
		ItemType.MEAT:
			return "meat_cooked" if cook_state == CookState.COOKED else "meat_raw"
		ItemType.SAUSAGE: return "sausage"
		ItemType.HOTDOG_BUN: return "hotdog_bun"
		ItemType.LETTUCE: return "lettuce"
		ItemType.TOMATO: return "tomato"
		ItemType.POTATO:
			return "fries_raw" if cook_state == CookState.CHOPPED else "potato"
		ItemType.FRIES: return "fries"
		ItemType.BURGER, ItemType.CHEESEBURGER: return "burger"
		ItemType.BURGER_DELUXE: return "burger_deluxe"
		ItemType.HOTDOG: return "hotdog"
		ItemType.SALAD: return "salad"
		ItemType.DOUGH: return "dough"
		ItemType.PEPPERONI: return "pepperoni"
		ItemType.PIZZA_RAW_MARGHERITA, ItemType.PIZZA_MARGHERITA: return "pizza_margherita"
		ItemType.PIZZA_RAW_PEPPERONI, ItemType.PIZZA_PEPPERONI: return "pizza_pepperoni"
	return ""


func update_visuals() -> void:
	if not is_node_ready():
		return
	for child: Node in visuals.get_children():
		child.queue_free()

	match item_type:
		ItemType.PLATE:
			_spawn_part("plate", 0.0)
			var y: float = 0.026
			if has_hotdog_bun:
				_spawn_part("hotdog_bun", y)
				y += 0.055
			if has_cooked_sausage:
				var s_node: Node3D = _spawn_part("sausage", y)
				_apply_material_recursive(s_node, MAT_MEAT_COOKED)
			if has_bun:
				_spawn_part("bun_bottom", y)
				y += 0.068
			if has_lettuce:
				_spawn_part("lettuce_chopped", y)
				y += 0.028
			if has_tomato:
				_spawn_part("tomato_chopped", y)
				y += 0.026
			if has_cooked_meat:
				var m_node: Node3D = _spawn_part("meat", y)
				_apply_material_recursive(m_node, MAT_MEAT_COOKED)
				y += 0.074
			if has_cheese:
				_spawn_part("cheese", y)
				y += 0.024
			if has_bun:
				_spawn_part("bun_top", y)

		ItemType.BUN:
			_spawn_part("bun_bottom", 0.0)
			_spawn_part("bun_top", 0.068)
		ItemType.CHEESE:
			_spawn_part("cheese", 0.0)
		ItemType.SODA:
			_spawn_part("soda", 0.0)
		ItemType.COFFEE:
			_spawn_part("coffee", 0.0)
		ItemType.MILKSHAKE:
			_spawn_part("milkshake", 0.0)
		ItemType.MEAT:
			var mn: Node3D = _spawn_part("meat", 0.0)
			_apply_cook_mat(mn)
		ItemType.SAUSAGE:
			var sn: Node3D = _spawn_part("sausage", 0.0)
			_apply_cook_mat(sn)
		ItemType.HOTDOG_BUN:
			_spawn_part("hotdog_bun", 0.0)
		ItemType.HOTDOG:
			_spawn_part("plate", 0.0)
			_spawn_part("hotdog_bun", 0.026)
			var hds: Node3D = _spawn_part("sausage", 0.078)
			_apply_material_recursive(hds, MAT_MEAT_COOKED)
		ItemType.LETTUCE:
			_spawn_part("lettuce_chopped" if cook_state == CookState.CHOPPED else "lettuce_raw", 0.0)
		ItemType.TOMATO:
			_spawn_part("tomato_chopped" if cook_state == CookState.CHOPPED else "tomato_raw", 0.0)
		ItemType.POTATO:
			_spawn_part("potato_chopped" if cook_state == CookState.CHOPPED else "potato_raw", 0.0)
		ItemType.FRIES:
			var fn: Node3D = _spawn_part("fries", 0.0)
			if cook_state == CookState.BURNT:
				_apply_material_recursive(fn, MAT_MEAT_BURNT)
		ItemType.SALAD:
			_spawn_part("salad_bowl", 0.0)
		ItemType.BURGER:
			_spawn_part("plate", 0.0)
			_spawn_part("bun_bottom", 0.026)
			var bm: Node3D = _spawn_part("meat", 0.094)
			_apply_material_recursive(bm, MAT_MEAT_COOKED)
			_spawn_part("bun_top", 0.168)
		ItemType.CHEESEBURGER:
			_spawn_part("plate", 0.0)
			_spawn_part("bun_bottom", 0.026)
			var cm: Node3D = _spawn_part("meat", 0.094)
			_apply_material_recursive(cm, MAT_MEAT_COOKED)
			_spawn_part("cheese", 0.168)
			_spawn_part("bun_top", 0.192)
		ItemType.BURGER_DELUXE:
			_spawn_part("plate", 0.0)
			_spawn_part("bun_bottom", 0.026)
			_spawn_part("garnish", 0.084)
			var dm: Node3D = _spawn_part("meat", 0.114)
			_apply_material_recursive(dm, MAT_MEAT_COOKED)
			_spawn_part("bun_top", 0.205)
		ItemType.DOUGH:
			_spawn_part("pizza_dough", 0.0)
			var dy: float = 0.032
			if has_cheese:
				_spawn_part("cheese", dy)
				dy += 0.022
			if has_tomato:
				_spawn_part("tomato_chopped", dy)
			if has_pepperoni:
				_spawn_part("pepperoni", dy)
		ItemType.PEPPERONI:
			_spawn_part("pepperoni", 0.0)
		ItemType.PIZZA_RAW_MARGHERITA:
			_spawn_part("pizza_raw_margherita", 0.0)
		ItemType.PIZZA_RAW_PEPPERONI:
			_spawn_part("pizza_raw_pepperoni", 0.0)
		ItemType.PIZZA_MARGHERITA:
			_spawn_part("plate", 0.0)
			var pm: Node3D = _spawn_part("pizza_cooked_margherita", 0.026)
			if cook_state == CookState.BURNT:
				_apply_material_recursive(pm, MAT_MEAT_BURNT)
		ItemType.PIZZA_PEPPERONI:
			_spawn_part("plate", 0.0)
			var pp: Node3D = _spawn_part("pizza_cooked_pepperoni", 0.026)
			if cook_state == CookState.BURNT:
				_apply_material_recursive(pp, MAT_MEAT_BURNT)


func play_pop_tween() -> void:
	if not is_node_ready():
		return
	visuals.scale = Vector3(0.72, 0.72, 0.72)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.18)


func _spawn_part(key: String, pos_y: float) -> Node3D:
	var scene: PackedScene = MODELS[key] as PackedScene
	var inst: Node3D = scene.instantiate() as Node3D
	visuals.add_child(inst)
	inst.position.y = pos_y
	return inst


func _apply_cook_mat(node: Node3D) -> void:
	match cook_state:
		CookState.RAW:
			_apply_material_recursive(node, MAT_MEAT_RAW)
		CookState.COOKED:
			_apply_material_recursive(node, MAT_MEAT_COOKED)
		CookState.BURNT:
			_apply_material_recursive(node, MAT_MEAT_BURNT)


func _apply_material_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child: Node in node.get_children():
		_apply_material_recursive(child, mat)


func _sync_flags_from_type() -> void:
	has_bun = false
	has_cooked_meat = false
	has_cheese = false
	has_lettuce = false
	has_tomato = false
	has_hotdog_bun = false
	has_cooked_sausage = false
	has_pepperoni = false

	match item_type:
		ItemType.BURGER:
			has_bun = true
			has_cooked_meat = true
			cook_state = CookState.COOKED
		ItemType.CHEESEBURGER:
			has_bun = true
			has_cooked_meat = true
			has_cheese = true
			cook_state = CookState.COOKED
		ItemType.BURGER_DELUXE:
			has_bun = true
			has_cooked_meat = true
			has_cheese = true
			has_lettuce = true
			has_tomato = true
			cook_state = CookState.COOKED
		ItemType.HOTDOG:
			has_hotdog_bun = true
			has_cooked_sausage = true
			cook_state = CookState.COOKED
		ItemType.SALAD:
			has_lettuce = true
			has_tomato = true
			cook_state = CookState.CHOPPED
		ItemType.PIZZA_MARGHERITA, ItemType.PIZZA_PEPPERONI, ItemType.FRIES:
			if cook_state != CookState.BURNT:
				cook_state = CookState.COOKED
