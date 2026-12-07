extends SceneTree
## Run from the project root with Godot --headless --script res://tools/bake_river_water.gd.

const River := preload("res://scenes/environment/river_water.gd")
const Guard := "res://scenes/guard_loop/main_guard.tscn"
const Opening := "res://scenes/opening/opening_sequence.tscn"
const TEXEL_M := 0.32
const CROWNS := [&"CrownLobes", &"Foliage", &"SilverLeaves", &"DetailedLeaves", &"ScannedCanopyCards"]

var _bounds: Rect2
var _size: Vector2i
var _step: Vector2
var _space: Transform3D
var _level: float
var _height: PackedFloat32Array
var _bed: PackedFloat32Array
var _canopy: PackedFloat32Array
var _contact: PackedFloat32Array
var _lee: PackedFloat32Array
var _contacts: Dictionary[Vector2i, Vector2] = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	AudioServer.set_bus_mute(0, true)
	for joined in [false, true]:
		var stage: Node3D = load(Opening if joined else Guard).instantiate()
		stage.get_node("Bay/InputGateway" if joined else "InputGateway").pose.port = 0
		root.add_child(stage)
		# Let the production nodes finish building their CSG and the mouth shoulders.
		for tick in 3:
			await physics_frame
		var result := _bake(stage, joined)
		stage.queue_free()
		if result != OK:
			quit(1)
			return
		await process_frame
	quit()


func _bake(stage: Node3D, joined: bool) -> Error:
	var guard := stage.get_node("GuardReach") if joined else stage
	var valley := guard.get_node("TerrainRoot/FloodedValleyArt") as Node3D
	var frame := stage if joined else valley
	var guard_from_field := valley.global_transform.affine_inverse() * frame.global_transform
	_space = frame.global_transform.affine_inverse()
	_bounds = River.JOINED_FIELD if joined else River.GUARD_FIELD
	_size = Vector2i((_bounds.size / TEXEL_M).ceil())
	_step = _bounds.size / Vector2(_size)
	_level = (stage.get_node("Bay/Water/Surface") if joined else guard.map.water_plane).global_position.y
	_height.resize(_size.x * _size.y)
	_height.fill(-INF)
	_bed.resize(_height.size())
	_bed.fill(-INF)
	_canopy.resize(_height.size())
	_canopy.fill(0)
	_contact.resize(_height.size())
	_contact.fill(0)
	_lee.resize(_height.size())
	_lee.fill(0)
	_contacts.clear()

	for path in ["GuardRiverbanks", "ForestedEscarpment", "FloodplainSiltBed", "DepositedSilt",
			"FarForest/LandBeyondFloodplain/Mud"]:
		_raster_ground(valley.get_node(path))
	_raster_forest(valley)
	if joined:
		var shoal := stage.get_node("WhitewoodShoalArt")
		for path in ["OpeningRiverbanks", "SculptedReturnCave", "DepositedSilt", "Forest/WhitewoodGrove/SlopingShoalSilt"]:
			_raster_ground(shoal.get_node(path))
		for path in ["Bay/Terrain/DeepBed", "Bay/Terrain/ShallowBed", "Downstream/RiverVisuals/ConnectedBanks"]:
			_raster_ground(stage.get_node(path))
		for path in ["ShoalAprons", "OpeningOutskirts"]:
			for mesh in shoal.get_node(path).find_children("*", "MeshInstance3D", true, false):
				_raster_ground(mesh)
		_raster_forest(shoal)
		for prop in [shoal.get_node("Whitewood"), shoal.get_node("WhitewoodFork")]:
			for mesh in prop.find_children("*", "MeshInstance3D", true, false):
				_trace_waterline(mesh)
	var wind := River._xz(_space.basis * valley.global_basis * River.GUARD_CURRENT).normalized()
	for point: Vector2 in _contacts.values():
		_stamp(_contact, point, Vector2(1.20, 1.20), 1.0)
		_stamp(_lee, point + wind * 1.15, Vector2(2.2, 3.0), 0.7)

	var image := Image.create(_size.x, _size.y, false, Image.FORMAT_RGBA8)
	var shore := _shore_distance()
	var seam: float = stage.downstream._seam_z if joined else 0.0
	for y in _size.y:
		for x in _size.x:
			var cell := Vector2i(x, y)
			var index := y * _size.x + x
			var point := _position(cell)
			var local := Vector3(point.x, 0.0, point.y)
			var exposure := _guard_exposure(River._xz(guard_from_field * local))
			if joined:
				var world_z := (frame.global_transform * local).z
				exposure = _opening_exposure(point).lerp(exposure, smoothstep(seam - 8.0, seam + 10.0, world_z))
			var bed_depth := clampf(_level - _bed[index], 0.0, 2.2)
			# Spread the bank's wet edge into a soft optical shelf, following its actual contour.
			var shelf := smoothstep(0.0, exposure.z, shore[index])
			var depth := minf(bed_depth, lerpf(0.10, 2.2, shelf))
			var cover := maxf(_canopy[index], smoothstep(0.08, 3.5, _height[index] - _level) * 0.91)
			var wind_zone := exposure.x * (1.0 - cover * 0.58) * lerpf(0.41, 1.0, smoothstep(0.02, 1.1, depth))
			wind_zone *= 1.0 - _lee[index] * 0.70
			var backwater := maxf(exposure.y, 0.36 * (1.0 - smoothstep(0.08, 0.90, depth)))
			var calm := lerpf(backwater * 0.75, 0.75 + 0.25 * _contact[index], smoothstep(0.06, 0.43, _contact[index]))
			image.set_pixelv(cell, Color(depth / 2.2, cover, wind_zone, calm))
	var name := "joined_water_field.res" if joined else "guard_water_field.res"
	print(name, " ", _size, " / waterline contacts ", _contacts.size())
	return ResourceSaver.save(ImageTexture.create_from_image(image), River.FIELD_DIR + name, ResourceSaver.FLAG_COMPRESS)


func _shore_distance() -> PackedFloat32Array:
	var distance := PackedFloat32Array()
	distance.resize(_height.size())
	for index in _height.size():
		distance[index] = 0.0 if _height[index] > _level + 0.045 else 8.0
	var diagonal := _step.length()
	for step: int in [1, -1]:
		var start := 0 if step > 0 else distance.size() - 1
		var end := distance.size() if step > 0 else -1
		for index: int in range(start, end, step):
			var x := index % _size.x
			@warning_ignore("integer_division")
			var y := index / _size.x
			if x - step >= 0 and x - step < _size.x:
				distance[index] = minf(distance[index], distance[index - step] + _step.x)
			if y - step >= 0 and y - step < _size.y:
				var row := index - step * _size.x
				distance[index] = minf(distance[index], distance[row] + _step.y)
				if x > 0:
					distance[index] = minf(distance[index], distance[row - 1] + diagonal)
				if x < _size.x - 1:
					distance[index] = minf(distance[index], distance[row + 1] + diagonal)
	return distance


func _guard_exposure(point: Vector2) -> Vector3:
	var nest := _patch(point, Vector2(-2.5, 4.5), Vector2(13.0, 10.0))
	var refuge := _patch(point, Vector2(-27.5, -0.5), Vector2(12.0, 8.5))
	var root_channel := _patch(point, Vector2(-24.5, -18.0), Vector2(13.0, 22.0))
	var open_water := _patch(point, Vector2(21.0, -17.0), Vector2(17.0, 25.0))
	var deadwood := _patch(point, Vector2(-2.0, -31.0), Vector2(15.0, 7.0))
	var banks := _patch(point, Vector2(8.0, -48.0), Vector2(31.0, 11.0))
	var calm := maxf(maxf(nest, refuge) * 0.89, maxf(root_channel * 0.57, deadwood * 0.47))
	var wind := clampf(0.46 + 0.52 * open_water - 0.38 * calm - 0.13 * banks, 0.14, 1.0)
	return Vector3(wind, calm, 1.2 + maxf(maxf(nest, refuge), banks) * 1.35)


func _opening_exposure(point: Vector2) -> Vector3:
	var refuge := _patch(point, Vector2(-5.0, 65.0), Vector2(7.0, 13.0))
	var shoal := _patch(point, Vector2(0.0, 0.0), Vector2(7.0, 16.0))
	var cave := _patch(point, Vector2(8.0, 49.0), Vector2(8.0, 12.0))
	var calm := maxf(refuge * 0.91, maxf(shoal * 0.56, cave * 0.68))
	return Vector3(0.53 - 0.38 * calm, calm, 1.5 + 0.8 * maxf(shoal, refuge))


func _raster_forest(group: Node3D) -> void:
	for part: MeshInstance3D in group.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		if part.name in CROWNS:
			var bounds := (_space * part.global_transform) * part.get_aabb()
			var radius := River._xz(bounds.size) * 0.50
			var crown_height := (part.global_transform * part.get_aabb()).get_center().y - _level
			if crown_height > 0.35 and radius.x > 0.30 and radius.y > 0.30:
				var weight := lerpf(0.56, 0.98, smoothstep(0.35, 4.4, crown_height))
				_stamp(_canopy, River._xz(bounds.get_center()), radius, weight)
		if part.name in [&"Bark", &"BranchBark", &"PlantStem", &"ExposedRootsAndBuriedWood"]:
			_trace_waterline(part)


func _raster_ground(part: Node3D) -> void:
	var mesh: Mesh
	var pose := part.global_transform
	if part is CSGShape3D:
		var result: Array = part.get_meshes()
		if result.size() != 2:
			return
		pose *= result[0]
		mesh = result[1]
	elif part is MeshInstance3D:
		mesh = part.mesh
	else:
		for child in part.find_children("*", "MeshInstance3D", true, false):
			_raster_ground(child)
		return
	var faces := mesh.get_faces()
	for index in range(0, faces.size(), 3):
		var a := pose * faces[index]
		var b := pose * faces[index + 1]
		var c := pose * faces[index + 2]
		_triangle(River._xz(_space * a), River._xz(_space * b), River._xz(_space * c), Vector3(a.y, b.y, c.y))


func _triangle(a: Vector2, b: Vector2, c: Vector2, heights: Vector3) -> void:
	var area := (b - a).cross(c - a)
	if absf(area) < 0.00001:
		return
	var first := _cell(a.min(b).min(c))
	var last := _cell(a.max(b).max(c))
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var offset := _position(Vector2i(x, y)) - a
			var u := offset.cross(c - a) / area
			var v := (b - a).cross(offset) / area
			if minf(u, v) >= -0.00001 and u + v <= 1.00001:
				var index := y * _size.x + x
				var y_m := heights.dot(Vector3(1.0 - u - v, u, v))
				_height[index] = maxf(_height[index], y_m)
				if y_m <= _level + 0.015:
					_bed[index] = maxf(_bed[index], y_m)


func _trace_waterline(part: MeshInstance3D) -> void:
	var pose := part.global_transform
	var bounds := pose * part.get_aabb()
	if bounds.position.y > _level or bounds.end.y < _level:
		return
	var faces := part.mesh.get_faces()
	for index in range(0, faces.size(), 3):
		var a := pose * faces[index]
		var b := pose * faces[index + 1]
		var c := pose * faces[index + 2]
		for edge: Array in [[a, b], [b, c], [c, a]]:
			if (edge[0].y < _level) != (edge[1].y < _level):
				var point: Vector3 = edge[0].lerp(edge[1], inverse_lerp(edge[0].y, edge[1].y, _level))
				var local := River._xz(_space * point)
				_contacts[Vector2i((local / 0.62).floor())] = local


func _stamp(surface: PackedFloat32Array, center: Vector2, radius: Vector2, amount: float) -> void:
	var first := _cell(center - radius)
	var last := _cell(center + radius)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var dist := ((_position(Vector2i(x, y)) - center) / radius).length()
			var index := y * _size.x + x
			surface[index] = maxf(surface[index], amount * (1.0 - smoothstep(0.22, 1.0, dist)))


func _cell(point: Vector2) -> Vector2i:
	return Vector2i(((point - _bounds.position) / _step).floor()).clamp(Vector2i.ZERO, _size - Vector2i.ONE)


func _position(cell: Vector2i) -> Vector2:
	return _bounds.position + (Vector2(cell) + Vector2(0.5, 0.5)) * _step


func _patch(point: Vector2, center: Vector2, radius: Vector2) -> float:
	return 1.0 - smoothstep(0.20, 1.0, ((point - center) / radius).length())
