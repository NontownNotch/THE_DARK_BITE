extends Path3D
## Turns a forward request into local steering along the opening's return route.

@export var capture_distance_m := 1.2
@export var lookahead_m := 0.85
@export var steering_gain := 2.5
@export_range(0.0, 1.0) var forward_limit := 0.30

var active := false


func steer(mother: Node3D, intent: Dictionary, manual_turn_threshold: float) -> Dictionary:
	active = false
	if intent.get("motion_paused", false) or float(intent.forward) <= 0.0:
		return intent
	if absf(float(intent.get("turn", 0.0))) > manual_turn_threshold or intent.get("quick_turn_pressed", false) \
		or intent.get("attack_pressed", false) or intent.get("splash_escape", false):
		return intent

	var position_on_plane := to_local(mother.global_position)
	position_on_plane.y = curve.get_point_position(0).y
	var offset := curve.get_closest_offset(position_on_plane)
	var nearest := curve.sample_baked(offset)
	var length := curve.get_baked_length()
	if position_on_plane.distance_to(nearest) > capture_distance_m or offset >= length - lookahead_m:
		return intent

	var ahead := curve.sample_baked(minf(offset + lookahead_m, length))
	var route_heading := (global_basis * (ahead - nearest)).slide(Vector3.UP)
	if (-mother.global_basis.z).dot(route_heading) <= 0.0:
		return intent

	var direction := (global_basis * (ahead - position_on_plane)).slide(Vector3.UP)
	if direction.is_zero_approx():
		return intent
	var target_yaw := atan2(-direction.x, -direction.z)
	var yaw_error := angle_difference(mother.global_rotation.y, target_yaw)
	var farther := curve.sample_baked(minf(offset + 2.0 * lookahead_m, length))
	var next_heading := (global_basis * (farther - ahead)).slide(Vector3.UP)
	var bend := route_heading.angle_to(next_heading) if not next_heading.is_zero_approx() else 0.0
	var slowdown := clampf(maxf(absf(yaw_error), bend) * steering_gain, 0.0, 1.0)
	var speed_cap := lerpf(1.0, forward_limit, slowdown)
	var steered := intent.duplicate()
	steered.turn = clampf(-yaw_error * steering_gain, -1.0, 1.0)
	steered.forward = minf(float(intent.forward), speed_cap) * maxf(0.0, cos(yaw_error))
	active = true
	return steered
