extends Node3D
## Articulated silhouette only; no authored animal skeleton or animation.
var collision_preview: MeshInstance3D

func build(profile: AnimalProfile) -> void:
	var body := profile.body_size_m
	box("Torso", body, Vector3.ZERO, profile.placeholder_color)
	box("Head", profile.head_extent_m, Vector3(0, 0, -(body.z + profile.head_extent_m.z) / 2), profile.placeholder_color)
	box("Tail", Vector3(body.x / 3, body.y / 2, profile.tail_length_m),
		Vector3(0, 0, (body.z + profile.tail_length_m) / 2), profile.placeholder_color)
	for side in [-1, 1]:
		for end in [-1, 1]:
			box("Limb_%s_%s" % [side, end], profile.limb_size_m,
				Vector3(side * body.x / 2, -body.y / 2, end * body.z / 3), profile.placeholder_color)
	collision_preview = box("LogicalCollisionPreview", body, Vector3.ZERO, Color(0.2, 1, 0.8, 0.2))
	collision_preview.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	collision_preview.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	collision_preview.visible = false
	var label := Label3D.new()
	label.text = "%s PLACEHOLDER\nP05 motion gait / 0 bones" % profile.species_id
	label.position.y = body.y + profile.limb_size_m.y
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func box(part_name: String, size_m: Vector3, offset_m: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var shape := BoxMesh.new()
	shape.size = size_m
	part.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	part.material_override = material
	part.position = offset_m
	add_child(part)
	return part
