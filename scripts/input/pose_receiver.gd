extends Node
## UDP v1 + owned Python bridge lifecycle; raw images stay in Python.

const BridgePaths := preload("res://scripts/input/bridge_paths.gd")

signal pose_changed(side: int, tracking_lost: bool, quality: float)

@export var port: int = 5055
# 20ms scheduling margin for the 350ms acceptance deadline at >=50 FPS.
@export_range(0.05, 0.35, 0.01) var timeout_seconds: float = 0.33
@export_range(0.0, 1.0, 0.01) var minimum_quality: float = 0.6
@export_range(0.0, 1.0, 0.01) var minimum_tracking_quality: float = 0.4
@export_file var python_executable: String = ""
@export var bridge_arguments: PackedStringArray = []
@export var preview_enabled := true
@export_range(1024, 65535) var preview_port: int = 5056
@export var source_max_age_seconds := 0.3
@export_node_path("Node3D") var mother_context_path := NodePath("../../MotherPlaceholder")
@export var neutral_context_interval_seconds := 0.1
@export_range(1.0, 50.0, 0.5) var head_shake_sweep_degrees := 18.0
@export_range(0.1, 1.0, 0.01) var head_shake_window_seconds := 0.45

var side: int = 0
var turn: float = 0.0
var forward: float = 0.0
var preview_visible := false
var tracking_lost: bool = true
var quality: float = 0.0
var seq: int = -1
var bind_error: Error = OK
var bridge_pid: int = -1
var bridge_status := "OFF (F2 starts camera bridge)"
var _bridge_pipes: Dictionary = {}
var _bridge_output := ""
var _udp := PacketPeerUDP.new()
var _last_packet_ms: int = -1
var _last_valid_ms: int = -1
var _valid_budget_ms := 330.0
var _session := ""
var _capture_id := -1.0
var _revision := -1
var _await_revision := -1
var _calibrated_tracking := false
var _context_sent_ms := -1
var _context_allowed := false
var _head_yaw_samples: Array[Array] = []
var _head_shake_ms := -1


func _ready() -> void:
	bind_error = _udp.bind(port, "127.0.0.1")
	if bind_error != OK:
		push_error("Pose UDP bind failed on 127.0.0.1:%d: %s" % [port, error_string(bind_error)])
		set_process(false)


func _process(_delta: float) -> void:
	_poll_bridge()
	_send_neutral_context()
	# Bound per-frame work, including malformed local datagrams.
	for _index in range(mini(_udp.get_available_packet_count(), 64)):
		var bytes := _udp.get_packet()
		if _udp.get_packet_ip() != "127.0.0.1" or bytes.size() > 1024:
			continue
		var json := JSON.new()
		if json.parse(bytes.get_string_from_utf8()) == OK:
			_accept(json.data, Time.get_ticks_msec())
	_check_timeout(Time.get_ticks_msec())


func start_bridge() -> void:
	if bridge_pid > 0 and OS.is_process_running(bridge_pid):
		return
	if bind_error != OK:
		bridge_status = "FAILED: UDP 5055 unavailable; A/D fallback"
		return
	if _last_packet_ms >= 0 and Time.get_ticks_msec() - _last_packet_ms < timeout_seconds * 1000:
		bridge_status = "EXTERNAL bridge reused (not owned)"
		return
	var script := BridgePaths.resolve("res://bridge/pose_bridge.py")
	if not FileAccess.file_exists(script):
		bridge_status = "FAILED: missing bridge/pose_bridge.py; keyboard fallback"
		return
	var executable := python_executable
	if executable.is_empty():
		var interpreter := "Scripts/python.exe" if OS.get_name() == "Windows" else "bin/python"
		executable = "res://.venv/".path_join(interpreter)
	executable = BridgePaths.resolve(executable)
	if not FileAccess.file_exists(executable):
		bridge_status = "FAILED: missing Python; check .venv or PoseReceiver.python_executable"
		return
	var arguments := PackedStringArray(["-u", script, "--managed", "--no-preview",
		"--preview-port", str(preview_port)])
	arguments.append_array(bridge_arguments)
	_bridge_output = ""
	_context_sent_ms = -1
	_bridge_pipes = OS.execute_with_pipe(executable, arguments, false)
	bridge_pid = int(_bridge_pipes.get("pid", -1))
	bridge_status = "STARTING camera bridge (PID %d)" % bridge_pid if bridge_pid > 0 else "FAILED: could not start Python; A/D fallback"


func _neutral_update_allowed() -> bool:
	var mother := get_node_or_null(mother_context_path)
	return mother != null and mother.get("returning") is bool and mother.get("returning") == false


func _send_neutral_context() -> void:
	var pipe: FileAccess = _bridge_pipes.get("stdio")
	if pipe == null or bridge_pid <= 0:
		return
	var now := Time.get_ticks_msec()
	var allowed := _neutral_update_allowed()
	if _context_sent_ms >= 0 and allowed == _context_allowed and now-_context_sent_ms < neutral_context_interval_seconds*1000:
		return
	pipe.store_line(JSON.stringify({"command": "neutral_context", "allowed": allowed,
		"sent_unix_ms": Time.get_unix_time_from_system()*1000.0}))
	_context_sent_ms = now
	_context_allowed = allowed


func _poll_bridge() -> void:
	if bridge_pid <= 0:
		return
	# Non-blocking, bounded reads prevent a stalled child freezing Godot.
	for stream in ["stdio", "stderr"]:
		var pipe: FileAccess = _bridge_pipes.get(stream)
		if pipe != null:
			var output := pipe.get_buffer(4096).get_string_from_utf8()
			_bridge_output = (_bridge_output + output).right(4096)
	if not OS.is_process_running(bridge_pid):
		bridge_status = "FAILED/EXITED: " + _bridge_output.strip_edges().get_slice("\n", _bridge_output.strip_edges().count("\n")).left(140)
		bridge_pid = -1
		_bridge_pipes.clear()
		_last_valid_ms = -1
		_last_packet_ms = -1
		preview_visible = false
		_publish(0, true, 0.0)
	elif _last_packet_ms >= 0:
		bridge_status = "RUNNING camera bridge (PID %d)" % bridge_pid


func stop_bridge() -> void:
	# Never terminate an external sender or search/kill other Python processes.
	if bridge_pid > 0 and OS.is_process_running(bridge_pid):
		OS.kill(bridge_pid)
	bridge_pid = -1
	_bridge_pipes.clear()
	bridge_status = "OFF (owned bridge stopped)"
	for _index in range(mini(_udp.get_available_packet_count(), 64)):
		_udp.get_packet()
	_last_packet_ms = -1
	_last_valid_ms = -1
	seq = -1
	preview_visible = false
	_session = ""
	_capture_id = -1
	_revision = -1
	_await_revision = -1
	_publish(0, true, 0.0)


func calibrate_bridge() -> bool:
	var pipe: FileAccess = _bridge_pipes.get("stdio")
	if pipe == null or bridge_pid <= 0 or not OS.is_process_running(bridge_pid):
		return false
	pipe.store_line(JSON.stringify({"command": "calibrate"}))
	_await_revision = _revision + 1
	_last_valid_ms = -1
	_publish(0, true, 0.0)
	return pipe.get_error() == OK


func has_calibrated_tracking() -> bool:
	return _calibrated_tracking and not tracking_lost


func _accept(data: Variant, now: int) -> void:
	if not data is Dictionary:
		return
	for field in ["v", "seq", "side", "quality"]:
		if not data.has(field) or not _number(data[field]):
			return
	if (data.v != 1 and data.v != 2 and data.v != 3) or not data.get("valid") is bool:
		return
	if data.seq < 0 or data.seq > 9007199254740991 or floor(data.seq) != data.seq:
		return
	if abs(data.side) > 1 or floor(data.side) != data.side or data.quality < 0.0 or data.quality > 1.0:
		return
	if data.v == 3 and (not _number(data.get("forward")) or absf(float(data.forward)) > 1.0):
		return
	var extra := {}
	if data.v >= 2:
		extra = _continuous(data)
		if extra.is_empty():
			return
		if data.session != _session and not _session.is_empty() and now - _last_packet_ms < timeout_seconds * 1000:
			return
		if data.session == _session and (data.revision < _revision or data.revision < _await_revision):
			return
		if data.session == _session and data.valid and data.capture_id <= _capture_id:
			return # Snapshot/preview heartbeats never refresh a captured frame.
	elif not _session.is_empty() and now - _last_packet_ms < timeout_seconds * 1000:
		return
	# A new sequence baseline is accepted only after a full quiet timeout.
	if _last_packet_ms >= 0 and now - _last_packet_ms < timeout_seconds * 1000 and data.seq <= seq:
		return
	seq = int(data.seq)
	_last_packet_ms = now
	if data.v != 3 or data.session != _session or data.revision != _revision or now - _last_valid_ms >= _valid_budget_ms:
		clear_head_shake()
	_valid_budget_ms = minf(timeout_seconds, source_max_age_seconds) * 1000 if data.v >= 2 else timeout_seconds * 1000
	if data.v >= 2:
		if data.session != _session:
			_await_revision = -1
		_capture_id = float(data.capture_id)
		_session = data.session
		_revision = int(data.revision)
		preview_visible = data.get("preview_shown", false) == true
	var ready: bool = data.valid and data.quality >= (minimum_tracking_quality if data.v >= 2 else minimum_quality)
	if data.v >= 2:
		ready = ready and data.calibrated and not data.paused and extra.age < _valid_budget_ms
	_calibrated_tracking = ready and data.v >= 2
	if not ready:
		_publish(0, true, 0.0)
		return
	_last_valid_ms = now - ceili(float(extra.get("age", 0.0)))
	_publish(int(data.side), false, float(data.quality), float(data.get("x", data.side)), float(data.forward) if data.v == 3 else 0.0)
	var yaw: Variant = data.get("head_yaw_deg")
	if data.v == 3 and _number(yaw) and absf(float(yaw)) <= 50.0:
		_sample_head_yaw(float(yaw), int(data.capture_id))
	else:
		clear_head_shake()


func _sample_head_yaw(yaw: float, captured_ns: int) -> void:
	var oldest_ns := captured_ns - roundi(head_shake_window_seconds * 1e9)
	while not _head_yaw_samples.is_empty() and int(_head_yaw_samples[0][0]) < oldest_ns:
		_head_yaw_samples.pop_front()
	var right_peak := yaw
	var left_peak := yaw
	# Search back for two opposite sweeps in capture order within one window.
	for index in range(_head_yaw_samples.size() - 1, -1, -1):
		var earlier := float(_head_yaw_samples[index][1])
		if (right_peak - maxf(earlier, yaw) >= head_shake_sweep_degrees
				or minf(earlier, yaw) - left_peak >= head_shake_sweep_degrees):
			_head_yaw_samples.clear()
			_head_shake_ms = _last_valid_ms
			break
		right_peak = maxf(right_peak, earlier)
		left_peak = minf(left_peak, earlier)
	_head_yaw_samples.append([captured_ns, yaw])


func take_head_shake() -> bool:
	var pending := _head_shake_ms >= 0 and Time.get_ticks_msec() - _head_shake_ms < _valid_budget_ms
	_head_shake_ms = -1
	return pending


func clear_head_shake() -> void:
	_head_yaw_samples.clear()
	_head_shake_ms = -1


func _continuous(data: Dictionary) -> Dictionary:
	for field in ["x", "capture_id", "capture_age_ms", "sent_unix_ms", "revision"]:
		if not data.has(field) or not _number(data[field]):
			return {}
	if not data.get("calibrated") is bool or not data.get("paused") is bool:
		return {}
	if not data.get("session") is String or data.session.is_empty() or data.session.length() > 64:
		return {}
	if absf(data.x) > 1.0 or int(signf(data.x)) != int(data.side):
		return {}
	if data.capture_id < 0 or data.capture_id > 9007199254740991 or floor(data.capture_id) != data.capture_id:
		return {}
	if data.revision < 0 or floor(data.revision) != data.revision or data.capture_age_ms < 0:
		return {}
	# Same Windows host UTC clock: never compare Python/Godot monotonic origins.
	var transit := Time.get_unix_time_from_system() * 1000.0 - float(data.sent_unix_ms)
	var age := float(data.capture_age_ms) + maxf(0.0, transit)
	return {"age": age if transit >= -5.0 else INF}


func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))


func _check_timeout(now: int) -> void:
	if _last_valid_ms < 0 or now - _last_valid_ms >= _valid_budget_ms:
		_publish(0, true, 0.0)


func _publish(next_side: int, lost: bool, next_quality: float, next_turn: float = NAN, next_forward: float = 0.0) -> void:
	if lost:
		clear_head_shake()
	var value := 0.0 if lost else (float(next_side) if is_nan(next_turn) else next_turn)
	var changed := side != next_side or tracking_lost != lost or quality != next_quality or turn != value or forward != next_forward
	side = next_side
	turn = value
	forward = 0.0 if lost else next_forward
	tracking_lost = lost
	quality = next_quality
	if changed:
		pose_changed.emit(side, tracking_lost, quality)


func _exit_tree() -> void:
	stop_bridge()
	_udp.close()
