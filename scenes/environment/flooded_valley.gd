@tool
extends Node3D
## Shared wet-forest materials and the guard instance's presentation overrides.

const Bark := preload("res://scenes/environment/valley_bark.tres")
const Mud := preload("res://scenes/environment/valley_mud.tres")
const LeafShader := preload("res://scenes/environment/valley_leaf.gdshader")
const ScannedLeaf := preload("res://scenes/environment/valley_scanned_leaf.tres")
const CrownShader := preload("res://scenes/environment/valley_crown.gdshader")
const RiverWater := preload("res://scenes/environment/river_water.gd")
const RiverbankShell := preload("res://scenes/environment/riverbank_shell.gd")
const RiverbankDetails := preload("res://scenes/environment/riverbank_details.gd")
const SilhouetteTree := preload("res://assets/environment/flooded_valley/silhouette_tree.glb")
const Finish := preload("res://scenes/environment/valley_forest_finish.gd")

@export var dress_guard := false
@export var dusk_gap := Vector2(35.0, -24.0)
@export var dusk_direction := Vector2(0.90, 0.44)

var staged_start := false


func _ready() -> void:
	if not staged_start:
		dress_for_entry()


func dress_for_entry() -> void:
	var water_path := "../Water/FloodWater_NoCollision" if dress_guard else "../../Bay/Water/Surface"
	var water_plane := get_node_or_null(water_path) as Node3D
	var level := water_plane.global_position.y if water_plane != null else 0.0
	var bark := Bark.duplicate() as ShaderMaterial
	bark.set_shader_parameter("waterline_y", level)
	var mud := Mud.duplicate() as ShaderMaterial
	mud.set_shader_parameter("waterline_y", level)
	var leaf := ShaderMaterial.new()
	leaf.shader = LeafShader
	var palmate := leaf.duplicate() as ShaderMaterial
	palmate.set_shader_parameter("palmate", true)
	var close_leaf := leaf.duplicate() as ShaderMaterial
	close_leaf.set_shader_parameter("waxy", true)
	var crown := ShaderMaterial.new()
	crown.shader = CrownShader
	var stem := StandardMaterial3D.new()
	stem.vertex_color_use_as_albedo = true
	stem.roughness = 0.76
	var pad := stem.duplicate() as StandardMaterial3D
	pad.cull_mode = BaseMaterial3D.CULL_DISABLED
	pad.roughness = 0.63
	pad.metallic_specular = 0.21
	var rear_bank := get_node("FarForest")
	var fallen_log := get_node_or_null("D_LogJunction/WindthrownRootPlate/ScannedBreak")
	var dead_bark := bark.duplicate() as ShaderMaterial
	dead_bark.set_shader_parameter("whitewood", true)
	var channel_bark := bark.duplicate() as ShaderMaterial
	channel_bark.set_shader_parameter("crevice_strength", 1.6)
	dead_bark.set_shader_parameter("crevice_strength", 1.6)
	var root_channel := get_node_or_null("B_RootChannel")
	var log_junction := get_node_or_null("D_LogJunction")
	var fern_finish: StandardMaterial3D
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		match part.name:
			&"Bark", &"BranchBark":
				part.material_override = bark
				if ((root_channel != null and root_channel.is_ancestor_of(part))
						or (log_junction != null and log_junction.is_ancestor_of(part))):
					part.material_override = channel_bark
			&"Foliage":
				part.material_override = leaf
			&"DetailedLeaves":
				part.material_override = close_leaf
			&"ScannedLeaves", &"ScannedLeafSprays", &"ScannedCanopyCards":
				part.material_override = ScannedLeaf
			&"CrownLobes":
				part.material_override = crown
			&"SilverLeaves":
				part.material_override = palmate
			&"PlantStem":
				part.material_override = stem
			&"WaterLeaves":
				part.material_override = pad
				part.global_position.y -= 0.018
			&"Mud":
				part.material_override = mud
		if String(part.name).begins_with("fern_02_"):
			if fern_finish == null:
				fern_finish = part.get_active_material(0).duplicate() as StandardMaterial3D
				fern_finish.albedo_color = Color(0.69, 0.72, 0.69)
			part.material_override = fern_finish
		Finish.set_mesh_budget(part, rear_bank)
		if fallen_log != null and fallen_log.is_ancestor_of(part):
			part.material_override = dead_bark
	if dress_guard and not Engine.is_editor_hint():
		await _dress_guard_terrain(mud, bark, crown)
		var guard := get_parent().get_parent()
		if guard._opening == null:
			guard.ready.connect(func(): RiverWater.mount(water_plane, self, guard), CONNECT_ONE_SHOT)
	if not Engine.is_editor_hint():
		Finish.hang_canopy_shadows(self, rear_bank)
		# The join seats the trees and assigns their wind materials before batching.
		Finish.batch_forest.call_deferred(self, rear_bank)


func _dress_guard_terrain(soil: ShaderMaterial, bark: ShaderMaterial, crown: ShaderMaterial) -> void:
	var terrain := get_parent()
	var shell := terrain.get_node("Dressing/S00C")
	# The original crowns still supply the authored camera obstruction proxies.
	shell.get_node("FloodForest").hide()
	shell.get_node("DistantForest_VisualOnly").hide()
	terrain.get_node("Dressing/S03Cover").hide()
	for floating_leaf: MeshInstance3D in terrain.get_node("Dressing").find_children(
			"*FloatingLeaf*", "MeshInstance3D", true, false):
		floating_leaf.hide()

	var plane := terrain.get_node("Water/FloodWater_NoCollision") as MeshInstance3D
	var riverbank := RiverbankShell.new(to_local(plane.global_position).y, _bank_character)
	var staging_tree := get_tree() if staged_start else null
	for group in ["Banks", "Islands", "RootChannels", "Boundary"]:
		await riverbank.add_guard_surfaces(terrain.get_node(group), self, -1.8, staging_tree)
	await riverbank.finish(self, "GuardRiverbanks", soil, Callable(), staging_tree)
	if staged_start:
		await get_tree().process_frame
	var rim := RiverbankShell.new(riverbank.waterline, _bank_character, true)
	await rim.add_guard_surfaces(shell.get_node("Escarpment"), self, -2.5, staging_tree)
	await rim.finish(self, "ForestedEscarpment", soil, riverbank.cap_height.bind(false), staging_tree)
	_break_rim_silhouette(rim, bark, crown)
	_add_silt_bed(plane, soil)
	if staged_start:
		await get_tree().process_frame
	_dress_guard_shore(riverbank, shell.get_node("WetlandDetail"), soil, bark)
	_finish_guard_shore(riverbank)
	for proxies in ["Roots", "Logs"]:
		for body: StaticBody3D in terrain.get_node(proxies).get_children():
			body.get_node("Trunk").hide()
	terrain.get_node("../Ground").hide()


func _break_rim_silhouette(rim: RiverbankShell, bark: Material, crown: Material) -> void:
	# The south rim is seen end-on across D. Place crowns only where its original land remains.
	var grove := get_node("FarForest")
	for i in range(-10, 11):
		var foot := Vector3(i * 3.24 + sin(float(i) * 1.43) * 0.88, 0.0, 0.0)
		for depth in range(11, 21):
			foot.z = depth + 0.52 * cos(float(i) * 0.93)
			foot.y = rim.cap_height(foot)
			if foot.y >= 3.0:
				break
		if foot.y < 3.0:
			continue
		var tree := SilhouetteTree.instantiate() as Node3D
		grove.add_child(tree)
		tree.position = grove.to_local(to_global(foot))
		tree.rotation.y = i * 2.40
		var spread := 0.55 + 0.14 * sin(float(i) * 1.07 + 0.58)
		tree.scale = Vector3(spread, spread * (0.93 + 0.24 * cos(float(i) * 0.67)), spread)
		for part: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
			match part.name:
				&"CrownLobes":
					part.material_override = crown
				&"ScannedCanopyCards":
					part.material_override = ScannedLeaf
				_:
					part.material_override = bark
			Finish.set_mesh_budget(part, grove)


func _finish_guard_shore(bank: RiverbankShell) -> void:
	for region: Node3D in get_children():
		if not String(region.name).contains("_") or region.name == &"FarForest":
			continue
		Finish.seat_along_bank(region, self, bank)
	Finish.plant_banks(self, bank, [
		[Vector2(-9.2, 5.0), 0.73], [Vector2(6.8, 6.1), 0.85],
		[Vector2(-24.2, -10.6), 1.27], [Vector2(-26.1, -14.3), 1.14],
		[Vector2(-25.4, -20.7), 1.31], [Vector2(-23.2, -22.7), 1.0],
		[Vector2(-32.9, -9.8), 1.15], [Vector2(-32.0, -4.5), 1.28],
		[Vector2(34.4, -13.8), 0.89], [Vector2(36.7, -8.2), 1.06],
		[Vector2(-7.5, -32.5), 0.77], [Vector2(-13.6, -39.7), 0.87],
		[Vector2(-12.6, -46.0), 0.57], [Vector2(21.0, -42.9), 0.75],
		[Vector2(9.2, -50.2), 0.79], [Vector2(2.5, -52.2), 1.0],
		[Vector2(-28.3, 1.5), 0.92], [Vector2(-29.7, 3.3), 1.05],
	])


func _bank_character(point: Vector3) -> Vector3:
	var reach := Vector2(point.x, point.z)
	var nest := reach.distance_to(Vector2(-0.5, 4.0))
	var refuge := reach.distance_to(Vector2(-29.0, -0.8))
	var deposit := 1.0 - smoothstep(4.0, 13.5, minf(nest, refuge))
	var wide := smoothstep(8.0, 28.0, point.x) * smoothstep(-37.0, -20.0, point.z)
	var root_channel := (1.0 - smoothstep(-14.0, -6.0, point.x)) * smoothstep(-42.0, -29.0, point.z)
	var scour := (1.0 - smoothstep(3.0, 9.0,
		reach.distance_to(Vector2(25.0, -44.7)))) * 0.82
	scour += (1.0 - smoothstep(2.0, 9.0, reach.distance_to(Vector2(-13.2, -47.8)))) * 0.59
	var deposition := 0.46 + 0.75 * wide + 0.47 * deposit - 0.27 * root_channel
	return Vector3(deposition, 0.09 + 0.22 * root_channel + scour, 0.16 + 0.29 * scour)


func _add_silt_bed(water_plane: MeshInstance3D, soil: Material) -> void:
	var river_bounds := water_plane.get_aabb()
	var bed := MeshInstance3D.new()
	bed.name = &"FloodplainSiltBed"
	var plane := PlaneMesh.new()
	plane.size = Vector2(river_bounds.size.x, river_bounds.size.z)
	bed.mesh = plane
	bed.material_override = soil
	bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bed)
	bed.position = to_local(water_plane.global_position)
	bed.position.y = -1.798


func _dress_guard_shore(bank: RiverbankShell, wetland: Node3D, soil: Material, bark: Material) -> void:
	var details := RiverbankDetails.new()
	for body: StaticBody3D in wetland.find_children("*", "StaticBody3D", false, false):
		var blockout := body.get_node("VisibleSolid") as MeshInstance3D
		if not blockout.mesh is CylinderMesh:
			blockout.material_override = soil
			continue
		var cylinder := blockout.mesh as CylinderMesh
		details.fallen_timber(global_transform.affine_inverse() * blockout.global_transform,
			cylinder.height, maxf(cylinder.bottom_radius, cylinder.top_radius))
		blockout.hide()
	var nest: Transform3D = bank.edge_near(Vector3(-5.8, 0.25, 4.2))
	var refuge: Transform3D = bank.edge_near(Vector3(-29.9, 0.25, 0.7))
	details.root_lip(nest, 1.55, 0.12, 0.28, 4)
	details.root_lip(refuge, 1.95, 0.13, 0.25, 4)
	var ground := bank.cap_height.bind(false)
	details.backwater(nest, 0.58, 112, ground)
	details.backwater(refuge.translated_local(Vector3(0.66, 0.0, 0.0)), 0.91, 902, ground)
	for guide: Vector3 in [Vector3(-23.9, 0.25, -14.2), Vector3(-25.4, 0.25, -18.8)]:
		var slot: Transform3D = bank.edge_near(guide)
		details.root_lip(slot, 1.4, 0.115, 0.45, 6)
		details.litter(slot.translated_local(Vector3(0.05, 0.0, -0.27)), 0.57, 48)
	var lee: Transform3D = bank.edge_near(Vector3(-8.0, 0.25, -31.5))
	details.driftwood(lee, 1.65)
	details.branch_imprint(lee, ground)
	details.litter(lee.translated_local(Vector3(0.27, 0.0, -0.45)), 0.8, 285)
	details.root_lip(bank.edge_near(Vector3(-10.9, 0.25, -46.4)), 2.35, 0.13, 0.61, 7)
	details.root_lip(bank.edge_near(Vector3(21.1, 0.25, -44.1)), 3.15, 0.19, 0.54, 9)
	details.root_lip(bank.edge_near(Vector3(23.6, 0.25, -41.9)), 1.60, 0.10, 0.49, 6)
	details.mount(self, soil, bark)
