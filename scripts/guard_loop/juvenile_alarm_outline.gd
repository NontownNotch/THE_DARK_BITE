extends CanvasLayer
## One depth-independent mask per animal, including when their silhouettes overlap.

const FIRST_MASK_LAYER := 16
const OUTLINE_SHADER := preload("res://scripts/guard_loop/juvenile_alarm_outline.gdshader")

var _masks: Array[SubViewport] = []
var _cameras: Array[Camera3D] = []
var _outlines: Array[TextureRect] = []


func bind(displays: Array[Node3D]) -> void:
	process_priority = 100
	var material := ShaderMaterial.new()
	material.shader = OUTLINE_SHADER
	var mask_environment := Environment.new()
	mask_environment.background_mode = Environment.BG_COLOR
	mask_environment.background_color = Color.TRANSPARENT
	for index in displays.size():
		var mask_layer := FIRST_MASK_LAYER + index
		for child in displays[index].find_children("*", "MeshInstance3D", true, false):
			var mesh := child as MeshInstance3D
			if mesh.mesh != null and mesh.layers != 0:
				mesh.set_layer_mask_value(mask_layer, true)
		var mask := SubViewport.new()
		mask.name = "JuvenileMask%d" % (index + 1)
		mask.world_3d = get_viewport().find_world_3d()
		mask.transparent_bg = true
		add_child(mask)
		_masks.append(mask)
		var camera := Camera3D.new()
		camera.cull_mask = 1 << (mask_layer - 1)
		camera.environment = mask_environment
		mask.add_child(camera)
		camera.make_current()
		_cameras.append(camera)
		var outline := TextureRect.new()
		outline.texture = mask.get_texture()
		outline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
		outline.material = material
		add_child(outline)
		outline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_outlines.append(outline)
	set_alarm(false)


func set_alarm(enabled: bool, indices: Array[int] = []) -> void:
	visible = enabled
	set_process(enabled)
	for index in _masks.size():
		var selected := indices.is_empty() or index in indices
		_outlines[index].visible = selected
		_masks[index].render_target_update_mode = SubViewport.UPDATE_ALWAYS if enabled and selected else SubViewport.UPDATE_DISABLED


func _process(_delta: float) -> void:
	var source := get_viewport().get_camera_3d()
	if source == null:
		return
	var drawing_size := Vector2i(get_viewport().get_visible_rect().size).max(Vector2i(2, 2))
	for index in _masks.size():
		if not _outlines[index].visible:
			continue
		var mask := _masks[index]
		if mask.size != drawing_size:
			mask.size = drawing_size
		var camera := _cameras[index]
		camera.keep_aspect = source.keep_aspect
		camera.h_offset = source.h_offset
		camera.v_offset = source.v_offset
		camera.global_transform = source.global_transform
		match source.projection:
			Camera3D.PROJECTION_ORTHOGONAL:
				camera.set_orthogonal(source.size, source.near, source.far)
			Camera3D.PROJECTION_FRUSTUM:
				camera.set_frustum(source.size, source.frustum_offset, source.near, source.far)
			_:
				camera.set_perspective(source.fov, source.near, source.far)
