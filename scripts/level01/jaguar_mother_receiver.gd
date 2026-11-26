extends Node3D
## Bind to the mother only. Downstream life/feedback systems consume accepted_hit.
signal accepted_hit(data: Dictionary)
@export var protection_seconds := 1.0
var active_in_level := true
var protection_remaining := 0.0
var accepted_hits := 0
var _latest: Dictionary = {}
var contact_gate: Callable
var guard_torso: CollisionShape3D

func sync_pose(mother: Transform3D, attacker: Vector3) -> void:
	global_transform = mother
	if not is_instance_valid(guard_torso):
		return
	var half_size: Vector3 = (guard_torso.shape as BoxShape3D).size * 0.5
	var local_point := guard_torso.to_local(attacker).clamp(-half_size, half_size)
	global_position = guard_torso.to_global(local_point)

func advance(delta: float) -> void:
	if is_finite(delta) and delta > 0:
		protection_remaining = maxf(0, protection_remaining - delta)

func receive_attack(data: Dictionary) -> bool:
	var attacker := int(data.get("attacker_id", -1))
	var id := int(data.get("attack_id", -1))
	if not active_in_level or attacker < 0 or id < 0 or id <= int(_latest.get(attacker, -1)):
		return false
	# Consume rejected IDs too: invulnerability cannot defer an old impact.
	_latest[attacker] = id
	if protection_remaining > 0:
		return false
	if contact_gate.is_valid() and not contact_gate.call(self, data):
		return false
	protection_remaining = maxf(0, protection_seconds)
	accepted_hits += 1
	accepted_hit.emit(data.duplicate(true))
	return true
