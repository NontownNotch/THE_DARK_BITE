extends "res://scripts/opening/opening_controls.gd"
## Production opening entry. Encounter producers are installed with their own beats.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const Events = preload("res://scripts/guard_loop/guard_alarm_events.gd")
const GuardAlarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const AlarmCues = preload("res://scripts/opening/opening_alarm_cues.gd")
const BeatPreview = preload("res://scripts/opening/opening_beat_preview.gd")
const Reunion = preload("res://scripts/opening/opening_reunion.gd")
const OpeningJuveniles = preload("res://scripts/opening/opening_juveniles.gd")
const SubtitleButtonIcons = preload("res://scripts/ui/subtitle_button_icons.gd")
const PAUSED_INTENT := {"source": "opening_hold", "motion_paused": true,
	"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}
const TURN_ACTION_IDLE := {"source": "opening_turn", "side": 0, "turn": 0.0, "forward": 0.0}
const SPLASH_ACTION_IDLE := {"source": "opening_splash", "side": 0, "turn": 0.0, "forward": 0.0}
const JAGUAR_DISCOVERY_SUBTITLE := "被美洲豹发现后，攻击无法对美洲豹造成伤害"
const SPLASH_SUBTITLE := "快速摇头以甩起水花致盲敌人"
const LATERAL_SUBTITLE := "左右移动身体以向左右旋转"
const BYPASS_SUBTITLE := "从隐蔽道路接近并攻击敌对生物"
const DOWNSTREAM_SUBTITLE := "沿水道继续前进进入地图"

@export var alarm_push_seconds := 5.6
@export var forward_dim_fade_seconds := 0.4
@export var junction_lookback_blend_seconds := 1.25
@export var reunion_radius_m := 3.2
@export var withdrawal_pursuit_distance_m := 8.0
@export var withdrawal_pursuit_seconds := 1.2
@export_range(0.0, 1.0) var withdrawal_pursuit_alignment := 0.75

enum Tutorial { NONE, FORWARD, ATTACK, TURN, SPLASH, LATERAL }

signal startup_completed

var staged_start := false

@onready var _rescue_shot: Camera3D = $Reveal/Rescue
@onready var _jaguar_shot: Camera3D = $Reveal/Jaguar
@onready var _lookback_offset := _jaguar_shot.position
@onready var _lookback_clock: Timer = $Reveal/ShotTimer
@onready var _downstream_gate: StaticBody3D = $DownstreamGate
@onready var _downstream_closed_layer := _downstream_gate.collision_layer
@onready var downstream = $Downstream
@onready var _camera_ready_hold: Timer = $Reveal/CameraReadyHold
@onready var _objective: SubtitleButtonIcons = $Overlay/Objective
@onready var _alarm_letter: Label = $Overlay/AlarmLetter
@onready var _forward_dim: ColorRect = $Overlay/ForwardDim
@onready var rescue = $WhitewoodRescue
@onready var counter = $JaguarCounter
@onready var escort = $RefugeEscort
@onready var ambush = $JaguarAmbush
@onready var care_position: Vector3 = $WhitewoodRescue/Regroup.global_position

var flow := Flow.new()
var events: Events
var alarm_cues := AlarmCues.new()
var reunion := Reunion.new()
var opening_juveniles := OpeningJuveniles.new()
var _scope := Vector3i.ZERO
var _rescue_frame: Camera3D
var _alarm_push: Tween
var _alarm_shot_skipped := false
var _alarm_closeup: Transform3D
var _alarm_closeup_fov: float
var _gateway_process_mode: Node.ProcessMode
var _forward_fade: Tween
var _tutorial := Tutorial.NONE
var _attack_locked := false
var _pending_attack: Dictionary = {}
var _pending_turn: Dictionary = {}
var _turn_lesson_scope := Vector3i.ZERO
var _splash_lesson_scope := Vector3i.ZERO
var _pending_splash: Dictionary = {}
var _splash_lesson_casting := false
var _paused_gateway_unhandled := false
var _preview_active := false
var _lookback_played := false
var _auto_to_bypass := false
var _skip_lookback_requested := false
var _lookback_start: Transform3D
var _lookback_position: Vector3


func _ready() -> void:
	if staged_start:
		debug_overlay.set_process(false)
		_prepare_controls()
		await downstream.bind_staged(self)
		_bind_mother_actions(_downstream_mother_actions())
	else:
		super._ready()
	set_physics_process(false)
	$Bay/Routes.hide()
	$Bay/Blocking/JaguarBank.hide()
	$Bay/Routes/JaguarRetreat.hide()
	if staged_start:
		await get_tree().process_frame
		await downstream.guard.stage_embedded_presentation()
		await get_tree().process_frame
	await rescue.bind(self, staged_start)
	rescue.reset_encounter()
	if staged_start:
		await get_tree().process_frame
	await counter.bind(self)
	escort.bind(self)
	ambush.bind(self)
	reunion.bind(self)
	if staged_start:
		await get_tree().process_frame
	downstream.guard.bind_directed_juveniles(rescue.regrouped_juveniles(), rescue.tegu_clips)
	add_child(opening_juveniles)
	opening_juveniles.bind(self)
	_stage_calibration()
	_rescue_shot.look_at(rescue.whitewood_focus())
	_alarm_closeup = _rescue_shot.global_transform
	_alarm_closeup.origin -= _alarm_closeup.basis.z * rescue.dropout.get_aabb().size.z
	_alarm_closeup_fov = _rescue_shot.fov
	gateway.reveal_skip_requested.connect(_opening_confirmed)
	gateway.opening_beat_requested.connect(_jump_to_beat)
	gateway.guard_preview_requested.connect(_enter_guard_preview, CONNECT_DEFERRED)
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
	alarm_cues.bind(events, _alarm_letter, debug_overlay)
	flow.restart()
	_update_controls_hint()
	if staged_start:
		await get_tree().process_frame
		await $WhitewoodShoalArt.dress_opening(true)
		debug_overlay.set_process(true)
	startup_completed.emit()


func _create_mother_actions() -> MotherActions:
	downstream.bind(self)
	return _downstream_mother_actions()


func _downstream_mother_actions() -> MotherActions:
	events = downstream.guard.alarm.directed_events
	return downstream.guard.mother_actions


func advance_directed_frame(delta: float) -> void:
	if flow.expected() == &"turn_completed_facing_jaguar" and not _attack_locked and _turn_lesson_scope != flow.ticket():
		_turn_lesson_scope = flow.ticket()
		gateway.require_fresh_opening_turn()
		camera_rig.camera.make_current()
		camera_rig.set_process_unhandled_key_input(false)
		_pause_for_tutorial(Tutorial.TURN, "按下 L1 + R1 快速转身")
		return
	if flow.expected() == &"jaguar_sight_disrupted" and _splash_lesson_scope != flow.ticket():
		_splash_lesson_scope = flow.ticket()
		gateway.require_fresh_opening_splash()
		_pause_for_tutorial(Tutorial.SPLASH, SPLASH_SUBTITLE)
		return
	var waiting := flow.expected() == &"calibration_ready"
	var rescue_frame: Camera3D
	if flow.expected() == &"juvenile_danger_started" or rescue.playing_water_approach():
		rescue_frame = _rescue_shot
	_frame_rescue(rescue_frame)
	_try_refuge_lookback()
	if _auto_to_bypass and escort.at_bypass_junction():
		_auto_to_bypass = false
		mother.clear_motion()
	var lookback := _jaguar_shot.current
	var paused := waiting or (lookback and not _auto_to_bypass) or _rescue_frame != null or (not _attack_locked and _holding_after_rescue())
	var intent: Dictionary = gateway.read_intent() if _alarm_shot_skipped \
		else _read_gameplay_intent(not paused and not lookback)
	if waiting and gateway.opening_calibration_status() == &"ready":
		if not gateway.pose_enabled:
			_finish_calibration(&"live")
		elif _camera_ready_hold.is_stopped():
			_camera_ready_hold.start()
	var previous: Transform3D = mother.global_transform
	var attack_before: int = combat.attack_id
	var gameplay := PAUSED_INTENT if paused else escort.steer(counter.steer(rescue.steer(intent), delta), delta, _auto_to_bypass) as Dictionary
	var beat_before_retreat := flow.beat
	var splash_was_pending := splash.pending
	ambush.advance(delta, lookback)
	if not downstream.guard.life.active:
		return
	_sync_downstream_gate()
	if lookback:
		_update_refuge_lookback(delta)
	_advance_controls(gameplay, delta, not mother.returning and not flow.beat in [Flow.Beat.ESCORT, Flow.Beat.REUNION])
	_frame_contact(delta)
	if beat_before_retreat == flow.beat:
		reunion.advance(gameplay, previous.origin, delta)
	ambush.publish_hit()
	if _splash_lesson_casting and not splash.pending:
		_splash_lesson_casting = false
	counter.advance(intent if not paused else PAUSED_INTENT, previous, delta, combat.attack_id != attack_before)
	escort.advance(gameplay, splash_was_pending, delta)
	if _attack_locked and mother_attack_finished():
		_unlock_attack()
		if flow.expected() == &"tegu_hit" and rescue.tegu.accepted_attack_id == 0:
			_pause_for_attack()
	_update_controls_hint()
	if flow.beat == Flow.Beat.AMBUSH:
		ambush.refuge_threat.update_alarm_range(ambush.is_withdrawing())
		_action_readout_requested = not paused and not lookback and ambush.mother_hit_visible()
		action_label.visible = debug_overlay.visible and _action_readout_requested
		if _action_readout_requested:
			action_label.text = "母鳄被咬中"
	if paused or lookback:
		action_label.text = ""
	$Bay/Routes.visible = not paused and not lookback and get_viewport().get_camera_3d() != camera_rig.camera
	var feedback_allowed: bool = intent.source != "unfocused" and not intent.get("motion_paused", false)
	downstream.guard.sortie.observe_motion(previous.origin, previous.basis.get_euler().y,
		not feedback_allowed or paused or lookback or mother.returning)
	if not get_tree().paused:
		downstream.guard.sample_swim_feedback(previous.origin, delta, feedback_allowed)
	if downstream.departure_open():
		downstream.advance(delta)
	else:
		opening_juveniles.advance(delta)
		downstream.guard._sample_juvenile_water(delta, water.column_surface_at)


func jaguar_is_preparing_attack() -> bool:
	if flow.beat == Flow.Beat.COUNTER:
		return counter.is_preparing_attack()
	return flow.beat == Flow.Beat.AMBUSH and not ambush.has_started_withdrawal() \
		and ambush.refuge_threat.is_preparing_attack()


func _frame_contact(delta: float) -> void:
	var follow: Camera3D = camera_rig.camera
	var gate := flow.expected()
	var side := 0.0
	var rescue_contact := gate in [&"tegu_hit", &"tegu_withdrawn"]
	var counter_contact := flow.beat in [Flow.Beat.COUNTER, Flow.Beat.SPLASH]
	var flank_contact: bool = gate == &"jaguar_ambush_hit" and ambush._returned_through_cave \
		and mother.global_position.distance_to(counter.jaguar.global_position) <= mother._body_shape.size.z
	if follow.current and (rescue_contact or counter_contact or flank_contact):
		side = mother._body_shape.size.x
	var offset := lerpf(follow.h_offset, side, 1.0 - exp(-camera_rig.follow_response * delta))
	offset *= 1.0 - camera_rig.attack_view_weight
	var origin := follow.global_position
	var destination := origin + follow.global_basis.x * offset
	follow.h_offset = offset * camera_rig._safe_fraction(origin, destination)


func mother_attack_finished() -> bool:
	return combat.stage == combat.Stage.READY and (not _bite_available or bite._driver.clock.alias.is_empty())


func set_jaguar_discovery_subtitle(visible: bool) -> void:
	if flow.beat >= Flow.Beat.SPLASH:
		return
	if visible:
		_objective.present_subtitle(JAGUAR_DISCOVERY_SUBTITLE, true)
	elif _objective.text == JAGUAR_DISCOVERY_SUBTITLE:
		_objective.fade_out_subtitle()


func on_life_failed() -> void:
	_camera_ready_hold.stop()
	_clear_tutorial_pause()
	gateway.set_process_unhandled_key_input(true)
	_objective.present_subtitle("")
	$Overlay.hide()


func _in_water() -> bool:
	if downstream.departure_open() and downstream.beyond_opening(mother.global_position):
		return downstream.is_guard_water(mother.global_position)
	if flow.beat in [Flow.Beat.SPLASH, Flow.Beat.ESCORT, Flow.Beat.AMBUSH, Flow.Beat.REUNION]:
		return escort.wet_at(mother.global_position)
	return super._in_water()


func _allows_water_move(from: Transform3D, to: Transform3D) -> bool:
	if downstream.departure_open() and downstream.beyond_opening(to.origin):
		return (to.origin - from.origin).slide(Vector3.UP).is_zero_approx() or downstream.is_guard_water(to.origin)
	return super._allows_water_move(from, to)


func _read_gameplay_intent(allow_camera_look: bool) -> Dictionary:
	if _splash_lesson_casting:
		var intent := _pending_splash
		_pending_splash = {}
		# Let the gateway observe released controls during the cast without moving the mother.
		if intent.is_empty():
			gateway.read_intent(false)
		return intent if not intent.is_empty() else SPLASH_ACTION_IDLE
	if not _pending_turn.is_empty():
		var turn_intent := _pending_turn
		_pending_turn = {}
		return turn_intent
	if flow.expected() == &"turn_completed_facing_jaguar" and mother._motor.avoidance._burst.active == "turn":
		return TURN_ACTION_IDLE
	if not _attack_locked:
		return gateway.read_intent(allow_camera_look, flow.expected() == &"tegu_approached")
	if _pending_attack.is_empty():
		return gateway.read_opening_attack_intent(false)
	var intent := _pending_attack
	_pending_attack = {}
	return intent


func _holding_after_rescue() -> bool:
	return flow.expected() in [&"tegu_withdrawn", &"juveniles_regrouped", &"jaguar_warning_presented"]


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
	_preview_active = false
	_clear_opening()
	flow.restart()


func _jump_to_beat(index: int) -> void:
	# Defer pause and actor changes until the keyboard event has been dispatched.
	_enter_preview.call_deferred(index)


func _enter_preview(index: int) -> void:
	if not downstream.guard.life.active:
		return
	_preview_active = true
	_clear_opening()
	flow.restart(index)
	BeatPreview.arrange(self, index)
	if index == Flow.Beat.SECOND_THREAT:
		counter.stage_second_threat_preview()
	elif index == Flow.Beat.ESCORT:
		escort.stage_preview()
	elif index == Flow.Beat.AMBUSH:
		care_position = $Bay/Marks/Refuge.global_position
		ambush.refuge_threat.start_alarm()
	elif index == Flow.Beat.REUNION:
		downstream.guard.arm_opening_reunion()
	opening_juveniles.reset()
	_update_controls_hint()


func _enter_guard_preview() -> void:
	if downstream.guard.opening_completed or not downstream.guard.life.active:
		return
	_preview_active = true
	_clear_opening()
	flow.restart(Flow.Beat.COMPLETE)
	downstream.stage_guard_preview()


func _clear_opening() -> void:
	$Overlay.show()
	_objective.present_subtitle("")
	downstream.guard.clear_jaguar_audio()
	downstream.guard.alarm.clear_directed_alarm()
	downstream.guard.threat_light.clear_opening_lighting()
	downstream.guard.clear_opening_reunion()
	downstream.reset()
	_clear_tutorial_pause()
	_finish_refuge_lookback()
	_lookback_played = false
	_pending_turn = {}
	_pending_splash = {}
	_splash_lesson_casting = false
	_unlock_attack()
	_camera_ready_hold.stop()
	cave_guide.clear_bypass()
	reunion.reset()
	super._reset_actions()
	rescue.reset_encounter()
	counter.reset()
	escort.reset()
	ambush.reset()
	opening_juveniles.reset()
	care_position = $WhitewoodRescue/Regroup.global_position
	_stage_calibration()
	downstream.guard.reset_opening_health()


func _stage_calibration() -> void:
	mother._motor.reset_main_at(rescue.calibration_mother.global_transform)
	camera_rig._snap()
	camera_rig.camera.h_offset = 0.0
	camera_rig.camera.make_current()


func _opening_confirmed() -> void:
	if not downstream.guard.life.active:
		return
	if _jaguar_shot.current:
		_skip_lookback_requested = true
	elif _rescue_shot.current and _rescue_frame == _rescue_shot:
		# Keep the approach on its existing clock while giving back the view.
		_alarm_shot_skipped = true
		camera_rig.camera.make_current()
		gateway.require_fresh_opening_intent()
	elif flow.expected() == &"calibration_ready" and gateway.opening_calibration_status() == &"keyboard":
		_finish_calibration(&"keyboard")


func _try_refuge_lookback() -> void:
	if _lookback_played or flow.expected() != &"jaguar_ambush_hit":
		return
	_lookback_played = true
	_auto_to_bypass = true
	_interrupt_actions()
	var follow: Camera3D = camera_rig.camera
	_lookback_start = follow.global_transform
	_lookback_position = ambush.lookback_focus() + _lookback_offset
	_jaguar_shot.global_transform = _lookback_start
	_jaguar_shot.reset_physics_interpolation()
	_jaguar_shot.environment = follow.environment
	_jaguar_shot.fov = follow.fov
	_jaguar_shot.make_current()
	camera_rig.set_process_unhandled_key_input(false)
	_lookback_clock.start()


func _update_refuge_lookback(delta: float) -> void:
	if not _auto_to_bypass and (_skip_lookback_requested or _lookback_clock.is_stopped()):
		_finish_refuge_lookback()
		gateway.require_fresh_opening_lateral(mother.turn_intent_threshold)
		_pause_for_tutorial(Tutorial.LATERAL, LATERAL_SUBTITLE)
		return
	var duration := _lookback_clock.wait_time
	var blend := clampf(junction_lookback_blend_seconds, 0.0, duration * 0.5)
	var left := _lookback_clock.time_left
	# Hold the rear view on a slower approach, before the return blend starts.
	_lookback_clock.paused = _auto_to_bypass and left <= blend + delta
	var lookout := Transform3D(Basis.IDENTITY, _lookback_position).looking_at(ambush.lookback_focus())
	if blend > 0.0 and duration - left < blend:
		lookout = _lookback_start.interpolate_with(lookout, smoothstep(0.0, blend, duration - left))
	elif blend > 0.0 and left < blend and not _auto_to_bypass:
		lookout = (camera_rig.camera as Camera3D).global_transform.interpolate_with(lookout, smoothstep(0.0, blend, left))
	_jaguar_shot.global_transform = lookout


func _finish_refuge_lookback() -> void:
	_lookback_clock.stop()
	_lookback_clock.paused = false
	_skip_lookback_requested = false
	_auto_to_bypass = false
	if not _jaguar_shot.current:
		return
	camera_rig.camera.make_current()
	camera_rig.set_process_unhandled_key_input(true)


func _finish_calibration(method: StringName) -> void:
	if not flow.report(flow.ticket(), &"calibration_ready", StringName("input/%s_ready" % method)):
		return
	_camera_ready_hold.stop()
	_start_alarm_push()


func _start_alarm_push() -> void:
	var follow: Camera3D = camera_rig.camera
	_rescue_shot.global_transform = follow.global_transform
	_rescue_shot.reset_physics_interpolation()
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


func _interrupt_actions() -> void:
	super._interrupt_actions()
	_pending_splash = {}
	_splash_lesson_casting = false


func _pause_for_tutorial(tutorial: Tutorial, prompt: String) -> void:
	downstream.guard.clear_jaguar_audio()
	_tutorial = tutorial
	if tutorial in [Tutorial.SPLASH, Tutorial.LATERAL]:
		_paused_gateway_unhandled = gateway.is_processing_unhandled_key_input()
		gateway.opening_beat_previews_blocked = true
		gateway.set_process_unhandled_key_input(false)
	_objective.present_subtitle(prompt)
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
	match _tutorial:
		Tutorial.FORWARD:
			var intent: Dictionary = gateway.read_intent(false, true)
			if float(intent.forward) <= 0.0:
				return
		Tutorial.ATTACK:
			var intent: Dictionary = gateway.read_opening_attack_intent()
			feedback.update_attack_controls(intent.source == "live_hardware", intent.get("attack_released", false))
			if not intent.attack_pressed:
				return
			_pending_attack = intent
			_attack_locked = true
			gateway.set_process_unhandled_key_input(false)
			set_process_unhandled_key_input(false)
		Tutorial.TURN:
			var intent: Dictionary = gateway.read_opening_turn_intent()
			if not intent.quick_turn_pressed:
				return
			_pending_turn = intent
		Tutorial.SPLASH:
			var intent: Dictionary = gateway.read_opening_splash_intent()
			if not intent.splash_escape:
				return
			_pending_splash = intent
			_splash_lesson_casting = true
		Tutorial.LATERAL:
			var intent: Dictionary = gateway.read_opening_lateral_intent(mother.turn_intent_threshold)
			if is_zero_approx(float(intent.turn)):
				var forward: Dictionary = gateway.read_intent(false, true)
				if float(forward.forward) <= 0.0:
					return
			else:
				_pending_turn = intent
			cave_guide.start_bypass(mother.global_position, $Bay/Routes/MudBypass)
			escort.at_bypass_controls = true
	var next_subtitle := BYPASS_SUBTITLE if _tutorial == Tutorial.LATERAL else ""
	_release_tutorial_pause()
	_fade_forward_dim(0.0)
	_objective.present_subtitle(next_subtitle, true)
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
	if _tutorial in [Tutorial.SPLASH, Tutorial.LATERAL]:
		gateway.opening_beat_previews_blocked = false
		gateway.set_process_unhandled_key_input(_paused_gateway_unhandled)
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
		audible_radius := 0.0, kind: StringName = GuardAlarm.TEGU, mark_location := true) -> bool:
	if flow.beat == Flow.Beat.STRAGGLER and (flow.expected() != &"juvenile_danger_started" or ticket != flow.ticket()):
		return false
	if not events.report_danger(ticket, event_id, juvenile, threat, position, active, juvenile_label, kind, mark_location):
		return false
	if active and is_finite(audible_radius) and audible_radius > 0.0:
		noise.emit_offspring_warning(position, audible_radius, juvenile.get_instance_id(), flow.ticket(), event_id)
	return true


func _advance_from_danger(event: Dictionary) -> void:
	if event.active and flow.expected() == &"juvenile_danger_started":
		flow.report(event.ticket, &"juvenile_danger_started", StringName("danger/%s" % event.id))


func _sync_downstream_gate() -> void:
	var open: bool = ambush.has_started_withdrawal() or downstream.departure_open()
	var layer := 0 if open else _downstream_closed_layer
	if _downstream_gate.collision_layer != layer:
		_downstream_gate.collision_layer = layer


func begin_downstream_departure() -> void:
	downstream.open_outlet()
	_sync_downstream_gate()


func open_encounter_area(channel: Curve3D) -> void:
	set_process_unhandled_key_input(false)
	_objective.present_subtitle("")
	$Overlay.hide()
	$Bay/Routes.hide()
	debug_overlay.controls_hint = "W/S 进退 · A/D 转向 · Space 咬击 · Q 甩水 · R 回片头\nF1 界面 · F2 输入 · F3 区域 · F4 俯视 · V 姿势预览 · T 校准 · M 试玩菜单"
	downstream.guard.open_encounter_area(channel)


func _bite_resolved(result: Dictionary) -> void:
	if not downstream.guard.opening_completed:
		super._bite_resolved(result)


func debug_text() -> String:
	return downstream.guard.debug_text() if downstream.guard.opening_completed else super.debug_text()


func _update_gate(scope: Vector3i, prompt: String) -> void:
	if not downstream.guard.life.active:
		return
	debug_overlay.set_calibration_preview(flow.expected() == &"calibration_ready", _objective.subtitle_fade_seconds)
	_sync_downstream_gate()
	if flow.beat == Flow.Beat.COMPLETE:
		begin_downstream_departure()
		downstream.guard.encounter_clock.start_initial_countdowns()
	var carry_alarm := _scope.x == scope.x and _scope.y == Flow.Beat.STRAGGLER and scope.y == Flow.Beat.RESCUE
	var carry_shoal_alarm := _scope.x == scope.x and _scope.y >= Flow.Beat.SECOND_THREAT \
		and scope.y <= Flow.Beat.ESCORT and scope.y >= _scope.y
	var carry_splash := _scope.x == scope.x and _scope.y == Flow.Beat.SPLASH and scope.y == Flow.Beat.ESCORT
	var carry_swim := _scope.x == scope.x and _scope.y == Flow.Beat.ESCORT and scope.y == Flow.Beat.AMBUSH
	var carry_return: bool = _scope.x == scope.x and _scope.y == Flow.Beat.AMBUSH and scope.y == Flow.Beat.REUNION and mother.returning
	var carry_departure: bool = _scope.x == scope.x and downstream.departure_open()
	match flow.beat:
		Flow.Beat.STRAGGLER:
			if prompt.is_empty():
				_objective.fade_out_subtitle()
			else:
				_objective.present_subtitle(prompt, true)
		Flow.Beat.SECOND_THREAT:
			_objective.present_subtitle(prompt, true)
		Flow.Beat.REUNION:
			if _scope != scope:
				_objective.present_subtitle(DOWNSTREAM_SUBTITLE, true)
		Flow.Beat.COMPLETE:
			# Keep the original timer when reunion advances to the downstream swim.
			if _scope.x != scope.x:
				_objective.present_subtitle("")
		_:
			if _objective.text == BYPASS_SUBTITLE:
				_objective.fade_out_subtitle()
			else:
				_objective.present_subtitle("")
	_action_readout_requested = flow.beat == Flow.Beat.STRAGGLER
	_sync_ui_visibility()
	if _scope == scope: # A retry updates the prompt while the same gate stays active.
		return
	var next_beat := Vector2i(_scope.x, _scope.y) != Vector2i(scope.x, scope.y)
	if next_beat and noise.last_event.has("opening_ticket"):
		noise.reset()
	_scope = scope
	# Let the ongoing bite or warning carry into the next gate in the same beat.
	if not next_beat and flow.beat in [Flow.Beat.RESCUE, Flow.Beat.SECOND_THREAT, Flow.Beat.AMBUSH]:
		return
	if not carry_alarm:
		_frame_rescue(null)
	# A bite on the same tick as arrival belongs to the response window.
	if flow.expected() != &"jaguar_counter_hit" and not carry_splash and not carry_return and not carry_departure:
		_interrupt_actions()
	events.set_scope(Vector3i.ZERO if flow.beat == Flow.Beat.COMPLETE else scope, carry_alarm or carry_shoal_alarm)
	if carry_swim:
		ambush.refuge_threat.start_alarm()
	if flow.expected() != &"jaguar_counter_hit" and not carry_splash and not carry_swim and not carry_return and not carry_departure:
		gateway.require_fresh_opening_intent()
	camera_rig.set_process_unhandled_key_input(flow.beat != Flow.Beat.STRAGGLER
		and flow.expected() != &"tegu_approached" and _rescue_frame == null and not _holding_after_rescue())


func _frame_rescue(shot: Camera3D) -> void:
	if _rescue_frame == shot:
		return
	if _rescue_frame == _rescue_shot and _alarm_push != null:
		_alarm_push.kill()
		_alarm_push = null
	_alarm_shot_skipped = false
	_rescue_frame = shot
	if shot != null:
		shot.make_current()
	else:
		camera_rig.camera.make_current()
		gateway.require_fresh_opening_intent()
	camera_rig.set_process_unhandled_key_input(shot == null and flow.expected() != &"tegu_approached")


func _update_controls_hint() -> void:
	super._update_controls_hint()
	if _tutorial == Tutorial.SPLASH:
		controls.text = "Q 甩水"
		return
	if _tutorial == Tutorial.LATERAL:
		controls.text = "W 沿绕后水道 · A/D 左右旋转"
		if gateway.mode == "live_hardware" and gateway.pose_enabled:
			controls.text += " · 低头前进"
		return
	var calibration := flow.expected() == &"calibration_ready"
	var start_hint := _calibration_hint() if calibration else ""
	var lesson_hint := ""
	match _tutorial:
		Tutorial.FORWARD: lesson_hint = "W 前进"
		Tutorial.ATTACK: lesson_hint = "Space 攻击"
		Tutorial.TURN: lesson_hint = "E 快转"
	if not debug_overlay.visible and (not lesson_hint.is_empty() or calibration):
		controls.text = lesson_hint if not lesson_hint.is_empty() else start_hint
		return
	controls.text = "F2 摄像头 · F3 USB · T 校准 · R 回片头"
	controls.text += "\nShift+1–9 跳幕 · Shift+0 守护副本"
	if _preview_active and flow.beat < Flow.Beat.COMPLETE:
		controls.text += " · 试玩第 %d 幕" % (flow.beat + 1)
	if not lesson_hint.is_empty() and _tutorial != Tutorial.TURN:
		controls.text += "\n" + lesson_hint
	match flow.expected():
		&"turn_completed_facing_jaguar":
			controls.text += "\nE 快转" + (" · L1+R1 快转" if gateway.controller.connected() else "")
		&"jaguar_approached":
			controls.text += "\nW/S 前后 · Space 攻击 · E 快转"
			if gateway.mode == "live_hardware" and gateway.pose_enabled:
				controls.text += " · 低头前进"
		&"jaguar_counter_hit":
			controls.text += "\nW 接近 · S 后退 · Space 攻击 · E 快转" if counter._retry else "\nS 后退 · Space 攻击 · E 快转"
	if flow.beat == Flow.Beat.SPLASH:
		controls.text += "\nW/S 前后 · A/D 转向 · E 快转 · Q 甩水"
	elif flow.beat == Flow.Beat.ESCORT:
		controls.text += "\nW 跟随幼体 · S 后退 · Space 攻击 · E 快转 · Q 甩水"
		if gateway.mode == "live_hardware" and gateway.pose_enabled:
			controls.text += " · 低头跟随"
	elif flow.beat == Flow.Beat.AMBUSH:
		controls.text += "\n" + ambush.keyboard_hint()
		if mother.returning:
			controls.text += "\n母鳄正返回幼体身边"
		elif downstream.guard.is_opening_reuniting():
			controls.text += "\n轻柔团聚"
			if ambush.is_withdrawing():
				controls.text += " · 等待美洲豹离场"
		elif reunion.met_juveniles:
			controls.text += "\n已与幼体会合 · 等待美洲豹离场"
	elif flow.beat == Flow.Beat.REUNION:
		controls.text += "\n回到幼体身边 · W/S 前后 · A/D 转向" if reunion.met_juveniles \
			else "\n松开操作 · 母鳄回到幼体身边"
	if calibration:
		controls.text += "\n" + start_hint


func _calibration_hint() -> String:
	if gateway.mode != "live_hardware":
		return "Enter 键盘开始"
	if gateway.opening_calibration_status() == &"no_usb":
		return "USB 手柄未就绪 · F3 返回键盘"
	return "%s 返回键盘" % ("F2" if gateway.pose_enabled else "F3")


func _trace_flow(action: StringName, scope: Vector3i, detail: StringName) -> void:
	if OS.is_debug_build() or OS.is_stdout_verbose():
		print("Opening ", scope, " ", action, " ", detail)
