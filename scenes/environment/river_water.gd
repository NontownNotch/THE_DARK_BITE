extends Node
## Visual-only water binding and bounded world-space wake history, one per production entry.

const WATER := preload("res://scenes/opening/art/shoal_water.gdshader")
const ActionSplash := preload("res://scenes/environment/river_action_splash.gd")
const Weather := preload("res://scenes/environment/valley_weather.gd")
const TEGU_RIG := preload("res://assets/models/animals/tegu/tegu_p10.rig.tres")
const FIELD_DIR := "res://assets/environment/flooded_valley/"
const GUARD_MASK := preload("res://assets/environment/flooded_valley/guard_water_field.res")
const JOINED_MASK := preload("res://assets/environment/flooded_valley/joined_water_field.res")
const GUARD_FIELD := Rect2(-86.0, -99.0, 173.0, 149.0)
const JOINED_FIELD := Rect2(-100.0, -66.0, 190.0, 293.0)
const GUARD_CURRENT := Vector3(0.26, 0.0, -0.97)
const LIVE_LIMIT := 12
const HISTORY_LIMIT := 18
const TURN_HISTORY_LIMIT := 10
const ACTION_RIPPLE_RESERVE := 3
const WAKE_LIMIT := LIVE_LIMIT + HISTORY_LIMIT + TURN_HISTORY_LIMIT
const BOW_RESPONSE_PER_SECOND := 4.0
const BOW_RETIRE_STRENGTH := 0.00025
const MAX_BOW_STRENGTH := 0.195
const TURN_PACKET_INTERVAL_S := 0.12
const SURFACE_GRID_M := 0.25
const BREAK_LIMIT := 24
const BREAK_LIFE_S := 1.25

class Bow:
	var center := Vector2.ZERO
	var heading := Vector2.UP
	var width := 0.0
	var sweep := 0.0
	var strength := 0.0
	var target := 0.0

class Track:
	var position := Vector2.ZERO
	var facing := Vector2.UP
	var next_packet := 0.0
	var next_turn_packet := 0.0
	var frame := -1
	var generation := -1
	var front := Bow.new()
	var rear := Bow.new()

class Packet:
	var center: Vector2
	var heading: Vector2
	var width: float
	var strength: float
	var born: float
	var lifetime: float

class SurfaceBreak:
	var center: Vector2
	var heading: Vector2
	var width: float
	var start: float
	var kind: int

var material := ShaderMaterial.new()
var _field: Image
var _bounds: Rect2
var _field_space: Transform3D
var _level: float
var _guard
var _opening
var _clock := 0.0
var _frame := 0
var _tracks: Dictionary[int, Track] = {}
var _bows: Array[Bow] = []
var _history: Array[Packet] = []
var _turn_history: Array[Packet] = []
var _origins := PackedVector4Array()
var _axes := PackedVector4Array()
var _count := 0
var _breaks: Array[SurfaceBreak] = []
var _break_origins := PackedVector4Array()
var _break_axes := PackedVector4Array()
var _relief_bounds := Rect2()
var _wind := Vector2.ZERO


static func mount(surface: MeshInstance3D, valley: Node3D, guard, opening = null, seam_z := 0.0) -> Node:
	var river = new()
	river.name = "RiverWater"
	river._bind(surface, valley, guard, opening, seam_z)
	surface.add_child(river)
	var action_splash := ActionSplash.new()
	action_splash.name = "ActionSplash"
	river.add_child(action_splash)
	action_splash.bind(guard, river._level, river.is_water_at, river.add_impact_ripple, river.add_surface_break)
	var weather := Weather.new()
	weather.name = "ValleyWeather"
	river.add_child(weather)
	weather.bind(valley, opening, river._level, river._wind, river.is_water_at, river._add_drip_ripple)
	return river


func _bind(surface: MeshInstance3D, valley, guard, opening, seam_z: float) -> void:
	_guard = guard
	_opening = opening
	_level = surface.global_position.y if opening == null else opening.water.global_position.y
	_bounds = GUARD_FIELD if opening == null else JOINED_FIELD
	_field_space = (valley.global_transform if opening == null else opening.global_transform).affine_inverse()
	var atlas := GUARD_MASK if opening == null else JOINED_MASK
	_field = atlas.get_image()
	material.shader = WATER
	material.render_priority = -3
	material.set_shader_parameter("river_field", atlas)
	material.set_shader_parameter("field_from_world", _field_space)
	material.set_shader_parameter("field_bounds", Vector4(_bounds.position.x, _bounds.position.y,
		_bounds.size.x, _bounds.size.y))
	material.set_shader_parameter("joined", opening != null)
	material.set_shader_parameter("join_z", Vector2(seam_z - 8.0, seam_z + 10.0))
	_wind = _xz(valley.global_basis * GUARD_CURRENT).normalized()
	material.set_shader_parameter("guard_flow", _wind)
	material.set_shader_parameter("weather_wind", _wind)
	if opening != null:
		material.set_shader_parameter("opening_flow", _xz(opening.global_basis.z).normalized())
	material.set_shader_parameter("side_gap", _xz(valley.to_global(Vector3(valley.dusk_gap.x, 0.0, valley.dusk_gap.y))))
	material.set_shader_parameter("side_direction", _xz(valley.global_basis *
		Vector3(valley.dusk_direction.x, 0.0, valley.dusk_direction.y)).normalized())
	guard.daylight.bind_water(material, opening)
	surface.layers = guard.threat_light.RECEIVER_LAYER
	if surface.mesh is PlaneMesh:
		var grid: PlaneMesh = surface.mesh.duplicate()
		grid.subdivide_width = ceili(grid.size.x / SURFACE_GRID_M) - 1
		grid.subdivide_depth = ceili(grid.size.y / SURFACE_GRID_M) - 1
		surface.mesh = grid
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.material_override = material
	surface.extra_cull_margin = 0.48
	process_physics_priority = 100
	_origins.resize(WAKE_LIMIT)
	_axes.resize(WAKE_LIMIT)
	_break_origins.resize(BREAK_LIMIT)
	_break_axes.resize(BREAK_LIMIT)
	guard.mother._motor.body.resetting.connect(_clear)


func _clear() -> void:
	_tracks.clear()
	_bows.clear()
	_history.clear()
	_turn_history.clear()
	_breaks.clear()
	material.set_shader_parameter("wake_count", 0)
	material.set_shader_parameter("break_count", 0)
	material.set_shader_parameter("relief_bounds", Vector4.ZERO)


func _physics_process(delta: float) -> void:
	_clock += delta
	_frame += 1
	_count = 0
	_relief_bounds = Rect2()
	for packets: Array[Packet] in [_history, _turn_history]:
		for index in range(packets.size() - 1, -1, -1):
			if _clock - packets[index].born >= packets[index].lifetime:
				packets.remove_at(index)
	if _guard.life.active:
		_sample_mother(delta)
		for juvenile: Node3D in _guard._juveniles:
			var display = juvenile.get_node_or_null("JuvenileVisual")
			if juvenile.is_visible_in_tree() and display != null and display._death_age < 0.0:
				_sample(juvenile, _wet_at(juvenile), display._loader.skeleton, display._joints,
					0.17, 0.24, 0, delta)
		for member in _guard.tegu_pack.members:
			var body: AnimalActor = member.body
			if member.active_in_level and is_instance_valid(body) and body.state.life == &"Alive":
				_sample_actor(body, body.state.locomotion in [&"Wade", &"SurfaceSwim"], 0.38, 0.49, delta)
		if _opening != null and not _guard.opening_completed:
			_sample_opening_tegu(_opening.rescue.tegu, delta)
			for flank in _opening.rescue.flanks.members:
				_sample_opening_tegu(flank.actor, delta)
	_advance_bows(delta)
	for id: int in _tracks.keys():
		var track: Track = _tracks[id]
		if track.frame != _frame and track.front.strength == 0.0 and track.rear.strength == 0.0:
			_tracks.erase(id)
	for pulse in _history:
		_upload(pulse.center, pulse.heading, pulse.width, pulse.strength, _clock - pulse.born, pulse.lifetime)
	for arc in _turn_history:
		_upload(arc.center, arc.heading, arc.width, arc.strength, _clock - arc.born, -arc.lifetime)
	material.set_shader_parameter("wake_origins", _origins)
	material.set_shader_parameter("wake_axes", _axes)
	material.set_shader_parameter("wake_count", _count)
	_upload_breaks()
	material.set_shader_parameter("relief_bounds", Vector4(_relief_bounds.position.x, _relief_bounds.position.y,
		_relief_bounds.end.x, _relief_bounds.end.y))


func _sample_mother(delta: float) -> void:
	var body: AnimalActor = _guard.mother._motor.body
	if body.state.life != &"Alive":
		return
	var wet := body.state.locomotion in [&"Wade", &"SurfaceSwim"]
	if _opening != null and body.get_node("AnimationDriver").physical_water == null:
		wet = _opening._in_water() and body.state.locomotion != &"Airborne"
	var solver = body.get_node("GroundingSolver")
	var snout: Variant = solver.head_alignment.tip_world() if _guard._bite_available else null
	_sample_actor(body, wet, 0.62, 0.96, delta, snout)


func _sample_actor(body: AnimalActor, wet: bool, width: float, scale: float, delta: float, snout: Variant = null) -> void:
	var driver = body.get_node("AnimationDriver")
	_sample(body, wet, driver.loader.skeleton, body.profile.rig_map.bones, width, scale,
		body.spawn_generation, delta, snout)


func _sample_opening_tegu(tegu, delta: float) -> void:
	if tegu.is_visible_in_tree() and not tegu.dead:
		_sample(tegu, _wet_at(tegu), tegu._loader.skeleton, TEGU_RIG.bones, 0.29, 0.42, tegu.spawn_generation, delta)


func _wet_at(animal: Node3D) -> bool:
	var position := animal.global_position
	if absf(position.y - _level) > 0.55:
		return false
	return is_water_at(position)


func is_water_at(position: Vector3) -> bool:
	if _opening == null or _opening.downstream.beyond_opening(position):
		return _guard.map.can_swim_at(position)
	var water: Dictionary = _opening.water.sample_at(position)
	return water.get("bottom_known", false) and float(water.depth_m) > 0.0


func _sample(animal: Node3D, wet: bool, skeleton: Skeleton3D, joints: Dictionary, width: float,
		scale: float, generation: int, delta: float, snout: Variant = null) -> void:
	if not wet:
		return
	var id := animal.get_instance_id()
	var position := _xz(animal.global_position)
	var facing := _xz(-animal.global_basis.z).normalized()
	var track: Track = _tracks.get(id)
	var motion := Vector2.ZERO
	var yaw_step := 0.0
	if track == null or track.generation != generation:
		track = Track.new()
		track.generation = generation
		_tracks[id] = track
	elif track.frame == _frame - 1:
		motion = position - track.position
		yaw_step = track.facing.angle_to(facing)
	track.position = position
	track.facing = facing
	track.frame = _frame
	var travel_speed := motion.length() / delta
	if travel_speed > 14.0 or (travel_speed <= 0.10 and is_zero_approx(yaw_step)):
		return
	var front := _bone_point(skeleton, joints, [&"jaw_tip", &"head"], position + facing * width)
	if snout is Vector3:
		front = _xz(snout)
	var tail := _bone_point(skeleton, joints, [&"tail_06", &"tail_03"], position - facing * width)
	var forward := motion.dot(facing)
	var sideways := motion - facing * forward
	# Each end leads only along its own part of the forward travel and yaw sweep.
	var front_arm := front - position
	var tail_arm := tail - position
	var turn_speed := absf(yaw_step) / delta
	var pivot := 0.0
	if animal == _guard.mother._motor.body:
		pivot = smoothstep(0.20, 0.85, turn_speed) * (1.0 - smoothstep(0.15, 0.68, travel_speed))
	if pivot > 0.0 and _clock >= track.next_turn_packet:
		track.next_turn_packet = _clock + TURN_PACKET_INTERVAL_S
		_lay_turn_arc(position, front_arm * 0.80, yaw_step, width * 0.88, scale * pivot * 0.72, turn_speed)
		_lay_turn_arc(position, tail_arm, yaw_step, width, scale * pivot, turn_speed)
	if is_equal_approx(pivot, 1.0):
		return
	var sweep_weight := lerpf(1.0, 0.28, smoothstep(0.30, 2.60, travel_speed))
	var front_motion := sideways + facing * maxf(forward, 0.0) + (front_arm - front_arm.rotated(-yaw_step)) * sweep_weight
	var tail_motion := sideways + facing * minf(forward, 0.0) + (tail_arm - tail_arm.rotated(-yaw_step)) * sweep_weight
	var swim_scale := scale * (1.0 - pivot)
	track.front = _aim_bow(track.front, front, front_motion / delta, facing, width, swim_scale, delta)
	track.rear = _aim_bow(track.rear, tail, tail_motion / delta, facing, width, swim_scale, delta)
	var strength_sum := track.front.target + track.rear.target
	if strength_sum > MAX_BOW_STRENGTH * swim_scale:
		var share := MAX_BOW_STRENGTH * swim_scale / strength_sum
		track.front.target *= share
		track.rear.target *= share
	if _clock < track.next_packet:
		return
	var front_leads := track.front.target >= track.rear.target
	var leader := track.front if front_leads else track.rear
	if leader.target < BOW_RETIRE_STRENGTH:
		return
	# Leave existing waves intact when all history slots are occupied.
	if _history.size() >= HISTORY_LIMIT - ACTION_RIPPLE_RESERVE:
		return
	track.next_packet = _clock + lerpf(0.57, 0.23, scale)
	var deposit := tail if front_leads else front
	_deposit_ripple(deposit, leader.heading, width, leader.target * 0.72)


func _lay_turn_arc(pivot: Vector2, arm: Vector2, yaw_step: float, width: float, scale: float, turn_speed: float) -> void:
	if _turn_history.size() >= TURN_HISTORY_LIMIT or arm.length_squared() < 0.09:
		return
	# Deposit halfway along the water contact's latest sweep; the arc keeps this world pose.
	var radius := arm.rotated(-0.5 * yaw_step)
	var point := pivot + radius
	if not is_water_at(Vector3(point.x, _level, point.y)):
		# A tip over dry ground can still sweep water closer to the body.
		radius *= 0.62
		point = pivot + radius
		if not is_water_at(Vector3(point.x, _level, point.y)):
			return
	var contact_speed := turn_speed * radius.length()
	var strength := lerpf(0.025, 0.068, smoothstep(0.25, 5.0, contact_speed)) * scale
	_deposit_ripple(point, radius, width * signf(yaw_step), strength, true)


func add_impact_ripple(point: Vector3, direction: Vector3, width: float, strength: float) -> void:
	if _history.size() < HISTORY_LIMIT:
		_deposit_ripple(_xz(point), _xz(direction).normalized(), width, strength)


func _add_drip_ripple(point: Vector3) -> void:
	if _history.size() < HISTORY_LIMIT - ACTION_RIPPLE_RESERVE and is_water_at(point):
		_deposit_ripple(_xz(point), _wind, 0.14, 0.034)


func add_surface_break(point: Vector3, direction: Vector3, size: float, delay: float, kind: int) -> void:
	if _breaks.size() >= BREAK_LIMIT:
		return
	var impact := SurfaceBreak.new()
	impact.center = _xz(point)
	impact.heading = _xz(direction).normalized()
	impact.width = sqrt(size)
	impact.start = _clock + delay
	impact.kind = kind
	_breaks.append(impact)


func _upload_breaks() -> void:
	var count := 0
	for index in range(_breaks.size() - 1, -1, -1):
		var impact := _breaks[index]
		var age := _clock - impact.start
		if age >= BREAK_LIFE_S:
			_breaks.remove_at(index)
		elif age >= 0.0:
			_break_origins[count] = Vector4(impact.center.x, impact.center.y, age, impact.width)
			_break_axes[count] = Vector4(impact.heading.x, impact.heading.y, impact.kind, BREAK_LIFE_S)
			_include_relief(impact.center, impact.width * 1.75 + age * 1.9)
			count += 1
	material.set_shader_parameter("break_origins", _break_origins)
	material.set_shader_parameter("break_axes", _break_axes)
	material.set_shader_parameter("break_count", count)


func _deposit_ripple(center: Vector2, heading: Vector2, width: float, strength: float, is_turn := false) -> void:
	var local := _xz(_field_space * Vector3(center.x, _level, center.y))
	var uv := (local - _bounds.position) / _bounds.size
	var texel := Vector2i(uv * Vector2(_field.get_size())).clamp(Vector2i.ZERO, _field.get_size() - Vector2i.ONE)
	var field := _field.get_pixelv(texel)
	var pulse := Packet.new()
	pulse.center = center
	pulse.heading = heading
	pulse.width = width
	pulse.strength = strength
	pulse.born = _clock
	var persistence := clampf(field.r * (1.0 - field.a), 0.0, 1.0)
	if is_turn:
		pulse.lifetime = lerpf(0.52, 0.86, persistence)
		_turn_history.append(pulse)
	else:
		pulse.lifetime = lerpf(0.85, 3.2, persistence)
		_history.append(pulse)


func _aim_bow(bow: Bow, center: Vector2, velocity: Vector2, facing: Vector2, width: float, scale: float, delta: float) -> Bow:
	var speed := velocity.length()
	var strength := lerpf(0.035, MAX_BOW_STRENGTH, smoothstep(0.1, 4.3, speed)) * scale * smoothstep(0.10, 0.72, speed)
	if strength < BOW_RETIRE_STRENGTH:
		return bow
	var heading := velocity / speed
	var sweep := 1.0 - absf(heading.dot(facing))
	strength *= lerpf(1.0, 0.68, sweep)
	if bow.strength > BOW_RETIRE_STRENGTH and bow.heading.dot(heading) < -0.15:
		# A reversal leaves the old crest in the water while the new one builds.
		if _bows.size() >= LIVE_LIMIT:
			return bow
		bow = Bow.new()
	if bow.strength == 0.0 and bow.target == 0.0:
		if _bows.size() >= LIVE_LIMIT:
			return bow
		bow.center = center
		bow.heading = heading
		bow.width = width
		bow.sweep = sweep
		_bows.append(bow)
	else:
		var follow := 1.0 - exp(-32.0 * delta)
		bow.center = bow.center.lerp(center, follow)
		bow.heading = bow.heading.slerp(heading, follow).normalized()
		bow.sweep = lerpf(bow.sweep, sweep, follow)
	bow.target = strength
	return bow


func _advance_bows(delta: float) -> void:
	var blend := 1.0 - exp(-BOW_RESPONSE_PER_SECOND * delta)
	for index in range(_bows.size() - 1, -1, -1):
		var bow := _bows[index]
		# When an end stops leading, its last pose stays in the water while it fades.
		bow.strength = lerpf(bow.strength, bow.target, blend)
		if bow.target == 0.0 and bow.strength < BOW_RETIRE_STRENGTH:
			bow.strength = 0.0
			_bows.remove_at(index)
		else:
			_upload(bow.center, bow.heading, bow.width, bow.strength, -1.0, bow.sweep)
		bow.target = 0.0


func _upload(point: Vector2, heading: Vector2, width: float, strength: float, age: float, sweep_or_life: float) -> void:
	_origins[_count] = Vector4(point.x, point.y, age, strength)
	_axes[_count] = Vector4(heading.x, heading.y, width, sweep_or_life)
	_count += 1
	_include_relief(point, absf(width) * 6.0 + maxf(age, 0.0) * 0.95)


func _include_relief(point: Vector2, radius: float) -> void:
	var bounds := Rect2(point, Vector2.ZERO).grow(radius)
	_relief_bounds = _relief_bounds.merge(bounds) if _relief_bounds.has_area() else bounds


static func _bone_point(skeleton: Skeleton3D, joints: Dictionary, names: Array, fallback: Vector2) -> Vector2:
	if is_instance_valid(skeleton):
		for joint in names:
			var value: Variant = joints.get(joint, &"")
			var bone := value as int if value is int else skeleton.find_bone(value)
			if bone >= 0:
				return _xz(skeleton.to_global(skeleton.get_bone_global_pose(bone).origin))
	return fallback


static func _xz(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)
