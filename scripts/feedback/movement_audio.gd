extends AudioStreamPlayer
## Looped movement audio, with fade and a retained cursor across idle periods.

@export var response_seconds := 0.15

var _weight := 0.0
var _target := 0.0
var _base_gain := 0.0
var _resume_at := 0.0
var _output_latency := 0.0
var _previous_mix_position := 0.0
var _looped := false


func _ready() -> void:
	set_process(false)


func use_recording(recording: AudioStreamWAV) -> void:
	var loop := recording.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	stream = loop


func update_motion(weight: float, base_gain: float) -> void:
	_base_gain = base_gain
	_target = weight if base_gain > 0.0 else 0.0
	if _target > 0.0 and not playing:
		_output_latency = AudioServer.get_output_latency()
		_previous_mix_position = 0.0
		_looped = false
		volume_linear = 0.0
		play(_resume_at)
		set_process(true)


func audible_frame() -> int:
	if not playing:
		return -1
	var loop := stream as AudioStreamWAV
	var position := get_playback_position()
	_looped = _looped or position < _previous_mix_position
	_previous_mix_position = position
	var heard := position + AudioServer.get_time_since_last_mix() - _output_latency
	if not _looped:
		heard = maxf(_resume_at, heard)
	return posmod(roundi(heard * loop.mix_rate), loop.loop_end)


func _process(delta: float) -> void:
	_weight = move_toward(_weight, _target, delta / response_seconds) if response_seconds > 0.0 else _target
	volume_linear = _weight * _base_gain
	if _weight == 0.0 and _target == 0.0:
		_resume_at = get_playback_position()
		stop()
		set_process(false)


func stop_motion() -> void:
	stop()
	set_process(false)
	_weight = 0.0
	_target = 0.0
	_resume_at = 0.0
