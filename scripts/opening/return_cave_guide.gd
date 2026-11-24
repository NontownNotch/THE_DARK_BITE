extends Path3D
## Turns a forward request into local steering along the opening's return route.

@export var capture_distance_m := 1.2
@export var lookahead_m := 0.85
@export var steering_gain := 2.5
@export_range(0.0, 1.0) var forward_limit := 0.30

var active := false
var _bypass_curve: Curve3D


func start_bypass(from: Vector3, bypass: Path3D) -> void:
	_bypass_curve = Curve3D.new()
	var start := to_local(from)
	start.y = curve.get_point_position(0).y
	_bypass_curve.add_point(start)
	var into_guide := global_transform.affine_inverse() * bypass.global_transform
	# Cut the junction corner from the actual stop so the snout turns before the gate.
	# The last bypass point is the first cave point; keep the cave's authored handles.
	for index in range(1, bypass.curve.point_count - 1):
		_bypass_curve.add_point(into_guide * bypass.curve.get_point_position(index),
			into_guide.basis * bypass.curve.get_point_in(index),
			into_guide.basis * bypass.curve.get_point_out(index))
	var join := _bypass_curve.point_count
	for index in curve.point_count:
		_bypass_curve.add_point(curve.get_point_position(index),
			curve.get_point_in(index), curve.get_point_out(index))
	for index in range(1, join):
		if not _bypass_curve.get_point_in(index).is_zero_approx() or not _bypass_curve.get_point_out(index).is_zero_approx():
			continue
		var point := _bypass_curve.get_point_position(index)
		var incoming := point - _bypass_curve.get_point_position(index - 1)
		var outgoing := _bypass_curve.get_point_position(index + 1) - point
		var reach := minf(lookahead_m, minf(incoming.length(), outgoing.length()) / 3.0)
		var handle := (incoming.normalized() + outgoing.normalized()).normalized() * reach
		_bypass_curve.set_point_in(index, -handle)
		_bypass_curve.set_point_out(index, handle)


func clear_bypass() -> void:
	_bypass_curve = null
	active = false


func steer(mother: Node3D, intent: Dictionary, manual_turn_threshold: float) -> Dictionary:
	active = false
	if intent.get("motion_paused", false) or float(intent.forward) <= 0.0:
		return intent
	if absf(float(intent.get("turn", 0.0))) > manual_turn_threshold or intent.get("quick_turn_pressed", false) \
		or intent.get("attack_pressed", false) or intent.get("splash_escape", false):
		return intent

	var bypassing := _bypass_curve != null
	var route := _bypass_curve if bypassing else curve
	var position_on_plane := to_local(mother.global_position)
	position_on_plane.y = route.get_point_position(0).y
	var offset := route.get_closest_offset(position_on_plane)
	var nearest := route.sample_baked(offset)
	var length := route.get_baked_length()
	if position_on_plane.distance_to(nearest) > capture_distance_m:
		return intent
	var end_margin: float = mother.collision_margin if bypassing else lookahead_m
	if offset >= length - end_margin:
		if bypassing:
			clear_bypass()
		return intent

	var ahead := route.sample_baked(minf(offset + lookahead_m, length))
	var route_heading := (global_basis * (ahead - nearest)).slide(Vector3.UP)
	if not bypassing and (-mother.global_basis.z).dot(route_heading) <= 0.0:
		return intent

	var direction := (global_basis * (ahead - position_on_plane)).slide(Vector3.UP)
	if direction.is_zero_approx():
		return intent
	var target_yaw := atan2(-direction.x, -direction.z)
	var yaw_error := angle_difference(mother.global_rotation.y, target_yaw)
	var farther := route.sample_baked(minf(offset + 2.0 * lookahead_m, length))
	var next_heading := (global_basis * (farther - ahead)).slide(Vector3.UP)
	var bend := route_heading.angle_to(next_heading) if not next_heading.is_zero_approx() else 0.0
	var slowdown := clampf(maxf(absf(yaw_error), bend) * steering_gain, 0.0, 1.0)
	var speed_cap := lerpf(1.0, forward_limit, slowdown)
	var steered := intent.duplicate()
	steered.turn = clampf(-yaw_error * steering_gain, -1.0, 1.0)
	steered.forward = minf(float(intent.forward), speed_cap) * maxf(0.0, cos(yaw_error))
	active = true
	return steered
