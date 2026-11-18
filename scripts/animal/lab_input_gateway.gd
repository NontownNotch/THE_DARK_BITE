extends Node
## Standalone keyboard path; optional legacy samples must come from InputGateway.
var _keys: Dictionary = {}
var camera: Camera3D
var legacy_mode := true
var legacy_gateway: Node
var _quick_turn_edge := false
var look_override := Vector2.ZERO
const Adapter = preload("res://scripts/animal/intent_adapter.gd")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		_keys[event.physical_keycode] = event.pressed
		if event.physical_keycode == KEY_Q and event.pressed:
			_quick_turn_edge = true

func read_intent() -> AnimalIntent:
	if legacy_mode and is_instance_valid(legacy_gateway):
		return Adapter.from_legacy(legacy_gateway.read_intent())
	var x := float(_keys.get(KEY_D, false)) - float(_keys.get(KEY_A, false))
	var y := float(_keys.get(KEY_S, false)) - float(_keys.get(KEY_W, false))
	var result := AnimalIntent.create(Vector2(x, y), &"Player")
	if legacy_mode:
		var quick_turn := _quick_turn_edge
		_quick_turn_edge = false
		var legacy := Adapter.from_legacy({"turn": x, "forward": -y, "dash_pressed": _keys.get(KEY_SHIFT, false), "quick_turn_pressed": quick_turn})
		legacy.look_delta = look_override
		return legacy
	result.sprint = bool(_keys.get(KEY_SHIFT, false))
	result.look_delta = look_override
	var forward := Vector3.FORWARD if not is_instance_valid(camera) else -camera.global_basis.z
	forward.y = 0
	forward = forward.normalized()
	result.move_world = (forward.cross(Vector3.UP) * x - forward * y).limit_length()
	return result

func release_input() -> void:
	_keys.clear()
	_quick_turn_edge = false
	look_override = Vector2.ZERO
