extends SceneTree
## Default: protocol + real localhost UDP tests. --listen: terminal monitor.

const Receiver = preload("res://scripts/input/pose_receiver.gd")
var receiver
var failures: int = 0
var sender := PacketPeerUDP.new()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	receiver = Receiver.new()
	root.add_child(receiver)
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
	print("POSE_RECEIVER_TEST: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)


func _packet(sequence: int, direction: int) -> Dictionary:
	return {"v": 1, "seq": sequence, "side": direction, "quality": 0.9, "valid": true}


func _external() -> void:
	var observed := {"sides": [], "invalid": false, "silence_ms": -1}
	receiver.pose_changed.connect(func(direction, lost, _quality):
		print("EXTERNAL side=%d tracking_lost=%s seq=%d" % [direction, lost, receiver.seq])
		if not lost:
			observed.sides.append(direction)
		else:
			observed.invalid = true
			var age: int = Time.get_ticks_msec() - receiver._last_valid_ms
			if age >= roundi(receiver.timeout_seconds * 1000):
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
