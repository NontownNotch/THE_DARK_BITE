extends RefCounted
## Small, deterministic deposits and anchored wood built in the bank's local frame.

const LEAF_COLORS := [Color("#675034"), Color("#80603a"), Color("#51432a"), Color("#786544")]
const PUDDLE_SIZE := Vector2(0.82, 0.53)
const RADIAL_STEPS := 24

var _wood := SurfaceTool.new()
var _silt := SurfaceTool.new()
var _leaves := SurfaceTool.new()
var _water := SurfaceTool.new()


func _init() -> void:
	for surface: SurfaceTool in [_wood, _silt, _leaves, _water]:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func root_lip(edge: Transform3D, spread: float, radius: float, drop: float, forks: int) -> void:
	var a := Vector3(-spread * 0.54, -0.06, -0.46)
	var b := Vector3(-spread * 0.24, 0.025, -0.11)
	var c := Vector3(spread * 0.04, -drop * 0.32, 0.055)
	var d := Vector3(spread * 0.34, -drop * 0.63, 0.035)
	var e := Vector3(spread * 0.57, -drop * 0.31, -0.28)
	_tube(edge, [a, b, c, d, e], [radius * 1.2, radius, radius * 0.76, radius * 0.47, radius * 0.13])
	for index in forks:
		var t := (index + 1.0) / (forks + 1.0)
		var joint := c.lerp(d, t)
		var direction := 1.0 if index % 2 == 0 else -1.0
		var tip := joint + Vector3(0.26 * direction, -drop * (0.36 + 0.36 * t), -0.11)
		var middle := joint.lerp(tip, 0.51) + Vector3(0.03, 0.0, 0.055)
		_tube(edge, [joint, middle, tip], [radius * 0.24, radius * 0.13, radius * 0.025])


func driftwood(edge: Transform3D, width: float) -> void:
	for index in 4:
		var along := width * (0.29 * index - 0.53)
		var a := Vector3(along, -0.012, -0.23 - 0.09 * index)
		var b := a + Vector3(width * 0.21, 0.024, -0.19)
		var c := b + Vector3(width * 0.23, -0.026, 0.135)
		_tube(edge, [a, b, c], [0.034 - 0.004 * index, 0.025 - 0.004 * index, 0.003])


func fallen_timber(pose: Transform3D, length_m: float, radius: float) -> void:
	var thick := Vector3(0.0, -0.43 * length_m, 0.0)
	var middle := Vector3(radius * 0.26, 0.07 * length_m, radius * -0.19)
	var thin := Vector3(-radius * 0.19, 0.48 * length_m, radius * 0.32)
	_tube(pose, [thick - Vector3.UP * (length_m * 0.06), thick, middle, thin],
		[radius * 0.58, radius, radius * 0.85, radius * 0.15])
	for side in [-1.0, 1.0]:
		var fork := middle + Vector3(radius * 0.82 * side, 0.10 * length_m, radius * 0.37)
		var tip := fork + Vector3(radius * 0.75 * side, 0.085 * length_m, 0.0)
		_tube(pose, [middle, fork, tip], [radius * 0.35, radius * 0.23, radius * 0.06])


func branch_imprint(edge: Transform3D) -> void:
	# A silt ridge on each side of the compressed branch track.
	var last := PackedVector3Array()
	for index in 13:
		var x := index / 12.0
		var fold := sin(x * PI)
		var width := lerpf(0.24, 0.09, x)
		var center := Vector3(1.48 * (x - 0.5), 0.004, -0.48 + 0.11 * sin(4.2 * x))
		var points := PackedVector3Array([
			edge * (center + Vector3(0.0, 0.0, -width)),
			edge * (center + Vector3(0.0, 0.075 * fold, -width * 0.42)),
			edge * center,
			edge * (center + Vector3(0.0, 0.042 * fold, width * 0.49)),
			edge * (center + Vector3(0.0, 0.0, width))])
		if not last.is_empty():
			for j in points.size() - 1:
				_triangle(_silt, last[j], points[j], points[j + 1])
				_triangle(_silt, last[j], points[j + 1], last[j + 1])
		last = points


func root_plate(pose: Transform3D) -> void:
	# Soil retained between the existing root disk and the torn root tips.
	var pivot := Vector3(3.71, 0.88, -0.11)
	for index in 7:
		var turn := index * 2.39996
		var scatter := 0.15 + index * 0.13
		var center := pivot + Vector3(-0.07, cos(turn) * scatter, sin(turn) * scatter)
		var tip := center + Vector3(0.33 - 0.021 * index, 0.025, -0.015)
		for side in 9:
			var a := _clod_edge(center, index, side)
			var b := _clod_edge(center, index, side + 1)
			_triangle(_silt, pose * tip, pose * b, pose * a)


func _clod_edge(center: Vector3, clod: int, side: int) -> Vector3:
	var turn := TAU * float(side % 9) / 9.0
	var radius := 0.28 + 0.075 * sin(3.0 * turn + clod) - 0.014 * clod
	return center + Vector3(-0.1 + 0.09 * sin(turn * 2.0), radius * cos(turn), radius * sin(turn))


func backwater(edge: Transform3D, size: float, seed_value: int, ground := Callable()) -> void:
	var pool := edge.translated_local(Vector3(0.0, 0.0, -0.72 * size))
	var bed := pool.origin.y
	if ground.is_valid():
		bed = float(ground.call(pool.origin))
		for index in RADIAL_STEPS:
			var inner := _pool_edge(index, size)
			bed = maxf(bed, float(ground.call(pool * inner)))
			bed = maxf(bed, float(ground.call(pool * (inner * 0.56))))
	var fill := bed - pool.origin.y + 0.019
	var center := Vector3.UP * fill
	for index in RADIAL_STEPS:
		var a := _pool_edge(index, size)
		var b := _pool_edge(index + 1, size)
		_triangle(_water, pool * center, pool * (a + center), pool * (b + center))
		var high_a := a * 1.22 + Vector3.UP * (fill + 0.026 + 0.013 * sin(index * 1.47))
		var high_b := b * 1.22 + Vector3.UP * (fill + 0.026 + 0.013 * sin((index + 1) % RADIAL_STEPS * 1.47))
		var outer_a := pool * (a * 1.58)
		var outer_b := pool * (b * 1.58)
		if ground.is_valid():
			outer_a.y = ground.call(outer_a)
			outer_b.y = ground.call(outer_b)
		outer_a.y += 0.003
		outer_b.y += 0.003
		_triangle(_silt, pool * (a + center - Vector3.UP * 0.013), pool * high_a, pool * high_b)
		_triangle(_silt, pool * (a + center - Vector3.UP * 0.013), pool * high_b,
			pool * (b + center - Vector3.UP * 0.013))
		_triangle(_silt, pool * high_a, outer_a, outer_b)
		_triangle(_silt, pool * high_a, outer_b, pool * high_b)
	var trapped := pool.translated_local(Vector3(0.39 * size, fill + 0.024, -0.45 * size))
	litter(trapped, size, seed_value)
	# A curled fragment breaks back out of the fine sediment at the berm.
	_leaf(pool, Vector3(-0.28 * size, fill + 0.014, -0.50 * size), 0.82, 0.28 * size, LEAF_COLORS[1], 0.045)


func litter(edge: Transform3D, size: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for index in 19:
		var center := Vector3(rng.randfn(0.0, 0.21), rng.randf_range(0.004, 0.018),
			rng.randfn(-0.09, 0.125)) * size
		center.x = clampf(center.x, -size * 0.55, size * 0.55)
		var length := size * rng.randf_range(0.065, 0.23)
		_leaf(edge, center, rng.randf_range(-PI, PI), length, LEAF_COLORS[index % LEAF_COLORS.size()],
			rng.randf_range(0.008, 0.029))


func mount(parent: Node3D, mud: Material, bark: Material) -> void:
	var leaves := StandardMaterial3D.new()
	leaves.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaves.vertex_color_use_as_albedo = true
	leaves.roughness = 0.72
	var pools := StandardMaterial3D.new()
	pools.albedo_color = Color("#233032")
	pools.roughness = 0.18
	pools.metallic_specular = 0.62
	_mount_part(parent, &"ExposedRootsAndBuriedWood", _wood, bark)
	_mount_part(parent, &"DepositedSilt", _silt, mud)
	_mount_part(parent, &"ShelteredLeafLitter", _leaves, leaves)
	_mount_part(parent, &"StillBackwaters", _water, pools)


func _mount_part(parent: Node3D, label: StringName, surface: SurfaceTool, material: Material) -> void:
	surface.generate_normals()
	if surface == _wood:
		surface.generate_tangents()
	var mesh := surface.commit()
	if mesh.get_surface_count() == 0:
		return
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = material
	if surface == _water:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)


func _pool_edge(index: int, size: float) -> Vector3:
	var turn := TAU * (index % RADIAL_STEPS) / RADIAL_STEPS
	var radius := (0.86 + 0.12 * sin(3.0 * turn + 0.6) + 0.08 * cos(5.0 * turn)) * size
	return Vector3(cos(turn) * PUDDLE_SIZE.x, 0.0, sin(turn) * PUDDLE_SIZE.y) * radius


func _leaf(edge: Transform3D, center: Vector3, turn: float, length: float, color: Color, curl: float) -> void:
	var pose := edge * Transform3D(Basis(Vector3.UP, turn), center)
	var back := pose * Vector3(-length * 0.47, -0.018, 0.0)
	var tip := pose * Vector3(length * 0.54, curl * 0.72, 0.0)
	var rib := pose * Vector3(length * 0.03, curl, 0.0)
	var left := pose * Vector3(-length * 0.07, curl * 0.28, length * 0.19)
	var right := pose * Vector3(length * 0.02, curl * 0.14, -length * 0.22)
	_leaves.set_color(color)
	_triangle(_leaves, back, left, rib)
	_triangle(_leaves, rib, left, tip)
	_leaves.set_color(color.darkened(0.22))
	_triangle(_leaves, back, rib, right)
	_triangle(_leaves, rib, tip, right)


func _tube(edge: Transform3D, axis: Array, radii: Array) -> void:
	const SIDES := 9
	var points := PackedVector3Array()
	var uvs := PackedVector2Array()
	var distance := 0.0
	for ring in axis.size():
		var center: Vector3 = axis[ring]
		if ring > 0:
			distance += center.distance_to(axis[ring - 1])
		var direction: Vector3 = axis[mini(ring + 1, axis.size() - 1)] - axis[maxi(0, ring - 1)]
		var across := direction.normalized().cross(Vector3.FORWARD).normalized()
		var up := across.cross(direction.normalized()).normalized()
		for side in SIDES + 1:
			var fraction := float(side) / SIDES
			var angle := TAU * fraction
			var ridge := 1.0 + 0.095 * sin(4.0 * angle + ring * 0.72)
			var radial := across * cos(angle) + up * sin(angle) * 0.77
			points.append(edge * (center + radial * radii[ring] * ridge))
			uvs.append(Vector2(fraction, distance / 1.2))
	var stride := SIDES + 1
	for ring in axis.size() - 1:
		for side in SIDES:
			var a := ring * stride + side
			for i in [a, a + 1, a + stride, a + 1, a + stride + 1, a + stride]:
				_wood.set_color(Color(0.82, 0.76, 0.67))
				_wood.set_uv(uvs[i])
				_wood.add_vertex(points[i])


func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for point in [a, b, c]:
		surface.add_vertex(point)
