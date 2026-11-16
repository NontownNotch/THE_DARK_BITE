extends Node3D
## Bind to the mother only. Downstream life/feedback systems consume accepted_hit.
signal accepted_hit(data: Dictionary)
@export var protection_seconds := 1.0
var active_in_level := true
var protection_remaining := 0.0
var accepted_hits := 0
var _latest: Dictionary = {}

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
	protection_remaining = maxf(0, protection_seconds)
	accepted_hits += 1
	accepted_hit.emit(data.duplicate(true))
	return true
