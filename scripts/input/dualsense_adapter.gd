extends Node
## Native input/rumble + owned USB trigger output; physical effects remain UNVERIFIED.

@export var calibration_seconds := 2.0
@export var pitch_deadzone_degrees := 8.0
@export var pitch_fast_degrees := 45.0
@export var gait_hysteresis_degrees := 3.0
@export_range(0.01, 0.5) var walk_speed_ratio := 0.25
@export var drive_acceleration := 0.35 # Normalized speed per second.
@export var drive_deceleration := 0.55
@export var coast_deceleration := 0.35
@export var rein_braking := 1.4
@export_range(0.01, 0.2) var reverse_speed_ratio := 0.10
@export var reverse_delay_seconds := 0.35
# Godot joy sensor axes: nose-down gives negative relative gravity pitch.
@export_enum("Down tilt forward:-1", "Up tilt forward:1") var pitch_sign: int = -1
@export_range(0.0, 1.0, 0.01) var motion_recovery_seconds := 0.12
@export var maximum_still_gyro := 0.35
@export var calibration_dropout_seconds := 0.35
@export var calibration_pose_tolerance_degrees := 6.0
@export var minimum_calibration_samples := 20
@export var gravity_minimum := 7.0
@export var gravity_maximum := 12.5
@export var stick_deadzone := 0.18
@export var flick_detector: Resource = preload("res://scripts/input/pitch_flick.gd").new()
@export var adaptive_triggers: Resource = preload("res://scripts/input/dualsense_triggers.gd").new()
@export var haptic_output: Resource = preload("res://scripts/input/dualsense_pcm.gd").new()

var device := -1
var neutral_pitch := 0.0
var neutral_valid := false
var status := "No controller; keyboard available"
var _calibration_start := -1
var _neutral_sum := Vector3.ZERO
var _neutral_count := 0
var _valid_motion_seconds := 0.0
var _calibration_good_seconds := 0.0
var _calibration_bad_seconds := 0.0
var _neutral_reference := Vector3.ZERO
var _drive_forward := 0.0
var _reverse_hold := 0.0
var _fast_gait := false
var _environment_device := ""
var _environment_active := false


func connected() -> bool:
	return device in Input.get_connected_joypads()


func motion_available() -> bool:
	return connected() and Input.has_joy_motion_sensors(device)


func select(id: int) -> void:
	stop_feedback()
	haptic_output.close()
	_environment_device = ""
	adaptive_triggers.close()
	if motion_available():
		if _calibration_start >= 0:
			Input.stop_joy_motion_sensors_calibration(device)
		Input.set_joy_motion_sensors_enabled(device, false)
	device = id
	neutral_valid = false
	_calibration_start = -1
	_clear_calibration_samples()
	clear_drive_intent()
	_valid_motion_seconds = 0.0
	status = "No controller; keyboard available"
	if motion_available():
		Input.set_joy_motion_sensors_enabled(device, true)


func request_rumble(weak: float, strong: float, seconds: float) -> bool:
	if not connected() or _calibration_start >= 0 or not is_finite(weak) or not is_finite(strong) or not is_finite(seconds) or seconds <= 0.0:
		return false
	haptic_output.stop() # Explicit A/B comparison; rumble and PCM never compete.
	_environment_active = false
	Input.start_joy_vibration(device, clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0), minf(seconds, 0.5))
	return true # Request accepted, not a physical measurement.


func stop_feedback(keep_triggers: bool = false) -> void:
	_environment_active = false
	haptic_output.stop()
	if connected():
		Input.stop_joy_vibration(device)
	if not keep_triggers:
		adaptive_triggers.stop()


func update_attack_feedback(ready: bool, released: bool = true) -> void:
	# Selection belongs to InputGateway; non-DualSense devices keep basic rumble.
	var name_lower := Input.get_joy_name(device).to_lower() if connected() else ""
	adaptive_triggers.set_ready(ready and connected() and _calibration_start < 0
		and ("dualsense" in name_lower or "ps5" in name_lower), released)


func request_attack_trigger(strong: bool, gain: float) -> bool:
	if not connected() or _calibration_start >= 0:
		return false
	return adaptive_triggers.attack(strong, gain)


func _process(delta: float) -> void:
	adaptive_triggers.advance(delta)
	haptic_output.advance(delta)


func request_haptic(command: Dictionary) -> bool:
	if not haptic_output.endpoint_ready:
		return false
	if connected():
		Input.stop_joy_vibration(device)
	if haptic_output.owns_triggers:
		adaptive_triggers.close() # Only the isolated lab takes trigger ownership.
	return haptic_output.play(command)


func request_environment(command: Dictionary) -> bool:
	# Output selection is independent from keyboard/body/controller input selection.
	if DisplayServer.get_name() == "headless":
		return false # Automated scene tests never start real hardware.
	var candidate := -1
	for id in Input.get_connected_joypads():
		var label := Input.get_joy_name(id).to_lower()
		if "dualsense" in label or "ps5" in label or "wireless controller" in label:
			candidate = id
			break
	if candidate < 0:
		if not _environment_device.is_empty():
			haptic_output.close()
		_environment_device = ""
		_environment_active = false
		return false
	var key := "%d:%s" % [candidate, Input.get_joy_name(candidate)]
	if key != _environment_device:
		_environment_device = key # One probe per connection/selection; never respawn on every frame.
		haptic_output.connect_usb(false)
	if not haptic_output.endpoint_ready:
		return false
	if not _environment_active:
		Input.stop_joy_vibration(candidate)
	_environment_active = haptic_output.play(command)
	return _environment_active


func feedback_capabilities() -> String:
	return "basic rumble: %s\nadaptive_trigger=UNVERIFIED (%s); HD Haptics=UNVERIFIED" % [
		"native request available; this run UNVERIFIED" if connected() else "unavailable / keyboard",
		adaptive_triggers.status]


func calibrate() -> void:
	stop_feedback()
	neutral_valid = false
	clear_drive_intent()
	_valid_motion_seconds = 0.0
	_clear_calibration_samples()
	if not motion_available():
		status = "Motion unavailable / UNVERIFIED; LEFT STICK Y fallback (not pitch)"
		return
	if _calibration_start >= 0:
		Input.stop_joy_motion_sensors_calibration(device)
	Input.start_joy_motion_sensors_calibration(device)
	_calibration_start = Time.get_ticks_msec()
	status = "Calibrating: hold a comfortable neutral pose; small tremor is OK"


func sample(delta: float) -> Dictionary:
	var result := {"connected": connected(), "calibrating": false, "valid": false,
		"forward": 0.0, "left": 0.0, "right": 0.0, "source": "invalid motion"}
	if not result.connected:
		neutral_valid = false
		clear_drive_intent()
		_valid_motion_seconds = 0.0
		return result
	result.left = clampf(Input.get_joy_axis(device, JOY_AXIS_TRIGGER_LEFT), 0.0, 1.0)
	result.right = clampf(Input.get_joy_axis(device, JOY_AXIS_TRIGGER_RIGHT), 0.0, 1.0)
	if not motion_available():
		clear_drive_intent()
		_valid_motion_seconds = 0.0
		result.source = "LEFT STICK Y fallback (not pitch; motion UNVERIFIED/unavailable)"
		result.forward = _deadzone(-Input.get_joy_axis(device, JOY_AXIS_LEFT_Y), stick_deadzone, 1.0)
		result.motion_neutral = is_zero_approx(float(result.forward))
		result.valid = true
		status = result.source
		return result
	return _sample_motion(result, {
		"gravity": Input.get_joy_gravity(device), "gyro": Input.get_joy_gyroscope(device),
		"acceleration": Input.get_joy_accelerometer(device),
		"ready": Input.is_joy_motion_sensors_enabled(device) and Input.get_joy_motion_sensors_rate(device) > 0.0,
	}, delta)


func _sample_motion(result: Dictionary, motion: Dictionary, delta: float) -> Dictionary:
	var gravity: Vector3 = motion.gravity
	var gyro: Vector3 = motion.gyro
	var acceleration: Vector3 = motion.acceleration
	var valid: bool = (motion.ready
		and _gravity_valid(gravity) and _gravity_valid(acceleration) and gyro.is_finite())
	var gesture_ready: bool = motion.ready and neutral_valid and _calibration_start < 0 and _gravity_valid(gravity) and gyro.is_finite() and acceleration.is_finite()
	result.gesture_valid = gesture_ready
	result.dash_pressed = false
	result.quick_turn_pressed = false
	if gesture_ready:
		var pitch := rad_to_deg(wrapf(atan2(gravity.z, -gravity.y) - neutral_pitch, -PI, PI)) * pitch_sign
		var flick: int = flick_detector.sample(pitch, gyro, delta, acceleration - gravity)
		result.dash_pressed = flick > 0
		result.quick_turn_pressed = flick < 0
	else:
		flick_detector.reset()
	if _calibration_start >= 0:
		clear_drive_intent()
		_valid_motion_seconds = 0.0
		result.calibrating = true
		_update_calibration(gravity, valid and gyro.length() <= maximum_still_gyro, delta)
		return result
	if not valid:
		clear_drive_intent(not gesture_ready)
		_valid_motion_seconds = 0.0
		# A transient acceleration spike is not a device change or a new neutral.
		status = "Motion paused: waiting for valid samples; neutral retained"
		return result
	if not neutral_valid:
		clear_drive_intent()
		status = "Neutral required: hold still then T (R also resets game)"
		return result
	_valid_motion_seconds = minf(motion_recovery_seconds, _valid_motion_seconds + maxf(0.0, delta))
	if _valid_motion_seconds < motion_recovery_seconds:
		status = "Motion recovering: fresh stable samples required; neutral retained"
		return result
	result.source = "relative gravity pitch"
	var degrees := rad_to_deg(wrapf(atan2(gravity.z, -gravity.y) - neutral_pitch, -PI, PI)) * pitch_sign
	result.forward = _pitch_forward(degrees, delta)
	result.motion_neutral = absf(degrees) <= pitch_deadzone_degrees
	result.valid = true
	status = "%s: %.1f deg | forward %.2f | integration UNVERIFIED" % [result.source, degrees, result.forward]
	return result


func _gravity_valid(vector: Vector3) -> bool:
	return vector.is_finite() and vector.length() >= gravity_minimum and vector.length() <= gravity_maximum


func _clear_calibration_samples() -> void:
	_neutral_sum = Vector3.ZERO
	_neutral_count = 0
	_calibration_good_seconds = 0.0
	_calibration_bad_seconds = 0.0
	_neutral_reference = Vector3.ZERO


func _update_calibration(gravity: Vector3, still: bool, delta: float) -> void:
	var dt := clampf(delta, 0.0, 0.1)
	if not still:
		_calibration_bad_seconds += dt
		if _calibration_bad_seconds >= calibration_dropout_seconds:
			_clear_calibration_samples()
		status = "Calibration: ignoring motion spike; keep a comfortable neutral pose"
		return
	if _neutral_count > 0 and rad_to_deg(_neutral_reference.angle_to(gravity)) > calibration_pose_tolerance_degrees:
		_clear_calibration_samples() # Do not average two different held poses.
	if _neutral_count == 0:
		_neutral_reference = gravity.normalized()
	_calibration_bad_seconds = 0.0
	_neutral_sum += gravity.normalized() # Acceleration magnitude cannot weight the neutral angle.
	_neutral_count += 1
	_calibration_good_seconds += dt
	status = "Calibrating neutral: %d%% (small tremor OK)" % mini(100, int(_calibration_good_seconds / maxf(0.001, calibration_seconds) * 100))
	if _calibration_good_seconds < calibration_seconds or _neutral_count < minimum_calibration_samples:
		return
	var native_ready := _stop_native_calibration()
	_calibration_start = -1
	neutral_valid = true
	neutral_pitch = atan2(_neutral_sum.z, -_neutral_sum.y)
	status = "Gravity neutral captured; native gyro: %s; hardware UNVERIFIED" % ("reports ready" if native_ready else "unconfirmed (gravity input only)")


func _stop_native_calibration() -> bool:
	Input.stop_joy_motion_sensors_calibration(device)
	return Input.is_joy_motion_sensors_calibrated(device)


func clear_drive_intent(reset_flick: bool = true) -> void:
	_drive_forward = 0.0
	_reverse_hold = 0.0
	_fast_gait = false
	if reset_flick:
		flick_detector.reset()


func _pitch_forward(degrees: float, delta: float) -> float:
	var dt := clampf(delta, 0.0, 0.1)
	if not is_finite(degrees):
		clear_drive_intent()
		return 0.0
	if absf(degrees) <= pitch_deadzone_degrees:
		_fast_gait = false
		_reverse_hold = 0.0
		_drive_forward = move_toward(_drive_forward, 0.0, coast_deceleration * dt)
		return _drive_forward
	if degrees < 0.0:
		_fast_gait = false
		if _drive_forward > 0.0:
			var pull := absf(_deadzone(degrees, pitch_deadzone_degrees, pitch_fast_degrees))
			_drive_forward = move_toward(_drive_forward, 0.0, rein_braking * lerpf(0.4, 1.0, pull) * dt)
			_reverse_hold = 0.0 # A brake frame can never also reverse.
		elif _reverse_hold < reverse_delay_seconds:
			_reverse_hold += dt
		else:
			_drive_forward = move_toward(_drive_forward, -reverse_speed_ratio, drive_acceleration * dt)
	else:
		_reverse_hold = 0.0
		var target := _forward_target(degrees)
		var braking := _drive_forward < 0.0 or target < _drive_forward
		_drive_forward = move_toward(_drive_forward, 0.0 if _drive_forward < 0.0 else target, (drive_deceleration if braking else drive_acceleration) * dt)
	return _drive_forward


func _forward_target(degrees: float) -> float:
	# Two fixed gaits; hysteresis prevents chatter around the gear boundary.
	if degrees >= pitch_fast_degrees:
		_fast_gait = true
	elif degrees < maxf(pitch_deadzone_degrees, pitch_fast_degrees - gait_hysteresis_degrees):
		_fast_gait = false
	return 1.0 if _fast_gait else walk_speed_ratio


func _deadzone(value: float, deadzone: float, full: float) -> float:
	return signf(value) * clampf((absf(value) - deadzone) / maxf(0.001, full - deadzone), 0.0, 1.0)


func _exit_tree() -> void:
	select(-1)
