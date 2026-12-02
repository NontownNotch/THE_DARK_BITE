extends AudioStreamPlayer
## Localize guard sounds relative to the mother's current heading.

signal sample_changed(source: StringName, sample: Dictionary)

const REUNION_CALLS: Array[AudioStreamWAV] = [
	preload("res://assets/audio/guard/brv_79_sm_audios2.wav"),
	preload("res://assets/audio/guard/brv_79_sm_audios6.wav"),
	preload("res://assets/audio/guard/brv_79_sm_audios7.wav"),
]

@export var half_distance_m := 30.0
@export var cutoff_hz := Vector2(350.0, 12000.0)
@export var preview_seconds := 2.0
@export var reunion_call_gap_seconds := Vector2(1.0, 2.5)

var listener: Node3D
var source: StringName
var sample: Dictionary = {}
var _point := Vector3.ZERO
var _gain := 1.0
var _remaining := 0.0
var _loop_clip: AudioStreamWAV
var _focused := true
var _bus_name: StringName
var _panner := AudioEffectPanner.new()
var _filter := AudioEffectLowPassFilter.new()
var _reunion_rng := RandomNumberGenerator.new()
var _reunion_playlist: Array[AudioStreamWAV] = []
var _reunion_wait := 0.0


func _ready() -> void:
	set_process(false)
	finished.connect(clear_cue)


func locate(point: Vector3) -> Dictionary:
	if not is_instance_valid(listener) or not listener.is_inside_tree() or not point.is_finite():
		return {}
	var offset := (point - listener.global_position).slide(Vector3.UP)
	var distance := offset.length()
	var forward := (-listener.global_basis.z).slide(Vector3.UP).normalized()
	var direction := offset.normalized()
	var side := clampf(forward.cross(Vector3.UP).dot(direction), -1.0, 1.0)
	var rear := clampf(-forward.dot(direction), 0.0, 1.0)
	var proximity := 1.0 / (1.0 + distance / maxf(half_distance_m, 0.001))
	var clarity := proximity / (1.0 + rear)
	var pan := side * lerpf(0.5, 1.0, clarity)
	var low := clampf(cutoff_hz.x, 20.0, 20500.0)
	var high := clampf(cutoff_hz.y, low, 20500.0)
	return {"distance_m": distance, "pan": pan, "gain": proximity, "blur": 1.0 - clarity,
		"cutoff_hz": low * pow(high / low, clarity),
		"haptic_left": proximity * sqrt((1.0 - pan) * 0.5),
		"haptic_right": proximity * sqrt((1.0 + pan) * 0.5)}


func follow_loop(id: StringName, point: Vector3, clip: AudioStreamWAV, gain: float) -> void:
	if clip == null or clip.get_length() <= 0.0:
		if source == id:
			clear_cue()
		return
	if source == id and _loop_clip == clip and playing:
		_point = point
		return
	present(id, point, clip, gain, true)


func update_reunion_calls(delta: float, point: Vector3, gain: float) -> void:
	if not _focused or not can_process():
		return
	if source == &"juvenile_reunion" and playing:
		_point = point
		return
	_reunion_wait -= delta
	if _reunion_wait > 0.0:
		return
	if _reunion_playlist.is_empty():
		_reunion_playlist.assign(REUNION_CALLS)
	var index := _reunion_rng.randi_range(0, _reunion_playlist.size() - 1)
	present(&"juvenile_reunion", point, _reunion_playlist.pop_at(index), gain)
	if source == &"juvenile_reunion" and playing:
		# Let the audio playback finish short recordings at their actual end.
		_remaining = INF
	var gap := reunion_call_gap_seconds
	_reunion_wait = _reunion_rng.randf_range(maxf(0.0, minf(gap.x, gap.y)), maxf(0.0, maxf(gap.x, gap.y)))


func stop_reunion_calls() -> void:
	if source == &"juvenile_reunion":
		clear_cue()
	_reunion_wait = 0.0
	_reunion_playlist.clear()


func present(id: StringName, point: Vector3, clip: AudioStream = null, gain := 1.0,
		loop := false, gain_scale := 1.0) -> void:
	if not _focused or not can_process() or id == &"" or not is_finite(gain) or not is_finite(gain_scale):
		return
	var initial := locate(point)
	if initial.is_empty():
		return
	stop()
	source = id
	_point = point
	_gain = clampf(gain, 0.0, 1.0) * maxf(0.0, gain_scale)
	_loop_clip = (clip as AudioStreamWAV) if loop else null
	stream = clip
	_remaining = maxf(preview_seconds, 0.0)
	if clip != null:
		_remaining = clip.get_length() if clip.get_length() > 0.0 else INF
		if _loop_clip != null:
			var looping := _loop_clip.duplicate() as AudioStreamWAV
			looping.loop_begin = 0
			looping.loop_end = roundi(_remaining * looping.mix_rate)
			looping.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream = looping
			_remaining = INF
		_prepare_bus()
	_apply_sample(initial)
	if clip != null:
		play()
	set_process(true)


func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0.0 or not is_instance_valid(listener):
		clear_cue()
		return
	var current := locate(_point)
	if current.is_empty():
		clear_cue()
	elif current != sample:
		_apply_sample(current)


func _apply_sample(current: Dictionary) -> void:
	sample = current
	if stream != null:
		volume_linear = _gain * float(sample.gain)
		_panner.pan = sample.pan
		_filter.cutoff_hz = sample.cutoff_hz
	sample_changed.emit(source, sample.duplicate())


func _prepare_bus() -> void:
	if _bus_name != &"":
		return
	_bus_name = StringName("GuardSpatial_%s" % get_instance_id())
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, _bus_name)
	AudioServer.add_bus_effect(index, _filter)
	AudioServer.add_bus_effect(index, _panner)
	bus = _bus_name


func clear_cue() -> void:
	stop()
	set_process(false)
	_loop_clip = null
	if source != &"":
		source = &""
		sample = {}
		sample_changed.emit(source, {})


func preview_text() -> String:
	if sample.is_empty():
		return ""
	var label := "巡逻豹"
	match source:
		&"juvenile_alarm": label = "幼体警报"
		&"juvenile_reunion": label = "团聚叫声"
		&"jaguar_twig": label = "美洲豹动静"
	return "%s %.1f 米 · 声像 %+.2f · 触觉预览 左 %.2f / 右 %.2f · 模糊 %.0f%%" % [
		label, sample.distance_m, sample.pan, sample.haptic_left, sample.haptic_right, 100.0 * sample.blur]


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			_focused = false
		clear_cue()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true


func _exit_tree() -> void:
	clear_cue()
	var index := AudioServer.get_bus_index(_bus_name) if _bus_name != &"" else -1
	if index > 0:
		AudioServer.remove_bus(index)
	_bus_name = &""
