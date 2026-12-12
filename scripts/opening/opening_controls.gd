extends "res://scripts/opening/opening_bay.gd"
## One clock for the production mother and actions in the independent bay.

const MotherActions = preload("res://scripts/guard_loop/guard_mother_actions.gd")
const MotherBite = preload("res://scripts/animal/main_mother_bite.gd")
const Combat = preload("res://scripts/level01/combat_resolver.gd")
const Splash = preload("res://scripts/level01/splash_escape.gd")
const NoiseEmitter = preload("res://scripts/level01/noise_emitter.gd")
const Feedback = preload("res://scripts/feedback/feedback_manager.gd")

@export var mother_visual_scale := 2.5
@export var mother_body_width_scale := 0.65
@export var mother_body_z_bounds_m := Vector2(-1.75, -0.15)

@onready var mother = $Bay/Mother
@onready var camera_rig = $Bay/CameraRig
@onready var debug_overlay: CanvasLayer = $DebugOverlay
@onready var cave_guide = $Bay/Routes/CaveReturn
@onready var controls: Label = $Overlay/Controls
@onready var action_label: Label = $Overlay/Action
@onready var _controls_top := controls.position.y
@onready var _status_panel: Control = $DebugOverlay/StatusPanel

var mother_actions: MotherActions
var combat: Combat
var splash: Splash
var bite: MotherBite
var noise: NoiseEmitter
var feedback: Feedback
var _bite_available := false
var _action_text := ""
var _action_readout_requested := true
var _combat_targets: Array = []


func _ready() -> void:
	_prepare_controls()
	_bind_mother_actions(_create_mother_actions())


func _prepare_controls() -> void:
	_setup_bay()
	# Cave cue visibility reports overhead cover to the opening encounter.
	cave_cue.reparent(mother, false)


func _bind_mother_actions(actions: MotherActions) -> void:
	mother_actions = actions
	combat = mother_actions.combat
	camera_rig.bind_attack_view(mother_actions.is_biting, mother_actions.attack_view_anchor())
	splash = mother_actions.splash
	bite = mother_actions.bite
	noise = mother_actions.noise
	feedback = mother_actions.feedback
	combat.attack_resolved.connect(_bite_resolved)
	splash.splashed.connect(_splash_released)
	_bite_available = mother_actions.bite_available
	if not _bite_available:
		push_warning("Opening P06 visual unavailable; using the production fallback attack.")
		probe.reparent(mother, false)
		probe.transform = Transform3D.IDENTITY
		probe.show()
	debug_overlay.visibility_changed.connect(_sync_ui_visibility)
	_status_panel.resized.connect(_position_controls)
	_sync_ui_visibility()


func _create_mother_actions() -> MotherActions:
	var actions := MotherActions.new()
	actions.create_fixture_nodes(self)
	actions.bind(mother, gateway, null, $Bay/Water/Surface, _in_water, _allows_water_move,
		mother_visual_scale, mother_body_width_scale, mother_body_z_bounds_m, false)
	gateway.reset_requested.connect(_reset_actions)
	gateway.motion_interrupted.connect(_interrupt_actions)
	gateway.recalibration_requested.connect(_interrupt_actions)
	return actions


func _physics_process(delta: float) -> void:
	_advance_controls(gateway.read_intent(), delta)


func _advance_controls(intent: Dictionary, delta: float, allow_cave_guide := true) -> void:
	var enabled: bool = intent.source != "unfocused" and not intent.get("motion_paused", false)
	mother_actions.update_attack_controls(intent, enabled)
	if allow_cave_guide:
		intent = cave_guide.steer(mother, intent, delta)
	else:
		cave_guide.active = false
	mother_actions.advance_motion(intent, delta)
	mother_actions.advance_actions(intent, delta, enabled)
	mother_actions.resolve_fallback(delta, _combat_targets, enabled)

	if enabled and intent.get("attack_pressed", false) and not splash.pending:
		if mother_actions.request_attack("normal"):
			_action_text = "咬合准备"
			feedback.attack_triggered("normal")

	if enabled and intent.get("splash_escape", false) and combat.stage == combat.Stage.READY:
		if splash.pending:
			_action_text = "甩水准备"
		elif splash.reason == "not_water":
			_action_text = "游到水里再甩水"
		elif splash.reason == "cooldown":
			_action_text = "甩水还在恢复"
	_update_bay_readouts(mother, mother.obstacle_mask)
	_update_prompt(enabled)


func _in_water() -> bool:
	return _has_water_at(mother.global_position)


func _allows_water_move(from: Transform3D, to: Transform3D) -> bool:
	return (to.origin - from.origin).slide(Vector3.UP).is_zero_approx() or _has_water_at(to.origin)


func _has_water_at(point: Vector3) -> bool:
	var sample := water.sample_at(point)
	return sample.get("bottom_known", false) and float(sample.depth_m) > 0.0


func _update_prompt(enabled: bool) -> void:
	var movement := "W 前进 · S 后退 · A/D 转向"
	var actions := "E 快转 · Space 咬合 · Q 甩水"
	var mode_hint := "键盘"
	if gateway.mode == "live_hardware":
		mode_hint = "USB 手柄"
		if gateway.pose_enabled:
			mode_hint = "摄像头与手柄"
			movement += " · 校准后低头前进"
			actions += " · 校准后摇头甩水"
		if gateway.controller.connected():
			actions += "\nL1+R1 快转 · L2+R2 咬合"
		elif gateway.pose_enabled:
			mode_hint = "摄像头"
	var prompt := "%s\n%s\n%s\nF2 摄像头 · F3 USB · T 校准 · R 重来\nF1 界面 · V 摄像头预览" % [mode_hint, movement, actions]
	if controls.text != prompt:
		controls.text = prompt
	if not enabled:
		action_label.text = "回到窗口后，松开按键让操作恢复"
	elif mother.motion_state == mother.Motion.QUICK_TURN:
		action_label.text = "快转中"
	elif cave_guide.active:
		action_label.text = "沿水道游入回程洞"
	else:
		action_label.text = _action_text


func _sync_ui_visibility() -> void:
	depth_label.visible = debug_overlay.visible
	action_label.visible = debug_overlay.visible and _action_readout_requested
	_update_controls_hint()
	_position_controls()


func _position_controls() -> void:
	controls.position.y = _status_panel.get_rect().end.y + 8.0 if debug_overlay.visible else _controls_top


func _update_controls_hint() -> void:
	controls.visible = debug_overlay.visible


func _bite_resolved(result: Dictionary) -> void:
	_action_text = "咬中" if result.hits > 0 else "咬空"
	feedback.emit_event("attack_weak" if result.hits > 0 else "water_ripple")


func _splash_released(_position: Vector3) -> void:
	_action_text = "水花甩出"


func _interrupt_actions() -> void:
	mother_actions.interrupt_directed_action()
	_action_text = ""


func _reset_actions() -> void:
	mother_actions.reset_mother()
	camera_rig._snap()
	_action_text = ""


func debug_text() -> String:
	var speed: float = mother._motor.actual_velocity_mps.slide(Vector3.UP).length()
	return ("母体 %s | 朝向 %.0f° | 速度 %.2f / %.2f m/s | %s\n"
		+ "咬合 %s | 剩余 %.2f s | 前摇 %.2f s\n"
		+ "镜头距离 %.2f m\n%s\n反馈 %s | %s") % [
		mother.Motion.keys()[mother.motion_state], rad_to_deg(mother.rotation.y),
		speed, mother.continuous_speed_limit_mps(), depth_label.text,
		combat.Stage.keys()[combat.stage], combat.remaining, combat.windup_seconds,
		camera_rig.arm.get_hit_length(), splash.debug_text(),
		feedback.active_event if not feedback.active_event.is_empty() else "待命", feedback.water_feedback.status,
	]


func _unhandled_key_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B:
		mother._motor.toggle_collision_debug()
		get_viewport().set_input_as_handled()
