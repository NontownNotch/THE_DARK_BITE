class_name AnimalIntent
extends RefCounted
## Normalized semantic request; never carries hardware handles.
var movement := Vector2.ZERO
var action: StringName = &"None"
var source: StringName = &"none"

static func create(direction := Vector2.ZERO, owner: StringName = &"none") -> AnimalIntent:
	var intent := AnimalIntent.new()
	intent.movement = direction.limit_length()
	intent.source = owner
	return intent
