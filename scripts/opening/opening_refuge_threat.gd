extends Node
## Each approach to the refuge uses the opening jaguar's resolver for one juvenile strike.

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
var _pressure_id := 0
var _landed := false
var pouncing := false
var accepted_hits := 0


func bind(opening, jaguar) -> void:
	_opening = opening
	_jaguar = jaguar
	add_child(_contact)
	_contact.struck.connect(_on_struck)


func reset() -> void:
	restart_pressure()
	_pressure_id = 0
	accepted_hits = 0


func restart_pressure() -> void:
	clear_alarm()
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


func clear_alarm() -> void:
	if _target != null:
		_report_alarm(false)
		_target.get_node("JuvenileVisual").show_alarm(false)


func _begin_wait() -> void:
	var nearest := INF
	for juvenile: MeshInstance3D in _opening.rescue.regrouped_juveniles():
		var distance: float = juvenile.global_position.distance_squared_to(_jaguar.global_position)
		if juvenile.visible and distance < nearest:
			nearest = distance
			_target = juvenile
	if _target == null:
		return
	_pressure_id += 1
	_wait_remaining = maxf(0.0, _jaguar.routine.observe_seconds.x)
	_target.get_node("JuvenileVisual").show_alarm(true)
	_report_alarm(true)


func _on_struck() -> void:
	_landed = true
	accepted_hits += 1
	_target.get_node("JuvenileVisual").reset_display(true)


func _report_alarm(active: bool) -> void:
	var edge := "danger" if active else "clear"
	var event_id := StringName("refuge/jaguar_%s/%d" % [edge, _pressure_id])
	_opening.report_juvenile_danger(_opening.flow.ticket(), event_id, _target, _jaguar,
		_target.global_position, active, "湾里的幼体")
