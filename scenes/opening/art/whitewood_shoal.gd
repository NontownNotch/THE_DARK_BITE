extends Node3D
## Dressing for the opening's Bay and the continuous river mouth.

const Bark := preload("res://scenes/environment/valley_bark.tres")
const RiverbankShell := preload("res://scenes/environment/riverbank_shell.gd")
const RiverbankDetails := preload("res://scenes/environment/riverbank_details.gd")
const ReturnCaveSkin := preload("res://scenes/opening/art/return_cave_skin.gd")
const RiverWater := preload("res://scenes/environment/river_water.gd")
const Finish := preload("res://scenes/environment/valley_forest_finish.gd")

@export var mud: ShaderMaterial
@export var whitewood: ShaderMaterial
@export var embedded_tree_ground_y: Dictionary[String, float]
@export var embedded_bank_placements: Dictionary[String, Vector3]
var water: ShaderMaterial


func _ready() -> void:
	var opening := get_parent()
	if not opening.staged_start:
		opening.ready.connect(dress_opening, CONNECT_ONE_SHOT)


func dress_opening(staged_start := false) -> void:
	var opening := get_parent()
	# The joined bed and water exist by the time the opening's ready signal fires.
	var river = opening.get_node("Downstream/RiverVisuals")
	var surface := river.get_node("ConnectedWater") as MeshInstance3D
	var level := opening.get_node("Bay/Water/Surface").global_position.y as float
	var soil := mud.duplicate() as ShaderMaterial
	soil.set_shader_parameter("waterline_y", level)
	var bark := Bark.duplicate() as ShaderMaterial
	bark.set_shader_parameter("waterline_y", level)
	var bleached := whitewood.duplicate() as ShaderMaterial
	bleached.set_shader_parameter("waterline_y", level)

	for dressing: Node3D in [$ShoalAprons, $OpeningOutskirts]:
		for mesh: MeshInstance3D in dressing.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = soil
	var props := opening.get_node("Bay/Props")
	_replace_wood(props.get_node("Whitewood"), $Whitewood, bleached)
	_replace_wood(props.get_node("WhitewoodFork"), $WhitewoodFork, bleached)
	for prop: Node in props.get_children():
		if prop is MeshInstance3D and String(prop.name).contains("Reed"):
			prop.hide()

	if staged_start:
		await get_tree().process_frame
	var terrain := opening.get_node("Bay/Terrain")
	var bank := RiverbankShell.new(to_local(Vector3(0.0, level, 0.0)).y, _bank_character)
	bank.add_polygon(terrain.get_node("WestBank"), self, true)
	bank.add_polygon(terrain.get_node("EastBank"), self, true)
	for part in ["NorthwestBank", "JaguarShelf", "RefugeBed"]:
		bank.add_polygon(terrain.get_node(part), self)
	bank.finish(self, "OpeningRiverbanks", soil)
	if staged_start:
		await get_tree().process_frame
	for region: Node3D in [$Forest/WhitewoodGrove, $Forest/JaguarShelf, $Forest/BackwaterAndReturn]:
		Finish.seat_along_bank(region, self, bank)
	Finish.plant_banks(self, bank, [
		[Vector2(-5.6, 9.5), 1.13], [Vector2(4.9, 15.4), 0.91],
		[Vector2(-5.0, 20.8), 1.12], [Vector2(3.75, 32.6), 0.82],
		[Vector2(17.1, 51.7), 0.88], [Vector2(-11.2, 63.5), 1.08],
		[Vector2(-13.8, 81.0), 0.98], [Vector2(3.9, 91.0), 0.71],
	])
	await ReturnCaveSkin.mount(self, terrain.get_node("MudBank"), terrain.get_node("MudRidge"), soil, staged_start)
	if staged_start:
		await get_tree().process_frame
	_coat_ground(terrain.get_node("ShallowBed"), soil, 0.66, true)
	_coat_ground(terrain.get_node("DeepBed"), soil, 0.92)
	_dress_shore(bank, river, soil, bark)

	if staged_start:
		await get_tree().process_frame
	var valley := opening.get_node("GuardReach/TerrainRoot/FloodedValleyArt")
	var river_water = RiverWater.mount(surface, valley, opening.downstream.guard, opening, opening.downstream._seam_z)
	water = river_water.material
	var banks := river.get_node("ConnectedBanks") as MeshInstance3D
	banks.material_override = soil
	var guard_forest := valley.get_node("FarForest")
	_trim_guard_skirt(guard_forest.get_node("LandBeyondFloodplain/Mud"),
		(banks.global_transform * banks.get_aabb()).end.z)
	for tree_name: String in embedded_tree_ground_y:
		var tree := guard_forest.get_node_or_null(NodePath(tree_name)) as Node3D
		if tree != null:
			tree.position.y = embedded_tree_ground_y[tree_name]
	for path: String in embedded_bank_placements:
		var plant := valley.get_node_or_null(NodePath(path)) as Node3D
		if plant != null:
			plant.position = embedded_bank_placements[path]


func _trim_guard_skirt(skirt: MeshInstance3D, river_end_z: float) -> void:
	# The standalone guard backdrop wraps around its front. In the join the upstream
	# arc would pass through the opening over the old east bank and the new shoulders.
	var faces := skirt.mesh.get_faces()
	var result := SurfaceTool.new()
	result.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, faces.size(), 3):
		var kept := PackedVector3Array()
		var previous := faces[i + 2]
		var previous_z := (skirt.global_transform * previous).z
		for corner in range(i, i + 3):
			var current := faces[corner]
			var current_z := (skirt.global_transform * current).z
			if (previous_z >= river_end_z) != (current_z >= river_end_z):
				kept.append(previous.lerp(current, inverse_lerp(previous_z, current_z, river_end_z)))
			if current_z >= river_end_z:
				kept.append(current)
			previous = current
			previous_z = current_z
		for j in range(1, kept.size() - 1):
			for p: Vector3 in [kept[0], kept[j], kept[j + 1]]:
				result.add_vertex(p)
	result.generate_normals()
	skirt.mesh = result.commit()


func _bank_character(point: Vector3) -> Vector3:
	var reach := Vector2(point.x, point.z)
	var jaguar := 1.0 - smoothstep(2.0, 7.0, reach.distance_to(Vector2(4.9, 30.7)))
	var refuge := 1.0 - smoothstep(3.0, 11.0, reach.distance_to(Vector2(-10.6, 65.3)))
	var cave := 1.0 - smoothstep(3.0, 14.0, reach.distance_to(Vector2(18.0, 50.6)))
	return Vector3(0.57 + 0.53 * refuge - 0.29 * cave, 0.10 + 0.69 * jaguar + 0.19 * cave,
		0.16 + 0.28 * jaguar + 0.17 * cave)


func _dress_shore(bank, river, soil: Material, bark: Material) -> void:
	var details := RiverbankDetails.new()
	var jaguar: Transform3D = bank.edge_near(Vector3(3.85, 0.57, 31.4))
	details.root_lip(jaguar, 3.35, 0.19, 0.57, 10)
	details.root_lip(bank.edge_near(Vector3(4.52, 0.57, 34.2)), 1.82, 0.11, 0.55, 6)
	details.root_lip(bank.edge_near(Vector3(-4.80, 0.55, 11.7)), 1.74, 0.12, 0.41, 5)
	details.root_lip(bank.edge_near(Vector3(18.59, 0.55, 53.8)), 1.83, 0.10, 0.44, 6)
	var refuge: Transform3D = bank.edge_near(Vector3(-11.0, 0.55, 64.5))
	details.root_lip(refuge, 2.35, 0.136, 0.46, 6)
	details.backwater(refuge, 1.24, 738)
	details.backwater(refuge.translated_local(Vector3(1.65, 0.0, 0.0)), 0.64, 310)
	for side in [-1, 1]:
		var edge: Transform3D = global_transform.affine_inverse() * river.bank_ledge(side, 5)
		details.root_lip(edge, 1.48, 0.095, 0.27, 4)
		details.driftwood(edge, 1.32)
		var wet_ledge: Transform3D = global_transform.affine_inverse() * river.bank_ledge(side, 8)
		details.root_lip(wet_ledge, 1.68, 0.11, 0.36, 4)
		details.litter(wet_ledge.translated_local(Vector3(0.28 * side, 0.01, -0.20)), 0.53, 90 + side)
	details.mount(self, soil, bark)


func _replace_wood(anchor: MeshInstance3D, replacement: Node3D, material: Material) -> void:
	replacement.global_transform = anchor.global_transform * replacement.transform
	for part: MeshInstance3D in replacement.find_children("*", "MeshInstance3D", true, false):
		part.material_override = material
	anchor.hide()


func _coat_ground(ground: CSGPolygon3D, soil: ShaderMaterial, bed_mix: float, hide_proxy := false) -> void:
	var coating := soil.duplicate() as ShaderMaterial
	coating.set_shader_parameter("bed_mix", bed_mix)
	coating.set_shader_parameter("hide_proxy", hide_proxy)
	ground.material_override = coating
