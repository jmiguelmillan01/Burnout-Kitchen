class_name Player
extends CharacterBody3D
## Controlador del cocinero: movimiento relativo a la cámara isométrica, animación articulada estilo Overcooked y detección inteligente.

signal held_item_changed(item_label: String, icon_key: String)

@export var move_speed: float = 5.6
@export var dash_speed: float = 12.4
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.72
@export var acceleration: float = 34.0
@export var turn_speed: float = 16.0

var held_item: FoodItem = null
var targeted_station: Station = null

var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_dir: Vector3 = Vector3.ZERO
var _anim_time: float = 0.0
var _idle_time: float = 0.0
var _hat_vel: Vector2 = Vector2.ZERO
var _hat_tilt: Vector2 = Vector2.ZERO
var _prev_vel: Vector3 = Vector3.ZERO
var _action_lunge: float = 0.0

# Nodos articulados del chef exportado desde Blender
var _body_root: Node3D = null
var _head_group: Node3D = null
var _hat_group: Node3D = null
var _foot_l: Node3D = null
var _foot_r: Node3D = null
var _hand_l: Node3D = null
var _hand_r: Node3D = null

var _body_base_pos: Vector3 = Vector3.ZERO
var _hand_l_base: Vector3 = Vector3.ZERO
var _hand_r_base: Vector3 = Vector3.ZERO
var _hold_base_pos: Vector3 = Vector3.ZERO

@onready var visuals: Node3D = $Visuals
@onready var chef_model: Node3D = $Visuals/ChefModel
@onready var foot_dust: CPUParticles3D = $FootDust
@onready var raycast: RayCast3D = $RayCast3D
@onready var hold_point: Marker3D = $HoldPoint


func _ready() -> void:
	_hold_base_pos = hold_point.position
	_bind_rig_nodes()
	held_item_changed.emit("Manos vacías", "")


func _physics_process(delta: float) -> void:
	if not GameManager.is_shift_active:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		foot_dust.emitting = false
		_set_targeted_station(null)
		_animate_chef(delta, 0.0)
		return

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir: Vector3 = _get_camera_relative_dir(input_vec)
	if move_dir.length() > 1.0:
		move_dir = move_dir.normalized()

	_dash_cooldown_timer = maxf(0.0, _dash_cooldown_timer - delta)
	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
		velocity.x = _dash_dir.x * dash_speed
		velocity.z = _dash_dir.z * dash_speed
	else:
		var target_vx: float = move_dir.x * move_speed
		var target_vz: float = move_dir.z * move_speed
		velocity.x = move_toward(velocity.x, target_vx, acceleration * delta)
		velocity.z = move_toward(velocity.z, target_vz, acceleration * delta)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0

	var face_dir: Vector3 = _dash_dir if _dash_timer > 0.0 else move_dir
	if face_dir.length_squared() > 0.01:
		var target_angle: float = atan2(-face_dir.x, -face_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, clampf(turn_speed * delta, 0.0, 1.0))

	move_and_slide()

	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	foot_dust.emitting = horiz_speed > 2.0 or _dash_timer > 0.0
	foot_dust.amount = 18 if _dash_timer > 0.0 else 10
	_animate_chef(delta, horiz_speed)
	_update_station_target()
	_prev_vel = velocity


func _unhandled_input(event: InputEvent) -> void:
	if not GameManager.is_shift_active:
		return
	if event.is_action_pressed("dash") and _dash_cooldown_timer <= 0.0:
		_trigger_dash()
		get_viewport().set_input_as_handled()
		return
	if targeted_station == null:
		return
	var acted: bool = false
	if event.is_action_pressed("pick_up") or event.is_action_pressed("interact"):
		acted = targeted_station.interact(self)

	if acted:
		_play_action_lunge()
		if is_instance_valid(targeted_station):
			targeted_station.update_action_hint(self)


func _trigger_dash() -> void:
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var dir: Vector3 = _get_camera_relative_dir(input_vec)
	if dir.length_squared() < 0.01:
		dir = -global_transform.basis.z
		dir.y = 0.0
	_dash_dir = dir.normalized()
	_dash_timer = dash_duration
	_dash_cooldown_timer = dash_cooldown
	GameManager.play_sfx("dash")
	visuals.scale = Vector3(0.84, 0.92, 1.24)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.24)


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
	if is_instance_valid(targeted_station):
		targeted_station.update_action_hint(self)


func _get_camera_relative_dir(input_vec: Vector2) -> Vector3:
	if input_vec.length_squared() < 0.001:
		return Vector3.ZERO
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return Vector3(input_vec.x, 0.0, input_vec.y)
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	cam_fwd.y = 0.0
	if cam_fwd.length_squared() < 0.001:
		cam_fwd = cam.global_transform.basis.y
		cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized()
	var cam_right: Vector3 = cam.global_transform.basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized()
	return cam_right * input_vec.x - cam_fwd * input_vec.y


func _update_station_target() -> void:
	raycast.force_raycast_update()
	var next_station: Station = null
	if raycast.is_colliding():
		var collider: Object = raycast.get_collider()
		if collider is Station:
			next_station = collider as Station

	# Si el rayo fino no toca nada, elegir la estación más cercana en un cono frontal (mucho más intuitivo)
	if next_station == null:
		var forward: Vector3 = -global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var best_score: float = 999.0
		for node: Node in get_tree().get_nodes_in_group("stations"):
			if not (node is Station):
				continue
			var st: Station = node as Station
			var to_st: Vector3 = st.global_position - global_position
			to_st.y = 0.0
			var dist: float = to_st.length()
			if dist > 1.38 or dist < 0.05:
				continue
			var alignment: float = forward.dot(to_st / dist)
			if alignment < 0.32:
				continue
			var score: float = dist - alignment * 0.45
			if score < best_score:
				best_score = score
				next_station = st

	_set_targeted_station(next_station)
	if is_instance_valid(targeted_station):
		targeted_station.update_action_hint(self)


func _set_targeted_station(next_station: Station) -> void:
	if targeted_station == next_station:
		return
	if is_instance_valid(targeted_station):
		targeted_station.set_highlighted(false)
	targeted_station = next_station
	if is_instance_valid(targeted_station):
		targeted_station.set_highlighted(true)
		targeted_station.update_action_hint(self)


func _bind_rig_nodes() -> void:
	_body_root = chef_model.find_child("BodyRoot", true, false) as Node3D
	_head_group = chef_model.find_child("HeadGroup", true, false) as Node3D
	_hat_group = chef_model.find_child("HatGroup", true, false) as Node3D
	_foot_l = chef_model.find_child("FootL", true, false) as Node3D
	_foot_r = chef_model.find_child("FootR", true, false) as Node3D
	_hand_l = chef_model.find_child("HandL", true, false) as Node3D
	_hand_r = chef_model.find_child("HandR", true, false) as Node3D

	if _body_root != null:
		_body_base_pos = _body_root.position
	if _hand_l != null:
		_hand_l_base = _hand_l.position
	if _hand_r != null:
		_hand_r_base = _hand_r.position


func _animate_chef(delta: float, horiz_speed: float) -> void:
	var speed_ratio: float = clampf(horiz_speed / move_speed, 0.0, 1.0)
	_idle_time += delta * 2.8
	if speed_ratio > 0.05:
		_anim_time += delta * (9.0 + speed_ratio * 8.0)

	_action_lunge = move_toward(_action_lunge, 0.0, delta * 6.5)

	# 1. Rebote y bamboleo adorable del cuerpo (estilo Overcooked)
	var hop: float = absf(sin(_anim_time)) * 0.085 * speed_ratio
	var waddle_roll: float = sin(_anim_time) * 0.13 * speed_ratio
	var forward_lean: float = -0.14 * speed_ratio - 0.24 * _action_lunge
	var breath: float = sin(_idle_time) * 0.014 * (1.0 - speed_ratio)

	if _body_root != null:
		_body_root.position.y = _body_base_pos.y + hop + breath
		_body_root.rotation.z = lerpf(_body_root.rotation.z, waddle_roll, clampf(delta * 16.0, 0.0, 1.0))
		_body_root.rotation.x = lerpf(_body_root.rotation.x, forward_lean, clampf(delta * 16.0, 0.0, 1.0))
	else:
		visuals.position.y = hop + breath

	# 2. Pasitos alternados en los pies
	if _foot_l != null and _foot_r != null:
		var stride: float = sin(_anim_time) * 0.65 * speed_ratio
		_foot_l.rotation.x = lerpf(_foot_l.rotation.x, stride, clampf(delta * 18.0, 0.0, 1.0))
		_foot_r.rotation.x = lerpf(_foot_r.rotation.x, -stride, clampf(delta * 18.0, 0.0, 1.0))

	# 3. Manos flotantes (brazos al frente al cargar comida, balanceo al caminar)
	if _hand_l != null and _hand_r != null:
		var holding: bool = held_item != null
		var swing: float = sin(_anim_time) * 0.12 * speed_ratio * (0.2 if holding else 1.0)
		var target_l: Vector3 = _hand_l_base + (Vector3(0.08, 0.05, -0.22) if holding else Vector3(0.0, 0.0, swing))
		var target_r: Vector3 = _hand_r_base + (Vector3(-0.08, 0.05, -0.22) if holding else Vector3(0.0, 0.0, -swing))
		target_l.z -= _action_lunge * 0.12
		target_r.z -= _action_lunge * 0.12
		_hand_l.position = _hand_l.position.lerp(target_l, clampf(delta * 18.0, 0.0, 1.0))
		_hand_r.position = _hand_r.position.lerp(target_r, clampf(delta * 18.0, 0.0, 1.0))

	# 4. Cabeza y gorro con inercia elástica (spring wobble)
	if _head_group != null:
		_head_group.rotation.z = lerpf(_head_group.rotation.z, -waddle_roll * 0.45, clampf(delta * 12.0, 0.0, 1.0))

	if _hat_group != null:
		var accel_world: Vector3 = (velocity - _prev_vel) / maxf(delta, 0.001)
		var accel_local: Vector3 = global_transform.basis.inverse() * accel_world
		var target_tilt: Vector2 = Vector2(
			clampf(accel_local.z * 0.012, -0.28, 0.28),
			clampf(-accel_local.x * 0.012, -0.28, 0.28)
		)
		_hat_vel += (target_tilt - _hat_tilt) * 85.0 * delta
		_hat_vel *= exp(-7.5 * delta)
		_hat_tilt += _hat_vel * delta
		_hat_group.rotation.x = clampf(_hat_tilt.x + sin(_anim_time * 2.0) * 0.04 * speed_ratio, -0.35, 0.35)
		_hat_group.rotation.z = clampf(_hat_tilt.y - waddle_roll * 0.55, -0.35, 0.35)

	# 5. El objeto sostenido rebota suavemente junto al chef
	hold_point.position = _hold_base_pos + Vector3(0.0, hop * 0.85 + breath, -_action_lunge * 0.12)


func _play_action_lunge() -> void:
	_action_lunge = 1.0
	visuals.scale = Vector3(1.12, 0.88, 1.12)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.18)
