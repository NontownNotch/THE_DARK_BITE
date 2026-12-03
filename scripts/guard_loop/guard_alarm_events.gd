extends RefCounted
## Scoped reports for round-authored encounters. Live guard alarm arbitration remains frame-based.

signal danger_changed(event: Dictionary)
signal jaguar_sight_changed(event: Dictionary)
signal scope_changed(keep_danger: bool)

var _scope := Vector2i.ZERO
var _seen: Dictionary[StringName, bool] = {}
var _danger: Dictionary[String, Dictionary] = {}
var _sight: Dictionary[String, bool] = {}


func set_scope(ticket: Vector3i, keep_danger: bool) -> void:
	var next := Vector2i(ticket.x, ticket.y)
	if next == _scope:
		return
	if next.x != _scope.x:
		_seen.clear()
		_sight.clear()
		keep_danger = false
	if not keep_danger:
		_danger.clear()
	_scope = next
	scope_changed.emit(keep_danger)


func report_danger(ticket: Vector3i, event_id: StringName, juvenile: Node3D, threat: Node3D,
		position: Vector3, active: bool, juvenile_label: String, kind: StringName, mark_location: bool) -> bool:
	if juvenile_label.strip_edges().is_empty() or not _valid(ticket, event_id, juvenile, threat, position):
		return false
	var pair := _pair(juvenile, threat)
	if _danger.has(pair) == active:
		return false
	var event := {"ticket": ticket, "id": event_id, "juvenile": juvenile, "threat": threat,
		"position": position, "active": active, "label": juvenile_label, "pair": pair,
		"kind": kind, "mark_location": mark_location}
	event.make_read_only()
	if active:
		_danger[pair] = event
	else:
		_danger.erase(pair)
	danger_changed.emit(event)
	return true


func active_dangers() -> Array[Dictionary]:
	return _danger.values()


func report_jaguar_sight(ticket: Vector3i, event_id: StringName, jaguar: Node3D, target: Node3D,
		position: Vector3, confirmed: bool) -> bool:
	if not _valid(ticket, event_id, jaguar, target, position):
		return false
	var pair := _pair(jaguar, target)
	if _sight.get(pair, false) == confirmed:
		return false
	var kind := &"jaguar_lost_sight"
	if confirmed:
		kind = &"jaguar_reconfirmed" if _sight.has(pair) else &"jaguar_discovered"
	_sight[pair] = confirmed
	var event := {"ticket": ticket, "id": event_id, "kind": kind, "jaguar": jaguar,
		"target": target, "position": position}
	event.make_read_only()
	jaguar_sight_changed.emit(event)
	return true


func _valid(ticket: Vector3i, event_id: StringName, a: Node3D, b: Node3D, position: Vector3) -> bool:
	if _scope.x == 0 or Vector2i(ticket.x, ticket.y) != _scope or event_id == &"" \
			or _seen.has(event_id) or not is_instance_valid(a) or not is_instance_valid(b) \
			or a.is_queued_for_deletion() or b.is_queued_for_deletion() or a == b or not position.is_finite():
		return false
	_seen[event_id] = true
	return true


func _pair(a: Node3D, b: Node3D) -> String:
	return "%d/%d" % [a.get_instance_id(), b.get_instance_id()]
