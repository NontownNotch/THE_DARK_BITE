extends Node3D
## Composition root for the guard copy. The legacy director is exclusive to Main.

const MotherMotor = preload("res://scripts/animal/main_mother_motor.gd")
const JuvenileDisplay = preload("res://scenes/level01/juvenile_visual.tscn")

@export var mother_p06_visual_scale := 2.5
@export_range(0.1, 1.0, 0.01) var mother_p06_body_width_scale := 0.65
@export var mother_p06_body_z_bounds_m := Vector2(-1.75, -0.15)
@export var mother_p13_pose_settings: Resource = preload("res://resources/animal/p13_terrain_pose.tres")

@onready var gateway = $InputGateway
@onready var mother = $MotherPlaceholder
@onready var map = $GuardMap
@onready var combat = $CombatResolver
@onready var splash = $SplashEscape
@onready var noise = $NoiseEmitter
@onready var feedback = $FeedbackManager
@onready var bite = $MotherBite

var _juveniles: Array[Node3D] = []
var _bite_available := false
var _restart_pending := false


func _ready() -> void:
	mother._motor = MotherMotor.install(mother, true, mother_p06_body_width_scale, mother_p06_body_z_bounds_m, true)
	map.install_water(mother.obstacle_mask)
	splash.setup(mother, map, noise, [], _can_splash)
	_bite_available = bite.bind_actor(mother, mother._motor, combat, splash, map.water_plane, mother_p06_visual_scale)
	if _bite_available:
		bite.bind_terrain_pose(mother_p13_pose_settings)
	feedback.adapter = gateway.controller
	gateway.reset_requested.connect(request_restart)
	gateway.recalibration_requested.connect(_interrupt_motion)
	gateway.motion_interrupted.connect(_interrupt_motion)
	_juveniles = map.juvenile_anchors()
	for juvenile in _juveniles:
		var display := JuvenileDisplay.instantiate()
		juvenile.add_child(display)
		display.set_enabled(true, false)
	mother.reset_actor()
	if OS.is_debug_build():
		gateway.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		var menu = preload("res://scripts/guard_loop/playtest_menu.gd").new()
		menu.name = "PlaytestMenu"
		menu.restart_requested.connect(request_restart)
		menu.collision_debug_requested.connect(mother._motor.toggle_collision_debug)
		menu.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		add_child(menu)


func _physics_process(delta: float) -> void:
	if _restart_pending:
		return
	var intent: Dictionary = gateway.read_intent()
	var interrupted: bool = intent.get("motion_paused", false) or intent.source == "unfocused"
	var trigger_controls: bool = gateway.mode == "live_hardware" and not interrupted
	feedback.update_attack_controls(trigger_controls, intent.get("attack_released", false))
	if interrupted and _bite_available:
		bite.clear_water_request()
	var before: Vector3 = mother.global_position
	mother.advance(intent, delta)
	if OS.is_debug_build():
		var position_now: Vector3 = mother.global_position
		var context: Dictionary = map.get_exposure_at(position_now)
		noise.sample(position_now, position_now.distance_to(before) / delta,
			false, delta, context.noise_multiplier, mother.get_instance_id())
	splash.advance(intent, delta, not interrupted and combat.stage == combat.Stage.READY)
	if _bite_available:
		bite.advance_main(delta)
		bite.sample_terrain(delta, interrupted)
	if interrupted:
		return
	var chained: String = mother.take_chained_attack()
	if not chained.is_empty() or (_bite_available and bite.take_water_request()) \
			or (intent.attack_pressed and not mother.is_dashing()):
		var accepted: bool = bite.request_main() if _bite_available else combat.request_attack()
		if accepted and trigger_controls:
			feedback.attack_triggered("normal")
	if not _bite_available:
		combat.advance(delta, mother, [])


func juvenile_positions() -> PackedVector3Array:
	var points := PackedVector3Array()
	for juvenile in _juveniles:
		if is_instance_valid(juvenile) and not juvenile.is_queued_for_deletion():
			points.append(juvenile.global_position)
	return points


func guard_status() -> Dictionary:
	return {"state": &"GUARD", "mother": 1, "juveniles": juvenile_positions().size(), "tegu": 0, "jaguar": 0}


func debug_text() -> String:
	return ("平静守护 | 母鳄 %s/%s | 咬击 %s #%d\n%s\n%s") % [
		mother.Motion.keys()[mother.motion_state], mother._motor.body.state.locomotion,
		combat.Stage.keys()[combat.stage], combat.attack_id, splash.debug_text(), feedback.debug_text()]


func _toggle_movement_noise() -> void:
	noise.movement_muted = not noise.movement_muted


func request_restart() -> void:
	if not _restart_pending:
		_restart_pending = true
		_reload.call_deferred()


func _reload() -> void:
	var result := get_tree().reload_current_scene()
	if result != OK:
		_restart_pending = false
		push_error("Guard copy restart failed (%s)" % error_string(result))


func _can_splash() -> bool:
	return map.surface_at(mother.global_position).get("medium") == &"water"


func _interrupt_motion() -> void:
	mother.clear_motion()
	splash.cancel_windup()
	if _bite_available:
		bite.clear()
		bite.clear_terrain()
		bite.clear_water_request()
	else:
		combat.reset()
	feedback.stop()
