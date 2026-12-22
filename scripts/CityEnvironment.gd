extends Node3D
## Da vida a la ciudad alrededor del restaurante: tráfico animado en 4 carriles, semáforos sincronizados y peatones articulados.

const VEHICLE_SCENES: Array[PackedScene] = [
	preload("res://assets/models/city_car_taxi.glb"),
	preload("res://assets/models/city_car_red.glb"),
	preload("res://assets/models/city_car_blue.glb"),
	preload("res://assets/models/city_car_mint.glb"),
	preload("res://assets/models/city_van_delivery.glb"),
	preload("res://assets/models/city_bus.glb"),
	preload("res://assets/models/city_scooter.glb"),
]

const PED_SCENES: Array[PackedScene] = [
	preload("res://assets/models/city_ped_commuter.glb"),
	preload("res://assets/models/city_ped_shopper.glb"),
	preload("res://assets/models/city_ped_student.glb"),
	preload("res://assets/models/city_ped_elder.glb"),
	preload("res://assets/models/city_ped_dogwalker.glb"),
]

# Semáforo: 0 = E-W verde, 1 = E-W amarillo, 2 = N-S verde, 3 = N-S amarillo
var _light_phase: int = 0
var _light_timer: float = 0.0
var _time: float = 0.0

var _vehicles: Array[Dictionary] = []
var _pedestrians: Array[Dictionary] = []
var _traffic_lights_ew: Array[Dictionary] = []
var _traffic_lights_ns: Array[Dictionary] = []

@onready var vehicles_root: Node3D = $DynamicVehicles
@onready var pedestrians_root: Node3D = $DynamicPedestrians
@onready var traffic_lights_root: Node3D = $TrafficLights


func _ready() -> void:
	_setup_traffic_lights()
	_spawn_vehicles()
	_spawn_pedestrians()
	_apply_traffic_light_visuals()


func _process(delta: float) -> void:
	_time += delta
	_update_traffic_lights(delta)
	_update_vehicles(delta)
	_update_pedestrians(delta)


func _setup_traffic_lights() -> void:
	for child: Node in traffic_lights_root.get_children():
		if not (child is Node3D):
			continue
		var info: Dictionary = {
			"node": child,
			"red": child.find_child("LightRed", true, false) as MeshInstance3D,
			"yellow": child.find_child("LightYellow", true, false) as MeshInstance3D,
			"green": child.find_child("LightGreen", true, false) as MeshInstance3D,
		}
		if child.name.ends_with("EW"):
			_traffic_lights_ew.append(info)
		else:
			_traffic_lights_ns.append(info)


func _update_traffic_lights(delta: float) -> void:
	_light_timer += delta
	var durations: Array[float] = [8.5, 2.0, 7.5, 2.0]
	if _light_timer >= durations[_light_phase]:
		_light_timer = 0.0
		_light_phase = (_light_phase + 1) % 4
		_apply_traffic_light_visuals()


func _apply_traffic_light_visuals() -> void:
	var ew_green: bool = _light_phase == 0
	var ew_yellow: bool = _light_phase == 1
	var ns_green: bool = _light_phase == 2
	var ns_yellow: bool = _light_phase == 3

	for tl: Dictionary in _traffic_lights_ew:
		_set_bulb(tl["red"] as MeshInstance3D, not ew_green and not ew_yellow)
		_set_bulb(tl["yellow"] as MeshInstance3D, ew_yellow)
		_set_bulb(tl["green"] as MeshInstance3D, ew_green)

	for tl: Dictionary in _traffic_lights_ns:
		_set_bulb(tl["red"] as MeshInstance3D, not ns_green and not ns_yellow)
		_set_bulb(tl["yellow"] as MeshInstance3D, ns_yellow)
		_set_bulb(tl["green"] as MeshInstance3D, ns_green)


func _set_bulb(mesh_inst: MeshInstance3D, lit: bool) -> void:
	if mesh_inst == null:
		return
	mesh_inst.visible = lit


func _spawn_vehicles() -> void:
	# 4 carriles alrededor de la esquina del restaurante:
	# Lane 0 (EW +X): z = 12.55, x: -26 -> +29, stop line antes del cruce x = -14.6
	# Lane 1 (EW -X): z = 10.05, x: +29 -> -26, stop line antes del cruce x = -6.9
	# Lane 2 (NS +Z): x = -12.0, z: -23 -> +25, stop line antes del cruce z = 7.4
	# Lane 3 (NS -Z): x = -9.5,  z: +25 -> -23, stop line antes del cruce z = 15.1
	var defs: Array[Dictionary] = [
		# Avenida Sur (Oeste -> Este)
		{"scene": 0, "lane": 0, "pos": -20.0, "speed": 4.4}, # Taxi
		{"scene": 1, "lane": 0, "pos": 1.0,   "speed": 4.2}, # Hatchback rojo
		{"scene": 5, "lane": 0, "pos": 16.0,  "speed": 3.5}, # Bus urbano
		# Avenida Sur (Este -> Oeste)
		{"scene": 4, "lane": 1, "pos": 22.0,  "speed": 4.0}, # Delivery Van
		{"scene": 2, "lane": 1, "pos": 5.0,   "speed": 4.5}, # Hatchback azul
		{"scene": 6, "lane": 1, "pos": -16.0, "speed": 5.2}, # Scooter pizza
		# Calle Oeste (Norte -> Sur)
		{"scene": 3, "lane": 2, "pos": -14.0, "speed": 4.1}, # Hatchback menta
		{"scene": 0, "lane": 2, "pos": 15.0,  "speed": 4.3}, # Taxi
		# Calle Oeste (Sur -> Norte)
		{"scene": 1, "lane": 3, "pos": 19.0,  "speed": 4.2}, # Hatchback rojo
		{"scene": 4, "lane": 3, "pos": -4.0,  "speed": 3.9}, # Delivery Van
	]

	for d: Dictionary in defs:
		var inst: Node3D = VEHICLE_SCENES[int(d["scene"])].instantiate() as Node3D
		vehicles_root.add_child(inst)
		var wheels: Array[Node3D] = []
		for w_name: String in ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]:
			var wn: Node3D = inst.find_child(w_name, true, false) as Node3D
			if wn != null:
				wheels.append(wn)
		var body: Node3D = inst.find_child("VehicleBody", true, false) as Node3D

		var lane: int = int(d["lane"])
		var entry: Dictionary = {
			"node": inst,
			"body": body,
			"body_base_y": body.position.y if body != null else 0.0,
			"wheels": wheels,
			"lane": lane,
			"coord": float(d["pos"]),
			"max_speed": float(d["speed"]),
			"cur_speed": float(d["speed"]),
			"phase": randf() * TAU,
		}
		_apply_vehicle_transform(entry)
		_vehicles.append(entry)


func _apply_vehicle_transform(v: Dictionary) -> void:
	var n: Node3D = v["node"] as Node3D
	var lane: int = int(v["lane"])
	var c: float = float(v["coord"])
	# Los vehículos en Blender miran hacia +Y => en Godot avanzan hacia -Z
	match lane:
		0: # +X (rot Y = -PI/2)
			n.position = Vector3(c, 0.0, 12.55)
			n.rotation = Vector3(0.0, -PI * 0.5, 0.0)
		1: # -X (rot Y = +PI/2)
			n.position = Vector3(c, 0.0, 10.05)
			n.rotation = Vector3(0.0, PI * 0.5, 0.0)
		2: # +Z (rot Y = PI)
			n.position = Vector3(-12.0, 0.0, c)
			n.rotation = Vector3(0.0, PI, 0.0)
		3: # -Z (rot Y = 0)
			n.position = Vector3(-9.5, 0.0, c)
			n.rotation = Vector3(0.0, 0.0, 0.0)


func _update_vehicles(delta: float) -> void:
	var ew_red: bool = _light_phase != 0
	var ns_red: bool = _light_phase != 2

	for i: int in range(_vehicles.size()):
		var v: Dictionary = _vehicles[i]
		var lane: int = int(v["lane"])
		var coord: float = float(v["coord"])
		var max_spd: float = float(v["max_speed"])
		var target_spd: float = max_spd

		# Frenar si hay luz roja justo antes de la línea de parada del cruce
		match lane:
			0:
				if ew_red and coord > -17.8 and coord < -14.2:
					target_spd = 0.0
			1:
				if ew_red and coord < -3.5 and coord > -7.1:
					target_spd = 0.0
			2:
				if ns_red and coord > 4.0 and coord < 7.5:
					target_spd = 0.0
			3:
				if ns_red and coord < 18.2 and coord > 14.8:
					target_spd = 0.0

		# Mantener distancia segura con el vehículo delante en el mismo carril
		var dir_sign: float = 1.0 if (lane == 0 or lane == 2) else -1.0
		for j: int in range(_vehicles.size()):
			if i == j:
				continue
			var other: Dictionary = _vehicles[j]
			if int(other["lane"]) != lane:
				continue
			var ahead: float = (float(other["coord"]) - coord) * dir_sign
			if ahead > 0.0 and ahead < 5.6:
				target_spd = minf(target_spd, float(other["cur_speed"]) * 0.5 if ahead < 4.3 else max_spd * 0.6)
				if ahead < 4.0:
					target_spd = 0.0

		var cur_spd: float = lerpf(float(v["cur_speed"]), target_spd, clampf(delta * 4.5, 0.0, 1.0))
		v["cur_speed"] = cur_spd
		coord += cur_spd * dir_sign * delta

		# Envolver en bucle fuera de cámara
		match lane:
			0:
				if coord > 28.0: coord = -26.0
			1:
				if coord < -26.0: coord = 28.0
			2:
				if coord > 24.0: coord = -23.0
			3:
				if coord < -23.0: coord = 24.0

		v["coord"] = coord
		_apply_vehicle_transform(v)

		# Rotación real de ruedas + vibración suave de motor
		var wheel_spin: float = cur_spd * delta * 3.2
		for w: Node3D in (v["wheels"] as Array[Node3D]):
			w.rotation.x -= wheel_spin
		var body: Node3D = v["body"] as Node3D
		if body != null:
			var vib: float = sin(_time * (14.0 if cur_spd > 0.4 else 7.0) + float(v["phase"])) * (0.016 if cur_spd > 0.4 else 0.006)
			body.position.y = float(v["body_base_y"]) + absf(vib)


func _spawn_pedestrians() -> void:
	# 4 paseos peatonales libres de obstáculos sobre las aceras amplias
	var defs: Array[Dictionary] = [
		# Acera frontal frente al restaurante (z = 7.95..8.25, entre patio z=7.3 y vía z=8.7)
		{"scene": 0, "axis": "x", "fixed": 7.95,  "min": -6.2, "max": 10.4, "coord": -3.2, "dir": 1.0,  "speed": 1.15},
		{"scene": 1, "axis": "x", "fixed": 8.20,  "min": -6.2, "max": 10.4, "coord": 7.5,  "dir": -1.0, "speed": 1.05},
		{"scene": 4, "axis": "x", "fixed": 7.85,  "min": -6.0, "max": 9.8,  "coord": 2.4,  "dir": 1.0,  "speed": 0.98}, # Paseador + Corgi!
		# Acera del parque enfrente (z = 14.55, x entre -14 y 14)
		{"scene": 2, "axis": "x", "fixed": 14.55, "min": -14.0,"max": 14.0, "coord": -6.0, "dir": 1.0,  "speed": 1.25},
		{"scene": 3, "axis": "x", "fixed": 14.85, "min": -14.0,"max": 14.0, "coord": 8.0,  "dir": -1.0, "speed": 0.92},
		# Acera izquierda junto al patio (x = -7.45, entre patio x=-6.75 y vía x=-8.15)
		{"scene": 2, "axis": "z", "fixed": -7.40, "min": -4.4, "max": 7.0,  "coord": -1.5, "dir": 1.0,  "speed": 1.12},
		{"scene": 0, "axis": "z", "fixed": -7.65, "min": -4.4, "max": 7.0,  "coord": 4.2,  "dir": -1.0, "speed": 1.18},
		# Acera oeste al otro lado de la calle (x = -13.9, z entre -6.0 y 9.0)
		{"scene": 1, "axis": "z", "fixed": -13.9, "min": -6.0, "max": 9.0,  "coord": 1.0,  "dir": 1.0,  "speed": 1.08},
	]

	for d: Dictionary in defs:
		var inst: Node3D = PED_SCENES[int(d["scene"])].instantiate() as Node3D
		inst.scale = Vector3(0.86, 0.86, 0.86)
		pedestrians_root.add_child(inst)

		var body: Node3D = inst.find_child("BodyRoot", true, false) as Node3D
		var head: Node3D = inst.find_child("HeadGroup", true, false) as Node3D
		var foot_l: Node3D = inst.find_child("FootL", true, false) as Node3D
		var foot_r: Node3D = inst.find_child("FootR", true, false) as Node3D
		var hand_l: Node3D = inst.find_child("HandL", true, false) as Node3D
		var hand_r: Node3D = inst.find_child("HandR", true, false) as Node3D
		var dog: Node3D = inst.find_child("DogBody", true, false) as Node3D

		var entry: Dictionary = {
			"node": inst,
			"body": body,
			"body_y": body.position.y if body != null else 0.0,
			"head": head,
			"foot_l": foot_l,
			"foot_r": foot_r,
			"hand_l": hand_l,
			"hand_r": hand_r,
			"dog": dog,
			"dog_y": dog.position.y if dog != null else 0.0,
			"axis": String(d["axis"]),
			"fixed": float(d["fixed"]),
			"min": float(d["min"]),
			"max": float(d["max"]),
			"coord": float(d["coord"]),
			"dir": float(d["dir"]),
			"speed": float(d["speed"]),
			"walk_t": randf() * TAU,
			"pause_timer": 0.0,
			"next_pause": randf_range(5.0, 12.0),
		}
		_pedestrians.append(entry)


func _update_pedestrians(delta: float) -> void:
	for p: Dictionary in _pedestrians:
		var is_paused: bool = false
		if float(p["pause_timer"]) > 0.0:
			p["pause_timer"] = maxf(0.0, float(p["pause_timer"]) - delta)
			is_paused = true
		else:
			p["next_pause"] = float(p["next_pause"]) - delta
			if float(p["next_pause"]) <= 0.0:
				p["pause_timer"] = randf_range(1.4, 2.8)
				p["next_pause"] = randf_range(7.0, 14.0)
				is_paused = true

		var coord: float = float(p["coord"])
		var dir: float = float(p["dir"])
		if not is_paused:
			coord += dir * float(p["speed"]) * delta
			if coord >= float(p["max"]):
				coord = float(p["max"])
				dir = -1.0
			elif coord <= float(p["min"]):
				coord = float(p["min"])
				dir = 1.0
			p["coord"] = coord
			p["dir"] = dir
			p["walk_t"] = float(p["walk_t"]) + delta * 8.6

		var n: Node3D = p["node"] as Node3D
		var axis: String = String(p["axis"])
		if axis == "x":
			n.position = Vector3(coord, 0.0, float(p["fixed"]))
			var target_rot: float = -PI * 0.5 if dir > 0.0 else PI * 0.5
			n.rotation.y = lerp_angle(n.rotation.y, target_rot, clampf(delta * 8.0, 0.0, 1.0))
		else:
			n.position = Vector3(float(p["fixed"]), 0.0, coord)
			var target_rot: float = PI if dir > 0.0 else 0.0
			n.rotation.y = lerp_angle(n.rotation.y, target_rot, clampf(delta * 8.0, 0.0, 1.0))

		# Animación articulada de pasos, brazos y perrito
		var wt: float = float(p["walk_t"])
		var stride: float = 0.0 if is_paused else sin(wt)
		var bounce: float = 0.0 if is_paused else absf(sin(wt))

		var fl: Node3D = p["foot_l"] as Node3D
		var fr: Node3D = p["foot_r"] as Node3D
		var hl: Node3D = p["hand_l"] as Node3D
		var hr: Node3D = p["hand_r"] as Node3D
		var body: Node3D = p["body"] as Node3D
		var head: Node3D = p["head"] as Node3D
		var dog: Node3D = p["dog"] as Node3D

		if fl != null: fl.rotation.x = lerpf(fl.rotation.x, stride * 0.58, clampf(delta * 12.0, 0.0, 1.0))
		if fr != null: fr.rotation.x = lerpf(fr.rotation.x, -stride * 0.58, clampf(delta * 12.0, 0.0, 1.0))
		if hl != null: hl.rotation.x = lerpf(hl.rotation.x, -stride * 0.42, clampf(delta * 12.0, 0.0, 1.0))
		if hr != null: hr.rotation.x = lerpf(hr.rotation.x, stride * 0.42, clampf(delta * 12.0, 0.0, 1.0))
		if body != null:
			body.position.y = float(p["body_y"]) + bounce * 0.055
			body.rotation.z = stride * 0.06
		if head != null:
			head.rotation.y = sin(_time * 1.4 + float(p["fixed"])) * (0.28 if is_paused else 0.08)
		if dog != null:
			dog.position.y = float(p["dog_y"]) + absf(sin(wt * 1.6)) * (0.015 if is_paused else 0.08)
			dog.rotation.x = sin(wt * 1.6) * (0.04 if is_paused else 0.14)
