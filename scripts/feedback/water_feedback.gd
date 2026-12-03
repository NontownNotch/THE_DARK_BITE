extends Resource
## Semantic region context and bounded, speed-driven environment requests.

@export var enabled := true
@export var water: HapticTexture
@export var roots: HapticTexture
@export_range(0.0, 1.0) var water_strength := 0.65
@export_range(0.0, 1.0) var root_strength := 0.45
@export_range(0.0, 4.0) var output_gain := 3.0
@export var minimum_speed := 0.08
@export var context_interval := 0.1

var status := "water: idle"
var movement_loop := false
var _elapsed := 0.0
var _active := false
var _movement_requested := false


func _init() -> void:
	water = HapticTexture.new()
	water.kind = "Water Flow"
	water.gain = 0.45
	water.wav_path = "res://assets/haptics/water_flow.wav"
	roots = HapticTexture.new()
	roots.kind = "Root Friction"
	roots.gain = 0.65
	roots.wav_path = "res://assets/haptics/root_friction.wav"


func is_root_water(context: Dictionary) -> bool:
	return context.get("haptic_environment", "OpenWater") == "RootWater"


func speed_weight(actual_speed: float, full_speed: float) -> float:
	if not is_finite(actual_speed) or not is_finite(full_speed) or actual_speed < minimum_speed:
		return 0.0
	return clampf(actual_speed / maxf(full_speed, 0.001), 0.0, 1.0)


func update(delta: float, actual_speed: float, full_speed: float, context: Dictionary, adapter: Node,
		movement_frame: int = -1) -> bool:
	if not enabled or not is_finite(actual_speed) or not is_finite(full_speed):
		if _active:
			adapter.stop_feedback(true)
		reset()
		return false
	_elapsed += maxf(delta, 0.0)
	if actual_speed < minimum_speed:
		release(adapter, movement_frame)
		return false
	if not adapter.has_method("request_environment"):
		return false
	var starting_movement := movement_loop and not _movement_requested
	if not starting_movement and _elapsed < maxf(0.02, context_interval):
		return _active
	_elapsed = 0.0
	var speed := speed_weight(actual_speed, full_speed)
	if movement_loop:
		_movement_requested = true
		_active = adapter.request_environment(_movement_command(speed, movement_frame))
		status = "movement: %.2f | %s" % [speed, "PCM requested" if _active else "PCM unavailable"]
		return _active
	var narrow := is_root_water(context)
	var command := {"mode": "environment", "textures": [water.descriptor(), roots.descriptor()],
		"water": water_strength * speed, "friction": root_strength * speed if narrow else 0.0,
		"output_gain": output_gain}
	_active = adapter.request_environment(command)
	status = "water: %s | speed %.2f | flow %.2f + roots %.2f | %s" % [
		"root region" if narrow else "open region", speed, command.water, command.friction,
		"PCM requested; physical UNVERIFIED" if _active else "PCM unavailable / basic fallback"]
	return _active


func _movement_command(speed: float, movement_frame: int) -> Dictionary:
	var command := {"mode": "environment", "movement": speed, "output_gain": output_gain}
	if movement_frame >= 0:
		command["movement_frame"] = movement_frame
	return command


func release(adapter: Node, movement_frame: int = -1) -> void:
	if _active and is_instance_valid(adapter):
		var silence := {"mode": "environment", "water": 0.0, "friction": 0.0}
		if movement_loop:
			silence = _movement_command(0.0, movement_frame)
		adapter.request_environment(silence)
	reset()


func reset() -> void:
	_active = false
	_movement_requested = false
	_elapsed = 0.0
	status = "water: idle"


func is_active() -> bool:
	return _active
