extends Node3D
## Positional alarm cues. Audio and haptics subscribe independently of the flow.

var _events
var _feedback: Node
var _water: Node3D
var _letter: Label
var _calls := AudioStreamPlayer3D.new()
var _ring := TorusMesh.new()
var _markers: Dictionary[int, Dictionary] = {}
var _call_pair := ""
var _warning_pair := ""


func bind(events: RefCounted, feedback: Node, water: Node3D, letter: Label, call_stream: AudioStream) -> void:
	_events = events
	_feedback = feedback
	_water = water
	_letter = letter
	add_child(_calls)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#ff9d60")
	_ring.material = material
	_ring.inner_radius = 0.90
	_ring.outer_radius = 1.0
	_events.danger_changed.connect(_show_alarm)
	_events.danger_changed.connect(_update_haptics)
	_events.scope_changed.connect(_change_scope)
	set_call_audio(call_stream)


func set_call_audio(stream: AudioStream) -> void:
	if _events.danger_changed.is_connected(_update_audio):
		_events.danger_changed.disconnect(_update_audio)
	_calls.stop()
	_call_pair = ""
	_calls.stream = stream
	if stream != null:
		_events.danger_changed.connect(_update_audio)


func _show_alarm(event: Dictionary) -> void:
	var juvenile_id: int = event.juvenile.get_instance_id()
	if event.active:
		if not _markers.has(juvenile_id):
			_markers[juvenile_id] = {"marker": _make_marker(event), "threats": {}}
		_markers[juvenile_id].threats[event.pair] = true
		_letter.show()
		return
	if not _markers.has(juvenile_id):
		return
	var row: Dictionary = _markers[juvenile_id]
	row.threats.erase(event.pair)
	if row.threats.is_empty():
		_remove_marker(row.marker)
		_markers.erase(juvenile_id)
		_letter.visible = not _markers.is_empty()


func _make_marker(event: Dictionary) -> Node3D:
	var marker := Node3D.new()
	var ripple := MeshInstance3D.new()
	ripple.mesh = _ring
	ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.add_child(ripple)
	add_child(marker)
	marker.global_position = event.position
	ripple.global_position.y = _water.global_position.y + 0.02
	return marker


func _update_haptics(event: Dictionary) -> void:
	if event.active:
		if _feedback.emit_event("offspring_warning", 1.0, false):
			_warning_pair = event.pair
	elif _warning_pair == event.pair:
		_stop_warning()


func _update_audio(event: Dictionary) -> void:
	if event.active:
		_call_pair = event.pair
		_calls.global_position = event.position
		_calls.play()
	elif _call_pair == event.pair:
		_calls.stop()
		_call_pair = ""


func _change_scope(keep_danger: bool) -> void:
	if keep_danger:
		return
	for row in _markers.values():
		_remove_marker(row.marker)
	_markers.clear()
	_letter.hide()
	_calls.stop()
	_call_pair = ""
	_stop_warning()


func _remove_marker(marker: Node3D) -> void:
	marker.hide()
	marker.queue_free()


func _stop_warning() -> void:
	if _feedback.active_event == "offspring_warning":
		_feedback.stop(true)
	_warning_pair = ""
