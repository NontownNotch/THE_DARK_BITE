extends CanvasLayer

@export_range(0.0, 0.15, 0.001) var strength := 0.025:
	set(value):
		strength = clampf(value, 0.0, 0.15)
		if is_node_ready():
			_apply_strength()

@onready var _material := $Lens.material as ShaderMaterial


func _ready() -> void:
	_apply_strength()
	get_window().window_input.connect(_map_pointer)


func _apply_strength() -> void:
	_material.set_shader_parameter(&"strength", strength)
	visible = strength > 0.0


func _map_pointer(event: InputEvent) -> void:
	if not visible or not event is InputEventMouse:
		return
	var viewport := get_viewport()
	var size := viewport.get_visible_rect().size
	var to_window := viewport.get_final_transform()
	var to_viewport := to_window.affine_inverse()
	var position: Vector2 = event.position
	var mapped := to_window * _source_position(to_viewport * position, size)
	if event is InputEventMouseMotion:
		var previous: Vector2 = to_viewport * (position - event.relative)
		event.relative = mapped - to_window * _source_position(previous, size)
	# Window input runs before the viewport computes hover and click targets.
	event.position = mapped
	event.global_position = mapped


func _source_position(position: Vector2, size: Vector2) -> Vector2:
	var offset := position - size * 0.5
	var radius_squared := 4.0 * offset.length_squared() / size.length_squared()
	return position + offset * (strength * (radius_squared - 1.0))
