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


func column_surface_at(point: Vector3) -> Dictionary:
	var surface := surface_at(point)
	var center := Vector3(point.x, global_position.y, point.z)
	var reach := Vector3.UP * settings.bottom_range_m
	var ray := PhysicsRayQueryParameters3D.create(center + reach, center - reach, bottom_mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and (surface.is_empty() or hit.position.y >= surface.height_m):
		return {"medium": &"land", "position": hit.position, "normal": hit.normal}
	if not surface.is_empty():
		return {"medium": &"water", "position": center, "normal": Vector3.UP,
			"bottom_m": -INF if hit.is_empty() else hit.position.y}
	return {}


func allows_water_move(from: Transform3D, to: Transform3D) -> bool:
	var horizontal := (to.origin - from.origin).slide(Vector3.UP)
	return horizontal.is_zero_approx() or has_swim_column(to.origin)


func has_swim_column(point: Vector3) -> bool:
	if surface_at(point).is_empty():
		return false
	# Query from the waterline so an overhead canopy does not close water below.
	var top := Vector3(point.x, global_position.y, point.z)
	var ray := PhysicsRayQueryParameters3D.create(top, top - Vector3.UP * settings.bottom_range_m, bottom_mask)
	ray.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit.position.y < top.y
