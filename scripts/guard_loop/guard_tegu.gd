extends "res://scripts/animal/tegu_ai_port.gd"

const Resolver = preload("res://scripts/level01/combat_resolver.gd")

@export_range(1.0, 89.0) var defended_half_angle_degrees := 60.0
@export var near_radius_m := 3.0
@export var contact_radius_m := 1.1
@export var attack_repeat_delay_seconds := 4.0
@export var bite_target_height_offset_m := -0.25
@export_range(1.0, 3.0) var sight_response_multiplier := 2.0
@export_range(1.0, 3.0) var escape_motion_response_multiplier := 1.5
@export_range(0.0, 0.99) var mother_speed_limit_ratio := 0.95
@export_range(1.0, 4.0) var evasion_motion_response_multiplier := 3.0

var pack
var group_id: int
var admitted := false
var _target: Node3D
var _attack: Resolver
var _attack_repeat_remaining := 0.0
var _previous_flank := "none"
var _has_evaded := false
var _refuge_departure := Vector3.INF
var _guard_origin := Vector3.ZERO
var _guard_forward := Vector3.ZERO
var _escape_goal := Vector3.INF
var _applied_motion_response := 1.0
var _bank_stall_s := 0.0
var _bank_release_goal := Vector3.INF
var _bank_release_sign := 0.0


func _ready() -> void:
	var guard = get_parent()
	_mother = guard.mother
	_routes = _mother.routes
	_zones = guard.map
	_initialize_body()
	perception.sight_gain *= sight_response_multiplier
	perception.near_gain *= sight_response_multiplier
	var speed_limit: float = _mother.continuous_speed_limit_mps() * clampf(mother_speed_limit_ratio, 0.0, 0.99)
	wander_speed = minf(wander_speed, speed_limit)
	approach_speed = minf(approach_speed, speed_limit)
	flee_speed = minf(flee_speed, speed_limit)
	install_body(Setup.MAIN_VISUAL_SCALE, 1.0, speed_limit, 0.0, pack.prepared_clips)
	if body != null:
		var attack_adapter = body.get_node("CombatAdapter")
		attack_adapter.use_distance_contacts(self, contact_radius_m, _strike_targets)
		_attack = attack_adapter.resolver
	else:
		_attack = Resolver.new()
		_attack.attack_radius = contact_radius_m
		add_child(_attack)
	active_in_level = false
	hide()


func prepare_entry(point: Vector3) -> void:
	spawn = point
	_navigation_height = point.y
	var toward: Vector3 = pack.center() - point
	if body != null:
		var yaw := atan2(-toward.x, -toward.z)
		body.spawn_pose = Transform3D(Basis(Vector3.UP, yaw), point)
	reset_actor()
	start_approach(true)
	_aim_at(pack.center())
	hide()


func step(delta: float) -> void:
	if not admitted:
		return
	if removal_reason == "killed" and body != null:
		advance_main(global_position, delta)
		return
	if not active_in_level:
		return
	_attack_repeat_remaining = maxf(0.0, _attack_repeat_remaining - delta)
	if behavior not in [Behavior.ATTACK_PREPARE, Behavior.ATTACK_NEST]:
		_target = pack.nearest_juvenile(global_position)
	var center: Vector3 = pack.center()
	if _target == null:
		return
	if (behavior == Behavior.FLEE and _approach_replan_remaining <= 0.0
			and (_plan_failed or (_at_exit and _nest_distance(center) <= nest_danger_radius))):
		_plan_escape(_escape_goal)
	var goal := center if behavior == Behavior.FLEE else _target.global_position
	var height := goal.y - global_position.y
	offspring_stop_radius = maxf(0.0, sqrt(maxf(0.0, contact_radius_m * contact_radius_m
		- height * height)) - 2.0 * waypoint_tolerance)
	var previous := behavior
	advance_main(goal, delta)
	_check_bank_stall(delta)
	if not active_in_level:
		return
	if body == null:
		if previous != Behavior.ATTACK_NEST and behavior == Behavior.ATTACK_NEST:
			if _attack.request_attack():
				_attack_repeat_remaining = maxf(0.0, attack_repeat_delay_seconds)
		_attack.advance(delta, self, _strike_targets(), behavior == Behavior.ATTACK_NEST)
	if behavior == Behavior.ATTACK_NEST and (_attack.stage == Resolver.Stage.READY or (body != null and not _lunging())):
		behavior = Behavior.APPROACH
		_approach_replan_remaining = 0.0


func advance(offspring: Vector3, delta: float) -> void:
	var reactions = pack.guard.bite_reactions
	if behavior == Behavior.HIT_REACT and reactions != null and reactions.has_guard_reaction(self):
		_pause = maxf(0.0, _pause - delta)
		return
	var previous := behavior
	super.advance(offspring, delta)
	if behavior not in [Behavior.REPOSITION, Behavior.APPROACH]:
		_refuge_departure = Vector3.INF
	elif (behavior == Behavior.APPROACH and _refuge_departure.is_finite()
			and _nest_distance(_refuge_departure) >= _body.radius):
		# Keep the turning response until the body has started along the new route.
		_refuge_departure = Vector3.INF
	_apply_escape_motion_response()
	if behavior == Behavior.ATTACK_PREPARE and previous != behavior:
		# Windup overlaps the interval between attacks.
		attack_prepare_remaining = maxf(attack_prepare_remaining, _attack_repeat_remaining)
		if body != null:
			body.motor.stop(body)
		else:
			_aim_at(offspring)
	if previous == Behavior.ATTACK_NEST and (behavior != previous or not _can_prepare_attack(offspring)):
		_cancel_lunge()
		if behavior == Behavior.ATTACK_NEST:
			_enter_reposition()


func _request_nest_lunge() -> bool:
	if super._request_nest_lunge():
		_attack_repeat_remaining = maxf(0.0, attack_repeat_delay_seconds)
		return true
	_enter_reposition()
	return false


func _strike_targets() -> Array:
	if body != null:
		sync_pose()
	if behavior != Behavior.ATTACK_NEST or not is_instance_valid(_target) or not _can_prepare_attack(_target.global_position):
		return []
	return [pack.guard.life.receiver_for(_target)]


func _lunging() -> bool:
	var action: StringName = body.get_node("AnimationDriver").clock.alias
	var profile := body.profile.attack_profile
	return action in [profile.action_id, profile.water_action_id]


func _cancel_lunge() -> void:
	if body != null and _lunging():
		body.get_node("AnimationDriver").cancel_motion(&"guard_target_lost")
	_attack.reset()


func receive_attack(hit_data: Dictionary) -> bool:
	var source: Node3D = pack.guard.bite.actor if pack.guard._bite_available else _mother
	if (not admitted or not pack.guard.can_spawn()
			or not pack.guard.combat.is_committing_contact(self, source, hit_data)):
		return false
	if not super.receive_attack(hit_data):
		return false
	_cancel_lunge()
	return true


func withdraw() -> void:
	if behavior in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED, Behavior.DEAD]:
		return
	_cancel_lunge()
	super._abandon_target("pack_first_kill")


func _remove_actor(reason: String) -> void:
	super._remove_actor(reason)
	if reason == "killed" and body != null:
		pack.confirm_death(self)


func _abandon_target(_reason: String) -> void:
	# Individual pressure can change the route. Only a confirmed pack kill can order withdrawal.
	pass


func _reacts_to_suspicion() -> bool:
	return false


func reset_actor() -> void:
	super.reset_actor()
	_attack_repeat_remaining = 0.0
	_has_evaded = false
	_refuge_departure = Vector3.INF
	_bank_stall_s = 0.0
	_bank_release_goal = Vector3.INF


func _assess_risk(_delta: float) -> void:
	risk_level = Risk.LOW
	if not perception.visible_now or not perception.target_confirmed:
		return
	_guard_origin = perception.last_seen_position
	_guard_forward = -_mother.global_basis.z
	var reapproaching := _has_evaded and behavior in [Behavior.REPOSITION, Behavior.APPROACH,
		Behavior.ATTACK_PREPARE, Behavior.ATTACK_NEST]
	var mother_followed := (behavior == Behavior.EVADE
		and (_guard_origin - _evade_threat_position).slide(Vector3.UP).length() >= evade_threat_move_distance)
	# Fresh evidence that the mother moved during this retreat can invalidate the refuge.
	# A view of her old position alone should not keep the animal retreating indefinitely.
	var distance_limit: float = INF if reapproaching or mother_followed else effective_block_distance
	risk_level = Risk.HIGH if _inside_defended_sector(global_position, distance_limit) else Risk.LOW


func _inside_defended_sector(point: Vector3, distance_limit: float) -> bool:
	var offset := point - _guard_origin
	offset.y = 0.0
	var forward := Vector3(_guard_forward.x, 0.0, _guard_forward.z)
	return offset.length() <= distance_limit and (offset.is_zero_approx()
		or forward.normalized().dot(offset.normalized()) >= cos(deg_to_rad(defended_half_angle_degrees)))


func _is_attack_position_guarded() -> bool:
	return risk_level == Risk.HIGH


func _should_retry_evasion() -> bool:
	return risk_level == Risk.HIGH


func _can_prepare_attack(offspring: Vector3) -> bool:
	return (global_position.distance_to(offspring) <= contact_radius_m
		and pack.allows_warning_entry() and super._can_prepare_attack(offspring))


func _begin_evade() -> void:
	if behavior != Behavior.EVADE:
		_previous_flank = nest_route
		if _previous_flank == "none":
			_previous_flank = "local_%d" % pack.direction_index(global_position - pack.center())
	patrol_points = pack.refuge_points(self, evade_distance)
	super._begin_evade()
	if _plan_failed and effective_block_distance < evade_distance:
		patrol_points = pack.refuge_points(self, effective_block_distance)
		super._begin_evade()
	_path = _merge_straight_escape_legs(_path)


func _select_approach(offspring: Vector3) -> bool:
	_approach_replan_remaining = approach_replan_seconds
	_approach_goal = offspring
	var guarded := Callable()
	if perception.time_since_seen <= risk_memory_seconds:
		guarded = func(point: Vector3) -> bool: return _inside_defended_sector(point, effective_block_distance)
	var outer_approach := _is_initial_outer_approach()
	if outer_approach:
		_routes.begin_cylinder_batch(_body)
	var result: Dictionary = approach_planner.choose_local(self, offspring, pack.flank_directions, guarded, _previous_flank)
	if outer_approach:
		_routes.end_cylinder_batch()
	route_reason = result.reason
	_path = result.points
	_index = 0
	_plan_failed = not result.ok
	if result.ok:
		nest_route = result.route
		approach_route = nest_route
	return result.ok


func _needs_approach_plan(offspring: Vector3) -> bool:
	var needs_plan := _path.is_empty() or _plan_failed or offspring.distance_to(_approach_goal) > waypoint_tolerance
	# While another member plans, keep walking the existing route with normal collision checks.
	return needs_plan and (not _is_initial_outer_approach() or pack.claim_approach_plan())


func _is_initial_outer_approach() -> bool:
	return (behavior == Behavior.APPROACH and not _has_evaded
		and _nest_distance(pack.center()) > nest_danger_radius and not pack.guard.alarm.has_source(self))


func _enter_reposition() -> void:
	if behavior == Behavior.EVADE:
		_has_evaded = true
		_refuge_departure = global_position
	super._enter_reposition()
	# The inherited attempt cap is for the lone Main actor's permanent abandonment.
	attempt_count = 0


func _walk(speed: float, delta: float) -> bool:
	_apply_escape_motion_response()
	if _bank_release_goal.is_finite() and behavior in [Behavior.APPROACH, Behavior.EVADE]:
		var remaining := (_bank_release_goal - body.global_position).dot(-body.global_basis.z) * _bank_release_sign
		var maximum: float = body.motor.settings.speed_mps
		if remaining <= waypoint_tolerance or maximum <= 0.0:
			_replan_after_bank_release()
		else:
			# Move along the current body axis until there is room to turn.
			intent.forward = _bank_release_sign * minf(wander_speed, remaining / delta) / maximum
			_walk_requested = true
		return false
	if behavior == Behavior.APPROACH and _target != null and _nest_distance(_target.global_position) <= near_radius_m:
		speed = minf(speed, wander_speed)
	var reached := super._walk(speed, delta)
	if behavior == Behavior.FLEE and route_reason.begins_with("path_unreachable"):
		_plan_failed = true
	return reached


func _check_bank_stall(delta: float) -> void:
	if (body == null or body.state.locomotion != &"SurfaceSwim"
			or behavior not in [Behavior.APPROACH, Behavior.EVADE]):
		_bank_release_goal = Vector3.INF
		_bank_stall_s = 0.0
		return
	var motor = body.motor
	if (not _walk_requested or not is_zero_approx(motor.distance_m)
			or not is_zero_approx(motor.angular_velocity_radps)):
		_bank_stall_s = 0.0
		return
	_bank_stall_s += delta
	var retry_seconds := evade_replan_seconds if behavior == Behavior.EVADE else approach_replan_seconds
	if _bank_stall_s < retry_seconds:
		return
	_bank_stall_s = 0.0
	if _bank_release_goal.is_finite() or not _start_bank_release():
		_replan_after_bank_release()


func _start_bank_release() -> bool:
	if _index >= _path.size():
		return false
	var heading := -body.global_basis.z
	var toward := _path[_index] - global_position
	var first := -1.0 if heading.dot(toward) < 0.0 else 1.0
	var pose := body.global_transform
	var avoidance = body.motor.avoidance
	for side in [first, -first]:
		var motion: Vector3 = heading * _body.radius * side
		var next := pose
		next.origin += motion
		# A move that leaves contact can sweep clear even while a turn at the start is blocked.
		if _allows_pose(pose, next) and avoidance._probe(pose, motion).clear and avoidance._probe(next, Vector3.ZERO).clear:
			_bank_release_goal = next.origin
			_bank_release_sign = side
			return true
	return false


func _replan_after_bank_release() -> void:
	_bank_release_goal = Vector3.INF
	_path.clear()
	_plan_failed = true
	_evade_replan_remaining = 0.0
	_approach_replan_remaining = 0.0


func _apply_escape_motion_response() -> void:
	var response := 1.0
	if behavior == Behavior.EVADE or (behavior == Behavior.APPROACH and _refuge_departure.is_finite()):
		response = maxf(1.0, evasion_motion_response_multiplier)
	elif behavior == Behavior.FLEE:
		response = maxf(1.0, escape_motion_response_multiplier)
	if response == _applied_motion_response:
		return
	var change := response / _applied_motion_response
	_applied_motion_response = response
	movement_turn_degrees_per_second *= change
	if body == null:
		return
	var motor = body.motor
	motor.settings.acceleration_mps2 *= change
	motor.settings.turn_speed_radps *= change
	motor.settings.turn_accel_radps2 *= change
	motor.avoidance.turn_speed *= change
	motor.avoidance.steering_response *= change
	motor.avoidance.steering_brake *= change
	body.profile.acceleration_mps2 *= change
	body.profile.braking_mps2 *= change


func _route_forward_scale(angle: float) -> float:
	var aligned := super._route_forward_scale(angle)
	if behavior != Behavior.EVADE or aligned > 0.0:
		return aligned
	var away := (global_position - _evade_threat_position).slide(Vector3.UP).normalized()
	var forward := -body.global_basis.z
	return maxf(0.0, minf(cos(angle), forward.dot(away)))


func _permits_step(next: Vector3) -> bool:
	return pack.step_clear(self, next)


func _allows_pose(previous: Transform3D, next: Transform3D) -> bool:
	if not _permits_step(next.origin):
		return false
	if (behavior != Behavior.APPROACH or perception.time_since_seen > risk_memory_seconds
			or _inside_defended_sector(previous.origin, effective_block_distance)):
		return true
	return (not _inside_defended_sector(previous.origin.lerp(next.origin, 0.5), effective_block_distance)
		and not _inside_defended_sector(next.origin, effective_block_distance))


func _route_to(from: Vector3, to: Vector3, allowed := Callable()) -> Dictionary:
	return _routes.request_path_with_shape(from, to, _body, allowed)


func _plan_escape(last := Vector3.INF) -> void:
	if not pack.claim_exit_plan():
		_plan_failed = true
		_approach_replan_remaining = 0.0
		return
	_approach_replan_remaining = approach_replan_seconds
	_at_exit = false
	_path.clear()
	_index = 0
	var exits: PackedVector3Array = pack.exit_points(self)
	var route := _find_exit(global_position, exits, last)
	if not route.ok:
		# A reachable refuge can sit outside the authored route's attachment radius.
		# Reconnect through the already validated spawn area before seeking an exit.
		var backtrack := _route_to(global_position, spawn)
		if backtrack.ok:
			var onward := _find_exit(spawn, exits, last)
			if onward.ok:
				onward.points = backtrack.points + onward.points
				route = onward
	_path = _merge_straight_escape_legs(route.points)
	_plan_failed = not route.ok
	route_reason = route.reason
	_escape_goal = _path[-1] if not _path.is_empty() else Vector3.INF


func _merge_straight_escape_legs(points: PackedVector3Array) -> PackedVector3Array:
	var legs := PackedVector3Array()
	for point in points:
		if not legs.is_empty() and point.is_equal_approx(legs[-1]):
			continue
		if legs.size() >= 2:
			var previous := (legs[-1] - legs[-2]).normalized()
			var next := (point - legs[-1]).normalized()
			# Each original segment was swept; retain any change of direction.
			if previous.is_equal_approx(next):
				legs[-1] = point
				continue
		legs.append(point)
	return legs


func _find_exit(from: Vector3, exits: PackedVector3Array, last: Vector3) -> Dictionary:
	for exit in exits:
		if exit.distance_squared_to(last) <= waypoint_tolerance * waypoint_tolerance:
			continue
		var route := _route_to(from, exit)
		if route.ok:
			return route
	return {"ok": false, "points": PackedVector3Array(), "reason": "path_unreachable: no guarded exit"}


func _aim_at(point: Vector3) -> void:
	var offset := point - global_position
	if not Vector2(offset.x, offset.z).is_zero_approx():
		global_rotation.y = atan2(-offset.x, -offset.z)
