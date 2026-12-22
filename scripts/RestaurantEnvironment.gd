extends Node3D
## Da vida al salón comedor: clientes sentados conversando, comiendo y celebrando cuando entregas un pedido.

var _time: float = 0.0
var _cheer_timer: float = 0.0
var _customers: Array[Node3D] = []
var _customer_base_y: Array[float] = []

@onready var customers_root: Node3D = $Customers


func _ready() -> void:
	for child: Node in customers_root.get_children():
		if child is Node3D:
			var c: Node3D = child as Node3D
			_customers.append(c)
			_customer_base_y.append(c.position.y)

	GameManager.order_completed.connect(_on_order_completed)


func _process(delta: float) -> void:
	_time += delta
	if _cheer_timer > 0.0:
		_cheer_timer = maxf(0.0, _cheer_timer - delta)

	var cheering: bool = _cheer_timer > 0.0
	for i: int in range(_customers.size()):
		var c: Node3D = _customers[i]
		var phase: float = _time * (11.0 if cheering else 2.2) + float(i) * 1.35
		if cheering:
			c.position.y = _customer_base_y[i] + absf(sin(phase)) * 0.16
			c.rotation.z = sin(phase) * 0.10
		else:
			c.position.y = _customer_base_y[i] + sin(phase) * 0.018
			c.rotation.z = lerpf(c.rotation.z, sin(phase * 0.7) * 0.04, clampf(delta * 6.0, 0.0, 1.0))


func _on_order_completed(_order: Dictionary, _points: int) -> void:
	_cheer_timer = 1.15
