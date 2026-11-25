extends Node3D
## Queries return world-space map data. Route selection and actor clearance stay with the animals.

@export var terrain: Node3D
@export var water_plane: MeshInstance3D
@export var exposure: Node3D
@export var juvenile_paths: Array[NodePath] = []
@export var patrol_paths: Array[NodePath] = []
@export var retreat_paths: Array[NodePath] = []

var _outline: PackedVector2Array
var _juvenile_starts: Array[Transform3D] = []
var _water: AnimalWaterVolume


func _ready() -> void:
	_outline = terrain.get_meta("outline")
	for anchor in juvenile_anchors():
		_juvenile_starts.append(anchor.global_transform)


func install_water(solid_mask: int) -> void:
	_water = AnimalWaterVolume.new()
	_water.name = "MotherWaterVolume"
	_water.settings = preload("res://resources/animal/p07_water_settings.tres")
	_water.size_m = (water_plane.mesh as PlaneMesh).size
	_water.bottom_mask = solid_mask
	water_plane.add_child(_water)


func juvenile_anchors() -> Array[Node3D]:
	var anchors: Array[Node3D] = []
	for path in juvenile_paths:
		anchors.append(get_node(path) as Node3D)
	return anchors


func juvenile_starts() -> Array[Transform3D]:
	return _juvenile_starts.duplicate()


func surface_at(point: Vector3) -> Dictionary:
	var local := terrain.to_local(point)
	if not Geometry2D.is_point_in_polygon(Vector2(local.x, local.z), _outline):
		return {}
	var water := _water.surface_at(point)
	var center := Vector3(point.x, water_plane.global_position.y, point.z)
	var reach := Vector3.UP * _water.settings.bottom_range_m
	var ray := PhysicsRayQueryParameters3D.create(center + reach, center - reach, _water.bottom_mask)
	var ground := get_world_3d().direct_space_state.intersect_ray(ray)
	if not ground.is_empty() and (water.is_empty() or ground.position.y >= water.height_m):
		return {"medium": &"land", "position": ground.position, "normal": ground.normal}
	if not water.is_empty():
		return {"medium": &"water", "position": center, "normal": Vector3.UP,
			"bottom_m": -INF if ground.is_empty() else ground.position.y}
	return {}


func sight_blocked(from: Vector3, to: Vector3, excluded: Array[RID] = []) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, exposure.occluder_mask, excluded)
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func can_swim_step(from: Vector3, motion: Vector3, facing: Basis, shape: Shape3D) -> bool:
	var to := from + motion
	if surface_at(to).get("medium") != &"water":
		return false
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = _water.bottom_mask
	query.transform = Transform3D(facing, from)
	query.motion = motion
	if space.cast_motion(query)[0] < 1.0:
		return false
	query.transform.origin = to
	query.motion = Vector3.ZERO
	return space.intersect_shape(query, 1).is_empty()


func get_exposure_at(point: Vector3) -> Dictionary:
	return exposure.get_exposure_at(point)


func patrol_candidates() -> PackedVector3Array:
	return _candidates(patrol_paths)


func retreat_candidates() -> PackedVector3Array:
	return _candidates(retreat_paths)


func _candidates(paths: Array[NodePath]) -> PackedVector3Array:
	var points := PackedVector3Array()
	for path in paths:
		var sample := surface_at((get_node(path) as Node3D).global_position)
		if not sample.is_empty():
			points.append(sample.position)
	return points
