extends Node3D
## Stages the bank approach and produces verified results for beats 3–5.

const Jaguar = preload("res://scripts/opening/opening_jaguar.gd")
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const Flow = preload("res://scripts/opening/opening_flow.gd")
const NEUTRAL := {"source": "opening_recoil", "side": 0, "turn": 0.0, "forward": 0.0}
const APPROACH_GATES := [&"jaguar_approached", &"jaguar_counter_hit"]

enum Response { CLOSED, AVAILABLE, MOTHER_ATTACKING }

@export var response_window_seconds := 2.0
@export_range(0.0, 10.0, 0.1) var quiet_before_jaguar_seconds := 2.0
@export_range(0.0, 5.0, 0.1) var jaguar_warning_lead_seconds := 3.0

@onready var jaguar := Jaguar.new()
@onready var _lookout: Marker3D = $"../Bay/Marks/JaguarBank"
@onready var _shore: Marker3D = $Launch
@onready var _water_entry: Marker3D = $"../Bay/Marks/ShoalApproach"
@onready var _shallows: Marker3D = $Shallows

var _opening
var _flow
var _mother
var _counter_ticket := Vector3i.ZERO
var _turn_yaw := NAN
var _threat_elapsed := 0.0
var _retry := false
var _approached := false
var _response := Response.CLOSED
var _response_seconds_left := 0.0
var _edge_id := 0
var _group_center: Vector3
var _retreat_target: Vector3
var _hit_origin: Vector3
var _retreat_m := 0.0


func bind(opening) -> void:
	_opening = opening
	_flow = opening.flow
	_mother = opening.mother
	add_child(jaguar)
	var home := _lookout.global_position
	home.y = _shore.global_position.y
	await jaguar.bind(opening, home, _shore.global_position, _water_entry.global_position)
	jaguar.senses.mother_confirmed.connect(_sight.bind(true))
	jaguar.senses.mother_lost.connect(_sight.bind(false))
	jaguar.attack.attack_resolved.connect(_counter_result)


func reset() -> void:
	_counter_ticket = Vector3i.ZERO
	_turn_yaw = NAN
	_threat_elapsed = 0.0
	_retry = false
	_approached = false
	_response = Response.CLOSED
	_response_seconds_left = 0.0
	jaguar.reset_encounter()


func stage_counter_preview(allow_approach: bool, in_water: bool) -> void:
	if in_water:
		jaguar.stage_at_launch()
	_stage_group_and_jaguar()
	if _flow.beat <= Flow.Beat.ESCORT:
		report_shoal_alarm()
	_retry = allow_approach


func stage_second_threat_preview() -> void:
	_reveal_shoal_threat()


func _reveal_shoal_threat() -> void:
	_stage_group_and_jaguar()
	report_shoal_alarm()
	_threat_elapsed = 0.0


func _advance_shoal_warning(delta: float) -> void:
	var alarm = _opening.downstream.guard.alarm
	if not jaguar.visible:
		if alarm.species != &"":
			_threat_elapsed = 0.0
			return
		_threat_elapsed += delta
		if _threat_elapsed >= quiet_before_jaguar_seconds or is_equal_approx(_threat_elapsed, quiet_before_jaguar_seconds):
			_reveal_shoal_threat()
		return
	if alarm.species != Alarm.JAGUAR or not alarm.has_source(jaguar):
		_threat_elapsed = 0.0
		return
	jaguar.inspect_bay(_group_center, delta)
	_threat_elapsed += delta
	if _threat_elapsed >= jaguar_warning_lead_seconds or is_equal_approx(_threat_elapsed, jaguar_warning_lead_seconds):
		_flow.report(_flow.ticket(), &"jaguar_warning_presented", &"jaguar/shoal_warning")


func _stage_group_and_jaguar() -> void:
	jaguar.show()
	jaguar.active_in_level = true
	_group_center = _opening.rescue.face_group_at(jaguar.global_position)
	jaguar.look_at(Vector3(_group_center.x, jaguar.global_position.y, _group_center.z))
	if _opening._bite_available:
		_opening.bite.register_target(jaguar, [jaguar.bite_area], "opening_jaguar", jaguar.spawn_generation)
	else:
		_opening._combat_targets.append(jaguar)


func report_shoal_alarm() -> void:
	var group: Array[MeshInstance3D] = _opening.rescue.regrouped_juveniles()
	for index in group.size():
		var juvenile := group[index]
		_opening.report_juvenile_danger(_flow.ticket(), StringName("shoal/jaguar/%d" % index),
			juvenile, jaguar, juvenile.global_position, true, "浅滩的幼体", 0.0, Alarm.JAGUAR, false)


func steer(intent: Dictionary, delta: float) -> Dictionary:
	var gate: StringName = _flow.expected()
	if gate == &"mother_recovered_in_shallows":
		return NEUTRAL
	if gate not in APPROACH_GATES and gate != &"turn_completed_facing_jaguar":
		return intent
	var result := intent.duplicate()
	result.dash_pressed = false
	result.splash_escape = false
	if gate == &"turn_completed_facing_jaguar":
		result.attack_pressed = false
		result.forward = minf(0.0, float(intent.forward))
		return result
	result.side = 0
	result.turn = 0.0
	if _response == Response.MOTHER_ATTACKING:
		result.attack_pressed = false
	var target_offset: Vector3 = jaguar.global_position - _mother.global_position
	var offset := target_offset.slide(Vector3.UP)
	var limit := _approach_speed_limit(target_offset, delta)
	if jaguar.entering_water():
		# Both animals can move this frame. Reserve the same gap at the water entry.
		limit = minf(limit, _approach_speed_limit(jaguar.launch - _mother.global_position, delta))
	if float(intent.forward) > 0.0 and not offset.is_zero_approx():
		var yaw_error := angle_difference(_mother.global_rotation.y, atan2(-offset.x, -offset.z))
		result.turn = 0.0 if intent.get("quick_turn_pressed", false) else clampf(-yaw_error, -1.0, 1.0)
		result.forward = minf(float(intent.forward) * maxf(0.0, cos(yaw_error)), limit)
		if gate == &"jaguar_counter_hit" and not _retry:
			result.forward = 0.0
	elif float(intent.forward) < 0.0 and _mother.global_basis.z.dot(offset) > 0.0:
		result.forward = maxf(float(intent.forward), -limit)
	return result


func _mother_attack_range() -> float:
	var radius: float = _opening.combat.attack_radius
	if _opening._bite_available:
		var settings = _opening.bite.settings
		radius = minf(radius, -settings.mouth_offset_m.z + settings.mouth_radius_m + jaguar.body_radius)
	return radius


func _approach_speed_limit(offset: Vector3, delta: float) -> float:
	var shared_range := minf(_mother_attack_range(), jaguar.reach_to_mother_root())
	var stop := sqrt(maxf(0.0, shared_range * shared_range - offset.y * offset.y))
	var step: float = _mother.continuous_speed_limit_mps() * delta
	var distance := offset.slide(Vector3.UP).length()
	return clampf((distance - stop + _mother.collision_margin) / maxf(step, _mother.collision_margin), 0.0, 1.0)


func _within_both_ranges() -> bool:
	return (_mother.global_position.distance_to(jaguar.global_position) <= _mother_attack_range()
		and jaguar.global_position.distance_to(jaguar.mother_contact_point(_mother)) <= jaguar.attack.attack_radius)


func advance(intent: Dictionary, previous: Transform3D, delta: float, mother_attack_started: bool) -> void:
	var gate: StringName = _flow.expected()
	if gate in APPROACH_GATES and _opening._bite_available and _opening.bite._driver.motion.active:
		# The action still advances and sweeps the mouth, but can't lunge past the approach stop.
		_opening.bite._driver.motion.contact_stopped = true
	match gate:
		&"jaguar_warning_presented":
			_advance_shoal_warning(delta)
		&"turn_completed_facing_jaguar":
			_track_turn(intent, previous)
		&"jaguar_approached", &"jaguar_counter_hit":
			_approach_or_counter(intent, previous.origin, delta, mother_attack_started)
		&"mother_recovered_in_shallows":
			_advance_recovery(delta)


func _track_turn(intent: Dictionary, previous: Transform3D) -> void:
	var planner = _mother._motor.avoidance
	var burst = planner._burst
	if is_nan(_turn_yaw) and intent.get("quick_turn_pressed", false):
		_turn_yaw = previous.basis.get_euler().y
	if is_nan(_turn_yaw) or burst.active == "turn":
		return
	var turned := absf(angle_difference(_turn_yaw, _mother.global_rotation.y))
	_turn_yaw = NAN
	if planner.motion_state == planner.Motion.QUICK_TURN and is_equal_approx(turned, PI) and _facing_jaguar():
		_flow.report(_flow.ticket(), &"turn_completed_facing_jaguar", &"jaguar/physical_turn_complete")
	elif planner.motion_state in [planner.Motion.BLOCKED, planner.Motion.QUICK_TURN]:
		_flow.report(_flow.ticket(), &"turn_completed_facing_jaguar", _next_id("turn_retry"), false)


func _approach_or_counter(intent: Dictionary, previous: Vector3, delta: float, mother_attack_started: bool) -> void:
	var offset := _offset()
	var displacement: Vector3 = (_mother.global_position - previous).slide(Vector3.UP)
	if float(intent.forward) < 0.0:
		_approached = false
	elif float(intent.forward) > 0.0 and displacement.dot(offset) > 0.0:
		_approached = true
	jaguar.watch(_mother, _group_center, delta, _opening.noise.current_time())
	if jaguar.attack.stage != jaguar.attack.Stage.READY:
		jaguar.advance_pounce(_mother, delta)
		return
	if _response != Response.CLOSED:
		_advance_response(delta, mother_attack_started)
		return
	if not jaguar.at_launch():
		jaguar.return_to_launch(_group_center, delta)
		return
	if float(intent.forward) <= 0.0 or not _approached or not _facing_jaguar() or not _within_both_ranges():
		return
	if not jaguar.ready_to_pounce(_mother) or not _in_shallows(jaguar.global_position):
		return
	if _flow.expected() == &"jaguar_approached":
		_flow.report(_flow.ticket(), &"jaguar_approached", &"jaguar/physical_approach")
	_counter_ticket = _flow.ticket()
	_retry = false
	_response = Response.AVAILABLE
	_response_seconds_left = maxf(0.0, response_window_seconds)
	_advance_response(0.0, mother_attack_started)


func is_preparing_attack() -> bool:
	return _response != Response.CLOSED and jaguar.ready_to_pounce(_mother)


func _advance_response(delta: float, mother_attack_started: bool) -> void:
	if _response == Response.AVAILABLE:
		if mother_attack_started and _response_seconds_left > 0.0:
			_response = Response.MOTHER_ATTACKING
			_opening.set_jaguar_discovery_subtitle(true)
			return
		_response_seconds_left = maxf(0.0, _response_seconds_left - delta)
		if _response_seconds_left > 0.0:
			return
	else:
		if not _opening.mother_attack_finished():
			return
		_opening.set_jaguar_discovery_subtitle(false)
	_response = Response.CLOSED
	if not jaguar.ready_to_pounce(_mother) or not jaguar.begin_pounce():
		_approached = false
		_retry = true


func _counter_result(result: Dictionary) -> void:
	if _counter_ticket != _flow.ticket():
		return
	var hit: bool = result.hits == 1
	if OS.is_debug_build():
		print("Opening counter ", result, " jaguar=", jaguar.global_position, " mother=", _mother.global_position,
			" sight=", jaguar.senses.reason, " blocked=", jaguar._pounce_blocked)
	_flow.report(_counter_ticket, &"jaguar_counter_hit", _next_id("counter"), hit)
	_retry = not hit
	if not hit:
		_approached = false
		_opening.gateway.require_fresh_opening_intent()
		return
	_hit_origin = _mother.global_position
	_retreat_m = _mother._body_shape.size.z
	var side: Vector3 = _mother.global_basis.x.slide(Vector3.UP).normalized()
	var into_water: Vector3 = _shallows.global_position - _hit_origin
	if side.dot(into_water) < 0.0:
		side = -side
	_retreat_target = _hit_origin + side * _retreat_m
	var eyes: Vector3 = jaguar.to_global(jaguar.senses.eye_offset)
	if not _in_shallows(_retreat_target) or _retreat_target.distance_to(eyes) > jaguar.senses.splash_range:
		_retreat_target = Vector3(_shallows.global_position.x, _hit_origin.y, _shallows.global_position.z)
	if _opening._bite_available:
		_opening.bite.show_jaguar_contact(jaguar.global_position)
	_opening.feedback.emit_event("attack_weak")


func _advance_recovery(delta: float) -> void:
	jaguar.watch(_mother, _group_center, delta, _opening.noise.current_time())
	if jaguar.attack.stage != jaguar.attack.Stage.READY:
		jaguar.advance_pounce(_mother, delta)
	var delta_to_water: Vector3 = (_retreat_target - _mother.global_position).slide(Vector3.UP)
	var speed := _retreat_m / jaguar.attack.recovery_seconds
	_mother._motor.advance_recoil(delta_to_water.limit_length(speed * delta), delta)
	var moved: float = (_mother.global_position - _hit_origin).slide(Vector3.UP).length()
	if jaguar.attack.stage == jaguar.attack.Stage.READY and moved > _mother.collision_margin and _in_shallows(_mother.global_position):
		_flow.report(_flow.ticket(), &"mother_recovered_in_shallows", &"jaguar/physical_recovery")


func _in_shallows(point: Vector3) -> bool:
	var sample: Dictionary = _opening.water.sample_at(point)
	var depth: float = sample.get("depth_m") if sample.get("bottom_known", false) else 0.0
	var reference: Dictionary = _opening.water.sample_at(_shallows.global_position)
	return reference.get("bottom_known", false) and depth > 0.0 and depth <= float(reference.depth_m) + _mother.collision_margin


func _sight(position: Vector3, confirmed: bool) -> void:
	_opening.events.report_jaguar_sight(_flow.ticket(), _next_id("vision"), jaguar, _mother, position, confirmed)


func _facing_jaguar() -> bool:
	return -_mother.global_basis.z.dot(_offset().normalized()) >= cos(deg_to_rad(_opening.combat.arc_degrees * 0.5))


func _offset() -> Vector3:
	var point: Vector3 = jaguar.global_position if jaguar.visible else jaguar.launch
	return (point - _mother.global_position).slide(Vector3.UP)


func _next_id(kind: String) -> StringName:
	_edge_id += 1
	return StringName("jaguar/%s/%d" % [kind, _edge_id])
