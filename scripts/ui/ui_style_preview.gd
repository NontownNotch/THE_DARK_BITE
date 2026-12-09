@tool
extends Control
## Standalone style-sheet preview. All signal data is generated locally.

const BOARD_SIZE := Vector2(1600, 900)
const SAMPLE_STEP := 1.0 / 30.0
const PEAKS := [
	Vector3(0.10, 0.41, 0.018), Vector3(0.18, 0.68, 0.010),
	Vector3(0.31, 0.29, 0.014), Vector3(0.43, 0.52, 0.027),
	Vector3(0.57, 0.44, 0.010), Vector3(0.62, 0.72, 0.019),
	Vector3(0.67, 0.23, 0.013), Vector3(0.79, 0.49, 0.022),
	Vector3(0.88, 0.34, 0.010), Vector3(0.95, 0.57, 0.016),
]

@export_range(0.25, 3.0, 0.05) var animation_speed := 1.0

@onready var _board: Control = $Board
@onready var _waveform := $Board/Surface/SignalWaveform
@onready var _alert := $Board/States/AlertBanner
@onready var _replay_button: Button = $Board/Replay
@onready var _crt_button: Button = $Board/CRT
@onready var _bars := [
	$Board/States/QuietBar, $Board/States/ActiveBar, $Board/States/DangerBar,
	$Board/States/UnknownBar,
]
@onready var _animated := [_waveform, $Board/Direction/DirectionScale, $Board/Direction/MarkerActive]

var _clock := 0.0
var _sample_wait := 0.0
var _replay_sequence: Tween
var _values := PackedFloat32Array()


func _ready() -> void:
	resized.connect(_fit_board)
	_fit_board()
	_write_trace()
	_crt_button.set_pressed_no_signal(_waveform.crt_enabled)
	_toggle_crt(_crt_button.button_pressed)
	if Engine.is_editor_hint():
		set_process(false)
		return
	_replay_button.pressed.connect(_replay)
	_crt_button.toggled.connect(_toggle_crt)


func _fit_board() -> void:
	var ratio := minf(size.x / BOARD_SIZE.x, size.y / BOARD_SIZE.y)
	_board.scale = Vector2.ONE * maxf(0.001, ratio)
	_board.position = (size - BOARD_SIZE * ratio) * 0.5


func _process(delta: float) -> void:
	_clock += delta * animation_speed
	_sample_wait += delta
	if _sample_wait >= SAMPLE_STEP:
		_sample_wait = fmod(_sample_wait, SAMPLE_STEP)
		_write_trace()


func _write_trace() -> void:
	_values.resize(_waveform.sample_count)
	for index in _values.size():
		var x := float(index) / float(_values.size() - 1)
		var travel := fposmod(x + _clock * 0.038, 1.0)
		var sum := 0.20 + sin(travel * TAU * 86.0 + _clock * 0.9) * 0.012
		sum += sin(travel * TAU * 17.0) * 0.016
		for peak: Vector3 in PEAKS:
			var distance := absf(travel - peak.x) / peak.z
			sum += peak.y * exp(-distance * distance)
		_values[index] = sum
	_waveform.set_samples(_values)


func _replay() -> void:
	if _replay_sequence:
		_replay_sequence.kill()
	_clock = 0.0
	_write_trace()
	for component in _animated + _bars:
		component.reveal = 0.0
		component.animate_reveal(true, animation_speed)
	_alert.pulse(animation_speed)
	_replay_sequence = create_tween().set_speed_scale(animation_speed)
	_replay_sequence.tween_interval(2.5)
	_replay_sequence.tween_callback(_set_sensed.bind(false))
	_replay_sequence.tween_interval(0.85)
	_replay_sequence.tween_callback(_set_sensed.bind(true))


func _set_sensed(appearing: bool) -> void:
	_waveform.animate_reveal(appearing, animation_speed)
	$Board/Direction/DirectionScale.animate_reveal(appearing, animation_speed)
	$Board/Direction/MarkerActive.animate_reveal(appearing, animation_speed)


func _toggle_crt(enabled: bool) -> void:
	_waveform.crt_enabled = enabled
	for bar in _bars:
		bar.crt_enabled = enabled
	_crt_button.text = "CRT 开启" if enabled else "CRT 关闭"
