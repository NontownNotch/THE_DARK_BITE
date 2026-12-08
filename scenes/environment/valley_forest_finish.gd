extends RefCounted
## Bank contact and distance budgets used by both flooded-forest entrances.

const Aroid := preload("res://assets/environment/flooded_valley/aninga.glb")
const ScannedLeaf := preload("res://scenes/environment/valley_scanned_leaf.tres")
const LeafShader := preload("res://scenes/environment/valley_leaf.gdshader")
const TREE_CELL_M := 14.0
const NEAR_TREE_CELL_M := 9.0
const CANOPY_MESH_NAMES := [&"ScannedLeaves", &"SilverLeaves"]
const BATCH_PARTS := [&"Bark", &"BranchBark", &"ScannedLeaves", &"ScannedLeafSprays",
	&"CrownLobes", &"ScannedCanopyCards", &"SilverLeaves", &"PlantStem", &"DetailedLeaves", &"CanopyShade"]
# Render layer 14. Water uses layer 15 and juvenile silhouette cameras use 16–20.
const FOREST_SHADOW_LAYER := 1 << 13


static func set_mesh_budget(part: MeshInstance3D, rear: Node) -> void:
	var distant := rear.is_ancestor_of(part)
	var thin_detail := part.name in [&"ScannedLeafSprays", &"DetailedLeaves", &"WaterLeaves"] \
		or String(part.name).begins_with("fern_02_")
	var canopy := part.name in CANOPY_MESH_NAMES
	if distant or thin_detail or canopy:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if distant or canopy:
		part.lod_bias = 0.35 if distant else 0.55
	if not distant and part.name == &"Bark" and part.get_aabb().size.y > 4.0:
		part.layers |= FOREST_SHADOW_LAYER
	if distant and part.name == &"ScannedCanopyCards":
		# Keep the edge of the first tree line. Behind it the opaque mass is enough.
		var tree_name := String(part.get_parent().name)
		if not tree_name.begins_with("Outer_0_") and not tree_name.begins_with("RiverRear_"):
			part.hide()


static func hang_canopy_shadows(forest: Node3D, rear: Node3D) -> void:
	var volume := SphereMesh.new()
	volume.radius = 0.5
	volume.height = 1.0
	volume.radial_segments = 8
	volume.rings = 4
	var lobes := SurfaceTool.new()
	var lobe_size := Basis.from_scale(Vector3(0.53, 0.62, 0.68))
	for side in [-1.0, 1.0]:
		lobes.append_from(volume, 0, Transform3D(lobe_size, Vector3(side * 0.175, 0.08, side * 0.10)))
	var silhouette := lobes.commit()
	for part: MeshInstance3D in forest.find_children("*", "MeshInstance3D", true, false):
		if part.name not in CANOPY_MESH_NAMES or rear.is_ancestor_of(part):
			continue
		var box := part.get_aabb()
		if box.size.x < 2.4 or box.size.y < 1.3:
			continue
		# A few rounded volumes preserve broad canopy shade without replaying leaf cards per light.
		var proxy := MeshInstance3D.new()
		proxy.name = &"CanopyShade"
		proxy.mesh = silhouette
		proxy.layers = FOREST_SHADOW_LAYER
		proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		part.get_parent_node_3d().add_child(proxy, true)
		proxy.transform = part.transform * Transform3D(Basis.from_scale(box.size), box.get_center())


static func batch_forest(forest: Node3D, rear: Node3D) -> void:
	# The headless water-field baker reads the authored crown instances directly.
	if DisplayServer.get_name() == "headless":
		return
	var forest_from_world := forest.global_transform.affine_inverse()
	var cells := {}
	for part: MeshInstance3D in forest.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or part.mesh == null or part.get_child_count() != 0:
			continue
		if part.name not in BATCH_PARTS and not String(part.name).begins_with("fern_02_"):
			continue
		var distant := rear.is_ancestor_of(part)
		var size := TREE_CELL_M if distant else NEAR_TREE_CELL_M
		var point := forest_from_world * part.global_position
		var cell := Vector2i(floori(point.x / size), floori(point.z / size))
		var key := [distant, cell, part.mesh, part.material_override, part.cast_shadow, part.layers, part.lod_bias]
		if not cells.has(key):
			cells[key] = []
		cells[key].append(part)
	for parts: Array in cells.values():
		if parts.size() > 1:
			_batch_cell(forest, parts, forest_from_world)


static func _batch_cell(forest: Node3D, parts: Array, forest_from_world: Transform3D) -> void:
	var sample: MeshInstance3D = parts[0]
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = sample.mesh
	multimesh.instance_count = parts.size()
	var bounds := AABB()
	for index in parts.size():
		var part: MeshInstance3D = parts[index]
		var pose := forest_from_world * part.global_transform
		multimesh.set_instance_transform(index, pose)
		var part_bounds := pose * part.get_aabb()
		bounds = part_bounds if index == 0 else bounds.merge(part_bounds)
		part.hide()
	multimesh.custom_aabb = bounds.grow(0.6)
	var batch := MultiMeshInstance3D.new()
	batch.name = &"ForestInstances"
	batch.multimesh = multimesh
	batch.material_override = sample.material_override
	batch.cast_shadow = sample.cast_shadow
	batch.layers = sample.layers
	batch.lod_bias = sample.lod_bias
	forest.add_child(batch, true)


static func seat_along_bank(region: Node3D, space: Node3D, bank: RefCounted) -> void:
	for plant: Node3D in region.get_children():
		var name_text := String(plant.name)
		if name_text.contains("Victoria") or name_text.contains("WaterRoot") \
				or name_text.contains("Drowned") or name_text.contains("Log") \
				or name_text.contains("RootPlate") or name_text.contains("MudAnd") \
				or name_text.contains("Snag"):
			continue
		var foot := space.to_local(plant.global_position)
		var cap: float = bank.cap_height(foot, false)
		# Deeply planted trees already meet the bank. Close small gaps at the foot.
		if is_finite(cap) and foot.y > cap - 0.04 and absf(cap - foot.y) < 0.8:
			foot.y = cap - 0.065
			plant.global_position = space.to_global(foot)
		if plant.scene_file_path.ends_with("/canopy_tree.glb"):
			# Repeated bank trees stay on their surveyed centres. Vary crown shoulders and lean.
			var phase := foot.x * 0.86 + foot.z * 1.37
			plant.scale *= Vector3(1.0 + 0.13 * sin(phase), 1.0 + 0.17 * cos(phase),
				1.0 + 0.15 * cos(phase * 0.74))
			plant.rotation.y += 0.38 * sin(phase * 1.56)
			plant.rotation.z += 0.045 * cos(phase * 0.88)


static func plant_banks(space: Node3D, bank: RefCounted, stations: Array) -> void:
	var leaf := ShaderMaterial.new()
	leaf.shader = LeafShader
	leaf.set_shader_parameter("low_leaf", true)
	var stem := StandardMaterial3D.new()
	stem.vertex_color_use_as_albedo = true
	stem.roughness = 0.8
	var group := Node3D.new()
	group.name = &"BankUnderstory"
	space.add_child(group)
	for index in stations.size():
		var xz: Vector2 = stations[index][0]
		var size: float = stations[index][1]
		var guide := Vector3(xz.x, bank.waterline, xz.y)
		var ledge: Transform3D = bank.edge_near(guide)
		if Vector2(guide.x - ledge.origin.x, guide.z - ledge.origin.z).length() > 3.7:
			continue
		var position := ledge * Vector3(sin(index * 1.43) * 0.6, 0.0, -0.82 - 0.28 * cos(index * 1.21))
		var cap: float = bank.cap_height(position, false)
		if not is_finite(cap):
			continue
		position.y = cap - 0.055
		plant_at(group, position, size, index * 2.41, leaf, stem)


static func plant_at(group: Node3D, foot: Vector3, size: float, yaw: float,
		leaf: Material, stem: Material) -> void:
	var plant := Aroid.instantiate() as Node3D
	group.add_child(plant, true)
	plant.position = foot
	plant.rotation.y = yaw
	plant.scale = Vector3(size * 1.12, size, size * 0.84)
	for part: MeshInstance3D in plant.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override = stem if part.name == &"PlantStem" else (
			ScannedLeaf if part.name == &"ScannedLeaves" else leaf)
