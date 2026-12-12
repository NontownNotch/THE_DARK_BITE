extends Resource
## Owned USB output bridge. Transport readiness never confirms physical capabilities.

const BridgePaths := preload("res://scripts/input/bridge_paths.gd")

@export var enabled := true
@export_file var python_executable := "res://.venv/Scripts/python.exe"
@export_range(0, 9) var resistance_start := 1
@export_range(1, 8) var resistance_force := 8
@export_range(1, 40) var pulse_hz := 24
@export_range(0, 9) var pulse_start := 1
@export_range(1, 8) var weak_force := 5
@export_range(1, 8) var strong_force := 8
@export_range(0.05, 0.5) var pulse_seconds := 0.5
@export_range(0.02, 0.10) var release_gap_seconds := 0.04

var status := "off; hardware UNVERIFIED"
var _pipes: Dictionary = {}
var _pid := -1
var _attempted := false
var _ready := false
var _heartbeat := 0.0
var _output := ""
var _latched := true
var _recoil_wait := 0.0
var _pending_recoil: Dictionary = {}


func set_ready(ready: bool, released: bool = true) -> void:
	ready = ready and enabled
	if ready and not _attempted:
		_start()
	if not ready:
		if _ready:
			stop()
		return
	_ready = ready
	if released and _latched:
		_latched = false
		_pending_recoil.clear()
		_send({"mode": "feedback", "start": clampi(resistance_start, 0, 9),
			"force": clampi(resistance_force, 1, 8)})


func attack(strong: bool, gain: float) -> bool:
	if not _ready or _latched or not enabled or not is_finite(gain):
		return false
	_latched = true
	_pending_recoil.clear()
	var cleared := _send({"mode": "off"}) # The wall drops before any recoil.
	if not cleared or gain <= 0.0:
		return false
	var force := strong_force if strong else weak_force
	_pending_recoil = {"mode": "vibration", "start": clampi(pulse_start, 0, 9),
		"force": clampi(roundi(force * gain), 1, 8), "hz": clampi(pulse_hz, 1, 40),
		"seconds": clampf(pulse_seconds, 0.05, 0.5)}
	_recoil_wait = clampf(release_gap_seconds, 0.02, 0.10)
	return true


func stop() -> void:
	_ready = false
	_latched = true
	_pending_recoil.clear()
	_send({"mode": "off"})


func close() -> void:
	_send({"mode": "quit"})
	for stream in ["stdio", "stderr"]:
		var pipe: FileAccess = _pipes.get(stream)
		if pipe != null:
			pipe.close() # EOF clears triggers; never kill before the cleanup write.
	_pipes.clear()
	_pid = -1
	_attempted = false
	_ready = false
	_latched = true
	_pending_recoil.clear()
	status = "off; hardware UNVERIFIED"


func advance(delta: float) -> void:
	if not enabled and _ready:
		stop()
	if not _pending_recoil.is_empty():
		_recoil_wait -= maxf(delta, 0.0)
		if _recoil_wait <= 0.0:
			_send(_pending_recoil)
			_pending_recoil.clear()
	if _pid <= 0:
		return
	for stream in ["stdio", "stderr"]:
		var pipe: FileAccess = _pipes.get(stream)
		if pipe != null:
			var chunk := pipe.get_buffer(1024).get_string_from_utf8()
			if not chunk.is_empty():
				_output = (_output + chunk).right(2048)
				print_verbose("DualSense triggers: ", chunk.strip_edges())
	if not OS.is_process_running(_pid):
		status = "unavailable: " + _output.strip_edges().right(160)
		_pid = -1
		_pipes.clear()
		_ready = false
		_latched = true
		_pending_recoil.clear()
		return
	if not _output.is_empty():
		status = _output.strip_edges().right(160)
	_heartbeat += maxf(delta, 0.0)
	if _heartbeat >= 0.2:
		_heartbeat = 0.0
		_send({"mode": "heartbeat"})


func _start() -> void:
	_attempted = true # Failure needs F2/reselection, never respawn every frame.
	if OS.get_name() != "Windows":
		status = "unavailable: Windows USB only"
		return
	var executable := BridgePaths.resolve(python_executable)
	var script := BridgePaths.resolve("res://bridge/trigger_bridge.py")
	if not FileAccess.file_exists(executable) or not FileAccess.file_exists(script):
		status = "unavailable: check Python and bridge/trigger_bridge.py"
		return
	_output = ""
	_heartbeat = 0.0
	_pipes = OS.execute_with_pipe(executable, PackedStringArray(["-u", script]), false)
	_pid = int(_pipes.get("pid", -1))
	status = "USB bridge starting; hardware UNVERIFIED" if _pid > 0 else "unavailable: Python start failed"


func _send(command: Dictionary) -> bool:
	var pipe: FileAccess = _pipes.get("stdio")
	if _pid <= 0 or pipe == null or not OS.is_process_running(_pid):
		return false
	pipe.store_line(JSON.stringify(command))
	return pipe.get_error() == OK
