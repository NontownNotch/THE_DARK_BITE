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
var _round_juveniles: Array[Node3D] = []
var _water: AnimalWaterVolume
var connected_inlet := Rect2()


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
	_water.global_basis = Basis.IDENTITY


func juvenile_anchors() -> Array[Node3D]:
	if not _round_juveniles.is_empty():
		return _round_juveniles.duplicate()
	var anchors: Array[Node3D] = []
	for path in juvenile_paths:
		anchors.append(get_node(path) as Node3D)
	return anchors


func juvenile_starts() -> Array[Transform3D]:
	return _juvenile_starts.duplicate()


func bind_juveniles(juveniles: Array[Node3D]) -> void:
	_round_juveniles.assign(juveniles)
	_juvenile_starts.clear()
	for juvenile in juveniles:
		_juvenile_starts.append(juvenile.global_transform)


func surface_at(point: Vector3) -> Dictionary:
	if not contains_position(point):
		return {}
	return _water.column_surface_at(point)


func contains_position(point: Vector3) -> bool:
	var local := terrain.to_local(point)
	var horizontal := Vector2(local.x, local.z)
	return connected_inlet.has_point(horizontal) or Geometry2D.is_point_in_polygon(horizontal, _outline)


func allows_water_move(from: Transform3D, to: Transform3D) -> bool:
	var horizontal := (to.origin - from.origin).slide(Vector3.UP)
	return horizontal.is_zero_approx() or can_swim_at(to.origin)


func can_swim_at(point: Vector3) -> bool:
	return contains_position(point) and _water.has_swim_column(point)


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
