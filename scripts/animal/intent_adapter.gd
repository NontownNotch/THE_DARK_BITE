extends Node
var owner_mode: StringName = &"AI"
var _intent := AnimalIntent.create(Vector2.ZERO, &"AI")
var last_rejection: StringName = &""

func set_control_owner(mode: StringName) -> void:
	clear()
	owner_mode = mode

func submit(intent: AnimalIntent) -> bool:
	if intent.source != owner_mode:
		last_rejection = &"control_owner_mismatch"
		return false
	_intent = AnimalIntent.create(intent.movement, intent.source)
	_intent.action = intent.action
	last_rejection = &""
	return true

func consume() -> AnimalIntent:
	var result := _intent
	_intent = AnimalIntent.create(Vector2.ZERO, owner_mode)
	return result

func clear() -> void:
	_intent = AnimalIntent.create(Vector2.ZERO, owner_mode)
	last_rejection = &""
