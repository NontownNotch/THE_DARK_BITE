extends RefCounted
## Closed cross-sections give the spray thickness from every angle.

const SURFACE := preload("res://scenes/environment/action_splash_sheet.gdshader")
const RINGS := 12
const SIDES := 10


static func make_batch(owner: Node3D, capacity: int, crown: bool) -> MultiMesh:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.use_custom_data = true
	batch.mesh = _mesh(crown)
	batch.instance_count = capacity
	batch.visible_instance_count = 0
	var material := ShaderMaterial.new()
	material.shader = SURFACE
	material.set_shader_parameter("rising_water", crown)
	material.render_priority = -2
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.extra_cull_margin = 4.0 if crown else 0.0
	owner.add_child(instance)
	return batch


static func _mesh(crown: bool) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := RINGS if crown else 8
	var sides := SIDES if crown else 8
	for ring in rings:
		for side in sides:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0),
					Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]:
				var along := float(ring + corner.x) / rings
				var around := float(side + corner.y) / sides
				var angle := TAU * around
				var profile := pow(maxf(sin(PI * along), 0.0), 0.68)
				var radius := profile * (0.49 - 0.25 * along)
				var bend := 0.21 * along * along - 0.057
				var thickness := 0.83
				var height := 1.42 * (along - 0.5)
				if crown:
					radius = profile
					bend = 0.0
					thickness = 1.0
					height = along
				mesh.set_uv(Vector2(along, around))
				mesh.add_vertex(Vector3(cos(angle) * radius + bend, height, sin(angle) * radius * thickness))
	mesh.generate_normals()
	return mesh.commit()
