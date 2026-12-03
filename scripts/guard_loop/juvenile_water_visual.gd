extends "res://scripts/level01/juvenile_visual.gd"
## Water presentation from actual root motion. Only the display and bones are posed.

@export_range(0.0, 1.0, 0.01) var waterline_blend := 0.62
@export var stroke_rate_hz := Vector2(0.68, 1.60)
@export var tail_swing_rad := 0.12
@export var paddle_swing_rad := 0.16
@export var steering_bend_rad := 0.14
@export var surface_bob_m := 0.013
@export var fear_dip_m := 0.066
@export var pose_response_per_sec := 5.5
@export var head_swim_sway_rad := 0.24
@export var head_scan_rad := 0.20
@export var fear_pose_rad := 0.64
@export var startle_seconds := 0.42
@export var death_seconds := 1.35
@export var death_roll_rad := 1.20
@export var death_sink_m := 0.10
@export var death_head_drop_rad := 0.28

const TAIL_JOINTS := 12
const BODY_JOINTS := [&"pelvis", &"spine_02", &"spine_04", &"neck_01", &"neck_02", &"head",
	&"upperarm.L", &"upperarm.R", &"forearm.L", &"forearm.R",
	&"thigh.L", &"thigh.R", &"shin.L", &"shin.R"]

var _joints: Dictionary[StringName, int] = {}
var _axes: Dictionary[int, Basis] = {}
var _rest_rotation: Dictionary[int, Quaternion] = {}
var _sampled_position: Vector3
var _sampled_yaw: float
var _speed_limit: float
var _turn_limit: float
var _surface_y: float
var _bottom_y := -INF
var _anatomical_line: float
var _mesh_bounds: AABB
var _scale_y: float
var _configured := false
var _motion := 0.0
var _steering := 0.0
var _swim := 0.0
var _turn := 0.0
var _alarm_requested := false
var _keep_swim_stroke := false
var _travel_swim := 0.0
var _fear := 0.0
var _alarm_age := 0.0
var _phase := 0.0
var _breath_time := 0.0
var _fear_side := 1.0
var _death_age := -1.0
var _death_origin_y: float
var _death_rotation: Vector3
var _death_bones: Dictionary[int, Quaternion] = {}


var _rest_transform: Transform3D


func begin_water_motion(water_y: float, speed_limit: float, turn_limit: float, phase: float,
		ease_in := false) -> void:
	if not _available or _configured:
		return
	var skeleton: Skeleton3D = _loader.skeleton
	var to_display := global_transform.affine_inverse() * skeleton.global_transform
	for label in BODY_JOINTS:
		_bind_joint(label, to_display)
	for index in range(1, TAIL_JOINTS + 1):
		_bind_joint(_tail_name(index), to_display)
	if not _joints.has(&"pelvis") or not _joints.has(&"head"):
		return
	var pelvis := to_display * skeleton.get_bone_global_rest(_joints[&"pelvis"]).origin
	var head := to_display * skeleton.get_bone_global_rest(_joints[&"head"]).origin
	_anatomical_line = lerpf(pelvis.y, head.y, waterline_blend)
	var has_bounds := false
	for node in _loader.model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var bounds := (global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		_mesh_bounds = _mesh_bounds.merge(bounds) if has_bounds else bounds
		has_bounds = true
	if not has_bounds:
		_mesh_bounds = AABB(pelvis, Vector3.ZERO)
	_scale_y = global_basis.y.length()
	_rest_transform = transform
	reset_travel_sample()
	_speed_limit = speed_limit
	_turn_limit = turn_limit
	_surface_y = water_y
	_phase = phase
	_breath_time = phase / TAU
	_fear_side = 1.0 if phase < PI else -1.0
	_configured = true
	if not ease_in:
		_apply_height(1.0)


func end_water_motion() -> void:
	if not _configured:
		return
	_configured = false
	transform = _rest_transform
	_swim = 0.0
	_turn = 0.0
	_fear = 0.0
	_alarm_requested = false
	_bottom_y = -INF
	reset_display()


func reset_travel_sample() -> void:
	_sampled_position = _anchor.global_position
	_sampled_yaw = _anchor.global_rotation.y
	_motion = 0.0
	_steering = 0.0
	_keep_swim_stroke = false
	_travel_swim = 0.0


func sample_water_motion(surface: Dictionary, frightened: bool, delta: float, keep_swim_stroke := false) -> void:
	if not _configured or _death_age >= 0.0 or delta <= 0.0:
		return
	var point := _anchor.global_position
	var yaw := _anchor.global_rotation.y
	var travel := (point - _sampled_position).slide(Vector3.UP).length()
	_motion = clampf(travel / (delta * maxf(_speed_limit, 0.001)), 0.0, 1.0)
	_steering = clampf(angle_difference(_sampled_yaw, yaw) / (delta * maxf(_turn_limit, 0.001)), -1.0, 1.0)
	_keep_swim_stroke = keep_swim_stroke
	_sampled_position = point
	_sampled_yaw = yaw
	if surface.get("medium") == &"water":
		_surface_y = surface.position.y
		_bottom_y = surface.get("bottom_m", -INF)
	if frightened != _alarm_requested:
		_alarm_requested = frightened
		_alarm_age = 0.0
		show_alarm(frightened)


func _process(delta: float) -> void:
	if _death_age >= 0.0:
		_advance_death(delta)
		return
	if not _configured:
		super._process(delta)
		return
	# Clear only our overlay channels before sampling the authored idle or alarm.
	var skeleton: Skeleton3D = _loader.skeleton
	for index in _rest_rotation:
		skeleton.set_bone_pose_rotation(index, _rest_rotation[index])
	super._process(delta)
	var weight := 1.0 - exp(-pose_response_per_sec * delta)
	_swim = lerpf(_swim, _motion, weight)
	_turn = lerpf(_turn, _steering, weight)
	_travel_swim = lerpf(_travel_swim, _motion if _keep_swim_stroke else 0.0, weight)
	var alarm_weight := 1.0 - (1.0 - weight) * (1.0 - weight) if _alarm_requested else weight
	_fear = lerpf(_fear, float(_alarm_requested), alarm_weight)
	_alarm_age += delta
	_breath_time += delta
	var shock_progress := clampf(_alarm_age / maxf(startle_seconds, 0.001), 0.0, 1.0)
	var startle := sin(PI * shock_progress) if _alarm_requested else 0.0
	var stroke := maxf(_travel_swim, maxf(_swim, absf(_turn) * 0.38) * (1.0 - 0.82 * _fear))
	_phase = fposmod(_phase + TAU * lerpf(stroke_rate_hz.x, stroke_rate_hz.y, stroke) * delta, TAU)
	var bend := _turn * steering_bend_rad
	rotation.x = 0.015 * cos(_phase) * stroke + fear_pose_rad * (0.075 * _fear + 0.14 * startle)
	rotation.z = 0.035 * sin(_phase) * stroke - bend * 0.40 + _fear_side * 0.04 * startle
	_apply_height(weight)
	_pose_body(stroke, bend, startle)


func _apply_height(weight: float) -> void:
	var breathing := sin(_breath_time * TAU * 0.52)
	var bob := surface_bob_m * (breathing * 0.36 + cos(_phase) * _swim * 0.64)
	var floor_y := _bottom_y - _mesh_bounds.position.y * _scale_y
	var float_y := _surface_y - _anatomical_line * _scale_y + bob - _fear * fear_dip_m
	var world := global_position
	world.y = maxf(floor_y, lerpf(world.y, maxf(floor_y, float_y), weight))
	global_position = world


func play_death() -> void:
	if not _configured or _death_age >= 0.0:
		return
	_death_age = 0.0
	_death_origin_y = global_position.y
	_death_rotation = rotation
	_loader.player.pause()
	var skeleton: Skeleton3D = _loader.skeleton
	for index in _rest_rotation:
		_death_bones[index] = skeleton.get_bone_pose_rotation(index)


func _advance_death(delta: float) -> void:
	_death_age += delta
	var progress := clampf(_death_age / maxf(death_seconds, 0.001), 0.0, 1.0)
	var settle := smoothstep(0.0, 1.0, progress)
	var skeleton: Skeleton3D = _loader.skeleton
	for index in _death_bones:
		skeleton.set_bone_pose_rotation(index, _death_bones[index].slerp(_rest_rotation[index], settle))
	_twist(&"neck_01", Vector3(-death_head_drop_rad * settle, 0.0, 0.0))
	rotation = _death_rotation.lerp(Vector3(0.0, _death_rotation.y, _fear_side * death_roll_rad), settle)
	var world := global_position
	var posed_bounds := Transform3D(global_basis, Vector3.ZERO) * _mesh_bounds
	world.y = maxf(_bottom_y - posed_bounds.position.y, _death_origin_y - settle * death_sink_m)
	global_position = world
	if progress >= 1.0:
		set_process(false)


func _pose_body(stroke: float, bend: float, startle: float) -> void:
	var brace := fear_pose_rad * _fear
	var flinch := fear_pose_rad * startle
	_twist(&"pelvis", Vector3(0.0, -0.075 * stroke * sin(_phase), 0.0))
	_twist(&"spine_02", Vector3(0.05 * brace, bend * 0.34, 0.0))
	_twist(&"spine_04", Vector3(0.09 * brace + 0.10 * flinch, bend * 0.30, 0.0))
	_pose_head(bend, brace, flinch)
	for index in range(1, TAIL_JOINTS + 1):
		var along := float(index) / TAIL_JOINTS
		var swing := sin(_phase - along * TAU * 0.9) * tail_swing_rad * (0.04 + stroke)
		var curl := _fear_side * (brace + flinch * 0.6) * 0.22 * (1.0 - along * 0.6)
		var yaw := swing * lerpf(0.75, 1.0, along) - bend * (1.0 - along) * 0.42 + curl
		_twist(_tail_name(index), Vector3(0.0, yaw, 0.0))
	for side in [&"L", &"R"]:
		var beat := _phase + (PI if side == &"R" else 0.0)
		var fore := sin(beat) * paddle_swing_rad * stroke
		var hind := sin(beat - PI * 0.35) * paddle_swing_rad * stroke
		var inward := (brace * 0.54 + flinch * 0.34) * (1.0 if side == &"L" else -1.0)
		_twist(StringName("upperarm." + str(side)), Vector3(fore - brace * 0.25, 0.0, inward))
		_twist(StringName("forearm." + str(side)), Vector3(-fore * 0.52 - brace * 0.78 - flinch * 0.25, 0.0, 0.0))
		_twist(StringName("thigh." + str(side)), Vector3(hind * 0.85 - brace * 0.20, 0.0, inward * 0.75))
		_twist(StringName("shin." + str(side)), Vector3(-hind * 0.68 - brace * 0.56, 0.0, 0.0))


func _pose_head(bend: float, brace: float, flinch: float) -> void:
	var calm := 1.0 - _fear
	var sweep := _phase - PI * 0.4
	var scan := 0.72 * sin(_breath_time * TAU * 0.37) + 0.28 * sin(_breath_time * TAU * 0.19)
	var look := (sin(sweep) * head_swim_sway_rad * _swim
		+ scan * head_scan_rad * lerpf(1.0, 0.55, _swim)) * calm
	var lift := (cos(sweep) * 0.09 * _swim + scan * 0.02) * calm
	_twist(&"neck_01", Vector3(lift * 0.4 + brace * 0.34 + flinch * 0.41,
		look * 0.46 + bend * 0.28, 0.0))
	_twist(&"neck_02", Vector3(lift * 0.25 + brace * 0.24 + flinch * 0.16,
		look * 0.34 + bend * 0.22, 0.0))
	_twist(&"head", Vector3(lift * 0.35 - brace * 0.35 - flinch * 0.19,
		look * 0.44 + bend * 0.64 + _fear_side * flinch * 0.15, 0.0))


func _bind_joint(label: StringName, to_display: Transform3D) -> void:
	var skeleton: Skeleton3D = _loader.skeleton
	var index := skeleton.find_bone(label)
	if index < 0:
		return
	_joints[label] = index
	_axes[index] = (to_display.basis * skeleton.get_bone_global_rest(index).basis).orthonormalized()
	_rest_rotation[index] = skeleton.get_bone_rest(index).basis.get_rotation_quaternion()


func _twist(label: StringName, angles: Vector3) -> void:
	if not _joints.has(label):
		return
	var skeleton: Skeleton3D = _loader.skeleton
	var index := _joints[label]
	var basis := _axes[index]
	var offsets := basis.inverse() * Basis.from_euler(angles) * basis
	var authored := skeleton.get_bone_pose_rotation(index)
	skeleton.set_bone_pose_rotation(index, (authored * offsets.get_rotation_quaternion()).normalized())


func _tail_name(index: int) -> StringName:
	return StringName("tail_%02d" % index)
