class_name AnimalState
extends Node
## Instance-owned mutable data; no Resource writes.
var life: StringName = &"Alive"
var locomotion: StringName = &"Ground"
var action: StringName = &"None"
var action_time_s: float = 0.0
var health: Variant = null # Unauthored, not an implicit HP design.
var interaction_peer: Node = null
var attack_id: int = 0
var interaction_id: int = 0

func release() -> void:
	interaction_peer = null
	action = &"None"
	action_time_s = 0.0
	# Monotonic IDs are deliberately retained across reset.

func reset_state() -> void:
	release()
	life = &"Alive"
	locomotion = &"Ground"
	health = null
