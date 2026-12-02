extends Node3D
## Composition root for the guard copy. The legacy director is exclusive to Main.

signal objective_changed(id: String, description: String)

const MotherMotor = preload("res://scripts/animal/main_mother_motor.gd")
const JuvenileDisplay = preload("res://scenes/guard_loop/juvenile_water_visual.tscn")
const GuardLife = preload("res://scripts/guard_loop/guard_life.gd")
const JuvenileGroup = preload("res://scripts/guard_loop/juvenile_group.gd")
const GuardAlarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const TeguPack = preload("res://scripts/guard_loop/guard_tegu_pack.gd")
const BiteReactions = preload("res://scripts/animal/main_bite_reactions.gd")
const AlarmOutline = preload("res://scripts/guard_loop/juvenile_alarm_outline.gd")
const EncounterClock = preload("res://scripts/guard_loop/guard_encounter_clock.gd")

@export var mother_p06_visual_scale := 2.5
@export_range(0.1, 1.0, 0.01) var mother_p06_body_width_scale := 0.65
@export var mother_p06_body_z_bounds_m := Vector2(-1.75, -0.15)
@export var mother_p13_pose_settings: Resource = preload("res://resources/animal/p13_terrain_pose.tres")
@export var reunion_radius_m := 3.2
@export var pursuit_distance_m := 8.0
@export var pursuit_seconds := 4.0
@export_range(0.0, 1.0, 0.01) var pursuit_alignment := 0.75
@export var pursuit_lockout_seconds := 20.0
@export_range(1, 20, 1, "or_greater") var pursuit_limit := 3
@export_group("Spatial hearing")
@export var patrol_sound: AudioStream
@export var juvenile_alarm_sound: AudioStreamWAV = preload("res://assets/audio/guard/spectacled_caiman_juvenile_contact_asa.wav")
@export var strong_juvenile_alarm_sound: AudioStreamWAV = preload("res://assets/audio/guard/yacare_caiman_juvenile_distress_thevenet_exp1.wav")
@export var juvenile_alarm_audio_gain_scale := 2.0
@export var jaguar_twig_gap_seconds := Vector2(8.0, 12.0)
@export var jaguar_twig_gain_scale := 8.0

const JAGUAR_TWIG := preload("res://assets/audio/guard/twig_snap_kyles.wav")
const JAGUAR_CUES: Array[AudioStreamWAV] = [
	JAGUAR_TWIG,
	preload("res://assets/audio/guard/jaguar_water_step_01.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_02.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_03.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_04.wav"),
]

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
@onready var alarm: GuardAlarm = $GuardAlarm
@onready var tegu_pack: TeguPack = $TeguPack
@onready var jaguar = $GuardJaguarEncounter
@onready var encounter_clock: EncounterClock = $GuardEncounterClock

var sortie := preload("res://scripts/guard_loop/guard_sortie.gd").new()
var pursuit := preload("res://scripts/guard_loop/guard_pursuit.gd").new()
var _juveniles: Array[Node3D] = []
var _juvenile_displays: Array[Node3D] = []
var _bite_available := false
var bite_reactions: BiteReactions
var _restart_pending := false
var _mother_death_driver: Node
var _death_intent := AnimalIntent.new()
var _outline := AlarmOutline.new()
var _fear_preview := false
var _reunion_pending := false
var _reunion_gathering := false
var _reunion_haptic_active := false
var _jaguar_twig_wait := -1.0
var _jaguar_twig_rng := RandomNumberGenerator.new()
var spatial_hearing := preload("res://scripts/feedback/spatial_hearing.gd").new()
var jaguar_calls := preload("res://scripts/feedback/jaguar_calls.gd").new()


func _ready() -> void:
	mother._motor = MotherMotor.install(mother, true, mother_p06_body_width_scale, mother_p06_body_z_bounds_m, true)
	map.install_water(mother.obstacle_mask)
	mother._motor.restrict_to_water(map.allows_water_move)
	splash.setup(mother, map, noise, [], _can_splash)
	splash.splashed.connect(feedback.splash_released)
	_bite_available = bite.bind_actor(mother, mother._motor, combat, splash, map.water_plane, mother_p06_visual_scale)
	if _bite_available:
		# Combat sight rays must exclude the actual MotorBody, which is internal to the facade.
		bite.legacy_attacker = bite.actor
		bite.bind_terrain_pose(mother_p13_pose_settings)
		bite.fit_guard_mouth(mother_p06_visual_scale)
		bite_reactions = BiteReactions.new()
		bite_reactions.name = "BiteReactions"
		add_child(bite_reactions)
		bite_reactions.setup_guard(self)
	feedback.adapter = gateway.controller
	spatial_hearing.name = "SpatialHearing"
	spatial_hearing.listener = mother
	feedback.add_child(spatial_hearing)
	jaguar_calls.name = "JaguarCalls"
	jaguar_calls.listener = mother
	feedback.add_child(jaguar_calls)
	feedback.water_feedback.movement_loop = true
	feedback.use_movement_audio(preload("res://assets/audio/Output 1-2.wav"))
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
	juvenile_group.bind(map, mother, _juveniles, _mother_swim_clearance())
	tegu_pack.bind(self)
	jaguar.bind(self)
	pursuit.bind(self)
	sortie.bind(self)
	sortie.sense_result.connect(_report_sensed_patrol)
	encounter_clock.bind(self)
	_outline.name = "JuvenileAlarmOutline"
	add_child(_outline)
	_outline.bind(_juvenile_displays)
	alarm.alarm_started.connect(_on_alarm_started)
	alarm.alarm_ended.connect(_on_alarm_ended)
	alarm.frame_resolved.connect(_advance_reunion)
	alarm.frame_resolved.connect(_advance_encounters)
	objective_changed.connect($ObjectiveUI._on_objective_changed)
	if OS.is_debug_build():
		gateway.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		var ranges = preload("res://scripts/guard_loop/guard_range_preview.gd").new()
		ranges.name = "GuardRangePreview"
		ranges.bind(tegu_pack, jaguar, map.water_plane)
		add_child(ranges)
		var menu = preload("res://scripts/guard_loop/playtest_menu.gd").new()
		menu.name = "PlaytestMenu"
		menu.restart_requested.connect(request_restart)
		menu.collision_debug_requested.connect(func(): ranges.set_enabled(mother._motor.toggle_collision_debug()))
		menu.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		add_child(menu)


func _physics_process(delta: float) -> void:
	if not can_spawn():
		_advance_mother_death(delta)
		_sample_juvenile_water(delta)
		return
	var respite := alarm.species == &"" and alarm.respite_remaining() > 0.0 and not _fear_preview
	juvenile_group.set_respite_circle(respite and juvenile_group.is_mother_near(reunion_radius_m, true))
	juvenile_group.advance(delta)
	_sample_juvenile_water(delta)
	var intent: Dictionary = gateway.read_intent()
	var interrupted: bool = intent.get("motion_paused", false) or intent.source == "unfocused"
	var returning: bool = mother.returning
	if returning:
		mother.update_return_center(to_local(juvenile_group._center()))
	var trigger_controls: bool = gateway.mode == "live_hardware" and not interrupted and not returning
	feedback.update_attack_controls(trigger_controls, intent.get("attack_released", false))
	if interrupted and _bite_available:
		bite.clear_water_request()
	var before: Vector3 = mother.global_position
	var yaw_before: float = mother.global_rotation.y
	mother.advance(intent, delta)
	if returning and mother.return_path_reason.begins_with("path_unreachable:"):
		mother.cancel_return()
	var position_now: Vector3 = mother.global_position
	var context: Dictionary = map.get_exposure_at(position_now)
	var travel := position_now - before
	feedback.update_environment(delta, Vector2(travel.x, travel.z).length() / maxf(delta, 0.001),
		mother.continuous_speed_limit_mps(), context, not interrupted)
	_update_juvenile_feedback(delta, interrupted, respite)
	noise.sample(position_now, position_now.distance_to(before) / delta,
		false, delta, context.noise_multiplier, mother.get_instance_id())
	splash.advance(intent, delta, not interrupted and not returning and combat.stage == combat.Stage.READY)
	if _bite_available:
		bite.advance_main(delta)
		bite.sample_terrain(delta, interrupted)
	for slot in jaguar.slots():
		if can_spawn():
			slot.advance(delta)
	if can_spawn():
		tegu_pack.advance(delta)
	if bite_reactions != null:
		bite_reactions.sample_guard(delta)
	sortie.observe_motion(before, yaw_before, interrupted or returning)
	if not can_spawn():
		return
	var forced := pursuit.advance(delta, before, position_now, not interrupted and not returning and intent.forward > 0.0)
	life.healing_blocked = pursuit.is_locked()
	if forced:
		_start_forced_return()
	if interrupted or returning or forced:
		return
	var chained: String = mother.take_chained_attack()
	if not chained.is_empty() or (_bite_available and bite.take_water_request()) \
			or (intent.attack_pressed and not mother.is_dashing()):
		var accepted: bool = bite.request_main() if _bite_available else combat.request_attack()
		if accepted:
			pursuit.begin_attack(combat.attack_id)
			feedback.attack_triggered("normal")
	if not _bite_available:
		var targets: Array = tegu_pack.members.duplicate()
		targets.append_array(jaguar.live_actors())
		combat.advance(delta, mother, targets)


func _start_forced_return() -> void:
	splash.cancel_windup()
	if _bite_available:
		bite.clear()
		bite.clear_water_request()
	else:
		combat.reset()
	sortie.finish_excursion()
	mother.begin_return(to_local(juvenile_group._center()), reunion_radius_m)
	feedback.report_guard_event(&"forced_return", &"guard")


func _sample_juvenile_water(delta: float) -> void:
	var frightened := life.active and juvenile_group.is_alarm_frozen()
	for index in _juvenile_displays.size():
		var display := _juvenile_displays[index]
		if is_instance_valid(display):
			var surface: Dictionary = map.surface_at(_juveniles[index].global_position)
			display.sample_water_motion(surface, frightened, delta)


func _advance_encounters() -> void:
	var delta := get_physics_process_delta_time()
	if can_spawn():
		jaguar.try_special_spawn()
		sortie.resolve()
		encounter_clock.advance()
	_update_jaguar_twig(delta)
	if alarm.species != &"" and alarm.species != GuardAlarm.JAGUAR:
		jaguar_calls.stop_calls()
	elif can_spawn():
		var finish: bool = jaguar.can_finish_preparation_call(jaguar_calls.preparation_emitter(), jaguar_calls.preparation_committed)
		jaguar_calls.update_calls(delta, jaguar.live_actors(), feedback.audio_gain, jaguar.attack_preparation_actor(), finish)


func _update_jaguar_twig(delta: float) -> void:
	if not can_spawn() or not sortie.is_still() or alarm.species != &"" \
			or _reunion_haptic_active or _reunion_gathering:
		_clear_jaguar_twig()
		return
	var actors: Array[Node3D] = jaguar.live_actors()
	if actors.is_empty():
		_clear_jaguar_twig()
		return
	if spatial_hearing.source == &"jaguar_twig" and spatial_hearing.playing:
		return
	if _jaguar_twig_wait < 0.0:
		var gap := jaguar_twig_gap_seconds
		_jaguar_twig_wait = _jaguar_twig_rng.randf_range(maxf(0.0, minf(gap.x, gap.y)), maxf(0.0, maxf(gap.x, gap.y)))
	_jaguar_twig_wait -= delta
	if _jaguar_twig_wait <= 0.0:
		var source := actors[_jaguar_twig_rng.randi_range(0, actors.size() - 1)]
		var variant := _jaguar_twig_rng.randi_range(0, JAGUAR_CUES.size() - 1)
		var audio_delay := maxf(0.0, AudioServer.get_output_latency() + AudioServer.get_time_to_next_mix())
		spatial_hearing.present(&"jaguar_twig", source.global_position, JAGUAR_CUES[variant],
			feedback.audio_gain, false, jaguar_twig_gain_scale)
		if spatial_hearing.source == &"jaguar_twig" and spatial_hearing.playing:
			feedback.play_jaguar_twig_haptic(spatial_hearing.sample, audio_delay, variant)
		_jaguar_twig_wait = -1.0


func _clear_jaguar_twig() -> void:
	_jaguar_twig_wait = -1.0
	feedback.stop_jaguar_twig_haptic()
	if spatial_hearing.source == &"jaguar_twig":
		spatial_hearing.clear_cue()


func _report_sensed_patrol(candidate: Node3D) -> void:
	if is_instance_valid(candidate):
		feedback.report_guard_sense_location(candidate.global_position)
		if spatial_hearing.source not in [&"juvenile_reunion", &"jaguar_twig"]:
			spatial_hearing.present(&"patrol", candidate.global_position, patrol_sound, feedback.audio_gain)


func juvenile_positions() -> PackedVector3Array:
	var points := PackedVector3Array()
	for juvenile in _juveniles:
		if is_instance_valid(juvenile) and not juvenile.is_queued_for_deletion():
			points.append(juvenile.global_position)
	return points


func guard_status() -> Dictionary:
	var live_tegu := 0
	for member in tegu_pack.members:
		if member.active_in_level:
			live_tegu += 1
	return {"state": &"GUARD" if life.active else &"FAILED",
		"alarm": alarm.species,
		"mother": 1, "juveniles": juvenile_positions().size(),
		"tegu": maxi(live_tegu, alarm.source_count(GuardAlarm.TEGU)),
		"jaguar": maxi(jaguar.live_actors().size(), alarm.source_count(GuardAlarm.JAGUAR))}


## The round gate. Tegu producers also need alarm.can_spawn_tegu().
func can_spawn() -> bool:
	return life.active and not _restart_pending


func toggle_fear_preview() -> void:
	if can_spawn() and alarm.species == &"":
		_fear_preview = not _fear_preview
		juvenile_group.set_alarm_frozen(_fear_preview)


func _on_alarm_started(species: StringName) -> void:
	_clear_jaguar_twig()
	spatial_hearing.stop_reunion_calls()
	_fear_preview = false
	_reunion_gathering = false
	if _reunion_haptic_active:
		_reunion_haptic_active = false
		feedback.update_juvenile_haptic(0.0, {})
	juvenile_group.set_respite_circle(false)
	juvenile_group.set_safe_approach(false)
	juvenile_group.set_alarm_frozen(true, true)
	_outline.set_alarm(true)
	_update_juvenile_alarm_audio(species, juvenile_group._center())
	feedback.report_guard_event(&"alarm_started", _alarm_quality(species))


func _update_juvenile_alarm_audio(species: StringName, center: Vector3) -> void:
	var clip := strong_juvenile_alarm_sound if species == GuardAlarm.JAGUAR else juvenile_alarm_sound
	spatial_hearing.follow_loop(&"juvenile_alarm", center, clip, feedback.audio_gain * juvenile_alarm_audio_gain_scale)


func _update_juvenile_feedback(delta: float, interrupted: bool, respite: bool) -> void:
	if _reunion_haptic_active:
		_reunion_haptic_active = alarm.species == &"" and not _fear_preview \
			and (respite or _reunion_gathering) and juvenile_group.is_mother_near(reunion_radius_m, respite)
	var quality := &""
	var center := Vector3.ZERO
	if not interrupted and alarm.species != &"":
		quality = _alarm_quality(alarm.species)
		center = juvenile_group._center()
		_update_juvenile_alarm_audio(alarm.species, center)
	elif spatial_hearing.source == &"juvenile_alarm":
		spatial_hearing.clear_cue()
	if not interrupted and _reunion_haptic_active:
		quality = &"gentle"
		center = juvenile_group._center()
		spatial_hearing.update_reunion_calls(delta, center, feedback.audio_gain)
	else:
		spatial_hearing.stop_reunion_calls()
	var sample := spatial_hearing.locate(center) if quality != &"" else {}
	feedback.update_juvenile_haptic(delta, sample, quality)


func _on_alarm_ended(species: StringName) -> void:
	feedback.update_juvenile_haptic(0.0, {})
	if spatial_hearing.source == &"juvenile_alarm":
		spatial_hearing.clear_cue()
	_reunion_pending = true
	juvenile_group.set_alarm_frozen(false)
	_outline.set_alarm(false)
	feedback.report_guard_event(&"alarm_ended", _alarm_quality(species))


func _advance_reunion() -> void:
	if not can_spawn() or alarm.species != &"" or _fear_preview:
		return
	if _reunion_gathering and juvenile_group.is_gathered():
		_reunion_gathering = false
		juvenile_group.set_safe_approach(false)
	if not _reunion_pending or not juvenile_group.is_mother_near(reunion_radius_m):
		return
	if life.restore_for_reunion():
		_reunion_pending = false
		_reunion_haptic_active = true
		if alarm.respite_remaining() <= 0.0:
			_reunion_gathering = true
			juvenile_group.set_safe_approach(true, minf(reunion_radius_m, juvenile_group.effective_member_radius()))
		feedback.report_guard_event(&"reunion", &"gentle")


func _mother_swim_clearance() -> AABB:
	var size: Vector3 = mother._body_shape.size
	var torso := AABB(mother._body_shape_offset - size * 0.5, size)
	var avoidance = mother._motor.avoidance
	if not is_instance_valid(avoidance._head_body):
		return torso
	var snout: BoxShape3D = avoidance._head_body.get_child(0).shape
	return torso.merge(AABB(avoidance._head_offset - snout.size * 0.5, snout.size))


func _alarm_quality(species: StringName) -> StringName:
	return &"strong" if species == GuardAlarm.JAGUAR else &"weak"


func _on_guard_failed(animal: Node3D, display_name: String) -> void:
	alarm.stop_round()
	juvenile_group.set_respite_circle(false)
	_reunion_pending = false
	_reunion_haptic_active = false
	_outline.set_alarm(false)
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
	return ("%s | %s\n母鳄 %s/%s | 咬击 %s #%d\n%s\n%s\n%s") % [
		"平静守护" if life.active else "守护失败", life.health_text(),
		mother.Motion.keys()[mother.motion_state], mother._motor.body.state.locomotion,
		combat.Stage.keys()[combat.stage], combat.attack_id, jaguar.playtest_status(),
		splash.debug_text(), feedback.debug_text()]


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
	jaguar_calls.stop_calls()
	_clear_jaguar_twig()
	spatial_hearing.clear_cue()
	if bite_reactions != null:
		bite_reactions.clear_main()
	mother.clear_motion()
	splash.cancel_windup()
	if _bite_available:
		bite.clear()
		bite.clear_terrain()
		bite.clear_water_request()
	else:
		combat.reset()
	feedback.stop()
