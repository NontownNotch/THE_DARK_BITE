extends "res://scripts/animal/bite_target.gd"
## Isolated receiver retaining the legacy hit contract and its monotonic ID.
var on_accepted: Callable

func receive_attack(data: Dictionary) -> bool:
	if not super.receive_attack(data):
		return false
	on_accepted.call(data)
	return true
