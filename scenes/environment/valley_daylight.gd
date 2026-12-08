extends Node
## Samples the authored water reaches to grade both production entries.

const DUSK := Vector3(1, 0, 0)
const AFTERGLOW := Vector3(0, 1, 0)
const NIGHT := Vector3(0, 0, 1)
const EDGE_M := 2.8
const TRANSITION_SECONDS := 4.0
const RESPONSE_RATE := 4.75 / TRANSITION_SECONDS # A held target reaches 95% in four seconds.
const SETTLE_EPSILON := 0.002
const OPENING_MESH_LOD_THRESHOLD := 5.0
const ForestFinish := preload("res://scenes/environment/valley_forest_finish.gd")

# Profile order also matches each local lamp's daylight envelope.
const PROFILES := [
	{
		"zenith": Color("#3d526b"), "horizon": Color("#d9a277"),
		"ambient": Color("#91aec6"), "fill": 0.70,
		"haze": Color("#536574"), "density": 0.0081, "exposure": 1.06,
		"sun": Color("#ffab64"), "energy": 1.40, "elevation": 15.0, "halo": 7.5,
		"water": Color("#879dab"), "silver": 0.92, "glow": 0.94, "width": 1.0,
		"glint": Color("#f5944e"),
	},
	{
		"zenith": Color("#294569"), "horizon": Color("#b47963"),
		"ambient": Color("#85a7c8"), "fill": 0.68,
		"haze": Color("#475e75"), "density": 0.0089, "exposure": 1.03,
		"sun": Color("#f28e54"), "energy": 0.94, "elevation": 11.0, "halo": 4.0,
		"water": Color("#7d9dbf"), "silver": 0.83, "glow": 0.47, "width": 0.63,
		"glint": Color("#df8151"),
	},
	{
		"zenith": Color("#1e3456"), "horizon": Color("#647e9e"),
		"ambient": Color("#89a9c9"), "fill": 0.72,
		"haze": Color("#3d5269"), "density": 0.0093, "exposure": 1.0,
		"sun": Color("#abc7e6"), "energy": 0.56, "elevation": 11.0, "halo": 0.7,
		"water": Color("#83a6ca"), "silver": 0.74, "glow": 0.0, "width": 0.48,
		"glint": Color("#df8151"),
	},
]

var weights := Vector3.ZERO
var _smoothed_target := Vector3.ZERO
var _last_target := Vector3.ZERO
var _spawn_generation := -1
var _mother: Node3D
var _inlet_dusk_end_z := -INF
var _nest: CollisionShape3D
var _guard_lights: Node3D
var _zone_bounds: Array[CollisionShape3D] = []
var _zone_profiles := PackedVector3Array()
var _environment: Environment
var _sky: ShaderMaterial
var _sun: DirectionalLight3D
var _toward_sun: Vector3
var _water: ShaderMaterial
var _lamps: Array[Light3D] = []
var _lamp_energies := PackedFloat32Array()
var _lod_viewport: Viewport
var _previous_mesh_lod_threshold := 1.0


func bind(camera: Camera3D, sun: DirectionalLight3D, valley: Node3D, mother: Node3D,
		zones: Node3D, guard_lights: Node3D, opening: Node3D) -> void:
	# Share within this entry's cameras, including cuts, but never mutate the source resource.
	_environment = camera.environment.duplicate()
	_environment.sky = _environment.sky.duplicate()
	_environment.sky.sky_material = _environment.sky.sky_material.duplicate()
	var water_plane: Node3D = (opening.get_node("Bay/Water/Surface") if opening != null
		else valley.get_node("../Water/FloodWater_NoCollision"))
	_environment.fog_height = water_plane.global_position.y + 1.1
	_environment.fog_height_density = 0.035
	_sky = _environment.sky.sky_material
	camera.environment = _environment
	if opening != null:
		_lod_viewport = camera.get_viewport()
		_previous_mesh_lod_threshold = _lod_viewport.mesh_lod_threshold
		_lod_viewport.mesh_lod_threshold = OPENING_MESH_LOD_THRESHOLD
	_sun = sun
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 36.0
	_sun.directional_shadow_fade_start = 0.67
	_sun.shadow_caster_mask = ForestFinish.FOREST_SHADOW_LAYER
	_mother = mother
	_guard_lights = guard_lights
	var direction: Vector2 = valley.dusk_direction
	_toward_sun = (valley.global_basis * Vector3(direction.x, 0.0, direction.y)).slide(Vector3.UP).normalized()
	_register_lamps(guard_lights)
	_register_zones(zones)
	if opening != null:
		for shot: Camera3D in [opening.get_node("Reveal/Rescue"), opening.get_node("Reveal/Jaguar")]:
			shot.environment = _environment
		_register_lamps(opening.get_node("WhitewoodShoalArt/Lighting"))
		# Carry the opening sunset into the wet front of A using the authored shoreline.
		var edge := (_nest.shape as BoxShape3D).size.z * 0.5
		var nest_front := minf(_nest.to_global(Vector3(0, 0, -edge)).z,
			_nest.to_global(Vector3(0, 0, edge)).z)
		_inlet_dusk_end_z = maxf(opening.downstream._seam_z, nest_front + EDGE_M)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_process(0.0)


func _exit_tree() -> void:
	if is_instance_valid(_lod_viewport) and _lod_viewport.mesh_lod_threshold == OPENING_MESH_LOD_THRESHOLD:
		_lod_viewport.mesh_lod_threshold = _previous_mesh_lod_threshold


func bind_water(water: ShaderMaterial, opening: Node3D) -> void:
	_water = water
	if opening != null:
		var gap: Vector3 = opening.get_node("Bay/Marks/Whitewood").global_position
		_water.set_shader_parameter("opening_sun_gap", Vector2(gap.x, gap.z))
	var nest_gap := _nest.global_position
	_water.set_shader_parameter("nest_sun_gap", Vector2(nest_gap.x, nest_gap.z))
	_apply_water()


func _process(delta: float) -> void:
	if not is_instance_valid(_mother):
		return
	var target := weights_at(_mother.global_position)
	var motor = _mother._motor
	var generation: int = motor.body.spawn_generation if motor != null else -1
	var reset_into_new_grade := generation != _spawn_generation and not target.is_equal_approx(_last_target)
	_spawn_generation = generation
	_last_target = target
	var next := weights
	if weights == Vector3.ZERO or reset_into_new_grade:
		_smoothed_target = target
		next = target
	else:
		# Two damped stages keep the displayed rate continuous when the target reverses.
		var time := RESPONSE_RATE * delta
		var decay := exp(-time)
		next = target.lerp(weights, decay) + (_smoothed_target - target) * (time * decay)
		_smoothed_target = target.lerp(_smoothed_target, decay)
		if next.distance_to(target) < SETTLE_EPSILON and _smoothed_target.distance_to(target) < SETTLE_EPSILON:
			_smoothed_target = target
			next = target
	if not next.is_equal_approx(weights):
		weights = next
		_apply()


func weights_at(position: Vector3) -> Vector3:
	var result := NIGHT
	for i in _zone_bounds.size():
		var bounds := _zone_bounds[i]
		var point := bounds.to_local(position).abs()
		var half_size := (bounds.shape as BoxShape3D).size * 0.5
		var margin := minf(half_size.x - point.x, half_size.z - point.z)
		result = result.lerp(_zone_profiles[i], smoothstep(0.0, EDGE_M, margin))
	result = _blend_forewater(result, position)
	if is_finite(_inlet_dusk_end_z):
		result = result.lerp(DUSK, 1.0 - smoothstep(_inlet_dusk_end_z, _inlet_dusk_end_z + EDGE_M, position.z))
	return result


func _blend_forewater(base: Vector3, position: Vector3) -> Vector3:
	# The navigable forewater extends beyond the gameplay boxes.
	var point := _guard_lights.to_local(position)
	var rect: Rect2 = _guard_lights.get_meta("warm_forewater")
	var offset := Vector2(point.x, point.z)
	var room := (offset - rect.position).min(rect.end - offset)
	var coverage := smoothstep(-EDGE_M, 0.0, minf(room.x, room.y))
	var span: Vector2 = _guard_lights.get_meta("afterglow_crossfade_x")
	var afterglow := smoothstep(span.x, span.y, point.x)
	return base.lerp(DUSK.lerp(AFTERGLOW, afterglow), coverage)


func _register_zones(group: Node3D) -> void:
	var zones := group.get_children().filter(func(zone): return zone.has_method("contains_point"))
	# Overlay in authored priority order; a higher priority dark reach can cover C.
	zones.sort_custom(func(a, b): return (a.zone_id > b.zone_id if a.zone_priority == b.zone_priority
		else a.zone_priority < b.zone_priority))
	for zone in zones:
		var bounds := zone.get_node("CollisionShape3D") as CollisionShape3D
		if bounds.disabled:
			continue
		_zone_bounds.append(bounds)
		match zone.zone_id:
			"A":
				_nest = bounds
				_zone_profiles.append(DUSK)
			"C":
				_zone_profiles.append(AFTERGLOW)
			_:
				_zone_profiles.append(NIGHT)


func _register_lamps(group: Node3D) -> void:
	for lamp: Light3D in group.get_children():
		if lamp.shadow_enabled:
			lamp.shadow_caster_mask = ForestFinish.FOREST_SHADOW_LAYER
		if lamp.has_meta(&"daylight_envelope"):
			_lamps.append(lamp)
			_lamp_energies.append(lamp.light_energy)


func _apply() -> void:
	_sky.set_shader_parameter("zenith_color", _color("zenith"))
	_sky.set_shader_parameter("horizon_color", _color("horizon"))
	_sky.set_shader_parameter("halo_degrees", _number("halo"))
	_sky.set_shader_parameter("sun_glow", _number("glow"))
	_environment.ambient_light_color = _color("ambient")
	_environment.ambient_light_energy = _number("fill")
	_environment.fog_light_color = _color("haze")
	_environment.fog_density = _number("density")
	_environment.tonemap_exposure = _number("exposure")
	_sun.light_color = _color("sun")
	_sun.light_energy = _number("energy")
	var elevation := deg_to_rad(_number("elevation"))
	var sun_direction := _toward_sun * cos(elevation) + Vector3.UP * sin(elevation)
	_sky.set_shader_parameter("sun_color", _sun.light_color)
	_sky.set_shader_parameter("sun_direction", sun_direction)
	_sun.look_at(_sun.global_position - sun_direction)
	for index in _lamps.size():
		var envelope: Vector3 = _lamps[index].get_meta(&"daylight_envelope")
		var energy := _lamp_energies[index] * envelope.dot(weights)
		_lamps[index].light_energy = energy
		_lamps[index].visible = energy > 0.0
	if _water != null:
		_apply_water()


func _apply_water() -> void:
	var glow := _number("glow")
	var dusk_glow: float = PROFILES[0].glow * weights.x
	_water.set_shader_parameter("sky_tint", _color("water"))
	_water.set_shader_parameter("side_tint", _color("glint"))
	_water.set_shader_parameter("sky_band", _number("silver"))
	_water.set_shader_parameter("sun_band", glow)
	_water.set_shader_parameter("nest_warmth", dusk_glow / glow if glow > 0.0 else 0.0)
	_water.set_shader_parameter("band_width", _number("width"))
	_water.set_shader_parameter("sun_height", tan(deg_to_rad(_number("elevation"))))


func _number(key: String) -> float:
	return Vector3(PROFILES[0][key], PROFILES[1][key], PROFILES[2][key]).dot(weights)


func _color(key: String) -> Color:
	return ((PROFILES[0][key] as Color) * weights.x + (PROFILES[1][key] as Color) * weights.y
		+ (PROFILES[2][key] as Color) * weights.z)
