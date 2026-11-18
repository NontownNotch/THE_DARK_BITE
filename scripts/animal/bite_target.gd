extends Node3D
## Independent legacy receiver, no production health/Director policy replacement.
var actor_id := "p08_target"
var spawn_generation := 1
var active_in_level := true
var accepted_hits := 0
var last_hit: Dictionary = {}
var _last_id := 0
var damage_policy: Callable

func receive_attack(data: Dictionary) -> bool:
	if not active_in_level or int(data.attack_id) <= _last_id:
		return false
	_last_id = int(data.attack_id)
	if damage_policy.is_valid() and not damage_policy.call(data):
		return false
	accepted_hits += 1
	last_hit = data.duplicate()
	return true
