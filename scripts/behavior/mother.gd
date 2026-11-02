extends MeshInstance3D
## Movement follows one of two waypoint routes; side=0 keeps the last choice.

@export var move_speed: float = 3.0
@export var return_speed: float = 3.6
@export var turn_speed: float = 5.0
@export var route_width: float = 3.0
@export var route_forward_distance: float = 3.0
@export var waypoint_radius: float = 0.2
@export var stop_distance: float = 1.0

var route_side: int = 1
var returning: bool = false
var home: Vector3
var _home_rotation: Vector3
var _route_progress: float = 0.0
var _return_via_waypoint: bool = false


func _ready() -> void:
	home = position
	_home_rotation = rotation


func reset_actor() -> void:
	position = home
	rotation = _home_rotation
	route_side = 1
	_route_progress = 0.0
	returning = false


func distance_to_offspring(offspring: Vector3) -> float:
	return Vector2(position.x, position.z).distance_to(Vector2(offspring.x, offspring.z))


func waypoint() -> Vector3:
	return home + Vector3(route_side * route_width, 0, -route_forward_distance)


func begin_return() -> void:
	returning = true
	# Retrace the chosen corridor only if we already passed its waypoint.
	_return_via_waypoint = _route_progress >= 1.0


func advance(intent: Dictionary, target: Vector3, delta: float) -> bool:
	if returning:
		var destination := waypoint() if _return_via_waypoint else home
		_move_toward(destination, return_speed * delta, delta)
		if position.distance_to(destination) <= waypoint_radius:
			if _return_via_waypoint:
				_return_via_waypoint = false
			else:
				position = home
				_route_progress = 0.0
				returning = false
				return true
		return false
	if intent.side != 0 and intent.side != route_side:
		route_side = intent.side
		_route_progress = 0.0
	var amount: float = intent.forward * move_speed * delta
	if is_zero_approx(amount):
		return false
	if amount < 0.0:
		var back_target := waypoint() if _route_progress >= 1.0 else home
		_move_toward(back_target, -amount, delta)
		if position.distance_to(back_target) <= waypoint_radius:
			_route_progress = 0.0
	else:
		var destination := waypoint() if _route_progress < 1.0 else target
		destination.y = home.y
		if _route_progress < 1.0 or position.distance_to(destination) > stop_distance:
			_move_toward(destination, amount, delta)
		if position.distance_to(waypoint()) <= waypoint_radius:
			_route_progress = 1.0
	return false


func _move_toward(destination: Vector3, distance: float, delta: float) -> void:
	destination.y = home.y
	var direction := destination - position
	if direction.length_squared() > 0.0001:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z),
			minf(1.0, turn_speed * delta))
	position = position.move_toward(destination, distance)
