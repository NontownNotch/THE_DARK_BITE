extends "res://scripts/feedback/spatial_hearing.gd"
## One intermittent voice, attached to the live jaguar chosen for each call.

const CALLS: Array[AudioStreamWAV] = [
	preload("res://assets/audio/guard/jaguar_snap_growl_01.wav"),
	preload("res://assets/audio/guard/jaguar_snap_growl_02.wav"),
	preload("res://assets/audio/guard/jaguar_growl_hiss_01.wav"),
]
const PREPARE_CALL := preload("res://assets/audio/guard/jaguar_growl_hiss_prepare.wav")

@export var call_gap_seconds := Vector2(10.0, 14.0)
@export var call_gain_scale := 2.0
@export var preparation_trim_db := 4.9

var preparation_committed := false

var _rng := RandomNumberGenerator.new()
var _playlist: Array[AudioStreamWAV] = []
var _emitter: Node3D
var _preparing: Node3D
var _wait := -1.0


func preparation_emitter() -> Node3D:
	return _emitter if source == &"jaguar_prepare" and playing and is_instance_valid(_emitter) else null


func update_calls(delta: float, actors: Array[Node3D], gain: float, preparing: Node3D = null,
		finish_preparation := false) -> void:
	if actors.is_empty() or not _focused or not can_process():
		stop_calls()
		return
	if is_instance_valid(preparing) and preparing in actors:
		if _preparing != preparing:
			_preparing = preparing
			_emitter = preparing
			_wait = -1.0
			preparation_committed = false
			present(&"jaguar_prepare", preparing.global_position, PREPARE_CALL, gain, false,
				call_gain_scale * db_to_linear(preparation_trim_db))
			if playing:
				_remaining = INF
		elif playing:
			_point = preparing.global_position
		return
	_preparing = null
	if source == &"jaguar_prepare":
		if finish_preparation and playing:
			preparation_committed = true
			_point = _emitter.global_position
			return
		clear_cue()
	preparation_committed = false
	if playing:
		if is_instance_valid(_emitter) and _emitter in actors:
			_point = _emitter.global_position
			return
		clear_cue()
	if _wait < 0.0:
		var gap := call_gap_seconds
		_wait = _rng.randf_range(maxf(0.0, minf(gap.x, gap.y)), maxf(0.0, maxf(gap.x, gap.y)))
	_wait -= delta
	if _wait > 0.0:
		return
	if _playlist.is_empty():
		_playlist.assign(CALLS)
	var index := _rng.randi_range(0, _playlist.size() - 1)
	_emitter = actors[_rng.randi_range(0, actors.size() - 1)]
	present(&"jaguar_call", _emitter.global_position, _playlist.pop_at(index), gain, false, call_gain_scale)
	if playing:
		_remaining = INF
	_wait = -1.0


func stop_calls() -> void:
	if source != &"":
		clear_cue()
	_emitter = null
	_preparing = null
	preparation_committed = false
	_wait = -1.0
	_playlist.clear()
