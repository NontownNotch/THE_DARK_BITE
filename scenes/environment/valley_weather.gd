extends Node3D
## World-anchored humidity and sparse, cosmetic water contacts.

const Wind := preload("res://scenes/environment/valley_wind.gd")
const Mist := preload("res://scenes/environment/valley_mist.gdshader")
const SplashGeometry := preload("res://scenes/environment/river_splash_geometry.gd")

# Positions are measured along the existing shore. Height is relative to water.
# Each ellipsoid has X/Y/Z radii, heading in degrees, density, drift, and light through a gap.
const GUARD_MIST := [
	["NestRootPocket", Vector3(-4.7, 0.45, 5.6), Vector3(4.8, 0.90, 3.0), -18.0, 0.063, 0.022, 0.0],
	["RootChannelMouth", Vector3(-24.9, 0.82, -12.0), Vector3(3.1, 1.25, 8.0), -14.0, 0.088, 0.067, 0.0],
	["RootChannelLee", Vector3(-27.2, 0.52, -23.5), Vector3(4.0, 1.02, 5.2), 24.0, 0.079, 0.044, 0.0],
	["FarShoreOfPool", Vector3(35.0, 1.25, -25.5), Vector3(6.5, 2.4, 14.0), -28.0, 0.047, 0.31, 0.0],
	["BehindFallenLog", Vector3(-7.9, 0.64, -30.0), Vector3(6.4, 1.3, 3.3), -23.0, 0.078, 0.071, 0.0],
	["MudBankGap", Vector3(-9.8, 1.26, -46.2), Vector3(3.6, 1.4, 1.5), 43.0, 0.092, 0.13, 0.82],
	["JaguarBankGap", Vector3(22.2, 1.42, -44.5), Vector3(4.6, 1.6, 1.8), -38.0, 0.093, 0.17, 0.88],
	["RefugeRootPocket", Vector3(-29.9, 0.53, 0.8), Vector3(4.1, 1.0, 4.3), 18.0, 0.066, 0.019, 0.0],
	["WestForkLee", Vector3(-36.0, 0.74, -10.0), Vector3(5.5, 1.45, 7.0), -35.0, 0.043, 0.094, 0.0],
	["EastForkLee", Vector3(37.5, 0.62, -5.4), Vector3(4.9, 1.26, 6.8), 26.0, 0.044, 0.16, 0.0],
	["BelowTheBanks", Vector3(7.3, 0.94, -53.2), Vector3(10.0, 2.0, 4.2), 8.0, 0.041, 0.14, 0.0],
]
const OPENING_MIST := [
	["WhitewoodLee", Vector3(-5.0, 0.67, 13.2), Vector3(4.4, 1.25, 6.8), -18.0, 0.064, 0.067, 0.0],
	["ShelfLightGap", Vector3(5.0, 1.18, 30.0), Vector3(4.0, 1.6, 2.8), 28.0, 0.071, 0.14, 0.69],
	["ReedBayPocket", Vector3(-10.6, 0.51, 63.6), Vector3(4.8, 1.05, 7.0), 18.0, 0.068, 0.027, 0.0],
	["ReturnPass", Vector3(15.3, 0.65, 53.4), Vector3(3.6, 1.16, 5.3), 25.0, 0.069, 0.092, 0.0],
	["DownstreamWillows", Vector3(-12.5, 0.92, 81.0), Vector3(5.5, 1.65, 10.0), 15.0, 0.045, 0.15, 0.0],
	["MouthShoulderWest", Vector3(-10.8, 0.85, 113.0), Vector3(4.4, 1.55, 9.5), 4.0, 0.051, 0.14, 0.0],
	["MouthShoulderEast", Vector3(11.2, 0.98, 120.3), Vector3(4.0, 1.60, 9.2), -12.0, 0.052, 0.14, 0.0],
]
const DRIP_RANGE_M := 13.0
const GRAVITY := 9.8

class Drip:
	var origin: Vector3
	var period: float
	var remaining: float
	var flight: float

var _level: float
var _heading: Vector2
var _rain_impact: Callable
var _wet: Callable
var _drips: Array[Drip] = []
var _drop_batch: MultiMesh
var _haze := Color.TRANSPARENT
var _mist_materials: Array[ShaderMaterial] = []


func bind(valley: Node3D, opening: Node3D, level: float, heading: Vector2, wet: Callable, impact: Callable) -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_level = level
	_heading = heading
	_wet = wet
	_rain_impact = impact
	Wind.apply(valley, heading)
	_add_mist(valley, GUARD_MIST)
	_root_drip(valley.get_node("B_RootChannel/FirstWaterRoot"), Vector3(0.28, 0.62, 0.16), 4.7)
	_root_drip(valley.get_node("G_LeafRefuge/RefugeWaterRoot"), Vector3(0.36, 0.57, 0.08), 6.3)
	_leaf_drip(valley.get_node("B_RootChannel/FirstRootArch"), 5.1)
	_leaf_drip(valley.get_node("G_LeafRefuge/WaterEdge_3"), 4.3)
	if opening != null:
		var forest := opening.get_node("WhitewoodShoalArt/Forest") as Node3D
		Wind.apply(forest, heading)
		_add_mist(forest, OPENING_MIST)
		_root_drip(forest.get_node("WhitewoodGrove/WhitewoodRootCradle"), Vector3(0.25, 1.1, 0.22), 5.2)
		_leaf_drip(forest.get_node("BackwaterAndReturn/ReedsInLee"), 6.7)
		_leaf_drip(forest.get_node("RiverSeam/InletReeds"), 5.9)
	_drop_batch = SplashGeometry.make_batch(self, maxi(1, _drips.size()), false)


func _add_mist(space: Node3D, layout: Array) -> void:
	var unit := BoxMesh.new()
	unit.size = Vector3(2.0, 2.0, 2.0)
	for entry: Array in layout:
		var mist := MeshInstance3D.new()
		mist.name = entry[0]
		mist.mesh = unit
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var finish := ShaderMaterial.new()
		finish.shader = Mist
		finish.render_priority = -1
		finish.set_shader_parameter("density", entry[4])
		finish.set_shader_parameter("drift", entry[5])
		finish.set_shader_parameter("light_gap", entry[6])
		finish.set_shader_parameter("waterline", _level)
		finish.set_shader_parameter("heading", _heading)
		mist.material_override = finish
		add_child(mist)
		var center: Vector3 = space.to_global(entry[1])
		center.y = _level + entry[1].y
		mist.transform = Transform3D((space.global_basis.orthonormalized() *
			Basis(Vector3.UP, deg_to_rad(entry[3]))).scaled_local(entry[2]), center)
		_mist_materials.append(finish)


func _root_drip(root: Node3D, offset: Vector3, period: float) -> void:
	var origin := root.to_global(offset)
	if origin.y > _level + 0.12 and _wet.call(origin):
		_add_drip(origin, period)
		return
	var closest := Vector3.INF
	var best := INF
	for part: MeshInstance3D in root.find_children("Bark", "MeshInstance3D", true, false):
		var data := part.mesh.surface_get_arrays(0)
		var positions: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		for local in positions:
			var point := part.to_global(local)
			if point.y < _level + 0.16 or point.y > _level + 1.35:
				continue
			var distance := point.distance_squared_to(origin)
			if distance < best and _wet.call(point):
				closest = point
				best = distance
	if closest.is_finite():
		_add_drip(closest, period)


func _leaf_drip(plant: Node3D, period: float) -> void:
	var origin := Vector3.INF
	var low_height := _level + 2.6
	for part: MeshInstance3D in plant.find_children("*", "MeshInstance3D", true, false):
		if part.name not in [&"DetailedLeaves", &"Foliage"]:
			continue
		var data := part.mesh.surface_get_arrays(0)
		if not data[Mesh.ARRAY_TEX_UV] is PackedVector2Array:
			continue
		var positions: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		for index in mini(positions.size(), uv.size()):
			if uv[index].y > 0.12:
				continue
			var point := part.to_global(positions[index])
			if point.y > _level + 0.12 and point.y < low_height and _wet.call(point):
				origin = point
				low_height = point.y
	if origin.is_finite():
		_add_drip(origin, period)


func _add_drip(origin: Vector3, period: float) -> void:
	var drip := Drip.new()
	drip.origin = origin
	drip.period = period
	drip.remaining = period * (0.22 + 0.51 * fposmod(period, 1.0))
	drip.flight = sqrt(2.0 * (origin.y - _level) / GRAVITY)
	_drips.append(drip)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	if camera.environment != null and _haze != camera.environment.fog_light_color:
		_haze = camera.environment.fog_light_color
		for finish in _mist_materials:
			finish.set_shader_parameter("haze", _haze)
	var count := 0
	for drip in _drips:
		drip.remaining -= delta
		var nearby := camera.global_position.distance_squared_to(drip.origin) < DRIP_RANGE_M * DRIP_RANGE_M
		if drip.remaining <= 0.0:
			if nearby:
				_rain_impact.call(drip.origin)
			drip.remaining += drip.period
		elif nearby and drip.remaining < drip.flight:
			var fall := drip.flight - drip.remaining
			var point := drip.origin - Vector3.UP * (GRAVITY * fall * fall * 0.5)
			var size := Basis.from_scale(Vector3(0.025, 0.04 + 0.045 * fall, 0.025))
			_drop_batch.set_instance_transform(count, Transform3D(size, point))
			_drop_batch.set_instance_color(count, Color(0.65, 0.77, 0.86,
				0.69 * smoothstep(0.0, 0.035, point.y - _level)))
			_drop_batch.set_instance_custom_data(count, Color(0.2, fall, 0.0))
			count += 1
	_drop_batch.visible_instance_count = count
