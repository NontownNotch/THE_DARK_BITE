extends Control
## Task 02 only: raw diagnostics; no game intent or main-scene integration.

@export_range(0.1, 3.0) var pulse_seconds := 0.6
@export_range(0.0, 1.0) var weak_strength := 0.35
@export_range(0.0, 1.0) var strong_strength := 0.6
@export_range(1.0, 5.0) var calibration_seconds := 2.0

# Spike-local boundaries; production integration belongs to a later task.
class DualSenseAdapter extends RefCounted:
	var device := -1
	var neutral_pitch := 0.0
	var neutral_valid := false
	var calibration_end := 0
	var calibration_note := "UNVERIFIED: 尚未校准"

	func connected() -> bool:
		return device in Input.get_connected_joypads()

	func motion_available() -> bool:
		return connected() and Input.has_joy_motion_sensors(device)

	func stop_rumble() -> void:
		if connected():
			Input.stop_joy_vibration(device)

	func cancel_calibration() -> void:
		if calibration_end > 0 and connected():
			Input.stop_joy_motion_sensors_calibration(device)
			calibration_note = "UNVERIFIED: 校准已中断"
		calibration_end = 0

	func select(id: int) -> void:
		stop_rumble()
		cancel_calibration()
		if motion_available():
			Input.set_joy_motion_sensors_enabled(device, false)
		device = id
		neutral_valid = false
		calibration_note = "UNVERIFIED: 尚未校准"
		if motion_available():
			Input.set_joy_motion_sensors_enabled(device, true)
		print("DualSense spike device=", device)

	func rumble(weak: float, strong: float, seconds: float) -> bool:
		if not connected() or not Input.has_joy_vibration(device):
			return false
		Input.start_joy_vibration(device, weak, strong, seconds)
		return true

	func calibrate(seconds: float) -> void:
		if not motion_available() or calibration_end > 0:
			return
		neutral_valid = false
		Input.start_joy_motion_sensors_calibration(device)
		calibration_end = Time.get_ticks_msec() + int(seconds * 1000.0)
		calibration_note = "采集中：保持中立静止；移动会使结果无效"
		print("Calibration started; gyro before=", Input.get_joy_gyroscope(device))

	func pitch() -> float:
		var gravity := Input.get_joy_gravity(device)
		return atan2(gravity.z, -gravity.y)

	func update() -> void:
		if calibration_end == 0 or Time.get_ticks_msec() < calibration_end:
			return
		Input.stop_joy_motion_sensors_calibration(device)
		calibration_end = 0
		neutral_valid = Input.is_joy_motion_sensors_calibrated(device) and Input.get_joy_gravity(device).length() > 1.0
		neutral_pitch = pitch() if neutral_valid else 0.0
		calibration_note = "API完成；请人工验证回中立/漂移" if neutral_valid else "UNVERIFIED: 无有效重力或校准未完成"
		print(calibration_note, "; offsets=", Input.get_joy_motion_sensors_calibration(device), "; gyro after=", Input.get_joy_gyroscope(device))

class FeedbackManager extends RefCounted:
	var adapter: DualSenseAdapter
	var end_ms := 0
	var request_note := "尚未请求"
	var felt := "UNVERIFIED"
	var was_sent := false

	func stop() -> void:
		adapter.stop_rumble()
		end_ms = 0
		request_note = "已停止"

	func update() -> void:
		if end_ms > 0 and Time.get_ticks_msec() >= end_ms:
			adapter.stop_rumble()
			end_ms = 0

	func request(event: String, strength: float, seconds: float) -> void:
		stop()
		felt = "UNVERIFIED"
		was_sent = false
		if adapter.calibration_end > 0:
			request_note = "校准期间拒绝震动；完成后重试"
			return
		var weak := strength if event == "test_weak" else 0.0
		var strong := strength if event == "test_strong" else 0.0
		if adapter.rumble(weak, strong, seconds):
			was_sent = true
			end_ms = Time.get_ticks_msec() + int(seconds * 1000.0)
			request_note = "%s: %.2f / %.2fs" % [event, strength, seconds]
		else:
			request_note = "未发送：无设备或 API 不报告 rumble 支持"
		print("Rumble request: ", request_note, "; physical=UNVERIFIED")

var adapter := DualSenseAdapter.new()
var feedback := FeedbackManager.new()
var devices := OptionButton.new()
var readout := Label.new()
var controls := HFlowContainer.new()

func _ready() -> void:
	feedback.adapter = adapter
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)
	column.add_child(devices)
	column.add_child(controls)
	column.add_child(readout)
	readout.add_theme_font_size_override("font_size", 18)
	devices.item_selected.connect(func(index: int): _select(devices.get_item_id(index)))
	_button("1 弱马达", func(): feedback.request("test_weak", weak_strength, pulse_seconds))
	_button("2 强马达", func(): feedback.request("test_strong", strong_strength, pulse_seconds))
	_button("Esc 停止", feedback.stop)
	_button("C 静止校准", _calibrate)
	_button("Y 确实感觉到震动", func(): _confirm(true))
	_button("N 未感觉到震动", func(): _confirm(false))
	Input.joy_connection_changed.connect(_connections_changed)
	_refresh_devices()
	print("DualSense spike ready; session physical confirmation UNVERIFIED")

func _button(caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(action)
	controls.add_child(button)

func _select(id: int) -> void:
	feedback.stop()
	feedback.felt = "UNVERIFIED"
	feedback.was_sent = false
	adapter.select(id)

func _connections_changed(_id: int, _connected: bool) -> void:
	_refresh_devices()

func _refresh_devices() -> void:
	devices.clear()
	var ids := Input.get_connected_joypads()
	for id in ids:
		devices.add_item("%s [ID %d]" % [Input.get_joy_name(id), id], id)
	if not adapter.connected():
		_select(ids[0] if not ids.is_empty() else -1)
	if ids.is_empty():
		devices.add_item("无手柄：USB 连接后自动刷新", -1)
	devices.select(maxi(0, devices.get_item_index(adapter.device)))

func _calibrate() -> void:
	feedback.stop()
	adapter.calibrate(calibration_seconds)

func _confirm(felt: bool) -> void:
	if not adapter.connected() or not feedback.was_sent:
		return
	feedback.felt = "人工报告：有震动" if felt else "人工报告：未感觉到"
	print(feedback.felt, "; device=", adapter.device, "; ", feedback.request_note, "; 请人工记录矩阵")

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_1: feedback.request("test_weak", weak_strength, pulse_seconds)
		KEY_2: feedback.request("test_strong", strong_strength, pulse_seconds)
		KEY_ESCAPE: feedback.stop()
		KEY_C: _calibrate()
		KEY_Y: _confirm(true)
		KEY_N: _confirm(false)

func _process(_delta: float) -> void:
	feedback.update()
	adapter.update()
	var lines := PackedStringArray(["USB DualSense / 原生 API 独立测试", "硬件验收见 HARDWARE_MATRIX；API 读数不自动记 PASS。"])
	if adapter.connected():
		var id := adapter.device
		var info := Input.get_joy_info(id)
		lines.append("设备: %s / ID %d / GUID %s" % [Input.get_joy_name(id), id, Input.get_joy_guid(id)])
		lines.append("VID/PID: %s / %s；映射已知: %s" % [info.get("vendor_id", "N/A"), info.get("product_id", "N/A"), Input.is_joy_known(id)])
		lines.append("L2 %.3f    R2 %.3f    左摇杆Y %.3f (显式降级候选)" % [Input.get_joy_axis(id, JOY_AXIS_TRIGGER_LEFT), Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)])
		lines.append("触摸板按下: %s（仅物理按键；轻触/坐标 UNAVAILABLE）" % Input.is_joy_button_pressed(id, JOY_BUTTON_TOUCHPAD))
		lines.append("motion 支持/启用: %s / %s    rate %.1f Hz" % [adapter.motion_available(), Input.is_joy_motion_sensors_enabled(id), Input.get_joy_motion_sensors_rate(id)])
		lines.append("gyro rad/s XYZ: %s\naccel m/s² XYZ: %s" % [Input.get_joy_gyroscope(id), Input.get_joy_accelerometer(id)])
		lines.append("校准 API 标志: %s / offsets: %s" % [Input.is_joy_motion_sensors_calibrated(id), Input.get_joy_motion_sensors_calibration(id)])
		lines.append("中立相对俯仰: %.2f° (重力估计，非积分)" % rad_to_deg(wrapf(adapter.pitch() - adapter.neutral_pitch, -PI, PI)) if adapter.neutral_valid else "中立相对俯仰: UNVERIFIED")
		lines.append("rumble API 支持/计时活动: %s / %s；回读弱强: %s" % [Input.has_joy_vibration(id), Input.is_joy_vibrating(id), Input.get_joy_vibration_strength(id)])
	else:
		lines.append("无设备；数值 N/A；键鼠按钮可用，未发送硬件输出。")
	lines.append("校准: " + adapter.calibration_note)
	lines.append("rumble 请求: %s / 体感: %s" % [feedback.request_note, feedback.felt])
	lines.append("API 回读/计时不是物理震动证明；Y/N 只记录本次人工体感。")
	lines.append("adaptive_trigger / HD Haptics: UNVERIFIED（未接入）\n校准：保持中立静止 → C → 等待完成 → 倾斜 → 回中立。")
	readout.text = "\n".join(lines)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		feedback.stop()
		adapter.cancel_calibration()

func _exit_tree() -> void:
	feedback.stop()
	adapter.select(-1)
