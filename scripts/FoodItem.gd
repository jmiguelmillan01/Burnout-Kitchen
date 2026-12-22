class_name FoodItem
extends Node3D
## Representa ingredientes individuales y platos apilables (PLATE, BUN, MEAT, CHEESE, SODA, BURGER, CHEESEBURGER).

enum ItemType {
	PLATE,
	BUN,
	MEAT,
	BURGER,
	CHEESE,
	SODA,
	CHEESEBURGER,
}

enum CookState {
	RAW,
	COOKED,
	BURNT,
}

const MAT_MEAT_RAW: StandardMaterial3D = preload("res://assets/materials/mat_meat_raw.tres")
const MAT_MEAT_COOKED: StandardMaterial3D = preload("res://assets/materials/mat_meat_cooked.tres")
const MAT_MEAT_BURNT: StandardMaterial3D = preload("res://assets/materials/mat_meat_burnt.tres")

@export var item_type: ItemType = ItemType.PLATE
@export var cook_state: CookState = CookState.RAW

var cook_progress: float = 0.0
var has_bun: bool = false
var has_cooked_meat: bool = false
var has_cheese: bool = false

@onready var visuals: Node3D = $Visuals
@onready var plate_model: Node3D = $Visuals/PlateModel
@onready var bun_bottom_model: Node3D = $Visuals/BunBottomModel
@onready var meat_model: Node3D = $Visuals/MeatModel
@onready var cheese_model: Node3D = $Visuals/CheeseModel
@onready var garnish_model: Node3D = $Visuals/GarnishModel
@onready var bun_top_model: Node3D = $Visuals/BunTopModel
@onready var soda_model: Node3D = $Visuals/SodaModel


func _ready() -> void:
	_sync_flags_from_type()
	update_visuals()


func setup(new_type: ItemType, new_cook_state: CookState = CookState.RAW) -> void:
	item_type = new_type
	cook_state = new_cook_state
	cook_progress = 0.0
	_sync_flags_from_type()
	if is_node_ready():
		update_visuals()


func set_cook_state(new_state: CookState) -> void:
	cook_state = new_state
	if is_node_ready():
		update_visuals()


func can_accept_ingredient(other: FoodItem) -> bool:
	if other == null or other == self:
		return false

	# Una hamburguesa clásica lista puede mejorarse a hamburguesa con queso agregándole queso
	if item_type == ItemType.BURGER:
		return other.item_type == ItemType.CHEESE and not has_cheese

	if item_type != ItemType.PLATE:
		return false

	if other.item_type == ItemType.BUN and not has_bun:
		return true
	if other.item_type == ItemType.MEAT and other.cook_state == CookState.COOKED and not has_cooked_meat:
		return true
	if other.item_type == ItemType.CHEESE and not has_cheese:
		return true
	return false


func add_ingredient(other: FoodItem) -> bool:
	if not can_accept_ingredient(other):
		return false

	if other.item_type == ItemType.BUN:
		has_bun = true
	elif other.item_type == ItemType.MEAT and other.cook_state == CookState.COOKED:
		has_cooked_meat = true
		cook_state = CookState.COOKED
	elif other.item_type == ItemType.CHEESE:
		has_cheese = true

	if has_bun and has_cooked_meat:
		item_type = ItemType.CHEESEBURGER if has_cheese else ItemType.BURGER

	update_visuals()
	play_pop_tween()
	return true


func get_recipe_id() -> String:
	match item_type:
		ItemType.BURGER:
			return "BURGER"
		ItemType.CHEESEBURGER:
			return "CHEESEBURGER"
		ItemType.SODA:
			return "SODA"
	return ""


func is_burnt() -> bool:
	return item_type == ItemType.MEAT and cook_state == CookState.BURNT


func get_display_name() -> String:
	match item_type:
		ItemType.PLATE:
			var parts: Array[String] = []
			if has_bun:
				parts.append("Pan")
			if has_cooked_meat:
				parts.append("Carne")
			if has_cheese:
				parts.append("Queso")
			if parts.is_empty():
				return "Plato limpio"
			return "Plato + %s" % " + ".join(parts)
		ItemType.BUN:
			return "Pan"
		ItemType.CHEESE:
			return "Queso cheddar"
		ItemType.SODA:
			return "Refresco frío"
		ItemType.MEAT:
			match cook_state:
				CookState.RAW:
					return "Carne cruda"
				CookState.COOKED:
					return "Carne cocida"
				CookState.BURNT:
					return "Carne quemada"
		ItemType.BURGER:
			return "Hamburguesa clásica"
		ItemType.CHEESEBURGER:
			return "Hamburguesa con queso"
	return "Objeto"


func get_icon_key() -> String:
	match item_type:
		ItemType.PLATE:
			if has_cheese and not has_bun and not has_cooked_meat:
				return "cheese"
			if has_bun:
				return "bun"
			if has_cooked_meat:
				return "meat_cooked"
			return "plate"
		ItemType.BUN:
			return "bun"
		ItemType.CHEESE:
			return "cheese"
		ItemType.SODA:
			return "soda"
		ItemType.MEAT:
			match cook_state:
				CookState.RAW:
					return "meat_raw"
				CookState.COOKED:
					return "meat_cooked"
				CookState.BURNT:
					return "meat_burnt"
		ItemType.BURGER, ItemType.CHEESEBURGER:
			return "burger"
	return ""


func update_visuals() -> void:
	if not is_node_ready():
		return

	plate_model.visible = false
	bun_bottom_model.visible = false
	bun_top_model.visible = false
	meat_model.visible = false
	cheese_model.visible = false
	garnish_model.visible = false
	soda_model.visible = false

	match item_type:
		ItemType.PLATE:
			plate_model.visible = true
			var stack_y: float = 0.026
			if has_bun:
				bun_bottom_model.visible = true
				bun_bottom_model.position.y = stack_y
				stack_y += 0.068
			if has_cooked_meat:
				meat_model.visible = true
				meat_model.position.y = stack_y
				_apply_material_recursive(meat_model, MAT_MEAT_COOKED)
				stack_y += 0.074
			if has_cheese:
				cheese_model.visible = true
				cheese_model.position.y = stack_y
				stack_y += 0.024
			if has_bun:
				bun_top_model.visible = true
				bun_top_model.position.y = stack_y

		ItemType.BUN:
			bun_bottom_model.visible = true
			bun_bottom_model.position.y = 0.0
			bun_top_model.visible = true
			bun_top_model.position.y = 0.068

		ItemType.CHEESE:
			cheese_model.visible = true
			cheese_model.position.y = 0.0

		ItemType.SODA:
			soda_model.visible = true
			soda_model.position.y = 0.0

		ItemType.MEAT:
			meat_model.visible = true
			meat_model.position.y = 0.0
			match cook_state:
				CookState.RAW:
					_apply_material_recursive(meat_model, MAT_MEAT_RAW)
				CookState.COOKED:
					_apply_material_recursive(meat_model, MAT_MEAT_COOKED)
				CookState.BURNT:
					_apply_material_recursive(meat_model, MAT_MEAT_BURNT)

		ItemType.BURGER:
			plate_model.visible = true
			bun_bottom_model.visible = true
			bun_bottom_model.position.y = 0.026
			meat_model.visible = true
			meat_model.position.y = 0.094
			_apply_material_recursive(meat_model, MAT_MEAT_COOKED)
			bun_top_model.visible = true
			bun_top_model.position.y = 0.168

		ItemType.CHEESEBURGER:
			plate_model.visible = true
			bun_bottom_model.visible = true
			bun_bottom_model.position.y = 0.026
			garnish_model.visible = true
			garnish_model.position.y = 0.084
			meat_model.visible = true
			meat_model.position.y = 0.114
			_apply_material_recursive(meat_model, MAT_MEAT_COOKED)
			bun_top_model.visible = true
			bun_top_model.position.y = 0.205


func play_pop_tween() -> void:
	if not is_node_ready():
		return
	visuals.scale = Vector3(0.72, 0.72, 0.72)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.18)


func _apply_material_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child: Node in node.get_children():
		_apply_material_recursive(child, mat)


func _sync_flags_from_type() -> void:
	if item_type == ItemType.CHEESEBURGER:
		has_bun = true
		has_cooked_meat = true
		has_cheese = true
		cook_state = CookState.COOKED
	elif item_type == ItemType.BURGER:
		has_bun = true
		has_cooked_meat = true
		has_cheese = false
		cook_state = CookState.COOKED
	elif item_type != ItemType.PLATE:
		has_bun = false
		has_cooked_meat = false
		has_cheese = false
