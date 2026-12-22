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
var _prev_step_half: int = 0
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
var _foot_l_base: Vector3 = Vector3.ZERO
var _foot_r_base: Vector3 = Vector3.ZERO
var _hand_l_base: Vector3 = Vector3.ZERO
var _hand_r_base: Vector3 = Vector3.ZERO
var _hold_base_pos: Vector3 = Vector3.ZERO

@onready var contact_shadow: MeshInstance3D = $ContactShadow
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
		var eff_speed: float = move_speed * GameManager.get_effective_move_speed_mult()
		var target_vx: float = move_dir.x * eff_speed
		var target_vz: float = move_dir.z * eff_speed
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
	foot_dust.speed_scale = 1.65 if _dash_timer > 0.0 else 1.0
	foot_dust.scale_amount_max = 1.4 if _dash_timer > 0.0 else 1.05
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
	_dash_cooldown_timer = dash_cooldown * GameManager.get_effective_dash_cooldown_mult()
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
	# Selección inteligente estilo Overcooked: prioriza la estación a la que miras directamente,
	# permitiendo alcanzar también las 4 esquinas sin que las estaciones vecinas bloqueen el rayo.
	var forward: Vector3 = -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3(0.0, 0.0, -1.0)
	else:
		forward = forward.normalized()

	var next_station: Station = null
	var best_score: float = 999.0
	for node: Node in get_tree().get_nodes_in_group("stations"):
		if not (node is Station):
			continue
		var st: Station = node as Station
		var to_st: Vector3 = st.global_position - global_position
		to_st.y = 0.0
		var dist: float = to_st.length()
		if dist > 1.55 or dist < 0.05:
			continue
		var alignment: float = forward.dot(to_st / dist)
		if alignment < 0.42:
			continue
		var direct_bonus: float = 0.35 if alignment >= 0.92 else 0.0
		var score: float = dist - alignment * 1.15 - direct_bonus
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
	if _foot_l != null:
		_foot_l_base = _foot_l.position
	if _foot_r != null:
		_foot_r_base = _foot_r.position
	if _hand_l != null:
		_hand_l_base = _hand_l.position
	if _hand_r != null:
		_hand_r_base = _hand_r.position


func _animate_chef(delta: float, horiz_speed: float) -> void:
	var speed_ratio: float = clampf(horiz_speed / move_speed, 0.0, 1.45)
	var move_blend: float = clampf(speed_ratio, 0.0, 1.0)
	_idle_time += delta * 3.0

	if move_blend > 0.08:
		_anim_time += delta * (10.5 + speed_ratio * 7.5)
		var step_half: int = int(floor(_anim_time / PI))
		if step_half != _prev_step_half:
			_prev_step_half = step_half
			if _dash_timer <= 0.0:
				GameManager.play_sfx("step")
	else:
		# Aterrizar suavemente al detenerse
		_anim_time = move_toward(_anim_time, round(_anim_time / PI) * PI, delta * 10.0)

	_action_lunge = move_toward(_action_lunge, 0.0, delta * 6.5)

	# Fase de zancada: sin=0 en cada pisada, |sin|=1 en el punto alto del paso
	var stride_sin: float = sin(_anim_time)
	var stride_cos: float = cos(_anim_time)
	var step_arc: float = absf(stride_sin)
	var hop: float = step_arc * 0.115 * move_blend
	var waddle_roll: float = stride_sin * 0.22 * move_blend
	var torso_twist: float = -stride_sin * 0.24 * move_blend
	var forward_lean: float = -0.19 * move_blend - 0.28 * _action_lunge
	var breath: float = sin(_idle_time) * 0.018 * (1.0 - move_blend)

	# 1. Sombra de contacto pegada al suelo (evita sensación de flotar)
	var shadow_scale: float = lerpf(1.06, 0.82, step_arc * move_blend)
	contact_shadow.scale = Vector3(shadow_scale, 1.0, shadow_scale)

	# 2. Cuerpo con squash-and-stretch marcado en cada pisada, bamboleo y giro de hombros
	if _body_root != null:
		_body_root.position.y = _body_base_pos.y + hop + breath
		_body_root.rotation.z = lerpf(_body_root.rotation.z, waddle_roll, clampf(delta * 20.0, 0.0, 1.0))
		_body_root.rotation.y = lerpf(_body_root.rotation.y, torso_twist, clampf(delta * 18.0, 0.0, 1.0))
		_body_root.rotation.x = lerpf(_body_root.rotation.x, forward_lean, clampf(delta * 18.0, 0.0, 1.0))

		# Squash al pisar (step_arc ~ 0), stretch al impulsarse (step_arc ~ 1)
		var squash_y: float = lerpf(0.90, 1.09, step_arc)
		var squash_xz: float = lerpf(1.07, 0.94, step_arc)
		var target_scale: Vector3 = Vector3.ONE.lerp(Vector3(squash_xz, squash_y, squash_xz), move_blend)
		_body_root.scale = _body_root.scale.lerp(target_scale, clampf(delta * 20.0, 0.0, 1.0))
	else:
		visuals.position.y = hop + breath

	# 3. Pies con pisada firme real: un pie se apoya en el suelo mientras el otro se levanta y avanza
	if _foot_l != null and _foot_r != null:
		var lift_l: float = maxf(0.0, stride_cos) * 0.125 * move_blend
		var lift_r: float = maxf(0.0, -stride_cos) * 0.125 * move_blend
		var step_z_l: float = -stride_sin * 0.145 * move_blend
		var step_z_r: float = stride_sin * 0.145 * move_blend

		var target_fl: Vector3 = _foot_l_base + Vector3(0.0, lift_l, step_z_l)
		var target_fr: Vector3 = _foot_r_base + Vector3(0.0, lift_r, step_z_r)
		_foot_l.position = _foot_l.position.lerp(target_fl, clampf(delta * 24.0, 0.0, 1.0))
		_foot_r.position = _foot_r.position.lerp(target_fr, clampf(delta * 24.0, 0.0, 1.0))

		_foot_l.rotation.x = lerpf(_foot_l.rotation.x, stride_sin * 0.95 * move_blend, clampf(delta * 22.0, 0.0, 1.0))
		_foot_r.rotation.x = lerpf(_foot_r.rotation.x, -stride_sin * 0.95 * move_blend, clampf(delta * 22.0, 0.0, 1.0))

	# 4. Manos con braceo enérgico al correr (o sujetando la comida al frente)
	if _hand_l != null and _hand_r != null:
		var holding: bool = held_item != null
		var arm_z: float = stride_sin * 0.22 * move_blend
		var arm_y_l: float = maxf(0.0, -stride_sin) * 0.075 * move_blend
		var arm_y_r: float = maxf(0.0, stride_sin) * 0.075 * move_blend

		var target_l: Vector3 = _hand_l_base + (
			Vector3(0.09, 0.07 + step_arc * 0.03 * move_blend, -0.24) if holding else Vector3(0.0, arm_y_l, arm_z)
		)
		var target_r: Vector3 = _hand_r_base + (
			Vector3(-0.09, 0.07 + step_arc * 0.03 * move_blend, -0.24) if holding else Vector3(0.0, arm_y_r, -arm_z)
		)
		target_l.z -= _action_lunge * 0.14
		target_r.z -= _action_lunge * 0.14
		_hand_l.position = _hand_l.position.lerp(target_l, clampf(delta * 20.0, 0.0, 1.0))
		_hand_r.position = _hand_r.position.lerp(target_r, clampf(delta * 20.0, 0.0, 1.0))

	# 5. Cabeza expresiva y gorro con rebote elástico marcado
	if _head_group != null:
		var head_nod: float = (step_arc - 0.45) * 0.18 * move_blend
		_head_group.rotation.x = lerpf(_head_group.rotation.x, head_nod, clampf(delta * 16.0, 0.0, 1.0))
		_head_group.rotation.z = lerpf(_head_group.rotation.z, -waddle_roll * 0.5, clampf(delta * 14.0, 0.0, 1.0))

	if _hat_group != null:
		var accel_world: Vector3 = (velocity - _prev_vel) / maxf(delta, 0.001)
		var accel_local: Vector3 = global_transform.basis.inverse() * accel_world
		var target_tilt: Vector2 = Vector2(
			clampf(accel_local.z * 0.018, -0.36, 0.36),
			clampf(-accel_local.x * 0.018, -0.36, 0.36)
		)
		_hat_vel += (target_tilt - _hat_tilt) * 95.0 * delta
		_hat_vel *= exp(-6.8 * delta)
		_hat_tilt += _hat_vel * delta
		_hat_group.rotation.x = clampf(_hat_tilt.x + stride_cos * 0.08 * move_blend, -0.42, 0.42)
		_hat_group.rotation.z = clampf(_hat_tilt.y - waddle_roll * 0.7, -0.42, 0.42)

	# 6. El objeto sostenido acompaña el rebote del cuerpo
	hold_point.position = _hold_base_pos + Vector3(0.0, hop * 0.95 + breath, -_action_lunge * 0.14)


func _play_action_lunge() -> void:
	_action_lunge = 1.0
	visuals.scale = Vector3(1.12, 0.88, 1.12)
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3.ONE, 0.18)
