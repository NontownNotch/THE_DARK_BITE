extends Node3D
## Renders short crests and spray at action contact points.

enum Kind { SHAKE, BITE, LAND }

const Geometry := preload("res://scenes/environment/river_splash_geometry.gd")
const BURST_LIMIT := 4
const DROPS_PER_BURST := 288
const DISTANT_DROPS_PER_BURST := 96
const ACTION_DROPS_PER_BURST := 216
const DISTANT_ACTION_DROPS_PER_BURST := 72
const CROWNS_PER_BURST := 5
const CROWN_SECONDS := 0.37
const GRAVITY := 9.8
const SPRAY_DRAG_PER_S := 1.65

class Drop:
	var origin: Vector3
	var velocity: Vector3
	var diameter: float
	var delay: float
	var flight: float
	var opacity: float
	var shape_seed: float

class Crown:
	var pose: Transform3D
	var delay: float
	var seed: float

class SpraySource:
	var point: Vector3
	var direction: Vector3
	var delay: float
	var height_scale: float

class Burst:
	var kind: Kind
	var point: Vector3
	var direction: Vector3
	var size: float
	var sources: Array[SpraySource] = []
	var age := 0.0
	var duration := 0.0
	var drops: Array[Drop] = []
	var crowns: Array[Crown] = []
	var returned := false

@export var shake_size_m := 3.80
@export var bite_size_m := 1.60
@export var landing_size_m := 1.90
@export var body_contact_height_m := 0.09

var _body: AnimalActor
var _driver
var _bite
var _level: float
var _previous: Vector3
var _last_strike := -1
var _attack_reentry := false
var _water_at: Callable
var _ripple: Callable
var _surface_break: Callable
var _bursts: Array[Burst] = []
var _drop_mesh: MultiMesh
var _crown_mesh: MultiMesh
var _rng := RandomNumberGenerator.new()


func bind(guard, level: float, water_at: Callable, ripple: Callable, surface_break: Callable) -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	process_physics_priority = 110
	_body = guard.mother._motor.body
	_driver = _body.get_node("AnimationDriver")
	_bite = guard.bite
	_level = level
	_water_at = water_at
	_ripple = ripple
	_surface_break = surface_break
	guard.splash._effects.render_release = _shake
	_body.resetting.connect(_reset)
	_previous = _body.global_position
	_rng.randomize()
	_drop_mesh = Geometry.make_batch(self, BURST_LIMIT * DROPS_PER_BURST, false)
	_crown_mesh = Geometry.make_batch(self, BURST_LIMIT * CROWNS_PER_BURST, true)


func _physics_process(_delta: float) -> void:
	var point := _body.global_position
	var forward := -_body.global_basis.z
	var attacking: bool = _driver.available and _driver.clock.alias in [
		_bite.attack_profile.action_id, _bite.attack_profile.water_action_id]
	for event: Dictionary in _driver.clock.events if _driver.available else []:
		if event.marker != "active_start" or event.clip != _bite.attack_profile.water_action_id:
			continue
		if int(event.action_sequence) == _last_strike:
			continue
		_last_strike = int(event.action_sequence)
		var mouth := _mouth_water_contact()
		if mouth.is_finite():
			_spawn(Kind.BITE, mouth, forward, bite_size_m)
	var contact_y := _level + body_contact_height_m
	if _previous.is_finite() and _previous.y > contact_y and point.y <= contact_y and _previous.distance_to(point) < 0.8:
		var impact := _previous.lerp(point, inverse_lerp(_previous.y, point.y, contact_y))
		if _water_at.call(impact):
			var origin := _mouth_water_contact() if attacking or _attack_reentry else impact
			if origin.is_finite():
				_spawn(Kind.LAND, origin, forward, landing_size_m)
		_attack_reentry = false
	elif attacking and point.y > contact_y:
		_attack_reentry = true
	elif not _body.motor.action_airborne:
		_attack_reentry = false
	_previous = point
	for burst in _bursts:
		if burst.returned:
			continue
		var drop := burst.drops[0]
		if burst.age >= drop.delay + drop.flight:
			burst.returned = true
			var landing := burst.point + _drop_offset(drop, drop.flight).slide(Vector3.UP)
			if _water_at.call(landing):
				_ripple.call(landing, burst.direction, burst.size * 0.42, 0.10)


func _shake(point: Vector3, forward: Vector3) -> void:
	_spawn(Kind.SHAKE, point, forward, shake_size_m)


func _snout() -> Vector3:
	if _driver.available:
		return _body.get_node("GroundingSolver").head_alignment.tip_world()
	return _body.global_position - _body.global_basis.z * 0.65


func _mouth_water_contact() -> Vector3:
	var tip := _snout()
	var jaw := _body_joint(&"head", tip)
	for point: Vector3 in [tip, tip.lerp(jaw, 0.5), jaw]:
		point.y = _level
		if _water_at.call(point):
			return point
	return Vector3.INF


func _spawn(kind: Kind, point: Vector3, forward: Vector3, size: float) -> void:
	if _bursts.size() >= BURST_LIMIT:
		return
	var burst := Burst.new()
	burst.kind = kind
	burst.point = Vector3(point.x, _level, point.z)
	burst.direction = forward.slide(Vector3.UP).normalized()
	if burst.direction.is_zero_approx():
		burst.direction = Vector3.FORWARD
	burst.size = size
	if kind == Kind.SHAKE:
		_layout_shake(burst)
		if burst.sources.is_empty():
			return
	var camera := get_viewport().get_camera_3d()
	var nearby := camera == null or camera.global_position.distance_to(point) < 21.0
	var count := DROPS_PER_BURST if nearby else DISTANT_DROPS_PER_BURST
	if kind != Kind.SHAKE:
		count = ACTION_DROPS_PER_BURST if nearby else DISTANT_ACTION_DROPS_PER_BURST
	for index in count:
		var drop := _make_drop(burst, index)
		burst.drops.append(drop)
		burst.duration = maxf(burst.duration, drop.delay + drop.flight)
	var crown_scale := sqrt(size)
	if kind == Kind.SHAKE:
		for source in burst.sources:
			if source.height_scale > 0.0:
				burst.crowns.append(_make_crown(source, crown_scale))
				_surface_break.call(source.point, source.direction, size, source.delay, kind)
	else:
		_surface_break.call(burst.point, burst.direction, size, 0.0, kind)
		var angles := Vector3(-0.55, 0.39, 0.85) if kind == Kind.BITE else Vector3(-1.21, 1.48, 2.48)
		for index in (3 if nearby else 2):
			var source := _source(burst.point, burst.direction.rotated(Vector3.UP, angles[index]),
				index * 0.032, 0.88)
			burst.crowns.append(_make_crown(source, crown_scale))
	for crown in burst.crowns:
		burst.duration = maxf(burst.duration, crown.delay + CROWN_SECONDS)
	_bursts.append(burst)
	_ripple.call(burst.point, burst.direction, size * 0.68, 0.20 if kind == Kind.SHAKE else 0.31)


func _layout_shake(burst: Burst) -> void:
	var forward := burst.direction
	var right := forward.cross(Vector3.UP)
	var body_size := _body.profile.body_size_m
	var width := body_size.x * 0.5 + 0.20
	var shoulder := _body_joint(&"chest", burst.point + forward * body_size.z * 0.25)
	var hip := _body_joint(&"pelvis", burst.point - forward * body_size.z * 0.25)
	var tail := _body_joint(&"tail_11", burst.point - forward * body_size.z)
	for side: float in [-1.0, 1.0]:
		var outward := right * side
		_add_shake_source(burst, shoulder + outward * width, outward - forward * 0.22, 0.0, 0.80)
		_add_shake_source(burst, hip + outward * width, outward - forward * 0.50, 0.045, 0.73)
	_add_shake_source(burst, tail - forward * 0.34, -forward, 0.065, 0.76)
	_add_shake_source(burst, _snout(), forward, 0.025, 0.0)
	if burst.sources.is_empty():
		_add_shake_source(burst, burst.point, -forward, 0.0, 0.70)


func _body_joint(joint: StringName, fallback: Vector3) -> Vector3:
	if not _driver.available:
		return fallback
	var skeleton: Skeleton3D = _driver.loader.skeleton
	var name_on_rig: StringName = _body.profile.rig_map.bones.get(joint, &"")
	var index := skeleton.find_bone(name_on_rig)
	return skeleton.to_global(skeleton.get_bone_global_pose(index).origin) if index >= 0 else fallback


func _add_shake_source(burst: Burst, point: Vector3, direction: Vector3, delay: float, height_scale: float) -> void:
	point.y = _level
	if _water_at.call(point):
		burst.sources.append(_source(point, direction, delay, height_scale))


func _source(point: Vector3, direction: Vector3, delay: float, height_scale: float) -> SpraySource:
	var source := SpraySource.new()
	source.point = point
	source.direction = direction.normalized()
	source.delay = delay
	source.height_scale = height_scale
	return source


func _make_crown(source: SpraySource, scale: float) -> Crown:
	var direction := source.direction.rotated(Vector3.UP, _rng.randf_range(-0.17, 0.17))
	var axis := Basis.looking_at(direction, Vector3.UP)
	var size := scale * _rng.randf_range(0.87, 1.0)
	var crown := Crown.new()
	crown.pose = Transform3D(axis.scaled_local(Vector3(0.91, source.height_scale, 1.0) * size), source.point)
	crown.delay = source.delay
	crown.seed = _rng.randf()
	return crown


func _make_drop(burst: Burst, index: int) -> Drop:
	var heavy := index % 7 == 0
	var source: SpraySource = burst.sources[index % burst.sources.size()] if burst.kind == Kind.SHAKE else null
	var facing := source.direction if source != null else burst.direction
	var spread := 0.47 if source != null else 0.68
	var angle := _rng.randf_range(-PI, PI) if burst.kind == Kind.LAND else _rng.randfn(0.0, spread)
	var direction := facing.rotated(Vector3.UP, angle)
	var across := burst.direction.cross(Vector3.UP)
	var drop := Drop.new()
	var scale := sqrt(burst.size)
	drop.origin = (across * _rng.randfn(0.0, 0.16) + burst.direction * _rng.randfn(0.0, 0.13)) * scale
	if source != null:
		drop.origin += source.point - burst.point
	drop.origin.y = _rng.randf_range(0.025, 0.13)
	drop.delay = _rng.randf_range(0.0, 0.075) if heavy else _rng.randf_range(0.015, 0.17)
	if source != null:
		drop.delay += source.delay
	var lift := _rng.randf_range(1.35, 2.85) if heavy else _rng.randf_range(1.55, 3.45)
	var reach := _rng.randf_range(0.45, 1.45) if heavy else _rng.randf_range(0.85, 2.15)
	if source != null:
		lift *= 1.0 - 0.19 * facing.dot(burst.direction)
	drop.velocity = (direction * reach + Vector3.UP * lift) * scale
	drop.diameter = scale * (_rng.randf_range(0.039, 0.075) if heavy else _rng.randf_range(0.017, 0.043))
	drop.opacity = _rng.randf_range(0.53, 0.80) if heavy else _rng.randf_range(0.46, 0.86)
	drop.shape_seed = _rng.randf()
	drop.flight = (drop.velocity.y + sqrt(drop.velocity.y * drop.velocity.y + 2.0 * GRAVITY * drop.origin.y)) / GRAVITY
	return drop


func _drop_offset(drop: Drop, time: float) -> Vector3:
	var drift := time / (1.0 + SPRAY_DRAG_PER_S * time)
	return drop.origin + drop.velocity.slide(Vector3.UP) * drift + Vector3.UP * (
		drop.velocity.y * time - 0.5 * GRAVITY * time * time)


func _process(delta: float) -> void:
	var drop_index := 0
	var crown_index := 0
	for index in range(_bursts.size() - 1, -1, -1):
		var burst := _bursts[index]
		burst.age += delta
		if burst.age >= burst.duration and burst.returned:
			_bursts.remove_at(index)
			continue
		for crown in burst.crowns:
			var t := burst.age - crown.delay
			if t <= 0.0 or t >= CROWN_SECONDS:
				continue
			var fade := smoothstep(0.0, 0.053, t) * (1.0 - smoothstep(0.12, CROWN_SECONDS, t))
			_crown_mesh.set_instance_transform(crown_index, crown.pose)
			_crown_mesh.set_instance_color(crown_index, Color(0.61, 0.75, 0.84, fade))
			var shake := 1.0 if burst.kind == Kind.SHAKE else 0.0
			_crown_mesh.set_instance_custom_data(crown_index, Color(crown.seed, t / CROWN_SECONDS, shake, 0.0))
			crown_index += 1
		for drop in burst.drops:
			var time := burst.age - drop.delay
			if time <= 0.0 or time >= drop.flight:
				continue
			var offset := _drop_offset(drop, time)
			var drag := 1.0 + SPRAY_DRAG_PER_S * time
			var velocity := drop.velocity.slide(Vector3.UP) / (drag * drag) + Vector3.UP * (
				drop.velocity.y - GRAVITY * time)
			var stretch := 1.0 + minf(velocity.length() * 0.023, 0.15)
			var diameter := drop.diameter * smoothstep(0.0, 0.055, time)
			var size := Vector3(diameter, diameter * stretch, diameter)
			var alignment := Basis(Quaternion(Vector3.UP, velocity.normalized()))
			var roll := Basis(Vector3.UP, drop.shape_seed * TAU)
			var basis := (alignment * roll).scaled_local(size)
			_drop_mesh.set_instance_transform(drop_index, Transform3D(basis, burst.point + offset))
			var fade := smoothstep(0.0, 0.09, offset.y)
			_drop_mesh.set_instance_color(drop_index, Color(0.71, 0.83, 0.91, drop.opacity * fade))
			_drop_mesh.set_instance_custom_data(drop_index, Color(drop.shape_seed, time, 0.0, 0.0))
			drop_index += 1
	_drop_mesh.visible_instance_count = drop_index
	_crown_mesh.visible_instance_count = crown_index


func _reset() -> void:
	_bursts.clear()
	_previous = Vector3.INF
	_attack_reentry = false
	_drop_mesh.visible_instance_count = 0
	_crown_mesh.visible_instance_count = 0
