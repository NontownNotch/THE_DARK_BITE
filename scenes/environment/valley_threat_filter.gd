extends MeshInstance3D
## Composites the active V06 tints over the river and beneath canvas UI.

const FILTER_SHADER := preload("res://scenes/environment/valley_threat_filter.gdshader")
# Matches the shader uniform capacity and accommodates the joined layout.
const MAX_REGIONS := 24

var _grade := ShaderMaterial.new()


func configure(waterline: float) -> void:
	name = "ThreatOrangeFilter"
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	mesh = quad
	extra_cull_margin = 512.0
	ignore_occlusion_culling = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grade.shader = FILTER_SHADER
	_grade.render_priority = 12
	_grade.set_shader_parameter(&"waterline_y", waterline)
	material_override = _grade
	hide()


func present(regions: PackedVector4Array) -> void:
	visible = not regions.is_empty()
	if visible:
		var count := mini(regions.size(), MAX_REGIONS)
		regions.resize(MAX_REGIONS)
		_grade.set_shader_parameter(&"regions", regions)
		_grade.set_shader_parameter(&"region_count", count)
