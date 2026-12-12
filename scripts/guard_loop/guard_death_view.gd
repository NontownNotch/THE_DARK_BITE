extends Camera3D
## Side-on framing sized to the visible animal, shared by both death poses.

const SIDE_VIEW := Vector3(0.69, 0.43, -0.27)
const HIGH_VIEW := Vector3(0.28, 0.86, -0.27)

var _subject: Node3D
var _reference: Camera3D
var _focus_local: Vector3
var _span_m: float
var _yaw: Basis
var _collision_mask: int
var _placed := false
var _tint_color: Color
var _tint_rect: ColorRect


func bind(subject: Node3D, reference: Camera3D, collision_mask: int, tint_color: Color) -> void:
	_subject = subject
	_reference = reference
	_collision_mask = collision_mask
	_tint_color = tint_color
	environment = reference.environment
	attributes = reference.attributes
	cull_mask = reference.cull_mask
	far = reference.far
	_yaw = Basis(Vector3.UP, subject.global_rotation.y)
	var bounds := AABB()
	var to_subject := subject.global_transform.affine_inverse()
	for child in subject.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh.is_visible_in_tree():
			var part := (to_subject * mesh.global_transform) * mesh.get_aabb()
			bounds = part if not bounds.has_volume() else bounds.merge(part)
	if subject is MeshInstance3D and not bounds.has_volume():
		bounds = subject.get_aabb()
	_focus_local = bounds.get_center()
	var size := bounds.size * subject.global_basis.get_scale().abs()
	_span_m = maxf(near * 4.0, size[size.max_axis_index()])


func _ready() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "DeathTint"
	canvas.layer = 1
	add_child(canvas)
	_tint_rect = ColorRect.new()
	_tint_rect.name = "Tint"
	_tint_rect.color = Color(_tint_color, 0.0)
	_tint_rect.material = preload("res://resources/ui/status_bar_crt.tres")
	_tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(_tint_rect)
	_tint_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func frame(progress: float) -> void:
	var focus := _subject.to_global(_focus_local)
	if not _placed:
		global_position = _choose_position(focus)
		_placed = true
	look_at(focus)
	if not current:
		make_current()
		reset_physics_interpolation()
	_tint_rect.color.a = _tint_color.a * smoothstep(0.0, 1.0, progress)


func _choose_position(focus: Vector3) -> Vector3:
	var best := focus
	var best_fraction := 0.0
	var clearance := near * 2.0
	var space := get_world_3d().direct_space_state
	for offset in [SIDE_VIEW, SIDE_VIEW * Vector3(-1.0, 1.0, 1.0),
			HIGH_VIEW, HIGH_VIEW * Vector3(-1.0, 1.0, 1.0)]:
		var end: Vector3 = focus + _yaw * offset * _span_m
		var ray := PhysicsRayQueryParameters3D.create(focus, end, _collision_mask)
		ray.hit_from_inside = true
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			return end
		var fraction := (focus.distance_to(hit.position) - clearance) / focus.distance_to(end)
		if fraction > best_fraction:
			best_fraction = fraction
			best = focus.lerp(end, fraction)
	if focus.distance_to(best) > clearance:
		return best
	var fallback := _reference.get_camera_transform().origin
	return fallback if not fallback.is_equal_approx(focus) else focus + _yaw * SIDE_VIEW * _span_m
