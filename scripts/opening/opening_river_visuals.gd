extends Node3D
## One continuous bed and shore surface where the two reaches meet.

# Each section gives downstream distance, west/east waterline offsets, and dry crest height.
@export var bank_sections: PackedVector4Array
@export var bed_depth_m := Vector2(0.90, 1.55)
# Tree values are bank offset, distance downstream of the seam, and visual scale.
@export var bank_trees: Dictionary
@export var downstream_bank_color := Color("#2b4641")
@export var downstream_bed_color := Color("#203c48")
@export var show_blockout_reeds := true

const FOREST_PATH := "Dressing/S00C/DistantForest_VisualOnly"
const BANK_COLUMNS := 12
const MOUTH_SHOULDERS := preload("res://assets/environment/flooded_valley/river_mouth_shoulders.glb")
const RiverWater := preload("res://scenes/environment/river_water.gd")
const ThreatLight := preload("res://scenes/environment/valley_threat_light.gd")
const BankLight := preload("res://scenes/opening/art/river_mouth_light.gdshader")
const SHOULDER_END_M := 9.8

var _bank_contour := PackedVector3Array()


func arrange_forest(terrain: Node3D, seam: Vector3) -> void:
	# The valley has its own inlet gap in terrain space. Its full grove is
	# already carried by the terrain transform, including the forest behind it.
	if terrain.has_node("FloodedValleyArt"):
		return
	var forest := terrain.get_node(FOREST_PATH) as Node3D
	var forest_pose := forest.transform
	var branch := forest.get_parent_node_3d()
	while branch != terrain:
		forest_pose = branch.transform * forest_pose
		branch = branch.get_parent_node_3d()
	forest_pose = terrain.transform * forest_pose
	var forest_space := forest_pose.affine_inverse()
	for tree: Node3D in forest.get_children():
		var placement: Variant = bank_trees.get(String(tree.name))
		if placement is Vector3:
			var foot := seam + Vector3(placement.x, _crest_at(placement.y), placement.y)
			tree.position = forest_space * foot
			tree.scale *= placement.z
			continue
		var position := forest_pose * tree.position
		# This outer scenery was built to face an exterior edge. Leave the opening clear.
		if position.z >= seam.z + bank_sections[0].x and position.z <= seam.z + 1.5 \
				and position.x >= seam.x - 18.0 and position.x <= seam.x + 23.0:
			tree.free()


func build(opening_water: MeshInstance3D, guard_water: MeshInstance3D, opening_terrain: Node3D,
		props: Node3D, seam: Vector3, backdrop: Color) -> void:
	var bank := opening_terrain.get_node("WestBank") as CSGPolygon3D
	var bed := opening_terrain.get_node("DeepBed") as CSGPolygon3D
	var join_start := seam + Vector3.BACK * bank_sections[0].x
	for part: CSGPolygon3D in [bank, opening_terrain.get_node("EastBank"), bed]:
		_trim_at_join(part, join_start)
	var opening_bounds := opening_water.global_transform * opening_water.get_aabb()
	var guard_bounds := guard_water.global_transform * guard_water.get_aabb()
	var surface := MeshInstance3D.new()
	surface.name = &"ConnectedWater"
	var grid := ArrayMesh.new()
	_add_water_grid(grid, opening_bounds, guard_bounds, opening_bounds.position.z, seam.z, seam.y)
	_add_water_grid(grid, guard_bounds, opening_bounds, seam.z, guard_bounds.end.z, seam.y)
	surface.mesh = grid
	surface.material_override = opening_water.get_active_material(0)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(surface)
	opening_water.hide()
	guard_water.hide()
	var mesh := _build_banks(opening_bounds, seam, (bank.material as StandardMaterial3D).albedo_color,
		(bed.material as StandardMaterial3D).albedo_color, bed.global_position.y, backdrop)
	var riverbed := StaticBody3D.new()
	riverbed.name = "RiverMouthTerrain"
	riverbed.collision_layer = bank.collision_layer | bed.collision_layer
	riverbed.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	riverbed.add_child(shape)
	add_child(riverbed)
	_plant_inlet(props, seam)


func _trim_at_join(part: CSGPolygon3D, join: Vector3) -> void:
	var cut := part.to_local(join).y
	var clipped := PackedVector2Array()
	var previous := part.polygon[-1]
	for point in part.polygon:
		if (point.y >= cut) != (previous.y >= cut):
			clipped.append(previous.lerp(point, inverse_lerp(previous.y, point.y, cut)))
		if point.y >= cut:
			clipped.append(point)
		previous = point
	part.polygon = clipped


func _add_water_grid(mesh: ArrayMesh, bounds: AABB, neighbor: AABB, start_z: float, end_z: float, height: float) -> void:
	var step := RiverWater.SURFACE_GRID_M
	var west := bounds.position.x
	var east := bounds.end.x
	# Both sides use the same vertices along their shared edge, including the narrower reach's ends.
	var x := PackedFloat32Array([west, east])
	for column in range(floori(west / step) + 1, ceili(east / step)):
		x.append(column * step)
	for edge in [neighbor.position.x, neighbor.end.x]:
		if edge > west and edge < east and not x.has(edge):
			x.append(edge)
	x.sort()
	var stride := x.size()
	var rows := ceili((end_z - start_z) / step)
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	vertices.resize(stride * (rows + 1))
	indices.resize((stride - 1) * rows * 6)
	var local := global_transform.affine_inverse()
	var face := 0
	for row in rows + 1:
		var z := lerpf(start_z, end_z, float(row) / rows)
		for column in stride:
			var corner := row * stride + column
			vertices[corner] = local * Vector3(x[column], height, z)
			if row < rows and column < stride - 1:
				indices[face] = corner
				indices[face + 1] = corner + 1
				indices[face + 2] = corner + stride
				indices[face + 3] = corner + 1
				indices[face + 4] = corner + stride + 1
				indices[face + 5] = corner + stride
				face += 6
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


func _build_banks(opening_bounds: AABB, seam: Vector3, bank_color: Color, bed_color: Color,
		upstream_bed_y: float, backdrop: Color) -> Mesh:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	for section in bank_sections:
		var z := seam.z + section.x
		var west := seam.x + section.y
		var east := seam.x + section.z
		var blend := smoothstep(bank_sections[0].x, bank_sections[-1].x, section.x)
		var dry := bank_color.lerp(downstream_bank_color, blend)
		var wet := bed_color.lerp(downstream_bed_color, blend)
		var shelf := wet.lerp(dry, 0.40)
		var crest := seam.y + section.w
		var depth := lerpf(upstream_bed_y + 0.02, seam.y - bed_depth_m.x,
			smoothstep(bank_sections[0].x, 0.0, section.x))
		depth = lerpf(depth, seam.y - bed_depth_m.y, smoothstep(2.3, bank_sections[-1].x, section.x))
		var ledge := minf(crest, seam.y - 0.31)
		var edge_height := minf(crest, seam.y)
		var dry_slope := lerpf(edge_height, crest, 0.60)
		var apron := smoothstep(bank_sections[0].x, bank_sections[2].x, section.x)
		points.append_array(PackedVector3Array([
			Vector3(minf(opening_bounds.position.x, west - 3.1), crest, z),
			Vector3(west - 2.6, crest, z), Vector3(west - 0.8, dry_slope, z), Vector3(west, edge_height, z),
			Vector3(west + lerpf(0.04, 0.62, apron), ledge, z),
			Vector3(west + lerpf(0.08, 1.58, apron), depth, z),
			Vector3(east - lerpf(0.08, 1.48, apron), depth, z),
			Vector3(east - lerpf(0.04, 0.58, apron), ledge, z),
			Vector3(east, edge_height, z), Vector3(east + 0.85, dry_slope, z),
			Vector3(east + 2.8, crest, z), Vector3(maxf(opening_bounds.end.x, east + 3.1), crest, z)]))
		var submerged := clampf(section.w / minf(-0.001, bank_sections[-1].w), 0.0, 1.0)
		for swatch: Color in [dry, dry, dry.lerp(shelf, 0.16), shelf, shelf, wet,
				wet, shelf, shelf, dry.lerp(shelf, 0.16), dry, dry]:
			colors.append(swatch.lerp(backdrop, submerged))
	var material := ShaderMaterial.new()
	material.shader = BankLight
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var visible := SurfaceTool.new()
	visible.begin(Mesh.PRIMITIVE_TRIANGLES)
	var upstream := Plane(Vector3.BACK, seam.z)
	var downstream := Plane(Vector3.FORWARD, -(seam.z + SHOULDER_END_M))
	var waterline := Plane(Vector3.UP, seam.y)
	_bank_contour = points
	for row in bank_sections.size() - 1:
		for column in BANK_COLUMNS - 1:
			var upper := row * BANK_COLUMNS + column
			var lower := upper + BANK_COLUMNS
			for triangle: Array in [[upper, upper + 1, lower], [upper + 1, lower + 1, lower]]:
				var corners: Array = []
				for index: int in triangle:
					surface.add_vertex(to_local(points[index]))
					corners.append([points[index], colors[index]])
				# The sculpted shoulders replace the first downstream segment of the visual bed.
				_draw_bank(visible, _clip_bank(corners, upstream))
				_draw_bank(visible, _clip_bank(_clip_bank(corners, downstream), waterline))
	visible.generate_normals()
	var banks := _add_mesh("ConnectedBanks", visible, material) as ArrayMesh
	_add_shoulder_surface(banks, material)
	return surface.commit()


func _add_shoulder_surface(banks: ArrayMesh, material: Material) -> void:
	var model := MOUTH_SHOULDERS.instantiate()
	var shoulders := model.get_node("RiverMouthShoulders") as MeshInstance3D
	var arrays := shoulders.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in vertices.size():
		vertices[i] = to_local(shoulders.transform * vertices[i])
		var depth := smoothstep(0.0, 1.0, -vertices[i].y)
		colors.append(downstream_bank_color.lerp(downstream_bed_color, depth))
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	banks.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	banks.surface_set_material(banks.get_surface_count() - 1, material)
	model.free()


func _clip_bank(corners: Array, boundary: Plane) -> Array:
	if corners.is_empty():
		return []
	var clipped: Array = []
	var previous: Array = corners[-1]
	var prior_distance := boundary.distance_to(previous[0])
	for current: Array in corners:
		var distance := boundary.distance_to(current[0])
		if (prior_distance < 0.0 and distance > 0.0) or (prior_distance > 0.0 and distance < 0.0):
			var t := inverse_lerp(prior_distance, distance, 0.0)
			clipped.append([previous[0].lerp(current[0], t), previous[1].lerp(current[1], t)])
		if distance <= 0.0:
			clipped.append(current)
		previous = current
		prior_distance = distance
	return clipped


func _draw_bank(surface: SurfaceTool, corners: Array) -> void:
	for i in range(1, corners.size() - 1):
		for corner: Array in [corners[0], corners[i], corners[i + 1]]:
			surface.set_color(corner[1])
			surface.add_vertex(to_local(corner[0]))


func bank_ledge(side: int, row: int) -> Transform3D:
	# The dressing follows the same section used by the visible mesh and its collider.
	var column := 2 if side < 0 else 9
	var point := _bank_contour[row * BANK_COLUMNS + column]
	var along := (_bank_contour[(row + 1) * BANK_COLUMNS + column]
		- _bank_contour[(row - 1) * BANK_COLUMNS + column])
	var across := _bank_contour[row * BANK_COLUMNS + column - side] - point
	var out := Vector3(across.x, 0.0, across.z).normalized()
	var up := along.cross(across).normalized()
	if up.y < 0.0:
		up = -up
	return Transform3D(Basis(up.cross(out).normalized(), up, out).orthonormalized(), point)


func _crest_at(distance: float) -> float:
	for index in range(1, bank_sections.size()):
		var before := bank_sections[index - 1]
		var after := bank_sections[index]
		if distance <= after.x:
			return lerpf(before.w, after.w, clampf(inverse_lerp(before.x, after.x, distance), 0.0, 1.0))
	return bank_sections[-1].w


func _plant_inlet(props: Node3D, seam: Vector3) -> void:
	for outlet in ["OutletLeft", "OutletRight"]:
		props.get_node(outlet).hide()
	if not show_blockout_reeds:
		return
	var reed := props.get_node("MouthReed1") as MeshInstance3D
	for index in range(2, bank_sections.size() - 2, 2):
		var section := bank_sections[index]
		for side in [-1.0, 1.0]:
			var edge := section.y if side < 0.0 else section.z
			for stem in 4:
				var tuft := MeshInstance3D.new()
				tuft.mesh = reed.mesh
				props.add_child(tuft)
				tuft.global_position = seam + Vector3(edge + side * (0.25 + 0.14 * stem),
					0.32 + section.w * 0.25, section.x + side * 0.65 + (stem - 1.5) * 0.27)
				tuft.scale = Vector3(0.56, 0.65 + 0.12 * stem, 0.56)
				tuft.rotation = Vector3(0.10 * (stem - 1), 0.75 * stem, 0.08 * side * (stem - 2))


func _add_mesh(mesh_name: String, surface: SurfaceTool, material: Material) -> Mesh:
	var part := MeshInstance3D.new()
	part.name = mesh_name
	part.mesh = surface.commit()
	part.material_override = material
	part.layers = ThreatLight.RECEIVER_LAYER
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(part)
	return part.mesh
