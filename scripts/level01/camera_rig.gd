extends Node3D
## Read-only presentation: never queries enemies or changes gameplay/visibility layers.
const MAX_PITCH_FRAME_SECONDS := 0.05

@export_group("References")
@export_node_path("Node3D") var mother_path := NodePath("../MotherPlaceholder")
@export_node_path("Camera3D") var camera_path := NodePath("../MainCamera")
@export_node_path("Node3D") var zones_path := NodePath("../GameplayZones")
@export_node_path("Node3D") var foliage_path := NodePath("../TerrainRoot/Dressing/S00C/FloodForest")
@export_group("Framing")
@export_range(10.0, 80.0, 0.5) var pitch_degrees := 20.0
@export_range(0.05, 3.0, 0.05) var focus_height := 0.1
@export_range(0.0, 0.5, 0.01) var lead_distance_ratio := 0.18
@export_range(0.05, 0.5, 0.01) var lag_distance_ratio := 0.28
## Each profile is (arm distance metres, pitch offset degrees, forward lead metres).
@export var default_profile := Vector3(4.2, 0.0, 1.2)
@export var nest_profile := Vector3(4.0, 0.0, 1.0)
@export var root_profile := Vector3(1.1, 0.0, 0.2)
@export var water_profile := Vector3(4.5, 0.0, 1.4)
@export var junction_profile := Vector3(4.0, 2.0, 1.0)
@export var search_profile := Vector3(4.3, 0.0, 1.2)
@export var return_profile := Vector3(4.2, 0.0, 1.2)
@export var close_framing_zones: Array[String] = ["B", "G"]
@export_group("Attack view")
## Local offset from the top rear edge of the head in metres.
@export var attack_view_offset_m := Vector3(0.0, 0.65, 1.1)
@export_range(0.0, 25.0, 0.5) var attack_view_pitch_degrees := 8.0
@export_range(0.05, 2.0, 0.01) var attack_view_transition_seconds := 1.0
@export_range(0.05, 2.0, 0.01) var attack_view_return_seconds := 1.0
@export_range(0.0, 2.0, 0.01) var attack_view_hold_seconds := 0.4
@export_range(50.0, 100.0, 0.5) var attack_view_fov_degrees := 82.0
@export_group("Body framing")
## Normalized screen Y; 1.0 is the bottom edge. Narrow crop hides the rear half.
@export_range(0.6, 1.0, 0.01) var body_screen_bottom := 0.96
@export_range(0.0, 0.8, 0.05) var narrow_body_crop := 0.5
@export_range(0.1, 10.0, 0.1) var framing_response := 2.0
@export_group("Smoothing (response per second)")
@export_range(0.1, 20.0, 0.1) var follow_response := 2.0
@export_range(0.1, 20.0, 0.1) var rotation_response := 1.2
@export_range(0.1, 20.0, 0.1) var profile_response := 1.4
@export_range(1.0, 50.0, 0.5) var teleport_distance := 8.0
@export_group("Limited camera look")
## Gameplay viewing envelope, not a biological field-of-view measurement.
@export_range(100.0, 179.0, 1.0) var mother_view_degrees := 160.0
@export_range(90.0, 170.0, 1.0) var mother_vertical_view_degrees := 140.0
@export_range(0.0, 40.0, 0.5) var look_max_degrees := 24.0
@export_range(0.0, 35.0, 0.5) var look_pitch_max_degrees := 18.0
@export_range(1.0, 120.0, 1.0) var look_speed_degrees := 70.0
@export_range(1.0, 120.0, 1.0) var look_pitch_speed_degrees := 12.0
@export_range(0.1, 12.0, 0.1) var look_pitch_response := 4.0
@export_range(1.0, 60.0, 1.0) var look_pitch_display_speed := 12.0
@export_range(1.0, 60.0, 1.0) var look_center_speed_degrees := 20.0
@export_range(0.1, 20.0, 0.5) var look_pitch_center_speed_degrees := 3.0
@export_range(0.1, 30.0, 0.5) var forward_center_speed_degrees := 6.0
@export_range(0.0, 5.0, 0.1) var look_idle_seconds := 1.8
@export_range(0.01, 1.0, 0.01) var forward_center_threshold := 0.1
@export_group("Obstruction")
## Layers 1/3: existing solids/sight blockers; layer 5: camera-only crown proxies.
@export_flags_3d_physics var collision_mask: int = 21
@export_flags_3d_physics var canopy_layer: int = 16
@export_range(0.1, 1.0, 0.05) var collision_radius := 0.35
@export_range(0.01, 0.5, 0.01) var collision_margin := 0.12
@export_range(0.0, 2.0, 0.05) var obstruction_reserve := 0.7
@export_range(0.0, 1.5, 0.05) var anticipation_seconds := 0.6
@export_range(0.1, 30.0, 0.1) var retract_response := 4.0
@export_range(0.1, 10.0, 0.1) var extend_response := 1.1
@export_range(0.0, 2.0, 0.05) var release_delay := 0.3
@export_group("Debug overview (debug builds only)")
@export var overview_key: Key = KEY_F4
@export var overview_position := Vector3(-0.5, 100.0, -22.5)
@export_range(20.0, 250.0, 1.0) var overview_size := 125.0

var profile_id := "DEFAULT"
var attack_view_weight := 0.0
var _attack_progress := 0.0
var _attack_hold_remaining := 0.0
var _attack_active: Callable
var _attack_anchor := Vector3.ZERO
var _profile := Vector3.ZERO
var _last_mother := Vector3.ZERO
var _blocked_for := 0.0
var _arm_sampled := false
var _sphere := SphereShape3D.new()
var _overview: Camera3D
var _body_crop := 0.0
var _look := 0.0
var _look_offset := 0.0
var _look_pitch := 0.0
var _look_pitch_offset := 0.0
var _framing_pitch := 0.0
var _display_pitch := 0.0
var _look_idle := Vector2.ZERO
var _look_received_ms := -1000
@onready var mother: Node3D = get_node(mother_path)
@onready var camera: Camera3D = get_node(camera_path)
@onready var _follow_fov := camera.fov
@onready var zones: Node3D = get_node(zones_path) if not zones_path.is_empty() else null
@onready var arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	# Keep the authored camera, lens, environment and saved transform intact on disk.
	_attach_camera.call_deferred()
	process_physics_priority = 20
	arm.process_physics_priority = 30
	arm.shape = _sphere
	var gateway := get_node_or_null("../InputGateway")
	if gateway != null:
		gateway.camera_look_requested.connect(_receive_look)
	_create_canopy_proxies(get_node_or_null(foliage_path))
	_snap()


func level_view() -> Dictionary:
	return {"pitch": pitch_degrees, "profile": default_profile, "body_bottom": body_screen_bottom,
		"close_framing_zones": close_framing_zones,
		"collision_mask": collision_mask, "foliage": get_node_or_null(foliage_path),
		"overview_position": overview_position, "overview_size": overview_size}


func bind_attack_view(active: Callable, head_anchor: Vector3) -> void:
	_attack_active = active
	_attack_anchor = head_anchor


func blend_level_view(from_view: Dictionary, to_view: Dictionary, area_zones: Node3D,
		terrain: Node3D, weight: float) -> void:
	zones = area_zones if weight > 0.0 else null
	close_framing_zones = to_view.close_framing_zones if weight > 0.0 else from_view.close_framing_zones
	pitch_degrees = lerpf(from_view.pitch, to_view.pitch, weight)
	default_profile = (from_view.profile as Vector3).lerp(to_view.profile, weight)
	body_screen_bottom = lerpf(from_view.body_bottom, to_view.body_bottom, weight)
	collision_mask = (from_view.collision_mask | to_view.collision_mask) if weight > 0.0 else from_view.collision_mask
	overview_position = (from_view.overview_position as Vector3).lerp(terrain.to_global(to_view.overview_position), weight)
	overview_size = lerpf(from_view.overview_size, to_view.overview_size, weight)


func _attach_camera() -> void:
	# Main must finish adding its children before an existing sibling can move.
	camera.reparent(arm, false)
	camera.transform = Transform3D.IDENTITY
	_display_pitch = arm.rotation.x
	if OS.is_debug_build():
		_overview = camera.duplicate() as Camera3D
		_overview.name = "DebugOverview"
		_overview.current = false
		add_child(_overview)
		_overview.set_as_top_level(true)
		_overview.projection = Camera3D.PROJECTION_ORTHOGONAL
		_overview.global_rotation = Vector3(-PI / 2.0, 0.0, 0.0)
		_overview.global_position = overview_position
		_overview.size = overview_size


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_instance_valid(_overview) or not event is InputEventKey:
		return
	if event.pressed and not event.echo and event.keycode == overview_key:
		if _overview.current:
			camera.make_current()
		else:
			_overview.make_current()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if camera.get_parent() != arm or not mother is MeshInstance3D:
		return
	_body_crop = lerpf(_body_crop, narrow_body_crop if profile_id in close_framing_zones else 0.0, 1.0 - exp(-profile_response * delta))
	var bounds := (mother as MeshInstance3D).get_aabb()
	var anchor := mother.to_global(Vector3(bounds.get_center().x, bounds.position.y, bounds.end.z - bounds.size.z * _body_crop))
	var local := arm.global_basis.inverse() * (anchor - camera.global_position)
	if local.z < -camera.near:
		# Keep the chosen body cut at the lower edge without moving the collision arm.
		var vertical_scale := camera.get_camera_projection().y.y
		var screen_angle := atan((1.0 - 2.0 * body_screen_bottom) / vertical_scale)
		var pitch := atan2(local.y, -local.z) - screen_angle
		_framing_pitch = lerp_angle(_framing_pitch, pitch, 1.0 - exp(-framing_response * delta))
	_limit_view_pitch(delta)
	_limit_view_yaw()


func _receive_look(value: float, enabled: bool, pitch_value: float = 0.0) -> void:
	_look = clampf(value, -1.0, 1.0) if enabled and is_finite(value) else 0.0
	_look_pitch = clampf(pitch_value, -1.0, 1.0) if enabled and is_finite(pitch_value) else 0.0
	_look_received_ms = Time.get_ticks_msec()
	if not enabled:
		_look_offset = 0.0
		_look_pitch_offset = 0.0


func _advance_look(delta: float, velocity: Vector3) -> void:
	var fresh := Time.get_ticks_msec() - _look_received_ms <= 100
	var moving_forward := velocity.dot(-mother.global_basis.z.normalized()) > forward_center_threshold
	var values := Vector2(-_look, _look_pitch) # Right = negative yaw; up = positive pitch.
	var offsets := Vector2(_look_offset, _look_pitch_offset)
	var rates := Vector2(look_speed_degrees, look_pitch_speed_degrees)
	for axis in 2:
		var looking := fresh and not is_zero_approx(values[axis])
		_look_idle[axis] = 0.0 if looking else _look_idle[axis] + delta
		if looking:
			offsets[axis] += values[axis] * deg_to_rad(rates[axis]) * delta
		elif not fresh or _look_idle[axis] > look_idle_seconds:
			var speed := forward_center_speed_degrees if fresh and moving_forward else look_center_speed_degrees
			if axis == 1:
				speed = minf(speed, look_pitch_center_speed_degrees)
			offsets[axis] = move_toward(offsets[axis], 0.0, deg_to_rad(speed) * delta)
	var limit := minf(deg_to_rad(look_max_degrees), _view_yaw_limit())
	_look_offset = clampf(offsets.x, -limit, limit)
	_look_pitch_offset = clampf(offsets.y, -deg_to_rad(look_pitch_max_degrees), deg_to_rad(look_pitch_max_degrees))


func _view_pitch_limit() -> float:
	var half_span := atan(1.0 / camera.get_camera_projection().y.y)
	return maxf(0.0, deg_to_rad(mother_vertical_view_degrees * 0.5) - half_span)


func _limit_view_pitch(delta: float) -> void:
	var base := arm.rotation.x + _framing_pitch
	var limit := _view_pitch_limit()
	_look_pitch_offset = clampf(_look_pitch_offset, minf(0.0, -limit - base), maxf(0.0, limit - base))
	# Clear invalid input targets immediately, but ease the displayed view home.
	# Only this render-frame path writes camera pitch; never snap to a new target.
	var target := clampf(base + _look_pitch_offset, -limit, limit)
	var dt := clampf(delta, 0.0, MAX_PITCH_FRAME_SECONDS)
	var eased := lerp_angle(_display_pitch, target, 1.0 - exp(-look_pitch_response * dt))
	_display_pitch = move_toward(_display_pitch, eased, deg_to_rad(look_pitch_display_speed) * dt)
	_display_pitch = clampf(_display_pitch, -limit, limit)
	var pitch := lerp_angle(_display_pitch, -deg_to_rad(attack_view_pitch_degrees), attack_view_weight)
	camera.rotation.x = clampf(pitch, -limit, limit) - arm.rotation.x


func _view_yaw_limit() -> float:
	# Include upper/lower screen corners: pitch can widen the azimuth span.
	var projection := camera.get_camera_projection()
	var pitch_basis := Basis(Vector3.RIGHT, arm.rotation.x + camera.rotation.x)
	var half_span := 0.0
	for side in [-1.0, 1.0]:
		var ray := pitch_basis * Vector3(1.0 / projection.x.x, side / projection.y.y, -1.0)
		half_span = maxf(half_span, atan2(absf(ray.x), -ray.z))
	return maxf(0.0, deg_to_rad(mother_view_degrees * 0.5) - half_span)


func _limit_view_yaw() -> void:
	var offset := angle_difference(mother.global_rotation.y, global_rotation.y)
	global_rotation.y = mother.global_rotation.y + clampf(offset, -_view_yaw_limit(), _view_yaw_limit())


func _create_canopy_proxies(foliage: Node, staged := false) -> void:
	if foliage == null:
		return
	var shapes: Dictionary[Mesh, ConcavePolygonShape3D] = {}
	var frame_deadline := Time.get_ticks_usec() + 8000
	for mesh: MeshInstance3D in foliage.find_children("*Crown_VisualOnly", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		if staged and Time.get_ticks_usec() >= frame_deadline:
			await get_tree().process_frame
			frame_deadline = Time.get_ticks_usec() + 8000
		if not shapes.has(mesh.mesh):
			shapes[mesh.mesh] = mesh.mesh.create_trimesh_shape()
		var body := StaticBody3D.new()
		body.name = "CameraCanopy"
		body.collision_layer = canopy_layer
		body.collision_mask = 0
		add_child(body)
		body.set_as_top_level(true)
		body.global_transform = mesh.global_transform
		var shape := CollisionShape3D.new()
		shape.shape = shapes[mesh.mesh]
		body.add_child(shape)


func _select_profile() -> Vector3:
	var zone: String = zones.get_exposure_at(mother.global_position).zone_id if zones != null else ""
	profile_id = "RETURN" if mother.get("returning") == true else zone
	# Narrow/covered geometry takes priority over return framing for safe passage.
	if zone in close_framing_zones:
		profile_id = zone
		return root_profile
	if profile_id == "RETURN":
		return return_profile
	match zone:
		"A": return nest_profile
		"C": return water_profile
		"D": return junction_profile
		"E", "F": return search_profile
	return default_profile


func _snap() -> void:
	_attack_progress = 0.0
	_attack_hold_remaining = 0.0
	attack_view_weight = 0.0
	if _attack_active.is_valid():
		camera.fov = _follow_fov
	_look_offset = 0.0
	_look = 0.0
	_look_pitch_offset = 0.0
	_look_pitch = 0.0
	_look_idle = Vector2.ZERO
	_framing_pitch = 0.0
	_profile = _select_profile()
	_last_mother = mother.global_position
	global_position = mother.global_position + Vector3.UP * focus_height
	global_rotation = Vector3(0.0, mother.global_rotation.y, 0.0)
	arm.rotation.x = -deg_to_rad(clampf(pitch_degrees + _profile.y, 10.0, 80.0))
	_display_pitch = arm.rotation.x + camera.rotation.x
	arm.spring_length = maxf(0.0, _profile.x)
	_blocked_for = 0.0
	_arm_sampled = false
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if is_instance_valid(_overview):
		_overview.global_position = overview_position
		_overview.size = overview_size
	if mother.global_position.distance_to(_last_mother) > teleport_distance:
		_snap()
	var velocity := (mother.global_position - _last_mother) / maxf(delta, 0.001)
	_last_mother = mother.global_position
	_profile = _profile.lerp(_select_profile(), 1.0 - exp(-profile_response * delta))
	var previous_yaw := global_rotation.y
	_advance_look(delta, velocity)
	global_rotation.y = lerp_angle(global_rotation.y, mother.global_rotation.y + _look_offset, 1.0 - exp(-rotation_response * delta))
	arm.rotation.x = lerp_angle(arm.rotation.x, -deg_to_rad(clampf(pitch_degrees + _profile.y, 10.0, 80.0)), 1.0 - exp(-profile_response * delta))
	_sphere.radius = maxf(collision_radius, camera.near * 1.5)
	arm.collision_mask = collision_mask
	arm.margin = collision_margin
	var focus := mother.global_position + Vector3.UP * focus_height
	var attack_focus := mother.to_global(_attack_anchor + attack_view_offset_m)
	var attack_view_bound := _attack_active.is_valid()
	var bite_active := attack_view_bound and bool(_attack_active.call())
	var attack_view := camera.current and (bite_active or _attack_hold_remaining > 0.0) \
		and _safe_fraction(focus, attack_focus) >= 1.0
	if not attack_view:
		_attack_hold_remaining = 0.0
	elif bite_active:
		_attack_hold_remaining = maxf(0.0, attack_view_hold_seconds)
	else:
		_attack_hold_remaining = maxf(0.0, _attack_hold_remaining - delta)
	var returning_from_attack := not attack_view and _attack_progress > 0.0
	var transition := attack_view_transition_seconds if attack_view else attack_view_return_seconds
	_attack_progress = move_toward(_attack_progress, float(attack_view), delta / maxf(transition, 0.001))
	attack_view_weight = smoothstep(0.0, 1.0, _attack_progress)
	if attack_view_bound:
		camera.fov = lerpf(_follow_fov, maxf(_follow_fov, attack_view_fov_degrees), attack_view_weight)
	global_rotation.y = lerp_angle(global_rotation.y, mother.global_rotation.y, attack_view_weight)
	_limit_view_yaw()
	var forward := -mother.global_basis.z.normalized()
	# A short collision arm cannot support the same lead as an open-water view.
	var available := minf(arm.spring_length, arm.get_hit_length()) if _arm_sampled else arm.spring_length
	var lead := minf(maxf(0.0, _profile.z), available * lead_distance_ratio)
	var desired := focus + forward * lead
	desired = global_position.lerp(desired, 1.0 - exp(-follow_response * delta))
	desired = focus + (desired - focus).limit_length(available * lag_distance_ratio)
	desired = desired.lerp(attack_focus, attack_view_weight)
	# Never let look-ahead or follow lag move the pivot through a root/bank.
	global_position = focus.lerp(desired, _safe_fraction(focus, desired))
	var distance := maxf(0.0, _profile.x) * (1.0 - attack_view_weight)
	var end := arm.global_position + arm.global_basis.z * distance
	var fraction := _safe_fraction(arm.global_position, end)
	# Also test the mother-to-camera diagonal: the forward pivot alone can miss logs.
	fraction = minf(fraction, _safe_fraction(focus, end))
	var safe_length := maxf(0.0, distance * fraction - collision_margin)
	var target := distance
	# Predict lateral entry under crowns as well as walls along the present arm.
	var shift := velocity * anticipation_seconds
	var yaw_step := angle_difference(previous_yaw, global_rotation.y) / maxf(delta, 0.001) * anticipation_seconds
	var future_basis := Basis(Vector3.UP, yaw_step) * arm.global_basis
	var future_start := arm.global_position + shift
	var future_end := future_start + future_basis.z * distance
	var predicted := minf(fraction, _safe_fraction(future_start, future_end))
	if predicted < 0.999:
		target = maxf(0.0, distance * predicted - collision_margin - obstruction_reserve)
		_blocked_for = release_delay
	else:
		_blocked_for = maxf(0.0, _blocked_for - delta)
		if _blocked_for > 0.0:
			target = minf(target, arm.spring_length)
	var response := retract_response if target < arm.spring_length else extend_response
	# Resume from the engine's resolved distance after any last-moment safety hit.
	var current := minf(arm.spring_length, arm.get_hit_length()) if _arm_sampled else arm.spring_length
	var length := lerpf(current, target, 1.0 - exp(-response * delta))
	# In open water the attack blend already eases the arm back.
	if returning_from_attack and _blocked_for <= 0.0:
		length = target
	arm.spring_length = minf(safe_length, length)
	_arm_sampled = true
	# Safety clamp may retract immediately on sudden contact; extension always eases.


func _safe_fraction(from: Vector3, to: Vector3) -> float:
	if from.is_equal_approx(to):
		return 1.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _sphere
	query.transform = Transform3D(Basis.IDENTITY, from)
	query.collision_mask = collision_mask
	var space := get_world_3d().direct_space_state
	# cast_motion ignores initial overlaps; explicitly handle a low overhead crown.
	if not space.intersect_shape(query, 1).is_empty():
		return 0.0
	query.motion = to - from
	return space.cast_motion(query)[0]
