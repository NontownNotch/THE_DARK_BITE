extends "res://scripts/opening/opening_controls.gd"
## Production opening entry. Encounter producers are installed with their own beats.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const Events = preload("res://scripts/opening/opening_events.gd")
const AlarmCues = preload("res://scripts/opening/opening_alarm_cues.gd")
const PAUSED_INTENT := {"source": "opening_hold", "motion_paused": true,
	"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}

@export var juvenile_call: AudioStream
@export_range(0.6, 1.0, 0.01) var rescue_body_screen_bottom := 0.76
@export var alarm_push_seconds := 5.6
@export var forward_dim_fade_seconds := 0.4

enum Tutorial { NONE, FORWARD, ATTACK }

@onready var _rescue_shot: Camera3D = $Reveal/Rescue
@onready var _camera_ready_hold: Timer = $Reveal/CameraReadyHold
@onready var _objective: Label = $Overlay/Objective
@onready var _alarm_letter: Label = $Overlay/AlarmLetter
@onready var _forward_dim: ColorRect = $Overlay/ForwardDim
@onready var rescue = $WhitewoodRescue

var flow := Flow.new()
var events := Events.new()
var alarm_cues := AlarmCues.new()
var _scope := Vector3i.ZERO
var _rescue_frame: Camera3D
var _alarm_push: Tween
var _alarm_closeup: Transform3D
var _alarm_closeup_fov: float
var _gateway_process_mode: Node.ProcessMode
var _forward_fade: Tween
var _tutorial := Tutorial.NONE
var _attack_locked := false
var _pending_attack: Dictionary = {}


func _ready() -> void:
	super._ready()
	camera_rig.body_screen_bottom = rescue_body_screen_bottom
	$Bay/Routes.hide()
	$Bay/Blocking/JaguarBank.hide()
	$Bay/Signs/Jaguar.hide()
	$Bay/Routes/JaguarRetreat.hide()
	rescue.bind(self)
	rescue.reset_encounter()
	_stage_calibration()
	_rescue_shot.look_at(rescue.dropout.global_position.lerp(rescue.water_entry.global_position, 0.4))
	_alarm_closeup = _rescue_shot.global_transform
	_alarm_closeup_fov = _rescue_shot.fov
	gateway.reveal_skip_requested.connect(_opening_confirmed)
	_camera_ready_hold.timeout.connect(_finish_calibration.bind(&"live"))
	gateway.motion_interrupted.connect(_camera_ready_hold.stop)
	gateway.recalibration_requested.connect(_camera_ready_hold.stop)
	flow.gate_changed.connect(_update_gate)
	flow.lifecycle.connect(_trace_flow)
	# Resolve the first alarm before starting the cues, so gate cleanup spares it.
	events.danger_changed.connect(_advance_from_danger)
	rescue.tegu_positioned.connect(_pause_for_forward)
	rescue.mother_positioned.connect(_pause_for_attack)
	add_child(alarm_cues)
	alarm_cues.bind(events, feedback, $Bay/Water/Surface, _alarm_letter, juvenile_call)
	flow.restart()
	_update_controls_hint()


func _physics_process(delta: float) -> void:
	var waiting := flow.expected() == &"calibration_ready"
	var rescue_frame: Camera3D
	if flow.expected() == &"juvenile_danger_started" or rescue.playing_water_approach():
		rescue_frame = _rescue_shot
	_frame_rescue(rescue_frame)
	var paused := waiting or _rescue_frame != null or (not _attack_locked and _holding_after_rescue())
	var intent: Dictionary = _read_gameplay_intent(not paused)
	if waiting and gateway.opening_calibration_status() == &"ready":
		if not gateway.pose_enabled:
			_finish_calibration(&"live")
		elif _camera_ready_hold.is_stopped():
			_camera_ready_hold.start()
	_advance_controls(PAUSED_INTENT if paused else rescue.steer(intent), delta)
	if _attack_locked and combat.stage == combat.Stage.READY and (not _bite_available or bite._driver.clock.alias.is_empty()):
		_unlock_attack()
		if flow.expected() == &"tegu_hit" and rescue.tegu.accepted_attack_id == 0:
			_pause_for_attack()
	_update_controls_hint()
	if paused:
		map_signs.hide()
		action_label.text = ""
	$Bay/Routes.visible = map_signs.visible


func _read_gameplay_intent(allow_camera_look: bool) -> Dictionary:
	if not _attack_locked:
		return gateway.read_intent(allow_camera_look, flow.expected() == &"tegu_approached")
	if _pending_attack.is_empty():
		return gateway.read_opening_attack_intent(false)
	var intent := _pending_attack
	_pending_attack = {}
	return intent


func _holding_after_rescue() -> bool:
	return flow.beat == Flow.Beat.SECOND_THREAT or flow.expected() in [&"tegu_withdrawn", &"juveniles_regrouped"]


func _unlock_attack() -> void:
	if not _attack_locked:
		return
	_attack_locked = false
	_pending_attack = {}
	gateway.set_process_unhandled_key_input(true)
	set_process_unhandled_key_input(true)
	camera_rig.set_process_unhandled_key_input(not _holding_after_rescue())
	gateway.require_fresh_opening_intent()


func _reset_actions() -> void:
	_clear_tutorial_pause()
	_unlock_attack()
	_camera_ready_hold.stop()
	super._reset_actions()
	rescue.reset_encounter()
	_stage_calibration()
	flow.restart()


func _stage_calibration() -> void:
	mother._motor.reset_main_at(rescue.calibration_mother.global_transform)
	camera_rig._snap()
	camera_rig.camera.make_current()


func _opening_confirmed() -> void:
	if flow.expected() == &"calibration_ready" and gateway.opening_calibration_status() == &"keyboard":
		_finish_calibration(&"keyboard")


func _finish_calibration(method: StringName) -> void:
	if not flow.report(flow.ticket(), &"calibration_ready", StringName("input/%s_ready" % method)):
		return
	_camera_ready_hold.stop()
	_start_alarm_push()


func _start_alarm_push() -> void:
	var follow: Camera3D = camera_rig.camera
	_rescue_shot.global_transform = follow.global_transform
	_rescue_shot.fov = follow.fov
	_rescue_shot.environment = follow.environment
	_frame_rescue(_rescue_shot)
	_alarm_push = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_alarm_push.set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_alarm_push.tween_property(_rescue_shot, "global_transform", _alarm_closeup, alarm_push_seconds)
	_alarm_push.tween_property(_rescue_shot, "fov", _alarm_closeup_fov, alarm_push_seconds)
	# Give the camera its final physics tick before the tegu can signal arrival.
	var travel_seconds: float = rescue.whitewood_travel_seconds()
	var approach_delay := maxf(0.0, alarm_push_seconds - travel_seconds + 1.0 / Engine.physics_ticks_per_second)
	_alarm_push.tween_callback(rescue.begin_whitewood).set_delay(approach_delay)


func _pause_for_forward() -> void:
	_frame_rescue(null)
	_pause_for_tutorial(Tutorial.FORWARD, "低头以前进")


func _pause_for_attack() -> void:
	gateway.require_fresh_opening_attack()
	camera_rig.set_process_unhandled_key_input(false)
	_pause_for_tutorial(Tutorial.ATTACK, "按下 L2 + R2 以攻击")


func _pause_for_tutorial(tutorial: Tutorial, prompt: String) -> void:
	_tutorial = tutorial
	_objective.text = prompt
	_objective.show()
	_update_controls_hint()
	if not _forward_dim.visible:
		_forward_dim.self_modulate.a = 0.0
	_forward_dim.show()
	_gateway_process_mode = gateway.process_mode
	gateway.process_mode = Node.PROCESS_MODE_ALWAYS
	var tree := get_tree()
	tree.physics_frame.connect(_read_tutorial_input)
	tree.paused = true
	_fade_forward_dim(1.0)


func _read_tutorial_input() -> void:
	_update_controls_hint()
	if _tutorial == Tutorial.FORWARD:
		var intent: Dictionary = gateway.read_intent(false, true)
		if float(intent.forward) <= 0.0:
			return
	else:
		var intent: Dictionary = gateway.read_opening_attack_intent()
		feedback.update_attack_controls(intent.source == "live_hardware", intent.get("attack_released", false))
		if not intent.attack_pressed:
			return
		_pending_attack = intent
		_attack_locked = true
		gateway.set_process_unhandled_key_input(false)
		set_process_unhandled_key_input(false)
	_release_tutorial_pause()
	_fade_forward_dim(0.0)
	_objective.hide()
	_objective.text = ""
	_update_controls_hint()


func _fade_forward_dim(target_opacity: float) -> void:
	if _forward_fade != null:
		_forward_fade.kill()
	var fade := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_forward_fade = fade
	fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade.tween_property(_forward_dim, "self_modulate:a", target_opacity, forward_dim_fade_seconds)
	if target_opacity == 0.0:
		fade.tween_callback(_forward_dim.hide)
		return
	# Let the current frame show before dimming the tutorial.
	fade.pause()
	var tree := get_tree()
	await tree.process_frame
	await tree.process_frame
	if fade.is_valid():
		fade.play()


func _release_tutorial_pause() -> void:
	if _tutorial == Tutorial.NONE:
		return
	_tutorial = Tutorial.NONE
	var tree := get_tree()
	tree.physics_frame.disconnect(_read_tutorial_input)
	gateway.process_mode = _gateway_process_mode
	tree.paused = false


func _clear_tutorial_pause() -> void:
	_release_tutorial_pause()
	if _forward_fade != null:
		_forward_fade.kill()
		_forward_fade = null
	if is_instance_valid(_forward_dim):
		_forward_dim.hide()


func _exit_tree() -> void:
	_clear_tutorial_pause()


func report_juvenile_danger(ticket: Vector3i, event_id: StringName, juvenile: Node3D,
		threat: Node3D, position: Vector3, active: bool, juvenile_label: String,
		audible_radius := 0.0) -> bool:
	if flow.beat == Flow.Beat.STRAGGLER and (flow.expected() != &"juvenile_danger_started" or ticket != flow.ticket()):
		return false
	if not events.report_danger(ticket, event_id, juvenile, threat, position, active, juvenile_label):
		return false
	if active and is_finite(audible_radius) and audible_radius > 0.0:
		noise.emit_offspring_warning(position, audible_radius, juvenile.get_instance_id(), flow.ticket(), event_id)
	return true


func _advance_from_danger(event: Dictionary) -> void:
	if event.active and flow.expected() == &"juvenile_danger_started":
		flow.report(event.ticket, &"juvenile_danger_started", StringName("danger/%s" % event.id))


func _update_gate(scope: Vector3i, prompt: String) -> void:
	var carry_alarm := _scope.x == scope.x and _scope.y == Flow.Beat.STRAGGLER and scope.y == Flow.Beat.RESCUE
	var show_subtitles := flow.beat == Flow.Beat.STRAGGLER or flow.beat == Flow.Beat.SECOND_THREAT
	_objective.visible = show_subtitles
	_objective.text = prompt if show_subtitles else ""
	action_label.visible = flow.beat == Flow.Beat.STRAGGLER
	if _scope == scope: # A retry updates the prompt while the same gate stays active.
		return
	var next_beat := Vector2i(_scope.x, _scope.y) != Vector2i(scope.x, scope.y)
	if next_beat and noise.last_event.has("opening_ticket"):
		noise.reset()
	_scope = scope
	# Let the ongoing bite carry from confirmed contact into the retreat beat.
	if not next_beat and flow.beat == Flow.Beat.RESCUE:
		return
	if not carry_alarm:
		_frame_rescue(null)
	_interrupt_actions()
	events.set_scope(Vector3i.ZERO if flow.beat == Flow.Beat.COMPLETE else scope, carry_alarm)
	gateway.require_fresh_opening_intent()
	camera_rig.set_process_unhandled_key_input(flow.beat != Flow.Beat.STRAGGLER
		and flow.expected() != &"tegu_approached" and _rescue_frame == null and not _holding_after_rescue())


func _frame_rescue(shot: Camera3D) -> void:
	if _rescue_frame == shot:
		return
	if _rescue_frame == _rescue_shot and _alarm_push != null:
		_alarm_push.kill()
		_alarm_push = null
	_rescue_frame = shot
	if shot != null:
		shot.make_current()
	else:
		camera_rig.camera.make_current()
		gateway.require_fresh_opening_intent()
	camera_rig.set_process_unhandled_key_input(shot == null and flow.expected() != &"tegu_approached")


func _update_controls_hint() -> void:
	controls.visible = not debug_overlay.visible
	controls.text = "F2 摄像头 · F3 USB · T 校准 · R 重来"
	match _tutorial:
		Tutorial.FORWARD:
			controls.text += "\nW 前进"
		Tutorial.ATTACK:
			controls.text += "\nSpace 攻击"
	if flow.expected() != &"calibration_ready":
		return
	var live: bool = gateway.mode == "live_hardware"
	if not live:
		controls.text += "\nEnter 键盘开始"
	elif gateway.opening_calibration_status() == &"no_usb":
		controls.text += "\nUSB 手柄未就绪 · F3 返回键盘"
	else:
		controls.text += "\n%s 返回键盘" % ("F2" if gateway.pose_enabled else "F3")


func _trace_flow(action: StringName, scope: Vector3i, detail: StringName) -> void:
	if OS.is_debug_build():
		print("Opening ", scope, " ", action, " ", detail)
