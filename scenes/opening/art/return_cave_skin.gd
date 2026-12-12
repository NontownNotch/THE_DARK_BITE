extends RefCounted
## Rounds the rendered cave from the same three extrusions used by the Bay's CSG.

const STEP_M := 0.28
const CORNERS := [Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(1, 1, 0), Vector3i(0, 1, 0),
	Vector3i(0, 0, 1), Vector3i(1, 0, 1), Vector3i(1, 1, 1), Vector3i(0, 1, 1)]
const TETRAHEDRA := [[0, 5, 1, 6], [0, 1, 2, 6], [0, 2, 3, 6],
	[0, 3, 7, 6], [0, 7, 4, 6], [0, 4, 5, 6]]


static func mount(parent: Node3D, bank: CSGPolygon3D, ridge: CSGPolygon3D,
		soil: Material, staged_start := false) -> void:
	var cut := bank.get_node("CaveCut") as CSGPolygon3D
	var footprints: Array[PackedVector2Array] = []
	var heights: Array[Vector2] = []
	var bounds := AABB(parent.to_local(bank.global_position), Vector3.ZERO)
	for part: CSGPolygon3D in [bank, ridge, cut]:
		var pose := parent.global_transform.affine_inverse() * part.global_transform
		var foot := PackedVector2Array()
		var levels := Vector2((pose * Vector3(0.0, 0.0, -part.depth)).y, pose.origin.y)
		for point in part.polygon:
			var p := pose * Vector3(point.x, point.y, 0.0)
			foot.append(Vector2(p.x, p.z))
			if part != cut:
				bounds = bounds.expand(p).expand(Vector3(p.x, levels.x, p.z))
		footprints.append(foot)
		heights.append(levels)
	bounds = bounds.grow(0.56)
	var arrays: Array = []
	if staged_start:
		var worker := Thread.new()
		if worker.start(_mesh_arrays.bind(bounds, footprints, heights)) == OK:
			var join_on_exit := func() -> void: worker.wait_to_finish()
			parent.tree_exiting.connect(join_on_exit, CONNECT_ONE_SHOT)
			while worker.is_alive():
				await parent.get_tree().process_frame
			parent.tree_exiting.disconnect(join_on_exit)
			arrays = worker.wait_to_finish()
	if arrays.is_empty():
		arrays = _mesh_arrays(bounds, footprints, heights)
	# Only the main thread creates the rendering resource and attaches it.
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var skin := MeshInstance3D.new()
	skin.name = &"SculptedReturnCave"
	skin.mesh = mesh
	skin.material_override = soil
	parent.add_child(skin)
	bank.layers = 0
	ridge.layers = 0


static func _mesh_arrays(bounds: AABB, footprints: Array[PackedVector2Array], heights: Array[Vector2]) -> Array:
	var count := Vector3i((bounds.size / STEP_M).ceil()) + Vector3i.ONE
	var samples := PackedFloat32Array()
	samples.resize(count.x * count.z * count.y)
	var stride := count.x * count.z
	for z in count.z:
		for x in count.x:
			var p := Vector2(bounds.position.x + STEP_M * x, bounds.position.z + STEP_M * z)
			var wall := _signed_distance(footprints[0], p)
			var lip := _signed_distance(footprints[1], p)
			var cut := _signed_distance(footprints[2], p)
			var lift := 0.09 * sin(p.x * 1.47 + p.y * 0.68) + 0.067 * sin(p.y * 2.38 - p.x)
			# Break the exposed end face seen from downstream. The low cave cut retains its clearance.
			var shoulder := smoothstep(66.8, 72.3, p.y) * smoothstep(-1.9, 3.4, p.x)
			var fold := shoulder * (0.30 + 0.21 * sin(p.x * 1.39 + p.y * 0.43))
			for y in count.y:
				var index := x + z * count.x + y * stride
				var h := bounds.position.y + STEP_M * y
				var shelf := smoothstep(0.28, 2.5, h)
				samples[index] = _distance(h, wall + fold * shelf, lip + fold, cut,
					lift - 0.29 * shoulder, heights, shoulder)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in count.y - 1:
		for z in count.z - 1:
			for x in count.x - 1:
				var origin := x + z * count.x + y * stride
				var signed := PackedFloat32Array()
				var inside := 0
				for corner: Vector3i in CORNERS:
					var distance := samples[origin + corner.x + corner.z * count.x + corner.y * stride]
					signed.append(distance)
					inside += int(distance < 0.0)
				if inside == 0 or inside == 8:
					continue
				var point := bounds.position + Vector3(x, y, z) * STEP_M
				for tetra: Array in TETRAHEDRA:
					_emit_tetra(surface, point, tetra, signed)
	surface.generate_normals()
	surface.index()
	return surface.commit_to_arrays()


static func _signed_distance(polygon: PackedVector2Array, p: Vector2) -> float:
	var best := INF
	var previous := polygon[-1]
	for point in polygon:
		var closest := Geometry2D.get_closest_point_to_segment(p, previous, point)
		best = minf(best, p.distance_squared_to(closest))
		previous = point
	return sqrt(best) * (-1.0 if Geometry2D.is_point_in_polygon(p, polygon) else 1.0)


static func _distance(h: float, wall: float, lip: float, cut: float, lift: float,
		heights: Array[Vector2], shoulder: float) -> float:
	var alcoves := (0.11 + 0.11 * sin(h * 3.7 + lift * 9.0)) * smoothstep(0.0, 1.1, h)
	var surface_levels := heights[0] - Vector2(0.0, 0.46 * shoulder)
	var mud := _rounded_prism(wall + alcoves + lift * 0.90, h, surface_levels, 0.38 + 0.40 * shoulder)
	var crest := _rounded_prism(lip + lift * 0.8, h - lift, heights[1], 0.12 + 0.23 * shoulder)
	var ceiling := heights[2].y + 0.14 + 0.49 * smoothstep(0.06, 1.54, -cut)
	var opening := _rounded_prism(cut - 0.11 + lift * 0.19, h, Vector2(heights[2].x, ceiling), 0.15)
	return _smooth_max(-_smooth_max(-mud, -crest, 0.16), -opening, 0.19)


static func _rounded_prism(foot: float, h: float, levels: Vector2, radius: float) -> float:
	var q := Vector2(foot, maxf(levels.x - h, h - levels.y)) + Vector2.ONE * radius
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius


static func _smooth_max(a: float, b: float, radius: float) -> float:
	var bevel := maxf(radius - absf(a - b), 0.0)
	return maxf(a, b) + bevel * bevel / (4.0 * radius)


static func _emit_tetra(surface: SurfaceTool, origin: Vector3, tetra: Array, signed: PackedFloat32Array) -> void:
	var inside: Array[int] = []
	var outside: Array[int] = []
	for corner: int in tetra:
		if signed[corner] < 0.0:
			inside.append(corner)
		else:
			outside.append(corner)
	if inside.is_empty() or outside.is_empty():
		return
	var outward := Vector3(CORNERS[outside[0]] - CORNERS[inside[0]])
	if inside.size() == 2:
		var a := _edge(origin, inside[0], outside[0], signed)
		var b := _edge(origin, inside[0], outside[1], signed)
		var c := _edge(origin, inside[1], outside[1], signed)
		var d := _edge(origin, inside[1], outside[0], signed)
		_face(surface, a, b, c, outward)
		_face(surface, a, c, d, outward)
	else:
		var solo := inside if inside.size() == 1 else outside
		var others := outside if inside.size() == 1 else inside
		_face(surface, _edge(origin, solo[0], others[0], signed), _edge(origin, solo[0], others[1], signed),
			_edge(origin, solo[0], others[2], signed), outward)


static func _edge(origin: Vector3, a: int, b: int, signed: PackedFloat32Array) -> Vector3:
	var first: int = mini(a, b)
	var second: int = maxi(a, b)
	var t := signed[first] / (signed[first] - signed[second])
	return origin + Vector3(CORNERS[first]).lerp(Vector3(CORNERS[second]), t) * STEP_M


static func _face(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var normal := (c - a).cross(b - a)
	if normal.length_squared() < 0.000000000001:
		return
	surface.add_vertex(a)
	surface.add_vertex(b if normal.dot(outward) > 0.0 else c)
	surface.add_vertex(c if normal.dot(outward) > 0.0 else b)
