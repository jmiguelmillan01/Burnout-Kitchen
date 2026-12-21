class_name Player
extends CharacterBody3D
## Controlador del cocinero: movimiento en 8 direcciones, detección por RayCast3D y manejo de objetos.

signal held_item_changed(item_label: String, icon_key: String)

@export var move_speed: float = 5.4
@export var acceleration: float = 30.0
@export var turn_speed: float = 15.0

var held_item: FoodItem = null
var targeted_station: Station = null
var _walk_bob_time: float = 0.0

@onready var visuals: Node3D = $Visuals
@onready var raycast: RayCast3D = $RayCast3D
@onready var hold_point: Marker3D = $HoldPoint


func _ready() -> void:
	held_item_changed.emit("Manos vacías", "")


func _physics_process(delta: float) -> void:
	if not GameManager.is_shift_active:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		_set_targeted_station(null)
		return

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir: Vector3 = Vector3(input_vec.x, 0.0, input_vec.y)
	if move_dir.length() > 1.0:
		move_dir = move_dir.normalized()

	var target_vx: float = move_dir.x * move_speed
	var target_vz: float = move_dir.z * move_speed
	velocity.x = move_toward(velocity.x, target_vx, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_vz, acceleration * delta)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0

	if move_dir.length_squared() > 0.01:
		var target_angle: float = atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, clampf(turn_speed * delta, 0.0, 1.0))
		_walk_bob_time += delta * 14.0
		visuals.position.y = absf(sin(_walk_bob_time)) * 0.06
	else:
		visuals.position.y = move_toward(visuals.position.y, 0.0, delta * 0.6)

	move_and_slide()
	_update_station_target()


func _unhandled_input(event: InputEvent) -> void:
	if not GameManager.is_shift_active:
		return
	if targeted_station == null:
		return
	if event.is_action_pressed("pick_up"):
		targeted_station.interact_pickup(self)
	elif event.is_action_pressed("place_down"):
		targeted_station.interact_place(self)
	elif event.is_action_pressed("interact"):
		targeted_station.interact(self)


func pick_up_item(item: FoodItem) -> void:
	if item == null:
		return
	held_item = item
	if item.get_parent() != hold_point:
		if item.get_parent() != null:
			item.get_parent().remove_child(item)
		hold_point.add_child(item)
	item.position = Vector3.ZERO
	item.rotation = Vector3.ZERO
	item.play_pop_tween()
	notify_held_item_updated()


func release_item() -> FoodItem:
	var item: FoodItem = held_item
	held_item = null
	if item != null and item.get_parent() == hold_point:
		hold_point.remove_child(item)
	notify_held_item_updated()
	return item


func notify_held_item_updated() -> void:
	if held_item == null:
		held_item_changed.emit("Manos vacías", "")
	else:
		held_item_changed.emit(held_item.get_display_name(), held_item.get_icon_key())


func _update_station_target() -> void:
	raycast.force_raycast_update()
	var next_station: Station = null
	if raycast.is_colliding():
		var collider: Object = raycast.get_collider()
		if collider is Station:
			next_station = collider as Station
	_set_targeted_station(next_station)


func _set_targeted_station(next_station: Station) -> void:
	if targeted_station == next_station:
		return
	if is_instance_valid(targeted_station):
		targeted_station.set_highlighted(false)
	targeted_station = next_station
	if is_instance_valid(targeted_station):
		targeted_station.set_highlighted(true)
