class_name HapticComposer
extends Resource
## Two-voice semantic composition; no PCM conversion in Godot's frame loop.

@export var primary: HapticTexture
@export var secondary: HapticTexture
@export_range(0.0, 1.0) var blend := 0.0
@export_range(0.0, 1.0) var strength := 0.25
@export_range(0.0, 4.0, 0.1) var output_gain := 3.0
@export_range(0.0, 1.0) var speed := 0.5
@export_range(0.0, 1.0) var roughness := 0.5
@export_range(0.0, 1.0) var left := 1.0
@export_range(0.0, 1.0) var right := 1.0
@export_range(0.2, 6.0) var seconds := 3.0
@export_range(0.02, 1.0) var fade_in := 0.15
@export_range(0.02, 1.0) var fade_out := 0.3
@export_range(0.02, 1.0) var crossfade := 0.2


func command() -> Dictionary:
	if primary == null or secondary == null:
		return {}
	return {"mode": "play", "textures": [primary.descriptor(), secondary.descriptor()],
		"mix": blend, "strength": strength, "output_gain": output_gain,
		"speed": speed, "roughness": roughness,
		"left": left, "right": right, "seconds": seconds, "fade_in": fade_in,
		"fade_out": fade_out, "crossfade": crossfade}
