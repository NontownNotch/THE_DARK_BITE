extends SceneTree
## Default: protocol + real localhost UDP tests. --listen: terminal monitor.

const Receiver = preload("res://scripts/input/pose_receiver.gd")
class ReturnProbe extends Node3D:
	var returning := false
var receiver
var failures: int = 0
var sender := PacketPeerUDP.new()

class PreviewHost extends Node:
	var gateway := {"mode": "live_hardware", "pose_enabled": true, "pose": {"preview_enabled": true,
		"bridge_pid": 1, "tracking_lost": false, "preview_port": 15056}}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	receiver = Receiver.new()
	root.add_child(receiver)
	var probe := ReturnProbe.new()
	root.add_child(probe)
	receiver.mother_context_path = probe.get_path()
	_check(receiver._neutral_update_allowed(), "known manual mother permits neutral adaptation")
	probe.returning = true
	_check(not receiver._neutral_update_allowed(), "autonomous RETURN freezes neutral adaptation")
	probe.free()
	_check(not receiver._neutral_update_allowed(), "missing mother context freezes adaptation")
	if receiver.bind_error != OK:
		quit(1)
		return
	if "--external" in OS.get_cmdline_user_args():
		await _external()
		return
	if "--listen" in OS.get_cmdline_user_args():
		receiver.pose_changed.connect(func(side, lost, quality):
			print("side=%d tracking_lost=%s quality=%.2f seq=%d" % [side, lost, quality, receiver.seq]))
		print("POSE_LISTEN 127.0.0.1:5055; tracking_lost=true; Ctrl+C to exit")
		return
	_check(receiver.tracking_lost and receiver.side == 0, "startup lost")
	var now := Time.get_ticks_msec()
	var deadline := roundi(receiver.timeout_seconds * 1000)
	receiver._accept(_packet(10, -1), now)
	_check(receiver.side == -1 and not receiver.tracking_lost, "valid left")
	for invalid in [null, [], {}, {"v": 2}, "bad"]:
		receiver._accept(invalid, now + 1)
	for field in ["v", "seq", "side", "quality", "valid"]:
		var bad := _packet(11, 1)
		bad.erase(field)
		receiver._accept(bad, now + 1)
	for change in [{"v": 2}, {"v": true}, {"seq": -1}, {"seq": 1.5},
			{"side": 2}, {"side": "1"}, {"quality": 1.1}, {"quality": NAN}, {"valid": 1}]:
		var bad := _packet(11, 1)
		bad.merge(change, true)
		receiver._accept(bad, now + 1)
	_check(receiver.seq == 10 and receiver.side == -1, "malformed packets ignored")
	receiver._accept(_packet(9, 1), now + 300)
	receiver._accept(_packet(10, 1), now + 300)
	receiver._check_timeout(now + deadline - 1)
	_check(not receiver.tracking_lost and receiver.side == -1, "old/duplicate ignored; before deadline")
	receiver._check_timeout(now + deadline)
	_check(receiver.tracking_lost and receiver.side == 0, "lost at deadline; replay did not refresh")
	receiver._accept(_packet(0, 1), now + deadline + 1)
	_check(receiver.side == 1 and not receiver.tracking_lost, "restart after quiet timeout")
	var bad_pose := _packet(1, -1)
	bad_pose.valid = false
	receiver._accept(bad_pose, now + deadline + 2)
	_check(receiver.tracking_lost and receiver.side == 0, "invalid pose immediately lost")
	bad_pose = _packet(2, -1)
	bad_pose.quality = 0.1
	receiver._accept(bad_pose, now + deadline + 3)
	_check(receiver.tracking_lost, "low quality lost")
	_continuous_protocol(now + deadline + 4)
	# Recreate to use only real wall time for UDP integration.
	root.remove_child(receiver)
	receiver.free()
	receiver = Receiver.new()
	root.add_child(receiver)
	sender.set_dest_address("127.0.0.1", 5055)
	sender.put_packet("not JSON".to_utf8_buffer())
	sender.put_packet("x".repeat(1100).to_utf8_buffer())
	for index in range(3):
		sender.put_packet(JSON.stringify(_packet(index, index - 1)).to_utf8_buffer())
		await create_timer(0.04).timeout
		_check(receiver.side == index - 1 and not receiver.tracking_lost,
			"UDP side %d (actual=%d lost=%s seq=%d)" % [index - 1, receiver.side, receiver.tracking_lost, receiver.seq])
	var last_valid: int = receiver._last_valid_ms
	while not receiver.tracking_lost and Time.get_ticks_msec() - last_valid < 500:
		await process_frame
	var elapsed := Time.get_ticks_msec() - last_valid
	_check(receiver.tracking_lost and receiver.side == 0, "sender silence clears side")
	_check(elapsed <= 350, "silence tracking_lost within 350ms")
	# Polling happens once per frame; report actual elapsed rather than inventing precision.
	print("UDP timeout observed at %dms (configured %dms)" % [elapsed, deadline])
	sender.close()
	await _preview_test()
	print("POSE_RECEIVER_TEST: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)


func _preview_test() -> void:
	# Synthetic JPEG over real loopback HTTP; never opens a camera.
	var server := TCPServer.new()
	if server.listen(15056, "127.0.0.1") != OK:
		_check(false, "preview test loopback port available")
		return
	var host := PreviewHost.new()
	root.add_child(host)
	var overlay = load("res://scripts/ui/debug_overlay.gd").new()
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(overlay)
	paused = true
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_V
	_check(not overlay.visible and not overlay._preview_image.visible, "gameplay preview starts closed")
	overlay._input(event)
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible, "V waits for a frame without a placeholder")
	var image := Image.create(16, 12, false, Image.FORMAT_RGB8)
	image.fill(Color.DARK_CYAN)
	var jpeg := image.save_jpg_to_buffer()
	var peer: StreamPeerTCP
	var replied := false
	var deadline := Time.get_ticks_msec() + 2000
	while overlay._preview_image.texture == null and Time.get_ticks_msec() < deadline:
		if peer == null and server.is_connection_available():
			peer = server.take_connection()
		if peer != null and not replied:
			peer.poll()
			if peer.get_available_bytes() > 0:
				var request := peer.get_utf8_string(peer.get_available_bytes())
				_check(request.begins_with("GET /preview.jpg "), "preview requests annotated endpoint")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: image/jpeg\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % jpeg.size()).to_utf8_buffer())
				peer.put_data(jpeg)
				replied = true
		await process_frame
	overlay._refresh_preview(0.0)
	_check(paused and not overlay.visible and overlay._preview_image.visible,
		"V opens the preview and the loopback JPEG updates during pause with F1 closed")
	_check(overlay._preview_layer.get_child_count() == 2 and overlay._preview_image.get_child_count() == 0,
		"the preview layer contains only the image and its HTTP request")
	if peer != null:
		peer.disconnect_from_host()
	server.stop()
	overlay.set_process(false)
	var deliver_frame := func() -> void:
		overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
		overlay._refresh_preview(0.0)
	for key in [KEY_F3, KEY_F4]:
		event.keycode = key
		overlay._input(event)
		_check(overlay._preview_image.visible, "existing F3/F4 do not toggle preview")
	event.keycode = KEY_F1
	overlay._input(event)
	overlay._input(event)
	_check(not overlay.visible and overlay._preview_image.visible and overlay._preview_image.texture != null,
		"F1 can open and close diagnostics independently of the preview")
	event.keycode = KEY_V
	event.echo = true
	overlay._input(event)
	_check(overlay._preview_image.visible, "V echo ignored")
	event.echo = false
	overlay._input(event)
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible and overlay._preview_image.texture == null, "V hides preview and clears image")
	_check(host.gateway.mode == "live_hardware", "V leaves Pose mode enabled")
	host.gateway.pose.tracking_lost = true
	deliver_frame.call()
	_check(not overlay.visible and overlay._preview_image.visible,
		"a new tracking loss opens the preview with F1 closed")
	overlay._input(event)
	overlay._refresh_preview(0.0)
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible, "V can dismiss a loss preview for the current outage")
	host.gateway.pose.tracking_lost = false
	overlay._refresh_preview(0.0)
	host.gateway.pose.tracking_lost = true
	deliver_frame.call()
	_check(overlay._preview_image.visible, "a later tracking loss opens the preview again")
	host.gateway.pose.tracking_lost = false
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible, "automatic preview closes when tracking recovers")
	overlay._input(event)
	deliver_frame.call()
	_check(overlay._preview_image.visible, "re-enabled preview accepts a new image")
	for lost in [true, false]:
		host.gateway.pose.tracking_lost = lost
		overlay._refresh_preview(0.0)
	_check(overlay._preview_image.visible, "a manually opened preview stays open after recovery")
	host.gateway.pose_enabled = false
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible and overlay._preview_image.texture == null,
		"USB-only mode hides the preview and clears the previous image")
	host.gateway.pose_enabled = true
	deliver_frame.call()
	_check(overlay._preview_image.visible, "restoring the camera mode shows a new frame")
	overlay._preview_frame_ms = Time.get_ticks_msec() - 1001
	overlay._refresh_preview(0.0)
	_check(not overlay._preview_image.visible, "a stale frame disappears without a placeholder")
	paused = false
	host.queue_free()
	await process_frame


func _packet(sequence: int, direction: int) -> Dictionary:
	return {"v": 1, "seq": sequence, "side": direction, "quality": 0.9, "valid": true}


func _v2(sequence: int, value: float, capture: int) -> Dictionary:
	return {"v": 2, "seq": sequence, "session": "unit-test", "revision": 0,
		"side": int(signf(value)), "x": value, "valid": true, "quality": 0.45,
		"calibrated": true, "paused": false, "capture_id": capture,
		"capture_age_ms": 10.0, "sent_unix_ms": Time.get_unix_time_from_system() * 1000.0}


func _continuous_protocol(now: int) -> void:
	receiver._accept(_v2(100, 0.25, 1), now)
	_check(receiver.turn == 0.25 and not receiver.tracking_lost, "v2 strength/quality pass unchanged")
	for field in ["x", "session", "revision", "capture_id", "capture_age_ms", "sent_unix_ms", "calibrated", "paused"]:
		var bad := _v2(101, 0.5, 2)
		bad.erase(field)
		receiver._accept(bad, now + 1)
	for change in [{"x": NAN}, {"x": 1.1}, {"side": -1}, {"capture_id": -1},
			{"capture_age_ms": -1}, {"session": ""}, {"revision": 0.5}, {"calibrated": 1}]:
		var bad := _v2(101, 0.5, 2)
		bad.merge(change, true)
		receiver._accept(bad, now + 1)
	_check(receiver.seq == 100 and receiver.turn == 0.25, "malformed v2 metadata rejected")
	var previous: int = receiver._last_valid_ms
	receiver._accept(_v2(101, 1.0, 1), now + 1)
	_check(receiver._last_valid_ms == previous and receiver.turn == 0.25, "duplicate capture cannot refresh input")
	var packet := _v2(102, 1.0, 2)
	packet.capture_age_ms = 310
	receiver._accept(packet, now + 2)
	_check(receiver.tracking_lost and receiver.turn == 0.0, "old source frame clears turn")
	packet = _v2(103, 0.8, 3)
	packet.sent_unix_ms -= 400
	receiver._accept(packet, now + 3)
	_check(receiver.tracking_lost, "UDP queue transit age counted")
	packet = _v2(104, 0.8, 4)
	packet.sent_unix_ms += 400
	receiver._accept(packet, now + 4)
	_check(receiver.tracking_lost, "future wall-clock packet cannot drive input")
	receiver._accept(_v2(105, -0.6, 5), now + 5)
	_check(receiver.turn == -0.6 and receiver.side == -1, "fresh source restores continuous input")
	packet = _v2(106, 0.0, 6)
	packet.valid = false
	packet.paused = true
	receiver._accept(packet, now + 6)
	_check(receiver.tracking_lost and receiver.turn == 0, "long-loss pause clears Pose")
	receiver._accept(_v2(107, -0.6, 7), now + 800)
	_check(not receiver.tracking_lost and receiver.turn == -0.6, "reacquired Pose resumes same session/revision without R")
	receiver._await_revision = 1
	receiver._accept(_v2(108, -1.0, 8), now + 801)
	_check(receiver.turn == -0.6, "old calibration cannot acknowledge a new request")
	packet = _v2(109, 0.0, 9)
	packet.revision = 1
	packet.calibrated = false
	packet.valid = false
	receiver._accept(packet, now + 802)
	_check(receiver.tracking_lost, "new calibration blocks shoulder turn")
	packet = _v2(110, 0.5, 10)
	packet.revision = 1
	receiver._accept(packet, now + 803)
	_check(receiver.turn == 0.5, "new calibrated revision accepted")
	packet = _v2(111, -0.5, 11)
	packet.v = 3
	packet.revision = 1
	packet.forward = 0.7
	receiver._accept(packet, now + 804)
	_check(receiver.forward == 0.7 and receiver.turn == -0.5, "v3 simultaneous axes")
	for invalid in [NAN, 1.1, "0.5", true]:
		packet.seq = 112
		packet.capture_id = 12
		packet.forward = invalid
		receiver._accept(packet, now + 805)
	_check(receiver.seq == 111, "invalid v3 forward rejected")
	receiver._check_timeout(now + 1103)
	_check(receiver.tracking_lost and receiver.turn == 0 and receiver.forward == 0, "both axes expire within 300ms")


func _external() -> void:
	var observed := {"sides": [], "invalid": false, "silence_ms": -1}
	receiver.pose_changed.connect(func(direction, lost, _quality):
		print("EXTERNAL side=%d tracking_lost=%s seq=%d" % [direction, lost, receiver.seq])
		if not lost:
			observed.sides.append(direction)
		else:
			observed.invalid = true
			var age: int = Time.get_ticks_msec() - receiver._last_valid_ms
			if age >= roundi(receiver._valid_budget_ms):
				observed.silence_ms = age)
	print("POSE_EXTERNAL_READY")
	await create_timer(10.0).timeout
	for direction in [-1, 0, 1]:
		_check(direction in observed.sides, "Python UDP direction %d" % direction)
	_check(observed.invalid and receiver.tracking_lost, "Python invalid + exit")
	_check(observed.silence_ms >= 0 and observed.silence_ms <= 350, "Python exit timeout <=350ms")
	print("POSE_EXTERNAL_TEST: %s (%d failures), exit timeout=%dms" % [
		"PASS" if failures == 0 else "FAIL", failures, observed.silence_ms])
	quit(0 if failures == 0 else 1)


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + label)
