extends CanvasLayer
## Observes the loop and owns the F1 visibility switch.

@export var mode_status: String = "BASELINE"
@export var state_status: String = "GUARD (placeholder)"
@export var pose_status: String = "NOT INITIALIZED"
@export var controller_status: String = "UNVERIFIED (not initialized)"
@export var feedback_status: String = "OFF (not initialized)"
@export var panel_offset: Vector2 = Vector2(16, 16)
@export_range(0.0, 1.0) var status_width_ratio := 0.0
@export_multiline var controls_hint := (
	"W/S: forward/back | A/D: gradual turn | Space: attack\n"
	+ "F1: UI | V: camera preview | live: Pose left/right + pitch forward/back + L2/R2 attack")

var preview_input_blocked := false
var _label: Label
var _preview_layer: CanvasLayer
var _preview_panel: PanelContainer
var _preview_status: Label
var _preview_image: TextureRect
var _preview_http: HTTPRequest
var _preview_elapsed := 0.0
var _preview_waiting := false
var _preview_pid := -1
var _preview_frame_ms := -1


func _ready() -> void:
	layer = 10
	hide()
	var panel := PanelContainer.new()
	panel.name = "StatusPanel"
	panel.position = panel_offset
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	panel.add_child(margin)

	var label := Label.new()
	_label = label
	label.name = "StatusLabel"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = "F1: toggle UI\nmode: %s\nstate: %s\npose: %s\ncontroller: %s\nfeedback: %s" % [
		mode_status, state_status, pose_status, controller_status, feedback_status
	]
	margin.add_child(label)
	if status_width_ratio > 0.0:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		get_viewport().size_changed.connect(_fit_status_width)
		_fit_status_width()
	_create_preview()
	visibility_changed.connect(_refresh_preview.bind(0.0))


func _fit_status_width() -> void:
	_label.custom_minimum_size.x = get_viewport().get_visible_rect().size.x * status_width_ratio


func set_top_clearance(pixels: float) -> void:
	var panel: Control = $StatusPanel
	panel.position.y = maxf(panel_offset.y, pixels)


func _create_preview() -> void:
	# Draw the preview above the status panel while preserving its V preference.
	_preview_layer = CanvasLayer.new()
	_preview_layer.name = "PosePreview"
	_preview_layer.layer = 11
	_preview_layer.process_mode = process_mode
	get_parent().add_child.call_deferred(_preview_layer)
	_preview_panel = PanelContainer.new()
	_preview_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_panel.hide()
	_preview_layer.add_child(_preview_panel)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_panel.add_child(column)
	_preview_status = Label.new()
	_preview_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_preview_status)
	_preview_image = TextureRect.new()
	_preview_image.custom_minimum_size = Vector2(384, 460)
	_preview_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_preview_image)
	_preview_http = HTTPRequest.new()
	_preview_http.timeout = 0.5
	_preview_http.body_size_limit = 262144
	_preview_http.request_completed.connect(_preview_received)
	_preview_layer.add_child(_preview_http)


func _process(delta: float) -> void:
	_refresh()
	_refresh_preview(delta)


func _refresh_preview(delta: float) -> void:
	if not get_parent().is_node_ready() or get_parent().get("gateway") == null:
		return
	var gateway = get_parent().gateway
	var pose = gateway.pose
	_preview_panel.visible = visible and pose.preview_enabled and gateway.mode == "live_hardware" and gateway.pose_enabled
	if not _preview_panel.visible or pose.bridge_pid != _preview_pid:
		_preview_http.cancel_request()
		_preview_waiting = false
		_preview_image.texture = null
		_preview_frame_ms = -1
	_preview_pid = pose.bridge_pid
	if not _preview_panel.visible:
		return
	_preview_panel.position = (get_viewport().get_visible_rect().size - _preview_panel.size - Vector2(16, 16)).max(Vector2(8, 8))
	_preview_status.text = "V: preview | Pose: %s" % ("LOST / reacquiring" if pose.tracking_lost else "OK")
	if _preview_frame_ms < 0 or Time.get_ticks_msec() - _preview_frame_ms > 1000:
		_preview_image.texture = null
		_preview_status.text += " | waiting for image"
	_preview_elapsed += delta
	if _preview_elapsed < 0.2 or _preview_waiting or pose.bridge_pid <= 0:
		return
	_preview_elapsed = 0.0
	_preview_waiting = _preview_http.request("http://127.0.0.1:%d/preview.jpg" % pose.preview_port) == OK


func _preview_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_preview_waiting = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200 or not _preview_panel.visible:
		return
	var image := Image.new()
	if image.load_jpg_from_buffer(body) == OK and image.get_width() <= 640 and image.get_height() <= 640:
		_preview_image.texture = ImageTexture.create_from_image(image)
		_preview_frame_ms = Time.get_ticks_msec()


func _refresh() -> void:
	var scene := get_parent()
	if not scene.is_node_ready() or not scene.has_method("debug_text"):
		return
	var mother_position: Vector3 = scene.mother.global_position
	_label.text = (controls_hint + "\n"
		+ "母体坐标（世界，米）  X %.2f  Y %.2f  Z %.2f\n" % [mother_position.x, mother_position.y, mother_position.z]
		+ scene.gateway.debug_text() + "\n"
		+ scene.debug_text())


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_F1:
			visible = not visible
			get_viewport().set_input_as_handled()
		elif event.pressed and not event.echo and event.keycode == KEY_V and not preview_input_blocked:
			var gateway = get_parent().get("gateway")
			if gateway != null:
				gateway.pose.preview_enabled = not gateway.pose.preview_enabled
				get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if is_instance_valid(_preview_layer):
		_preview_layer.queue_free()
