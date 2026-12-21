extends Node3D
## Escena principal: conecta jugador, HUD, efectos de sonido y sacudida de cámara.

const SFX_STREAMS: Dictionary = {
	"bell": preload("res://assets/audio/bell.wav"),
	"cooked": preload("res://assets/audio/cooked.wav"),
	"alert": preload("res://assets/audio/alert.wav"),
	"error": preload("res://assets/audio/error.wav"),
	"pickup": preload("res://assets/audio/pickup.wav"),
	"trash": preload("res://assets/audio/trash.wav"),
	"shift_end": preload("res://assets/audio/shift_end.wav"),
}

var _camera_base_pos: Vector3 = Vector3.ZERO
var _shake_intensity: float = 0.0
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0

@onready var camera: Camera3D = $Camera3D
@onready var player: Player = $Player
@onready var hud: HUD = $HUD


func _ready() -> void:
	_camera_base_pos = camera.position

	# Pool simple de AudioStreamPlayer para permitir sonidos superpuestos
	for i: int in range(8):
		var asp: AudioStreamPlayer = AudioStreamPlayer.new()
		asp.volume_db = -3.0
		add_child(asp)
		_sfx_players.append(asp)

	player.held_item_changed.connect(hud.set_held_item)
	GameManager.sfx_requested.connect(_on_sfx_requested)
	GameManager.food_burnt.connect(_on_food_burnt)
	GameManager.order_expired.connect(_on_order_expired)
	GameManager.delivery_failed.connect(_on_delivery_failed)

	GameManager.start_shift()


func _process(delta: float) -> void:
	if _shake_intensity > 0.001:
		camera.position = _camera_base_pos + Vector3(
			randf_range(-_shake_intensity, _shake_intensity),
			randf_range(-_shake_intensity, _shake_intensity),
			0.0
		)
		_shake_intensity = maxf(0.0, _shake_intensity - delta * 1.1)
	else:
		camera.position = _camera_base_pos


func _on_sfx_requested(sfx_name: String) -> void:
	if not SFX_STREAMS.has(sfx_name):
		return
	var asp: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	asp.stream = SFX_STREAMS[sfx_name] as AudioStream
	asp.pitch_scale = randf_range(0.95, 1.05) if sfx_name == "pickup" else 1.0
	asp.play()


func _on_food_burnt(_world_pos: Vector3) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.24)


func _on_order_expired(_order: Dictionary) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.16)


func _on_delivery_failed(_reason: String) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.14)
