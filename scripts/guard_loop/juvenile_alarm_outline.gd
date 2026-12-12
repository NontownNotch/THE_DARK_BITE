extends CanvasLayer
## One depth-independent mask per animal, including when their silhouettes overlap.

const FIRST_MASK_LAYER := 16
const OUTLINE_SHADER := preload("res://scripts/guard_loop/juvenile_alarm_outline.gdshader")
const EDGE_GLOW_CRT := preload("res://resources/ui/status_bar_crt.tres")
const ALARM_ORANGE := Color(1.0, 0.42, 0.08)
const EDGE_GLOW_RECT_SIZE := Vector2(0.135, 0.465)
const EDGE_GLOW_FADE_SECONDS := 1.0

enum FrameVisibility { HIDDEN, IN_FRAME, OFFSCREEN }

var _masks: Array[SubViewport] = []
var _cameras: Array[Camera3D] = []
var _outlines: Array[TextureRect] = []
var _geometry: Array[Array] = []
var _displays: Array[Node3D] = []
var _selected := PackedByteArray()
var _left_glow: TextureRect
var _right_glow: TextureRect
var _edge_glow_progress := Vector2.ZERO


func bind(displays: Array[Node3D]) -> void:
	process_priority = 100
	_displays = displays
	var material := ShaderMaterial.new()
	material.shader = OUTLINE_SHADER
	material.set_shader_parameter("outline_color", ALARM_ORANGE)
	var mask_environment := Environment.new()
	mask_environment.background_mode = Environment.BG_COLOR
	mask_environment.background_color = Color.TRANSPARENT
	for index in displays.size():
		var mask_layer := FIRST_MASK_LAYER + index
		var geometry: Array[MeshInstance3D] = []
		for child in displays[index].find_children("*", "MeshInstance3D", true, false):
			var mesh := child as MeshInstance3D
			if mesh.mesh != null and mesh.layers != 0:
				mesh.set_layer_mask_value(mask_layer, true)
				geometry.append(mesh)
		_geometry.append(geometry)
		var mask := SubViewport.new()
		mask.name = "JuvenileMask%d" % (index + 1)
		mask.world_3d = get_viewport().find_world_3d()
		mask.transparent_bg = true
		# The compositor only samples alpha from the animal silhouette.
		mask.positional_shadow_atlas_size = 0
		add_child(mask)
		_masks.append(mask)
		var camera := Camera3D.new()
		# Copy the rendered pose once, without interpolating the mask a second time.
		camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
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
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	gradient.colors = PackedColorArray([
		Color(ALARM_ORANGE, 0.85), Color(ALARM_ORANGE, 0.52),
		Color(ALARM_ORANGE, 0.12), Color(ALARM_ORANGE, 0.0)])
	var glow_texture := GradientTexture2D.new()
	glow_texture.gradient = gradient
	glow_texture.fill = GradientTexture2D.FILL_RADIAL
	glow_texture.fill_from = Vector2(0.0, 0.5)
	# A half-texture radius lets the glow fade out at both vertical bounds.
	glow_texture.fill_to = Vector2(0.5, 0.5)
	# The glows can fade after the silhouette layer has shut off.
	var glow_layer := CanvasLayer.new()
	glow_layer.name = "EdgeGlows"
	glow_layer.layer = layer
	add_child(glow_layer)
	_left_glow = _make_edge_glow(glow_layer, &"LeftEdgeGlow", glow_texture, false)
	_right_glow = _make_edge_glow(glow_layer, &"RightEdgeGlow", glow_texture, true)
	_selected.resize(displays.size())
	set_alarm(false)


func set_alarm(enabled: bool, indices: Array[int] = []) -> void:
	visible = enabled
	set_process(enabled or _edge_glow_progress != Vector2.ZERO)
	for index in _masks.size():
		_selected[index] = int(enabled and (indices.is_empty() or index in indices))
		_set_mask_active(index, false)


func _process(delta: float) -> void:
	if not visible:
		_update_edge_glows(false, false, delta)
		if _edge_glow_progress == Vector2.ZERO:
			set_process(false)
		return
	var source := get_viewport().get_camera_3d()
	if source == null:
		_update_edge_glows(false, false, delta)
		return
	var drawing_size := Vector2i(get_viewport().get_visible_rect().size).max(Vector2i(2, 2))
	var frustum := source.get_frustum()
	var camera_transform := source.get_camera_transform()
	var glow_left := false
	var glow_right := false
	for index in _masks.size():
		if not _selected[index]:
			continue
		var frame_visibility := _frame_visibility(_geometry[index], frustum)
		_set_mask_active(index, frame_visibility == FrameVisibility.IN_FRAME)
		if frame_visibility == FrameVisibility.OFFSCREEN and is_instance_valid(_displays[index]):
			# The camera's right axis also gives the correct side for targets behind it.
			var offset := _displays[index].global_position - camera_transform.origin
			var lateral := camera_transform.basis.x.dot(offset)
			var centered := is_zero_approx(lateral)
			glow_left = glow_left or centered or lateral < 0.0
			glow_right = glow_right or centered or lateral > 0.0
		if frame_visibility != FrameVisibility.IN_FRAME:
			continue
		var mask := _masks[index]
		if mask.size != drawing_size:
			mask.size = drawing_size
		var camera := _cameras[index]
		camera.keep_aspect = source.keep_aspect
		# get_camera_transform() already includes both camera offsets.
		camera.global_transform = camera_transform
		match source.projection:
			Camera3D.PROJECTION_ORTHOGONAL:
				camera.set_orthogonal(source.size, source.near, source.far)
			Camera3D.PROJECTION_FRUSTUM:
				camera.set_frustum(source.size, source.frustum_offset, source.near, source.far)
			_:
				camera.set_perspective(source.fov, source.near, source.far)
	_update_edge_glows(glow_left, glow_right, delta)


func _update_edge_glows(left: bool, right: bool, delta: float) -> void:
	var step := delta / EDGE_GLOW_FADE_SECONDS
	_edge_glow_progress.x = move_toward(_edge_glow_progress.x, float(left), step)
	_edge_glow_progress.y = move_toward(_edge_glow_progress.y, float(right), step)
	_left_glow.self_modulate.a = smoothstep(0.0, 1.0, _edge_glow_progress.x)
	_right_glow.self_modulate.a = smoothstep(0.0, 1.0, _edge_glow_progress.y)
	_left_glow.visible = _edge_glow_progress.x > 0.0
	_right_glow.visible = _edge_glow_progress.y > 0.0


func _make_edge_glow(parent: CanvasLayer, label: StringName, texture: Texture2D, right: bool) -> TextureRect:
	var glow := TextureRect.new()
	glow.name = label
	glow.texture = texture
	glow.material = EDGE_GLOW_CRT
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.flip_h = right
	glow.hide()
	glow.self_modulate.a = 0.0
	parent.add_child(glow)
	glow.anchor_left = 1.0 - EDGE_GLOW_RECT_SIZE.x if right else 0.0
	glow.anchor_right = 1.0 if right else EDGE_GLOW_RECT_SIZE.x
	glow.anchor_top = (1.0 - EDGE_GLOW_RECT_SIZE.y) * 0.5
	glow.anchor_bottom = (1.0 + EDGE_GLOW_RECT_SIZE.y) * 0.5
	return glow


func _set_mask_active(index: int, active: bool) -> void:
	_outlines[index].visible = active
	var mode := SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	if _masks[index].render_target_update_mode != mode:
		_masks[index].render_target_update_mode = mode


func _frame_visibility(meshes: Array[MeshInstance3D], frustum: Array[Plane]) -> FrameVisibility:
	var has_visible_geometry := false
	for mesh in meshes:
		if not is_instance_valid(mesh) or not mesh.is_visible_in_tree():
			continue
		has_visible_geometry = true
		var box := mesh.global_transform * mesh.get_aabb()
		# Leave room for skinned motion and the outline at the frame edge.
		box = box.grow(maxf(box.size.length() * 0.15, 0.15))
		var center := box.get_center()
		var extent := box.size * 0.5
		var outside := false
		for plane in frustum:
			if plane.distance_to(center) > extent.dot(plane.normal.abs()):
				outside = true
				break
		if not outside:
			return FrameVisibility.IN_FRAME
	return FrameVisibility.OFFSCREEN if has_visible_geometry else FrameVisibility.HIDDEN
