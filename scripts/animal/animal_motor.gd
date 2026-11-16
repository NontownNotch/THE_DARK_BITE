class_name AnimalMotor
extends Node
## Sole root-pose owner. No local physics callback: Actor invokes once per tick.
var desired_velocity_mps := Vector3.ZERO
var actual_velocity_mps := Vector3.ZERO
var last_rejection: StringName = &"motor_pending"
var _last_tick: int = -1

func advance(actor: CharacterBody3D, intent: AnimalIntent, profile: AnimalProfile, tick: int) -> void:
	assert(tick > _last_tick, "Actor advanced twice in one physical tick")
	_last_tick = tick
	desired_velocity_mps = Vector3(intent.movement.x, 0, intent.movement.y) * profile.requested_speed_mps
	actual_velocity_mps = Vector3.ZERO
	actor.velocity = Vector3.ZERO
	last_rejection = &"motor_pending" if not intent.movement.is_zero_approx() else &""

func reset_pose(actor: CharacterBody3D, spawn_pose: Transform3D) -> void:
	actor.transform = spawn_pose
	actor.velocity = Vector3.ZERO
	desired_velocity_mps = Vector3.ZERO
	actual_velocity_mps = Vector3.ZERO
	last_rejection = &""
