@tool
extends Node3D
## Shared wet-forest materials and the guard instance's presentation overrides.

const Bark := preload("res://scenes/environment/valley_bark.tres")
const Mud := preload("res://scenes/environment/valley_mud.tres")
const LeafShader := preload("res://scenes/environment/valley_leaf.gdshader")
const WaterShader := preload("res://scenes/opening/art/shoal_water.gdshader")

@export var dress_guard := false
@export var dusk_gap := Vector2(35.0, -24.0)
@export var dusk_direction := Vector2(0.70, -0.71)


func _ready() -> void:
	var leaf := ShaderMaterial.new()
	leaf.shader = LeafShader
	var palmate := leaf.duplicate() as ShaderMaterial
	palmate.set_shader_parameter("palmate", true)
	var stem := StandardMaterial3D.new()
	stem.vertex_color_use_as_albedo = true
	stem.roughness = 0.76
	var pad := stem.duplicate() as StandardMaterial3D
	pad.cull_mode = BaseMaterial3D.CULL_DISABLED
	pad.roughness = 0.48
	pad.metallic_specular = 0.34
	var rear_bank := get_node("FarForest")
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		match part.name:
			&"Bark":
				part.material_override = Bark
			&"Foliage":
				part.material_override = leaf
			&"SilverLeaves":
				part.material_override = palmate
			&"PlantStem":
				part.material_override = stem
			&"WaterLeaves":
				part.material_override = pad
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			&"Mud":
				part.material_override = Mud
		if rear_bank.is_ancestor_of(part):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if dress_guard and not Engine.is_editor_hint():
		_dress_guard_terrain()


func make_river_water() -> ShaderMaterial:
	var water := ShaderMaterial.new()
	water.shader = WaterShader
	water.render_priority = -3
	water.set_shader_parameter("ripple_fade_z", Vector2(500, 501))
	var gap := to_global(Vector3(dusk_gap.x, 0.0, dusk_gap.y))
	var sightline := global_basis * Vector3(dusk_direction.x, 0.0, dusk_direction.y)
	water.set_shader_parameter("dusk_position", Vector2(gap.x, gap.z))
	water.set_shader_parameter("dusk_axis", Vector2(sightline.x, sightline.z).normalized())
	return water


func _dress_guard_terrain() -> void:
	var terrain := get_parent()
	var shell := terrain.get_node("Dressing/S00C")
	# The original crowns still supply the authored camera obstruction proxies.
	shell.get_node("FloodForest").hide()
	shell.get_node("DistantForest_VisualOnly").hide()
	for leaf: MeshInstance3D in terrain.get_node("Dressing").find_children(
			"*FloatingLeaf*", "MeshInstance3D", true, false):
		leaf.hide()

	var plane := terrain.get_node("Water/FloodWater_NoCollision") as MeshInstance3D
	var soil := Mud.duplicate() as ShaderMaterial
	soil.set_shader_parameter("waterline_y", plane.global_position.y)
	for group in ["Banks", "Islands", "RootChannels", "Boundary", "Dressing/S00C/Escarpment"]:
		_coat(terrain.get_node(group), soil)
	for proxies in ["Roots", "Logs"]:
		for body: StaticBody3D in terrain.get_node(proxies).get_children():
			body.get_node("Trunk").hide()
	plane.material_override = make_river_water()
	terrain.get_node("../Ground").hide()


func _coat(branch: Node, soil: ShaderMaterial) -> void:
	for surface: MeshInstance3D in branch.find_children("*", "MeshInstance3D", true, false):
		surface.material_override = soil
