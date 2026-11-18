class_name AnimalIntent
extends RefCounted
## Normalized semantic request; never carries hardware handles.
var movement := Vector2.ZERO
var action: StringName = &"None"
var source: StringName = &"none"
var move_world := Vector3.ZERO
var look_delta := Vector2.ZERO
var legacy := false
var turn: float = 0.0
var side: int = 0
var forward: float = 0.0
var sprint := false
var motion_paused := false
var attack_pressed := false
var attack_released := false
var quick_turn_pressed := false
var crouch := false
var dive := false
var surface := false
## Normalized optional local pose request (0..1); hardware remains outside driver.
var jaw_open: float = 0.0
var walk_speed_limited := false

func limit_walk_speed(speed_mps: float, move_speed_mps: float, forward_multiplier: float) -> void:
	if sprint or quick_turn_pressed:
		return
	var full_speed := move_speed_mps * (forward_multiplier if forward >= 0.0 else 1.0)
	if full_speed <= 0.0:
		return
	var ratio := minf(1.0, speed_mps / full_speed)
	walk_speed_limited = true
	if legacy:
		forward *= ratio
	else:
		move_world *= ratio
		movement *= ratio

static func create(direction := Vector2.ZERO, owner: StringName = &"none") -> AnimalIntent:
	var intent := AnimalIntent.new()
	intent.movement = direction.limit_length()
	intent.source = owner
	return intent
