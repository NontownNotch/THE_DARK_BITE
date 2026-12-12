class_name HapticTexture
extends Resource
## Parameters only; waveform construction and WAV parsing happen in the PCM worker.

const BridgePaths := preload("res://scripts/input/bridge_paths.gd")

@export_enum("Water Flow", "Root Friction", "Water Turbulence", "Predator Disturbance", "WAV") var kind := "Water Flow"
@export_range(20.0, 450.0, 1.0) var frequency := 90.0
@export_range(0.0, 1.0) var gain := 0.5
@export_range(0.0, 1.0) var roughness := 0.3
@export_file("*.wav") var wav_path := ""


func descriptor() -> Dictionary:
	return {"kind": kind, "frequency": frequency, "gain": gain, "roughness": roughness,
		"path": BridgePaths.resolve(wav_path) if not wav_path.is_empty() else ""}
