extends "res://tools/animal_assets/preview_orbit_camera.gd"
## P06 perspective inspection; P04 orthographic preview remains unchanged.
func _update_view() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	var span := size / minf(aspect, 1.0)
	var distance := span / (2.0 * tan(deg_to_rad(fov) / 2.0))
	var direction := Vector3(cos(azimuth) * cos(elevation), sin(elevation), sin(azimuth) * cos(elevation))
	position = focus + direction * distance
	look_at(focus)
