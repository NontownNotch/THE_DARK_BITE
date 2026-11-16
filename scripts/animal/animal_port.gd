extends Node
## Explicit inert extension ports, advanced only by AnimalActor's pipeline.
var available := false
var last_rejection: StringName = &"not_implemented"
var snapshot: Dictionary = {}

func sample(_actor: Node, _delta: float) -> Dictionary:
	return snapshot.duplicate(true)

func request(_payload: Dictionary) -> bool:
	last_rejection = &"not_implemented"
	return false

func clear() -> void:
	snapshot.clear()
