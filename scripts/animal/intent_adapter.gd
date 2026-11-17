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
	_intent = intent
	if intent.motion_paused:
		clear()
		_intent.motion_paused = true
	last_rejection = &""
	return true

func consume() -> AnimalIntent:
	var result := _intent
	_intent = AnimalIntent.create(Vector2.ZERO, owner_mode)
	return result

func clear() -> void:
	_intent = AnimalIntent.create(Vector2.ZERO, owner_mode)
	last_rejection = &""

## One-way translation AFTER the original gateway has selected/calibrated inputs.
## Caller must not also advance the old Mother. No HID/Pose access here.
static func from_legacy(sample: Dictionary, owner: StringName = &"Player") -> AnimalIntent:
	var result := AnimalIntent.create(Vector2.ZERO, owner)
	result.legacy = true
	result.turn = clampf(float(sample.get("turn", sample.get("side", 0.0))), -1.0, 1.0)
	result.side = int(sample.get("side", signf(result.turn)))
	result.forward = clampf(float(sample.get("forward", 0.0)), -1.0, 1.0)
	result.motion_paused = bool(sample.get("motion_paused", false)) or sample.get("source", "") == "unfocused"
	result.attack_pressed = bool(sample.get("attack_pressed", false))
	result.attack_released = bool(sample.get("attack_released", false))
	result.sprint = bool(sample.get("dash_pressed", false))
	result.quick_turn_pressed = bool(sample.get("quick_turn_pressed", false))
	if result.motion_paused:
		result.turn = 0.0
		result.side = 0
		result.forward = 0.0
		result.attack_pressed = false
		result.attack_released = false
		result.sprint = false
		result.quick_turn_pressed = false
	return result
