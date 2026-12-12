extends RefCounted
## Builds a visual skin from the authored bank caps and extrusion edges in reach space.

const EDGE_STEP_M := 0.65
const SNAP_M := 0.001
const STAGED_WORK_USEC := 8000

var waterline: float
var _character: Callable
var _far_rim: bool
var _cap := SurfaceTool.new()
var _walls: Dictionary = {}
var _inside: Dictionary = {}
var _outward: Dictionary = {}
var _hidden: Array[Node3D] = []
var _cap_faces: PackedVector3Array
var _cap_top := 0.0
var _preserve_guard_outline := false
var _rim_support: Callable


func _init(level: float, bank_character: Callable, far_rim := false) -> void:
	waterline = level
	_character = bank_character
	_far_rim = far_rim
	_cap.begin(Mesh.PRIMITIVE_TRIANGLES)


func add_guard_surfaces(branch: Node, space: Node3D, floor_y: float, staging_tree: SceneTree = null) -> void:
	_preserve_guard_outline = true
	var frame_deadline := Time.get_ticks_usec() + STAGED_WORK_USEC
	for part: MeshInstance3D in branch.find_children("*", "MeshInstance3D", true, false):
		if not part.visible:
			continue
		var pose := space.global_transform.affine_inverse() * part.global_transform
		var faces := part.mesh.get_faces()
		for i in range(0, faces.size(), 3):
			if staging_tree != null and i % 384 == 0 and Time.get_ticks_usec() >= frame_deadline:
				await staging_tree.process_frame
				frame_deadline = Time.get_ticks_usec() + STAGED_WORK_USEC
			var a := pose * faces[i]
			var b := pose * faces[i + 1]
			var c := pose * faces[i + 2]
			var normal := (c - a).cross(b - a)
			if normal.y > 0.000001:
				_add_cap(a, b, c)
			elif absf(normal.y) < 0.000001:
				var crest := PackedVector3Array()
				for p: Vector3 in [a, b, c]:
					if p.y > floor_y + SNAP_M:
						crest.append(p)
				if crest.size() == 2:
					_add_wall(crest[0], crest[1], floor_y)
		_hidden.append(part)


func add_polygon(part: CSGPolygon3D, space: Node3D, open_end := false) -> void:
	var pose := space.global_transform.affine_inverse() * part.global_transform
	var outline := PackedVector3Array()
	for p: Vector2 in part.polygon:
		outline.append(pose * Vector3(p.x, p.y, 0.0))
	var indices := Geometry2D.triangulate_polygon(part.polygon)
	for i in range(0, indices.size(), 3):
		var a := outline[indices[i]]
		var b := outline[indices[i + 1]]
		var c := outline[indices[i + 2]]
		if (c - a).cross(b - a).y > 0.0:
			_add_cap(a, b, c)
		else:
			_add_cap(a, c, b)
	var end_z := -INF
	for p in outline:
		end_z = maxf(end_z, p.z)
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		if not open_end or minf(a.z, b.z) < end_z - SNAP_M:
			_add_wall(a, b, minf(a.y, b.y) - part.depth)
	_hidden.append(part)


func finish(parent: Node3D, label: String, material: Material, rim_support := Callable(),
		staging_tree: SceneTree = null) -> void:
	_rim_support = rim_support
	var faces := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	var frame_deadline := Time.get_ticks_usec() + STAGED_WORK_USEC
	for key: Vector4i in _walls.keys():
		if staging_tree != null and Time.get_ticks_usec() >= frame_deadline:
			await staging_tree.process_frame
			frame_deadline = Time.get_ticks_usec() + STAGED_WORK_USEC
		# Shared cap edges are interior seams of the original extrusions.
		if not _inside.has(key) or _inside[key] == null:
			_walls.erase(key)
			continue
		var wall: PackedVector3Array = _walls[key]
		var direction := wall[1] - wall[0]
		var outward := Vector3(-direction.z, 0.0, direction.x).normalized()
		if outward.dot(_inside[key] - wall[0]) > 0.0:
			wall = PackedVector3Array([wall[1], wall[0], wall[2]])
			outward = -outward
			_walls[key] = wall
		_accumulate(wall[0], outward)
		_accumulate(wall[1], outward)
	for wall: PackedVector3Array in _walls.values():
		if staging_tree != null and Time.get_ticks_usec() >= frame_deadline:
			await staging_tree.process_frame
			frame_deadline = Time.get_ticks_usec() + STAGED_WORK_USEC
		_skin(faces, wall)
	faces.generate_normals()
	_cap.generate_normals()
	var mesh := _cap.commit()
	_cap_faces = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	_cap_top = mesh.get_aabb().end.y
	faces.commit(mesh)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = material
	parent.add_child(part)
	for source in _hidden:
		if source is CSGPolygon3D:
			source.layers = 0
		else:
			source.hide()


## The guide point is on the water side of the bank to dress.
func edge_near(guide: Vector3) -> Transform3D:
	var best := INF
	var result := Transform3D.IDENTITY
	for wall: PackedVector3Array in _walls.values():
		var a := wall[0]
		var b := wall[1]
		var tangent := Vector3(b.x - a.x, 0.0, b.z - a.z)
		var outward := Vector3(-tangent.z, 0.0, tangent.x).normalized()
		var t := clampf((guide - a).dot(tangent) / tangent.length_squared(), 0.0, 1.0)
		var point := a.lerp(b, t)
		var towards_guide := guide - point
		if outward.dot(towards_guide) < 0.0:
			continue
		var score := towards_guide.length_squared() + 3.0 * towards_guide.y * towards_guide.y
		if score < best:
			best = score
			result = Transform3D(Basis(Vector3.UP.cross(outward), Vector3.UP, outward), _crest(a).lerp(_crest(b), t))
	return result


func cap_height(point: Vector3, fallback_to_point := true) -> float:
	var highest := -INF
	var start := Vector3(point.x, _cap_top + 1.0, point.z)
	for i in range(0, _cap_faces.size(), 3):
		var a := _cap_faces[i]
		var b := _cap_faces[i + 1]
		var c := _cap_faces[i + 2]
		if point.x < minf(a.x, minf(b.x, c.x)) or point.x > maxf(a.x, maxf(b.x, c.x)):
			continue
		if point.z < minf(a.z, minf(b.z, c.z)) or point.z > maxf(a.z, maxf(b.z, c.z)):
			continue
		var hit: Variant = Geometry3D.ray_intersects_triangle(start, Vector3.DOWN, a, b, c)
		if hit != null:
			highest = maxf(highest, hit.y)
	return point.y if fallback_to_point and not is_finite(highest) else highest


func _point_key(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / SNAP_M), roundi(p.z / SNAP_M))


func _edge_key(a: Vector3, b: Vector3) -> Vector4i:
	var u := _point_key(a)
	var v := _point_key(b)
	if u.x > v.x or (u.x == v.x and u.y > v.y):
		return Vector4i(v.x, v.y, u.x, u.y)
	return Vector4i(u.x, u.y, v.x, v.y)


func _add_cap(a: Vector3, b: Vector3, c: Vector3) -> void:
	for p: Vector3 in [a, b, c]:
		_cap.add_vertex(_crest(p))
	for edge: Array in [[a, b, c], [b, c, a], [c, a, b]]:
		var key := _edge_key(edge[0], edge[1])
		_inside[key] = null if _inside.has(key) else edge[2]


func _add_wall(a: Vector3, b: Vector3, floor_y: float) -> void:
	if _point_key(a) != _point_key(b):
		_walls[_edge_key(a, b)] = PackedVector3Array([a, b, Vector3(0.0, floor_y, 0.0)])


func _accumulate(p: Vector3, outward: Vector3) -> void:
	var key := _point_key(p)
	_outward[key] = _outward.get(key, Vector3.ZERO) + outward


func _skin(surface: SurfaceTool, wall: PackedVector3Array) -> void:
	var a := wall[0]
	var b := wall[1]
	var count := maxi(1, ceili(a.distance_to(b) / EDGE_STEP_M))
	var left: Vector3 = _outward[_point_key(a)]
	var right: Vector3 = _outward[_point_key(b)]
	var top_a := _crest(a).y
	var top_b := _crest(b).y
	var previous := _profile(a, left.normalized(), wall[2].y, top_a)
	for step in range(1, count + 1):
		var t := float(step) / count
		var current := _profile(a.lerp(b, t), left.lerp(right, t).normalized(), wall[2].y, lerpf(top_a, top_b, t))
		for i in current.size() - 1:
			for point: Vector3 in [previous[i], current[i], previous[i + 1],
					current[i], current[i + 1], previous[i + 1]]:
				surface.add_vertex(point)
		previous = current


func _profile(crest: Vector3, outward: Vector3, bottom: float, top: float) -> PackedVector3Array:
	if _far_rim:
		return _terraced_rim(crest, outward, bottom, top)
	# Deposit width, undercut strength, and surface breakup are set per reach.
	var style: Vector3 = _character.call(crest)
	var wet := clampf(waterline, bottom + 0.05, top - 0.06)
	var notch := lerpf(top, wet, 0.54)
	var runout := minf(style.x, 0.8 * (wet - bottom))
	var scallop := (0.7 + 0.21 * sin(crest.x * 1.14 + crest.z * 0.78)
		+ 0.15 * sin(crest.z * 2.59 - crest.x * 1.62))
	var rows := PackedVector2Array([
		Vector2(0.0, top),
		Vector2((0.022 + 0.070 * style.y) * scallop, lerpf(top, notch, 0.46)),
		Vector2(0.12 * runout - style.y * scallop, notch),
		Vector2(0.20 * runout - 0.46 * style.y * scallop, lerpf(notch, wet, 0.65)),
		Vector2(0.26 * runout, wet - 0.025),
		Vector2((0.08 + 0.54 * runout) * scallop, lerpf(wet, bottom, 0.26)),
		Vector2((0.14 + runout) * scallop, lerpf(wet, bottom, 0.64)),
		Vector2(0.22 + 1.25 * runout, bottom)])
	var points := PackedVector3Array()
	for i in rows.size():
		var row := rows[i]
		var point := Vector3(crest.x, row.y, crest.z)
		if 0 < i and i < rows.size() - 1:
			point.y += (style.z * sin(crest.x * 2.1 + crest.z * 1.58 + i * 1.72)
				* minf(rows[i - 1].y - row.y, row.y - rows[i + 1].y))
		var width := row.x
		if _preserve_guard_outline:
			# Keep exposed mud inside the authored edge. Feather the toe below water.
			width = clampf(width, -0.08, maxf(0.0, width) * smoothstep(0.0, 0.36, waterline - point.y))
		point += outward * width
		points.append(point)
	return points


func _terraced_rim(crest: Vector3, outward: Vector3, bottom: float, top: float) -> PackedVector3Array:
	# Keep the rooted upper bank and wet foot in place. Break up the face between them.
	var fold := sin(crest.x * 0.58 + crest.z * 0.44) + 0.40 * sin(crest.z * 1.09 - crest.x)
	var shoulder := clampf((top - waterline) * 0.47, 0.48, 3.8) * (0.88 + 0.23 * fold)
	if _rim_support.is_valid():
		# A terrace can widen only onto the ground below it.
		var halfway := float(_rim_support.call(crest + outward * shoulder * 0.5))
		var edge := float(_rim_support.call(crest + outward * shoulder))
		if halfway <= waterline:
			shoulder = 0.0
		elif edge <= waterline:
			shoulder *= 0.5
	var rows := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 0.22), Vector2(0.27, 0.48),
		Vector2(0.38, 0.79), Vector2(0.53, 0.71), Vector2(0.65, 0.96), Vector2(0.84, 0.92), Vector2(1.0, 0.83)])
	var points := PackedVector3Array()
	for row in rows:
		var h := lerpf(top, bottom, row.x + sin(row.x * PI) * fold * 0.041)
		var width := lerpf(minf(shoulder, 0.82), shoulder, smoothstep(waterline, waterline + 2.45, h))
		points.append(Vector3(crest.x, h, crest.z) + outward * row.y * width)
	return points


func _crest(point: Vector3) -> Vector3:
	if _far_rim:
		var roll := 0.50 + 0.30 * sin(0.43 * point.x + 0.62 * point.z) + 0.18 * cos(0.83 * point.x)
		point.y += roll * smoothstep(2.0, 5.5, point.y)
		return point
	var width: float = _character.call(point).x
	var low := smoothstep(0.08, 0.22, point.y - waterline)
	low *= 1.0 - smoothstep(0.43, 0.83, point.y - waterline)
	var scallop := 0.65 + 0.25 * sin(1.06 * point.x + 0.74 * point.z)
	point.y -= low * maxf(0.0, width - 0.55) * 0.14 * scallop
	return point
