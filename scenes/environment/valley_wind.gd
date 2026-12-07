extends RefCounted
## Adds wind to existing grove materials after the two reaches share world space.

const Leaf := preload("res://scenes/environment/valley_leaf.gdshader")
const Scanned := preload("res://scenes/environment/valley_scanned_leaf.gdshader")
const Crown := preload("res://scenes/environment/valley_crown.gdshader")
const Bark := preload("res://scenes/opening/art/whitewood_bark.gdshader")
const EXPOSURE := {
	"A_Nest": 0.43, "B_RootChannel": 0.49, "C_OpenWater": 1.22,
	"D_LogJunction": 0.66, "E_ErodedBank": 0.81, "F_JaguarBank": 0.90,
	"G_LeafRefuge": 0.36, "WhitewoodGrove": 0.55, "JaguarShelf": 0.81,
	"BackwaterAndReturn": 0.44, "DownstreamBanks": 0.78, "RiverSeam": 0.70,
	"FarForest": 0.82,
}


static func apply(forest: Node3D, heading: Vector2) -> void:
	var materials := {}
	var hanging_branch_meshes := {}
	for part: MeshInstance3D in forest.find_children("*", "MeshInstance3D", true, false):
		var source := part.material_override as ShaderMaterial
		var model := ""
		var group: Node = part
		while group.get_parent() != forest:
			if not group.scene_file_path.is_empty():
				model = group.scene_file_path.get_file().get_basename()
			group = group.get_parent()
		var reeds := model == "river_reeds"
		var low_leaf := model in ["aninga", "heliconia", "river_reeds"]
		var stem := reeds and part.name == &"PlantStem"
		if stem:
			source = ShaderMaterial.new()
			source.shader = Leaf
		if source == null or source.shader not in [Leaf, Scanned, Crown, Bark]:
			continue
		if source.shader == Bark and source.get_shader_parameter("whitewood"):
			continue
		var vines := part.name == &"BranchBark" and model == "river_arch"
		if vines:
			if not hanging_branch_meshes.has(part.mesh):
				hanging_branch_meshes[part.mesh] = _tag_vine_tips(part.mesh)
			part.mesh = hanging_branch_meshes[part.mesh]
		var exposure: float = EXPOSURE.get(String(group.name), 0.72)
		var key := [source if not stem else Leaf, exposure, low_leaf, reeds, stem, vines]
		if not materials.has(key):
			var finish := source.duplicate() as ShaderMaterial
			finish.set_shader_parameter("weather_wind", heading)
			finish.set_shader_parameter("wind_exposure", exposure)
			if source.shader == Leaf:
				finish.set_shader_parameter("low_leaf", low_leaf)
				finish.set_shader_parameter("reed", reeds)
				finish.set_shader_parameter("reed_stem", stem)
			elif source.shader == Bark:
				finish.set_shader_parameter("hanging_vines", vines)
			materials[key] = finish
		part.material_override = materials[key]
		part.extra_cull_margin = maxf(part.extra_cull_margin, 0.56)


static func _tag_vine_tips(mesh: ArrayMesh) -> ArrayMesh:
	# In river_arch, the six-sided hanging tubes have a 0.4-wide unwrapped
	# circumference. The limb, twig and climbing-liana tubes use other counts.
	var result := ArrayMesh.new()
	for surface in mesh.get_surface_count():
		var data := mesh.surface_get_arrays(surface)
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		var weights := PackedVector2Array()
		weights.resize(uv.size())
		for index in range(0, indices.size(), 3):
			var a := indices[index]
			var b := indices[index + 1]
			var c := indices[index + 2]
			var span := maxf(uv[a].x, maxf(uv[b].x, uv[c].x)) - minf(uv[a].x, minf(uv[b].x, uv[c].x))
			if absf(span - 0.4 / 6.0) >= 0.0001:
				continue
			for vertex in [a, b, c]:
				weights[vertex].x = smoothstep(0.0, 1.45, maxf(1.0 - uv[vertex].y, 0.0))
		data[Mesh.ARRAY_TEX_UV2] = weights
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	return result
