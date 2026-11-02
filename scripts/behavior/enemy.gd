extends MeshInstance3D
## Replaceable single-threat actor. The loop controller owns gameplay transitions.

enum Behavior { PATROL, APPROACH, FLEE }

@export var approach_speed: float = 0.65
@export var flee_speed: float = 4.0
@export var offspring_stop_radius: float = 3.2
@export var fade_seconds: float = 1.5
@export var flee_distance: float = 7.0

var behavior: Behavior = Behavior.PATROL
var threat_level: float = 0.0
var spawn: Vector3
var _flee_target: Vector3


func _ready() -> void:
	spawn = position


func reset_actor() -> void:
	position = spawn
	behavior = Behavior.PATROL
	threat_level = 0.0
	visible = true


func start_approach() -> void:
	behavior = Behavior.APPROACH
	threat_level = 1.0


func receive_attack(mother_position: Vector3) -> void:
	behavior = Behavior.FLEE
	var direction := (position - mother_position).normalized()
	if direction.is_zero_approx():
		direction = Vector3.FORWARD
	_flee_target = position + direction * flee_distance
	_flee_target.y = spawn.y


func advance(offspring: Vector3, delta: float) -> void:
	if behavior == Behavior.APPROACH:
		var destination := offspring
		destination.y = spawn.y
		if position.distance_to(destination) > offspring_stop_radius:
			position = position.move_toward(destination, approach_speed * delta)
	elif behavior == Behavior.FLEE:
		position = position.move_toward(_flee_target, flee_speed * delta)
		threat_level = move_toward(threat_level, 0.0, delta / maxf(fade_seconds, 0.01))
