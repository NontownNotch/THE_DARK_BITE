class_name AnimalWaterVolume
extends Node3D
## Explicit flat, horizontal water adapter. No names/material inference.
## Tilted/scaled volumes are rejected, rather than inventing a surface normal.
var settings: AnimalWaterSettings
var size_m := Vector2.ZERO
var bottom_mask: int = 0
var enabled := true

func _ready() -> void:
	add_to_group(&"animal_water_volumes")

func surface_at(point: Vector3) -> Dictionary:
	if not enabled or not global_basis.is_equal_approx(Basis.IDENTITY):
		return {}
	var offset := point - global_position
	if absf(offset.x) > size_m.x / 2 or absf(offset.z) > size_m.y / 2:
		return {}
	return {"height_m": global_position.y, "normal": Vector3.UP, "volume_id": get_instance_id()}

func sample_at(point: Vector3, excluded: Array = []) -> Dictionary:
	var result := surface_at(point)
	if result.is_empty():
		return result
	var top := Vector3(point.x, result.height_m, point.z)
	var ray := PhysicsRayQueryParameters3D.create(top, top - Vector3.UP * settings.bottom_range_m, bottom_mask, excluded)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	result.bottom_known = not hit.is_empty()
	result.depth_m = null
	result.bottom_m = null
	if result.bottom_known:
		result.bottom_m = hit.position.y
		result.depth_m = maxf(0.0, top.y - hit.position.y)
	return result
