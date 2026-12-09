extends Node3D
## Marks the individual caller for the opening's close-up lessons.

var _events
var _water: Node3D
var _letter: Label
var _overlay: CanvasLayer
var _ring := TorusMesh.new()
var _markers: Dictionary[int, Dictionary] = {}


func bind(events: RefCounted, water: Node3D, letter: Label, overlay: CanvasLayer) -> void:
	_events = events
	_water = water
	_letter = letter
	_overlay = overlay
	_overlay.visibility_changed.connect(_update_letter)
	_update_letter()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#ff9d60")
	_ring.material = material
	_ring.inner_radius = 0.90
	_ring.outer_radius = 1.0
	_events.danger_changed.connect(_show_alarm)
	_events.scope_changed.connect(_change_scope)


func _show_alarm(event: Dictionary) -> void:
	if not event.mark_location:
		return
	var juvenile_id: int = event.juvenile.get_instance_id()
	if event.active:
		if not _markers.has(juvenile_id):
			_markers[juvenile_id] = {"marker": _make_marker(event), "threats": {}}
		_markers[juvenile_id].threats[event.pair] = true
		_update_letter()
		return
	if not _markers.has(juvenile_id):
		return
	var row: Dictionary = _markers[juvenile_id]
	row.threats.erase(event.pair)
	if row.threats.is_empty():
		_remove_marker(row.marker)
		_markers.erase(juvenile_id)
	_update_letter()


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


func _change_scope(keep_danger: bool) -> void:
	if keep_danger:
		return
	for row in _markers.values():
		_remove_marker(row.marker)
	_markers.clear()
	_update_letter()


func _update_letter() -> void:
	_letter.visible = _overlay.visible and not _markers.is_empty()


func _remove_marker(marker: Node3D) -> void:
	marker.hide()
	marker.queue_free()
