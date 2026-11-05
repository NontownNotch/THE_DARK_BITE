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
var _elapsed := 0.0
var _active := false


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


func update(delta: float, actual_speed: float, full_speed: float, context: Dictionary, adapter: Node) -> bool:
	if not enabled or not is_finite(actual_speed) or not is_finite(full_speed):
		if _active:
			adapter.stop_feedback(true)
		reset()
		return false
	_elapsed += maxf(delta, 0.0)
	if actual_speed < minimum_speed:
		if _active:
			adapter.request_environment({"mode": "environment", "water": 0.0, "friction": 0.0})
		reset()
		return false
	if not adapter.has_method("request_environment"):
		return false
	if _elapsed < maxf(0.02, context_interval):
		return _active
	_elapsed = 0.0
	var speed := clampf(actual_speed / maxf(full_speed, 0.001), 0.0, 1.0)
	var narrow := is_root_water(context)
	var command := {"mode": "environment", "textures": [water.descriptor(), roots.descriptor()],
		"water": water_strength * speed, "friction": root_strength * speed if narrow else 0.0,
		"output_gain": output_gain}
	_active = adapter.request_environment(command)
	status = "water: %s | speed %.2f | flow %.2f + roots %.2f | %s" % [
		"root region" if narrow else "open region", speed, command.water, command.friction,
		"PCM requested; physical UNVERIFIED" if _active else "PCM unavailable / basic fallback"]
	return _active


func reset() -> void:
	_active = false
	_elapsed = 0.0
	status = "water: idle"


func is_active() -> bool:
	return _active
