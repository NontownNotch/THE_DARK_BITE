extends Node
## Each approach to the refuge uses the opening jaguar's resolver for one juvenile strike.

const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")

class JuvenileContact extends Node3D:
	signal struck
	var active_in_level := false

	func receive_attack(_data: Dictionary) -> bool:
		if not active_in_level:
			return false
		struck.emit()
		return true

var _opening
var _jaguar
var _target: MeshInstance3D
var _contact := JuvenileContact.new()
var _wait_remaining := 0.0
var _finished := false
var _alarm_id := 0
var _alarm_active := false
var _alarm_range_live := false
var _landed := false
var pouncing := false
var accepted_hits := 0


func bind(opening, jaguar) -> void:
	_opening = opening
	_jaguar = jaguar
	add_child(_contact)
	_contact.struck.connect(_on_struck)


func reset() -> void:
	clear_alarm()
	restart_pressure()
	_alarm_id = 0
	_alarm_range_live = false
	accepted_hits = 0


func restart_pressure() -> void:
	_target = null
	_wait_remaining = 0.0
	_finished = false
	pouncing = false
	_landed = false
	_contact.active_in_level = false


func advance(delta: float) -> bool:
	if _finished:
		return false
	if _target == null:
		_begin_wait()
	if _target == null:
		return false
	if _wait_remaining > 0.0:
		_wait_remaining = maxf(0.0, _wait_remaining - delta)
		_jaguar.inspect_bay(_target.global_position, delta)
		return true
	if not pouncing and _jaguar.attack.stage != _jaguar.attack.Stage.READY:
		_jaguar.inspect_bay(_target.global_position, delta)
		return true
	_contact.global_position = _target.global_position
	_contact.active_in_level = true
	_jaguar.advance_juvenile_attack(_contact, delta)
	var active: bool = _jaguar.attack.stage != _jaguar.attack.Stage.READY
	_finished = pouncing and not active
	pouncing = active
	_contact.active_in_level = active
	return not _finished


func interrupt() -> void:
	if not pouncing:
		return
	_jaguar.attack.advance(0.0, _jaguar, [], false)
	pouncing = false
	_contact.active_in_level = false
	_finished = _landed


func start_alarm() -> void:
	_set_alarm(true)


func clear_alarm() -> void:
	_set_alarm(false)


func update_alarm_range(withdrawing: bool) -> void:
	var group: Array[MeshInstance3D] = _opening.rescue.regrouped_juveniles()
	var center := Vector3.ZERO
	for juvenile in group:
		center += juvenile.global_position
	center /= group.size()
	var radius: float = _opening.downstream.guard.tegu_pack.danger_radius()
	var inside: bool = (_jaguar.global_position - center).slide(Vector3.UP).length() <= radius
	# Keep the opening warning during the initial approach. Once the leopard
	# enters the circle, or begins its retreat, the guard boundary takes over.
	_alarm_range_live = _alarm_range_live or inside or withdrawing
	if _alarm_range_live:
		_set_alarm(inside)


func _begin_wait() -> void:
	_target = _nearest_juvenile()
	if _target == null:
		return
	_wait_remaining = maxf(0.0, _jaguar.routine.observe_seconds.x)


func is_preparing_attack() -> bool:
	return _wait_remaining > 0.0 and not _finished and not _jaguar.senses.target_confirmed \
		and _jaguar.senses.visual_interference <= 0.0 and _jaguar.senses.reason != "visual_interference"


func _nearest_juvenile() -> MeshInstance3D:
	var caller: MeshInstance3D
	var nearest := INF
	for juvenile: MeshInstance3D in _opening.rescue.regrouped_juveniles():
		var distance: float = juvenile.global_position.distance_squared_to(_jaguar.global_position)
		if juvenile.visible and distance < nearest:
			nearest = distance
			caller = juvenile
	return caller


func _set_alarm(active: bool) -> void:
	if _alarm_active == active:
		return
	_alarm_active = active
	_alarm_id += 1
	var group: Array[MeshInstance3D] = _opening.rescue.regrouped_juveniles()
	for index in group.size():
		var juvenile := group[index]
		var event_id := StringName("refuge/jaguar/%d/%d" % [_alarm_id, index])
		_opening.report_juvenile_danger(_opening.flow.ticket(), event_id, juvenile, _jaguar,
			juvenile.global_position, active, "湾里的幼体群", 0.0, Alarm.JAGUAR, false)


func _on_struck() -> void:
	_landed = true
	accepted_hits += 1
	_target.get_node("JuvenileVisual").reset_display(_alarm_active)
