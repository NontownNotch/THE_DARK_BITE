extends Node3D
## Composition root for the guard copy. The legacy director is exclusive to Main.

signal objective_changed(id: String, description: String)

const MotherMotor = preload("res://scripts/animal/main_mother_motor.gd")
const JuvenileDisplay = preload("res://scenes/guard_loop/juvenile_water_visual.tscn")
const GuardLife = preload("res://scripts/guard_loop/guard_life.gd")
const JuvenileGroup = preload("res://scripts/guard_loop/juvenile_group.gd")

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
@onready var life: GuardLife = $GuardLife
@onready var juvenile_group: JuvenileGroup = $JuvenileGroup

var _juveniles: Array[Node3D] = []
var _juvenile_displays: Array[Node3D] = []
var _bite_available := false
var _restart_pending := false
var _mother_death_driver: Node
var _death_intent := AnimalIntent.new()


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
	for index in _juveniles.size():
		var display := JuvenileDisplay.instantiate()
		_juveniles[index].add_child(display)
		display.set_enabled(true, false)
		display.begin_water_motion(map.water_plane.global_position.y, JuvenileGroup.SWIM_SPEED_LIMIT_MPS,
			deg_to_rad(juvenile_group.turn_speed_degrees_per_sec), TAU * float(index) / _juveniles.size())
		_juvenile_displays.append(display)
	mother.reset_actor()
	life.bind(mother, _juveniles)
	life.failed.connect(_on_guard_failed)
	juvenile_group.bind(map, mother, _juveniles)
	objective_changed.connect($ObjectiveUI._on_objective_changed)
	if OS.is_debug_build():
		gateway.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		var menu = preload("res://scripts/guard_loop/playtest_menu.gd").new()
		menu.name = "PlaytestMenu"
		menu.restart_requested.connect(request_restart)
		menu.collision_debug_requested.connect(mother._motor.toggle_collision_debug)
		menu.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		add_child(menu)


func _physics_process(delta: float) -> void:
	if not can_spawn():
		_advance_mother_death(delta)
		_sample_juvenile_water(delta)
		return
	juvenile_group.advance(delta)
	_sample_juvenile_water(delta)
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


func _sample_juvenile_water(delta: float) -> void:
	var frightened := life.active and juvenile_group.is_alarm_frozen()
	for index in _juvenile_displays.size():
		var display := _juvenile_displays[index]
		if is_instance_valid(display):
			var surface: Dictionary = map.surface_at(_juveniles[index].global_position)
			display.sample_water_motion(surface, frightened, delta)


func juvenile_positions() -> PackedVector3Array:
	var points := PackedVector3Array()
	for juvenile in _juveniles:
		if is_instance_valid(juvenile) and not juvenile.is_queued_for_deletion():
			points.append(juvenile.global_position)
	return points


func guard_status() -> Dictionary:
	return {"state": &"GUARD" if life.active else &"FAILED",
		"mother": 1, "juveniles": juvenile_positions().size(), "tegu": 0, "jaguar": 0}


## Enemy producers check this before spawning. Receivers use the same round gate.
func can_spawn() -> bool:
	return life.active and not _restart_pending


func _on_guard_failed(animal: Node3D, display_name: String) -> void:
	_interrupt_motion()
	if animal == mother and _bite_available:
		var actor: AnimalActor = mother._motor.body
		actor.state.life = &"Dead"
		_mother_death_driver = actor.get_node("AnimationDriver")
	elif animal != mother:
		var index := _juveniles.find(animal)
		if index >= 0:
			_juvenile_displays[index].play_death()
	var reason := "倒下" if animal == mother else "生命耗尽"
	objective_changed.emit("guard_failed", "%s%s · 守护失败 · 按 R 重开" % [display_name, reason])


func _advance_mother_death(delta: float) -> void:
	if _mother_death_driver == null:
		return
	var actor: AnimalActor = mother._motor.body
	# Sample only the existing death graph, with the Motor and water alignment held.
	_mother_death_driver.prepare(actor, _death_intent, delta)
	_mother_death_driver.sample(actor, delta)
	if _mother_death_driver._death_time_s >= float(_mother_death_driver.animation_set.gait_metadata.clips.death.duration_s):
		_mother_death_driver = null


func debug_text() -> String:
	return ("%s | %s\n母鳄 %s/%s | 咬击 %s #%d\n%s\n%s") % [
		"平静守护" if life.active else "守护失败", life.health_text(),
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
