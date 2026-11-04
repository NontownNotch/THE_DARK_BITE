extends Node3D
## Read-only presentation: never queries enemies or changes gameplay/visibility layers.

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
var _profile := Vector3.ZERO
var _last_mother := Vector3.ZERO
var _blocked_for := 0.0
var _arm_sampled := false
var _sphere := SphereShape3D.new()
var _overview: Camera3D
var _body_crop := 0.0
@onready var mother: Node3D = get_node(mother_path)
@onready var camera: Camera3D = get_node(camera_path)
@onready var zones: Node3D = get_node(zones_path)
@onready var arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	# Keep the authored camera, lens, environment and saved transform intact on disk.
	_attach_camera.call_deferred()
	process_physics_priority = 20
	arm.process_physics_priority = 30
	arm.shape = _sphere
	_create_canopy_proxies()
	_snap()


func _attach_camera() -> void:
	# Main must finish adding its children before an existing sibling can move.
	camera.reparent(arm, false)
	camera.transform = Transform3D.IDENTITY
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
	_body_crop = lerpf(_body_crop, narrow_body_crop if profile_id in ["B", "G"] else 0.0, 1.0 - exp(-profile_response * delta))
	var bounds := (mother as MeshInstance3D).get_aabb()
	var anchor := mother.to_global(Vector3(bounds.get_center().x, bounds.position.y, bounds.end.z - bounds.size.z * _body_crop))
	var local := arm.global_basis.inverse() * (anchor - camera.global_position)
	if local.z >= -camera.near:
		return
	# Keep the chosen body cut at the lower edge without moving the collision arm.
	var vertical_scale := camera.get_camera_projection().y.y
	var screen_angle := atan((1.0 - 2.0 * body_screen_bottom) / vertical_scale)
	var pitch := atan2(local.y, -local.z) - screen_angle
	camera.rotation.x = lerp_angle(camera.rotation.x, pitch, 1.0 - exp(-framing_response * delta))


func _create_canopy_proxies() -> void:
	var foliage := get_node_or_null(foliage_path)
	if foliage == null:
		return
	for mesh: MeshInstance3D in foliage.find_children("*Crown_VisualOnly", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		var body := StaticBody3D.new()
		body.name = "CameraCanopy"
		body.collision_layer = canopy_layer
		body.collision_mask = 0
		add_child(body)
		body.set_as_top_level(true)
		body.global_transform = mesh.global_transform
		var shape := CollisionShape3D.new()
		shape.shape = mesh.mesh.create_trimesh_shape()
		body.add_child(shape)


func _select_profile() -> Vector3:
	var zone: String = zones.get_exposure_at(mother.global_position).zone_id
	profile_id = "RETURN" if mother.get("returning") == true else zone
	# Narrow/covered geometry takes priority over return framing for safe passage.
	if zone in ["B", "G"]:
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
	_profile = _select_profile()
	_last_mother = mother.global_position
	global_position = mother.global_position + Vector3.UP * focus_height
	global_rotation = Vector3(0.0, mother.global_rotation.y, 0.0)
	arm.rotation.x = -deg_to_rad(clampf(pitch_degrees + _profile.y, 10.0, 80.0))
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
	global_rotation.y = lerp_angle(global_rotation.y, mother.global_rotation.y, 1.0 - exp(-rotation_response * delta))
	arm.rotation.x = lerp_angle(arm.rotation.x, -deg_to_rad(clampf(pitch_degrees + _profile.y, 10.0, 80.0)), 1.0 - exp(-profile_response * delta))
	_sphere.radius = maxf(collision_radius, camera.near * 1.5)
	arm.collision_mask = collision_mask
	arm.margin = collision_margin
	var focus := mother.global_position + Vector3.UP * focus_height
	var forward := -mother.global_basis.z.normalized()
	# A short collision arm cannot support the same lead as an open-water view.
	var available := minf(arm.spring_length, arm.get_hit_length()) if _arm_sampled else arm.spring_length
	var lead := minf(maxf(0.0, _profile.z), available * lead_distance_ratio)
	var desired := focus + forward * lead
	desired = global_position.lerp(desired, 1.0 - exp(-follow_response * delta))
	desired = focus + (desired - focus).limit_length(available * lag_distance_ratio)
	# Never let look-ahead or follow lag move the pivot through a root/bank.
	global_position = focus.lerp(desired, _safe_fraction(focus, desired))
	var distance := maxf(0.0, _profile.x)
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
	arm.spring_length = minf(safe_length, lerpf(current, target, 1.0 - exp(-response * delta)))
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
