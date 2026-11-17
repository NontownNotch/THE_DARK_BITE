extends Camera3D
## Display-only orbit camera. Never moves the inspected model or animation clock.
@export_group("Preview controls")
@export var orbit_radians_per_pixel := 0.008
@export_range(1.0, 89.0) var elevation_limit_degrees := 85.0
@export_range(1.01, 2.0) var zoom_factor := 1.15
@export var minimum_zoom_ratio := 0.05
@export var maximum_zoom_ratio := 12.0
@export var pan_multiplier := 1.0

var focus := Vector3.ZERO
var home_focus := Vector3.ZERO
var home_size := 1.0
var azimuth := 0.0
var elevation := 0.0

func frame_subject(center: Vector3, span_m: float) -> void:
	home_focus = center
	home_size = maxf(span_m, 0.001)
	reset_view()

func reset_view() -> void:
	focus = home_focus
	size = home_size
	azimuth = 0.0
	elevation = 0.0
	_update_view()

func _update_view() -> void:
	var direction := Vector3(cos(azimuth) * cos(elevation), sin(elevation), sin(azimuth) * cos(elevation))
	position = focus + direction * maxf(home_size * 3.0, size * 2.0)
	look_at(focus)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var pan: bool = (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE) != 0
		pan = pan or (event.shift_pressed and (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0)
		if pan:
			var height := maxf(get_viewport().get_visible_rect().size.y, 1.0)
			focus += (-basis.x * event.relative.x + basis.y * event.relative.y) * size / height * pan_multiplier
		elif (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
			azimuth = wrapf(azimuth - event.relative.x * orbit_radians_per_pixel, -PI, PI)
			var limit := deg_to_rad(elevation_limit_degrees)
			elevation = clampf(elevation + event.relative.y * orbit_radians_per_pixel, -limit, limit)
		else:
			return
		_update_view()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			return
		var multiplier: float = 1.0 / zoom_factor if event.button_index == MOUSE_BUTTON_WHEEL_UP else zoom_factor
		size = clampf(size * multiplier, home_size * minimum_zoom_ratio, home_size * maximum_zoom_ratio)
		_update_view()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		reset_view()
		get_viewport().set_input_as_handled()
