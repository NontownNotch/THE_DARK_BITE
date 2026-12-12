extends Resource
## USB PCM session for gameplay and HapticLab. Requests never certify physical capabilities.

const BridgePaths := preload("res://scripts/input/bridge_paths.gd")

@export_file var python_executable := "res://.venv/Scripts/python.exe"
var status := "HD PCM: disconnected; physical UNVERIFIED"
var endpoint_ready := false
var owns_triggers := true
var _pipes: Dictionary = {}
var _pid := -1
var _heartbeat := 0.0
var _text := ""
var _attack_id := 0
var _active_attack_id := 0
var _speaker_pending := false
var _speaker_failed := false


func connect_usb(isolate_triggers: bool = true) -> void:
	close()
	owns_triggers = isolate_triggers
	if OS.get_name() != "Windows":
		status = "HD PCM unavailable: Windows USB only"
		return
	var executable := BridgePaths.resolve(python_executable)
	var script := BridgePaths.resolve("res://bridge/haptic_bridge.py")
	if not FileAccess.file_exists(executable) or not FileAccess.file_exists(script):
		status = "HD PCM: check Python and bridge/haptic_bridge.py"
		return
	var arguments := PackedStringArray(["-u", script])
	if not owns_triggers:
		arguments.append("--keep-triggers")
	_pipes = OS.execute_with_pipe(executable, arguments, false)
	_pid = int(_pipes.get("pid", -1))
	status = "HD PCM: probing USB + quad endpoint; physical UNVERIFIED"
	_heartbeat = 0.0
	_text = ""
	if _pid <= 0:
		status = "HD PCM: Python start failed"


func play(command: Dictionary) -> bool:
	return endpoint_ready and not command.is_empty() and _send(command)


func play_attack(speaker_gain := 0.0) -> bool:
	_attack_id += 1
	_speaker_pending = false
	_speaker_failed = false
	if not play({"mode": "attack", "id": _attack_id, "speaker_gain": speaker_gain}):
		return false
	_active_attack_id = _attack_id
	_speaker_pending = speaker_gain > 0.0
	return true


func attack_playing() -> bool:
	return endpoint_ready and _active_attack_id != 0


func take_attack_speaker_failure() -> bool:
	var failed := _speaker_failed
	_speaker_failed = false
	return failed


func stop() -> void:
	_active_attack_id = 0
	_speaker_pending = false
	_speaker_failed = false
	_send({"mode": "stop"})


func close() -> void:
	_send({"mode": "quit"})
	for stream in ["stdio", "stderr"]:
		var pipe: FileAccess = _pipes.get(stream)
		if pipe != null:
			pipe.close() # EOF + 700ms worker watchdog, never force-kill before cleanup.
	_pipes.clear()
	_pid = -1
	endpoint_ready = false
	_active_attack_id = 0
	_speaker_pending = false
	_speaker_failed = false


func advance(delta: float) -> void:
	if _pid <= 0:
		return
	var pipe: FileAccess = _pipes.get("stdio")
	if pipe != null:
		_text += pipe.get_buffer(4096).get_string_from_utf8()
	while "\n" in _text:
		var newline := _text.find("\n")
		var line := _text.left(newline).strip_edges()
		_text = _text.substr(newline + 1)
		var message: Variant = JSON.parse_string(line)
		if message is Dictionary:
			if message.get("state") == "ready":
				endpoint_ready = true
			if message.get("state") in ["unavailable", "expired", "cleanup_failed"]:
				endpoint_ready = false
			if message.get("id") == _active_attack_id:
				if message.get("state") in ["attack_playing", "attack_finished"] and _speaker_pending:
					_speaker_failed = not message.get("speaker", false)
					_speaker_pending = false
				if message.get("state") == "attack_finished":
					_active_attack_id = 0
			status = "HD PCM: " + line
			print_verbose(status)
	var errors: FileAccess = _pipes.get("stderr")
	if errors != null:
		var error_text := errors.get_buffer(2048).get_string_from_utf8()
		if not error_text.is_empty():
			status = "HD PCM unavailable: " + error_text.right(400)
	if not OS.is_process_running(_pid):
		endpoint_ready = false
		if not _text.is_empty():
			status = "HD PCM unavailable: " + _text.right(400)
		elif "probing" in status:
			status = "HD PCM unavailable: Python exited; check executable"
		var use_default := _speaker_pending or _speaker_failed
		close()
		_speaker_failed = use_default
		return
	_heartbeat += maxf(delta, 0.0)
	if _heartbeat >= 0.2:
		_heartbeat = 0.0
		_send({"mode": "heartbeat"})


func _send(command: Dictionary) -> bool:
	var pipe: FileAccess = _pipes.get("stdio")
	if _pid <= 0 or pipe == null or not OS.is_process_running(_pid):
		return false
	pipe.store_line(JSON.stringify(command))
	return pipe.get_error() == OK
