extends Node3D
## Guard composition for independent play or the river reached from the opening.

signal objective_changed(id: String, description: String)

const MotherActions = preload("res://scripts/guard_loop/guard_mother_actions.gd")
const JuvenileDisplay = preload("res://scenes/guard_loop/juvenile_water_visual.tscn")
const GuardLife = preload("res://scripts/guard_loop/guard_life.gd")
const JuvenileGroup = preload("res://scripts/guard_loop/juvenile_group.gd")
const GuardAlarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const TeguPack = preload("res://scripts/guard_loop/guard_tegu_pack.gd")
const BiteReactions = preload("res://scripts/animal/main_bite_reactions.gd")
const AlarmOutline = preload("res://scripts/guard_loop/juvenile_alarm_outline.gd")
const EncounterClock = preload("res://scripts/guard_loop/guard_encounter_clock.gd")
const Daylight = preload("res://scenes/environment/valley_daylight.gd")
const DeathView = preload("res://scripts/guard_loop/guard_death_view.gd")
const HealthBar = preload("res://scripts/ui/mother_health_bar.gd")
const MAIN_MENU_SCENE := "res://scenes/ui/main_menu.tscn"

@export var mother_p06_visual_scale := 2.5
@export_range(0.1, 1.0, 0.01) var mother_p06_body_width_scale := 0.65
@export var mother_p06_body_z_bounds_m := Vector2(-1.75, -0.15)
@export var mother_p13_pose_settings: Resource = preload("res://resources/animal/p13_terrain_pose.tres")
@export var mother_bite_settings: Resource = preload("res://resources/animal/guard_mother_bite_settings.tres")
@export var reunion_radius_m := 3.2
@export var unguarded_juvenile_attack_radius_m := 8.0
@export var unguarded_juvenile_attack_extra_seconds := 5.0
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
@export_group("Death close-up")
@export_range(0.1, 1.0, 0.01) var death_slow_motion_rate := 0.35
@export var death_tint_color := Color(0.90, 0.30, 0.05, 0.22)
@export_range(0.0, 10.0, 0.1, "or_greater") var death_final_hold_seconds := 3.0
@export_group("Ambience")
@export var ambience_volume_db := -18.0

const JAGUAR_TWIG := preload("res://assets/audio/guard/twig_snap_kyles.wav")
const JAGUAR_CUES: Array[AudioStreamWAV] = [
	JAGUAR_TWIG,
	preload("res://assets/audio/guard/jaguar_water_step_01.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_02.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_03.wav"),
	preload("res://assets/audio/guard/jaguar_water_step_04.wav"),
]

@onready var gateway = $InputGateway if _opening == null else _opening.gateway
@onready var mother = $MotherPlaceholder if _opening == null else _opening.mother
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
var mother_actions := MotherActions.new()
var pursuit := preload("res://scripts/guard_loop/guard_pursuit.gd").new()
var _juveniles: Array[Node3D] = []
var _juvenile_displays: Array[Node3D] = []
var _bite_available := false
var bite_reactions: BiteReactions
var _restart_pending := false
var _mother_death_driver: Node
var _dying_juvenile: Node3D
var _death_intent := AnimalIntent.new()
var _death_view: DeathView
var _death_duration := 0.0
var _death_elapsed := 0.0
var _death_hold_started := false
var _outline := AlarmOutline.new()
var _fear_preview := false
var _reunion_pending := false
var _reunion_gathering := false
var _reunion_haptic_active := false
var _jaguar_twig_wait := -1.0
var _jaguar_twig_rng := RandomNumberGenerator.new()
var spatial_hearing := preload("res://scripts/feedback/spatial_hearing.gd").new()
var jaguar_calls := preload("res://scripts/feedback/jaguar_calls.gd").new()
var opening_completed := false
var _opening: Node3D
var _camera_view: Dictionary
var _opening_view: Dictionary
var _playtest_menu: CanvasLayer
var _mother_health_bar := HealthBar.new()
var _juvenile_health_bar := HealthBar.new()
var _directed_alarm_juveniles: Array[Node3D] = []
var daylight := Daylight.new()
var threat_light := preload("res://scenes/environment/valley_threat_light.gd").new()


func prepare_embedded(opening: Node3D) -> void:
	_opening = opening
	$TerrainRoot/FloodedValleyArt.staged_start = _opening.staged_start
	_camera_view = $CameraRig.level_view()
	var standalone_gateway = $InputGateway
	standalone_gateway.pose.free()
	standalone_gateway.controller.free()
	for node in [$InputGateway, $MotherPlaceholder, $MainCamera, $CameraRig, $Sun, $DebugOverlay]:
		node.free()
	for juvenile in $GuardMap.juvenile_anchors():
		juvenile.free()
	var unused_anchors: Array[NodePath] = []
	$GuardMap.juvenile_paths = unused_anchors
	$GameplayZones.mother_path = NodePath("../../Bay/Mother")
	$GameplayZones.overlay_path = NodePath("../../DebugOverlay")
	$ObjectiveUI.hide()


func _ready() -> void:
	daylight.name = "ValleyDaylight"
	add_child(daylight)
	var camera: Camera3D = $MainCamera if _opening == null else _opening.camera_rig.camera
	var sun: DirectionalLight3D = $Sun if _opening == null else _opening.get_node("Bay/Sun")
	daylight.bind(camera, sun, $TerrainRoot/FloodedValleyArt, mother, $GameplayZones,
		$TerrainRoot/LocalDaylight, _opening)
	map.install_water(mother.obstacle_mask)
	bite.settings = mother_bite_settings
	mother_actions.combat = combat
	mother_actions.bite = bite
	mother_actions.splash = splash
	mother_actions.noise = noise
	mother_actions.feedback = feedback
	if _opening != null and _opening.staged_start:
		return
	if _opening == null:
		mother_actions.bind(mother, gateway, map, map.water_plane, _can_splash, map.allows_water_move,
			mother_p06_visual_scale, mother_p06_body_width_scale, mother_p06_body_z_bounds_m, true)
		mother._motor.use_chamfered_swim_torso()
		$CameraRig.bind_attack_view(mother_actions.is_biting, mother_actions.attack_view_anchor())
	else:
		mother_actions.bind(mother, gateway, null, _opening.get_node("Bay/Water/Surface"),
			_opening._in_water, _opening._allows_water_move, _opening.mother_visual_scale,
			_opening.mother_body_width_scale, _opening.mother_body_z_bounds_m, false)
	_finish_round_setup(sun)


func finish_staged_opening() -> void:
	await mother_actions.bind_opening_staged(mother, gateway, _opening.get_node("Bay/Water/Surface"),
		_opening._in_water, _opening._allows_water_move, _opening.mother_visual_scale,
		_opening.mother_body_width_scale, _opening.mother_body_z_bounds_m)
	_finish_round_setup(_opening.get_node("Bay/Sun"))


func _finish_round_setup(sun: DirectionalLight3D) -> void:
	_bite_available = mother_actions.bite_available
	if _opening != null:
		alarm.set_directed(true)
	add_child(threat_light)
	threat_light.bind(self, _opening, sun, $GameplayZones, $TerrainRoot/LocalDaylight)
	encounter_clock.bind(self)
	_wire_runtime()
	feedback.water_feedback.movement_loop = true
	feedback.use_movement_audio(preload("res://assets/audio/Output 1-2.wav"))
	$ObjectiveUI.bind_visibility(_opening.debug_overlay if _opening != null else $DebugOverlay)
	_mother_health_bar.name = "MotherHealthBar"
	add_child(_mother_health_bar)
	_juvenile_health_bar.name = "JuvenileHealthBar"
	_juvenile_health_bar.for_juveniles = true
	add_child(_juvenile_health_bar)
	if _opening == null:
		_prepare_juvenile_displays(map.juvenile_anchors())
		mother.reset_actor()
		_bind_life()
		_prepare_guard_encounters()
		_enable_guard_encounters()
		_activate_health_bars()
		encounter_clock.start_initial_countdowns()
	else:
		$GameplayZones.set_process(false)
		$GameplayZones.set_physics_process(false)
		$GameplayZones.set_process_input(false)
		if not _opening.staged_start:
			_opening.camera_rig._create_canopy_proxies(_camera_view.foliage)
	_start_ambience()


func stage_embedded_presentation() -> void:
	await $TerrainRoot/FloodedValleyArt.dress_for_entry()
	await get_tree().process_frame
	await _opening.camera_rig._create_canopy_proxies(_camera_view.foliage, true)


func _start_ambience() -> void:
	var tree := get_tree()
	var menu_cover := tree.root.get_node_or_null("OpeningTransition")
	if menu_cover != null:
		await menu_cover.tree_exited
	# Allow the uncovered gameplay scene to complete a frame before starting audio.
	await tree.process_frame
	for player: AudioStreamPlayer in [$ForestWind, $ForestNight]:
		player.volume_db = ambience_volume_db
		player.play()


func bind_directed_juveniles(group: Array[MeshInstance3D], tegu_clips: AnimationLibrary = null) -> void:
	var juveniles: Array[Node3D] = []
	juveniles.assign(group)
	_prepare_juvenile_displays(juveniles, true)
	map.bind_juveniles(_juveniles)
	_bind_life()
	var actor = _opening.counter.jaguar
	life.register_attacker(actor, actor.attack, GuardAlarm.JAGUAR)
	var mother_receiver := life.receiver_for(mother)
	actor.receiver.contact_gate = func(target: Node3D, data: Dictionary) -> bool:
		return life._receive(mother_receiver, data, target)
	actor.receiver.accepted_hit.connect(func(_data: Dictionary):
		if _is_directed() and actor.receiver.accepted_hits == 1:
			_juvenile_health_bar.hold_visible())
	tegu_pack.prepared_clips = tegu_clips
	_prepare_guard_encounters()
	var alarm_letter: Label = _opening.get_node("Overlay/AlarmLetter")
	var letter_top := alarm_letter.position.y
	_juvenile_health_bar.top_clearance_changed.connect(func(pixels: float):
		alarm_letter.position.y = maxf(letter_top, pixels))
	_activate_health_bars()


func _activate_health_bars() -> void:
	_mother_health_bar.set_active(true)
	_juvenile_health_bar.set_active(true)


func _bind_life() -> void:
	life.bind(mother, _juveniles)
	var debug_overlay = _opening.debug_overlay if _opening != null else $DebugOverlay
	_mother_health_bar.bind(life.receiver_for(mother).health, debug_overlay,
		_show_mother_health, _can_reveal_health_bars)
	_juvenile_health_bar.bind(life.juvenile_group_health(), null, _show_juvenile_health, _can_reveal_health_bars)


func _show_juvenile_health() -> bool:
	if not life.active:
		return _juvenile_health_bar.visible or life.juvenile_group_health().hp == 0
	return alarm.species != &"" or (_reunion_pending and _juvenile_health_bar.is_showing_injury())


func _can_reveal_health_bars() -> bool:
	return not life.active or not _is_directed() or _opening.counter.jaguar.receiver.accepted_hits > 0


func _show_mother_health() -> bool:
	if not life.active:
		return _mother_health_bar.visible or life.receiver_for(mother).health.hp == 0
	if alarm.species == &"":
		return _reunion_pending and _mother_health_bar.is_showing_injury()
	var radius := tegu_pack.danger_radius()
	if radius <= 0.0 or _juveniles.is_empty():
		return false
	var offset: Vector3 = mother.global_position - JuvenileGroup.center_of(_juveniles)
	return offset.slide(Vector3.UP).length_squared() <= radius * radius


func begin_river() -> void:
	_opening_view = _opening.camera_rig.level_view()
	$ObjectiveUI._on_objective_changed("", "带幼体沿水道继续游。")
	$ObjectiveUI.show()


func reset_river() -> void:
	if _opening_view.is_empty():
		return
	blend_river_view(0.0)
	_opening_view.clear()
	$ObjectiveUI.hide()


func reset_opening_health() -> void:
	life.restore_for_reunion()
	_activate_health_bars()


func blend_river_view(weight: float) -> void:
	_opening.camera_rig.blend_level_view(_opening_view, _camera_view, $GameplayZones, map.terrain, weight)


func open_encounter_area(path: Curve3D) -> void:
	alarm.set_directed(false)
	clear_opening_reunion()
	alarm.frame_resolved.disconnect(_advance_directed_alarm)
	_outline.process_mode = Node.PROCESS_MODE_INHERIT
	opening_completed = true
	$ObjectiveUI._on_objective_changed("", "在幼体附近观察水面和岸边。")
	$GameplayZones.set_process(true)
	$GameplayZones.set_physics_process(true)
	$GameplayZones.set_process_input(true)
	gateway.use_guard_controls()
	var routes = mother.routes
	routes.debug_round = self
	routes.configure_guard_graph(map.terrain)
	routes.add_connected_channel(path)
	mother._motor.enable_connected_swim()
	mother._motor.use_chamfered_swim_torso()
	mother._motor.restrict_to_water(_opening._allows_water_move)
	splash.zones = map
	splash.targets = []
	if _bite_available:
		bite.sweep.bindings.clear()
	_enable_guard_encounters()


func _wire_runtime() -> void:
	spatial_hearing.name = "SpatialHearing"
	spatial_hearing.listener = mother
	feedback.add_child(spatial_hearing)
	jaguar_calls.name = "JaguarCalls"
	jaguar_calls.listener = mother
	feedback.add_child(jaguar_calls)
	gateway.reset_requested.connect(_dispatch_reset)
	var startup_scene := String(ProjectSettings.get_setting("application/run/main_scene"))
	gateway.bind_game_restart(_request_frontend_scene.bind(startup_scene))
	gateway.recalibration_requested.connect(_dispatch_interrupt)
	gateway.motion_interrupted.connect(_dispatch_interrupt)
	life.failed.connect(_on_guard_failed)
	objective_changed.connect($ObjectiveUI._on_objective_changed)
	alarm.alarm_started.connect(_on_alarm_started)
	alarm.alarm_ended.connect(_on_alarm_ended)
	if _opening != null:
		alarm.frame_resolved.connect(_advance_directed_alarm)
	alarm.frame_resolved.connect(_advance_reunion)
	alarm.frame_resolved.connect(_advance_encounters)


func _enable_guard_encounters() -> void:
	if _bite_available:
		# Combat sight rays must exclude the actual MotorBody, which is internal to the facade.
		bite.legacy_attacker = bite.actor
		bite.bind_terrain_pose(mother_p13_pose_settings)
		bite.fit_guard_mouth(mother_p06_visual_scale)
		bite_reactions = BiteReactions.new()
		bite_reactions.name = "BiteReactions"
		add_child(bite_reactions)
		bite_reactions.setup_guard(self)
	map.bind_juveniles(_juveniles)
	juvenile_group.bind(map, mother, _juveniles, _mother_swim_clearance(), _opening != null)
	if _playtest_menu != null:
		var overlay: CanvasLayer = _opening.debug_overlay if _opening != null else $DebugOverlay
		var sync := func(): _playtest_menu.visible = overlay.visible
		overlay.visibility_changed.connect(sync)
		sync.call()
		_playtest_menu.process_mode = Node.PROCESS_MODE_INHERIT
		gateway.movement_noise_toggle_requested.connect(_toggle_movement_noise)


func _prepare_guard_encounters() -> void:
	# Prepare visuals during scene loading. Encounter updates still wait for arrival.
	tegu_pack.bind(self)
	jaguar.bind(self)
	if _opening != null:
		var loader = _opening.counter.jaguar.loader
		if loader.player != null and loader.errors.is_empty() and loader.missing.is_empty():
			jaguar.prepare_first_body(loader.player.get_animation_library(&""))
	pursuit.bind(self)
	sortie.bind(self)
	sortie.sense_result.connect(_report_sensed_patrol)
	_outline.name = "JuvenileAlarmOutline"
	if _opening != null:
		_outline.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_outline)
	_outline.bind(_juvenile_displays)
	if OS.is_debug_build():
		var ranges = preload("res://scripts/guard_loop/guard_range_preview.gd").new()
		ranges.name = "GuardRangePreview"
		ranges.bind(tegu_pack, jaguar, map.water_plane)
		add_child(ranges)
		var menu = preload("res://scripts/guard_loop/playtest_menu.gd").new()
		menu.name = "PlaytestMenu"
		menu.restart_requested.connect(request_restart)
		menu.collision_debug_requested.connect(func(): ranges.set_enabled(mother._motor.toggle_collision_debug()))
		menu.movement_noise_toggle_requested.connect(_toggle_movement_noise)
		menu.hide()
		menu.process_mode = Node.PROCESS_MODE_DISABLED
		_playtest_menu = menu
		add_child(menu)
		_juvenile_health_bar.top_clearance_changed.connect(menu.set_top_clearance)


func _prepare_juvenile_displays(juveniles: Array[Node3D], ease_in := false) -> void:
	_juveniles = juveniles
	for index in _juveniles.size():
		var display := _juveniles[index].get_node_or_null("JuvenileVisual")
		if display == null:
			display = JuvenileDisplay.instantiate()
			_juveniles[index].add_child(display)
			display.set_enabled(true, false)
		display.begin_water_motion(map.water_plane.global_position.y, JuvenileGroup.SWIM_SPEED_LIMIT_MPS,
			deg_to_rad(juvenile_group.turn_speed_degrees_per_sec), TAU * float(index) / _juveniles.size(), ease_in)
		_juvenile_displays.append(display)


func _physics_process(delta: float) -> void:
	if not life.active:
		_advance_death_view(delta)
		if not _is_directed():
			_sample_juvenile_water(delta)
		return
	if _is_directed():
		_opening.advance_directed_frame(delta)
		if not get_tree().paused:
			_opening.rescue.advance(delta)
		return
	if not can_spawn():
		return
	var respite := alarm.species == &"" and alarm.respite_remaining() > 0.0 and not _fear_preview
	juvenile_group.set_respite_circle(respite and juvenile_group.is_mother_near(reunion_radius_m, true))
	juvenile_group.advance(delta)
	_sample_juvenile_water(delta)
	var intent: Dictionary = gateway.read_intent()
	var interrupted: bool = intent.get("motion_paused", false) or intent.source == "unfocused"
	var returning: bool = mother.returning
	if returning:
		mother.update_return_center(mother.get_parent_node_3d().to_local(juvenile_group._center()))
	mother_actions.update_attack_controls(intent, not interrupted and not returning)
	if interrupted and _bite_available:
		bite.clear_water_request()
	var before: Vector3 = mother.global_position
	var yaw_before: float = mother.global_rotation.y
	mother_actions.advance_motion(intent, delta)
	if returning and mother.return_path_reason.begins_with("path_unreachable:"):
		mother.cancel_return()
	var position_now: Vector3 = mother.global_position
	if _opening != null:
		_opening.downstream.update_view()
	var context := sample_swim_feedback(before, delta, not interrupted)
	_update_juvenile_feedback(delta, interrupted, respite)
	noise.sample(position_now, position_now.distance_to(before) / delta,
		false, delta, context.noise_multiplier, mother.get_instance_id())
	mother_actions.advance_actions(intent, delta, not interrupted and not returning)
	if _bite_available:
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
		if mother_actions.request_attack():
			pursuit.begin_attack(combat.attack_id)
			feedback.attack_triggered("normal")
	if not _bite_available:
		var targets: Array = tegu_pack.members.duplicate()
		targets.append_array(jaguar.live_actors())
		mother_actions.resolve_fallback(delta, targets)


func _start_forced_return() -> void:
	splash.cancel_windup()
	if _bite_available:
		bite.clear()
		bite.clear_water_request()
	else:
		combat.reset()
	sortie.finish_excursion()
	mother.begin_return(mother.get_parent_node_3d().to_local(juvenile_group._center()), reunion_radius_m)
	feedback.report_guard_event(&"forced_return", &"guard")


func sample_swim_feedback(before: Vector3, delta: float, allowed: bool) -> Dictionary:
	var position_now: Vector3 = mother.global_position
	var context: Dictionary = map.get_exposure_at(position_now)
	var speed := (position_now - before).slide(Vector3.UP).length() / maxf(delta, 0.001)
	feedback.update_environment(delta, speed, mother.continuous_speed_limit_mps(), context, allowed)
	return context


func reset_juvenile_samples() -> void:
	for display in _juvenile_displays:
		display.reset_travel_sample()


func _sample_juvenile_water(delta: float, water_at := Callable()) -> void:
	var frightened := life.active and juvenile_group.is_alarm_frozen()
	var opening_shoal = _opening.opening_juveniles if _is_directed() else null
	var escorting: bool = opening_shoal != null and opening_shoal.is_escorting()
	for index in _juvenile_displays.size():
		var display := _juvenile_displays[index]
		if is_instance_valid(display):
			var juvenile := _juveniles[index]
			var point := juvenile.global_position
			var surface: Dictionary = water_at.call(point) if water_at.is_valid() else map.surface_at(point)
			var shoal_alarm: bool = opening_shoal != null and opening_shoal.is_shoal_alarm_member(juvenile)
			display.sample_water_motion(surface, frightened or shoal_alarm or juvenile in _directed_alarm_juveniles,
				delta, escorting)


func _advance_encounters() -> void:
	var delta := get_physics_process_delta_time()
	if not _is_directed() and can_spawn():
		jaguar.try_special_spawn()
		sortie.resolve()
		encounter_clock.advance()
	_update_jaguar_twig(delta)
	var actors := _audible_jaguars()
	if actors.is_empty() or (alarm.species != &"" and alarm.species != GuardAlarm.JAGUAR):
		jaguar_calls.stop_calls()
		return
	var preparing: Node3D
	var finish := false
	if _is_directed():
		var actor = actors.front()
		if alarm.has_source(actor):
			var stage: int = actor.attack.stage
			if stage == actor.attack.Stage.WINDUP or _opening.jaguar_is_preparing_attack():
				preparing = actor
			finish = jaguar_calls.preparation_emitter() == actor and (jaguar_calls.preparation_committed
				or stage in [actor.attack.Stage.ACTIVE, actor.attack.Stage.RECOVERY])
	else:
		preparing = jaguar.attack_preparation_actor()
		finish = jaguar.can_finish_preparation_call(jaguar_calls.preparation_emitter(), jaguar_calls.preparation_committed)
	jaguar_calls.update_calls(delta, actors, feedback.audio_gain, preparing, finish)


func _audible_jaguars() -> Array[Node3D]:
	var actors: Array[Node3D] = []
	if not _is_directed():
		return jaguar.live_actors() if can_spawn() else actors
	var actor = _opening.counter.jaguar
	if life.active and not get_tree().paused and actor.active_in_level and actor.is_visible_in_tree():
		actors.append(actor)
	return actors


func _update_jaguar_twig(delta: float) -> void:
	if not sortie.is_still() or alarm.species != &"" \
			or _reunion_haptic_active or _reunion_gathering:
		_clear_jaguar_twig()
		return
	var actors := _audible_jaguars()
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


func clear_jaguar_audio() -> void:
	jaguar_calls.stop_calls()
	_clear_jaguar_twig()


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
	return (_opening == null or opening_completed) and life.active and not _restart_pending


func unguarded_juvenile_attack_delay() -> float:
	if juvenile_group.is_mother_near(unguarded_juvenile_attack_radius_m):
		return 0.0
	return maxf(0.0, unguarded_juvenile_attack_extra_seconds)


func toggle_fear_preview() -> void:
	if can_spawn() and alarm.species == &"":
		_fear_preview = not _fear_preview
		juvenile_group.set_alarm_frozen(_fear_preview)


func _on_alarm_started(species: StringName) -> void:
	_clear_jaguar_twig()
	if _is_directed():
		clear_opening_reunion()
		feedback.report_guard_event(&"alarm_started", _alarm_quality(species))
		return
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


func _advance_directed_alarm() -> void:
	if not _is_directed() or alarm.species == &"":
		return
	var juveniles := alarm.directed_juveniles()
	if juveniles != _directed_alarm_juveniles:
		_directed_alarm_juveniles = juveniles
		var indices: Array[int] = []
		for index in _juveniles.size():
			if _juveniles[index] in juveniles:
				indices.append(index)
		_outline.set_alarm(not indices.is_empty(), indices)
	if juveniles.is_empty() or get_tree().paused:
		return
	var center := Vector3.ZERO
	for juvenile in juveniles:
		center += juvenile.global_position
	center /= juveniles.size()
	_update_juvenile_alarm_audio(alarm.species, center)
	var delta := get_physics_process_delta_time()
	feedback.update_juvenile_haptic(delta, spatial_hearing.locate(center), _alarm_quality(alarm.species))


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
		_play_reunion_feedback(delta, juvenile_group._center())
		return
	spatial_hearing.stop_reunion_calls()
	var sample := spatial_hearing.locate(center) if quality != &"" else {}
	feedback.update_juvenile_haptic(delta, sample, quality)


func _on_alarm_ended(species: StringName) -> void:
	feedback.update_juvenile_haptic(0.0, {})
	if spatial_hearing.source == &"juvenile_alarm":
		spatial_hearing.clear_cue()
	_directed_alarm_juveniles.clear()
	if _is_directed():
		if species == GuardAlarm.JAGUAR and _opening.reunion.is_refuge_reunion_beat():
			arm_opening_reunion()
	else:
		_reunion_pending = true
		juvenile_group.set_alarm_frozen(false)
	_outline.set_alarm(false)
	feedback.report_guard_event(&"alarm_ended", _alarm_quality(species))


func _advance_reunion() -> void:
	if _is_directed():
		_advance_opening_reunion()
		return
	if not can_spawn() or alarm.species != &"" or _fear_preview:
		return
	if _reunion_gathering and juvenile_group.is_gathered():
		_reunion_gathering = false
		juvenile_group.set_safe_approach(false)
	if not _reunion_pending or not juvenile_group.is_mother_near(reunion_radius_m):
		return
	if _restore_reunion_health():
		if alarm.respite_remaining() <= 0.0:
			_reunion_gathering = true
			juvenile_group.set_safe_approach(true, minf(reunion_radius_m, juvenile_group.effective_member_radius()))
		feedback.report_guard_event(&"reunion", &"gentle")


func arm_opening_reunion() -> void:
	_reunion_pending = true
	alarm.start_respite(GuardAlarm.JAGUAR, alarm.clock.call())


func clear_opening_reunion() -> void:
	_reunion_pending = false
	_stop_reunion_feedback()


func is_opening_reuniting() -> bool:
	return _reunion_haptic_active and alarm.species == &"" and alarm.respite_remaining() > 0.0


func _advance_opening_reunion() -> void:
	if not (_reunion_pending or _reunion_haptic_active) or get_tree().paused or alarm.species != &"":
		return
	var center: Vector3 = _opening.reunion.guard_reunion_center()
	var nearby: bool = center.is_finite() and (mother.global_position - center).slide(Vector3.UP).length() <= reunion_radius_m
	if not life.active or not nearby:
		_stop_reunion_feedback()
		return
	if _reunion_pending and _restore_reunion_health():
		_opening.reunion.record_guard_reunion()
		# A later safe arrival also gets a bounded care window.
		if alarm.respite_remaining() <= 0.0:
			alarm.start_respite(GuardAlarm.JAGUAR, alarm.clock.call())
		feedback.report_guard_event(&"reunion", &"gentle")
	if is_opening_reuniting():
		_play_reunion_feedback(get_physics_process_delta_time(), center)
	else:
		_stop_reunion_feedback()


func _restore_reunion_health() -> bool:
	if not life.restore_for_reunion():
		return false
	_reunion_pending = false
	_reunion_haptic_active = true
	return true


func _play_reunion_feedback(delta: float, center: Vector3) -> void:
	spatial_hearing.update_reunion_calls(delta, center, feedback.audio_gain)
	feedback.update_juvenile_haptic(delta, spatial_hearing.locate(center), &"gentle")


func _stop_reunion_feedback() -> void:
	if _reunion_haptic_active:
		feedback.update_juvenile_haptic(0.0, {})
	_reunion_haptic_active = false
	spatial_hearing.stop_reunion_calls()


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


func _on_guard_failed(animal: Node3D, _display_name: String) -> void:
	alarm.stop_round()
	juvenile_group.set_respite_circle(false)
	_reunion_pending = false
	_reunion_haptic_active = false
	_outline.set_alarm(false)
	_interrupt_motion()
	var subject := animal
	if animal == mother and _bite_available:
		var actor: AnimalActor = mother._motor.body
		actor.state.life = &"Dead"
		_mother_death_driver = actor.get_node("AnimationDriver")
		_death_duration = float(_mother_death_driver.animation_set.gait_metadata.clips.death.duration_s)
		subject = actor.get_node("VisualRoot")
	elif animal != mother:
		var index := _juveniles.find(animal)
		if index >= 0:
			var display := _juvenile_displays[index]
			subject = display
			if display.play_death():
				_dying_juvenile = display
				_death_duration = display.death_seconds
	var rig = $CameraRig if _opening == null else _opening.camera_rig
	rig.set_process_unhandled_key_input(false)
	_death_view = DeathView.new()
	_death_view.name = "GuardDeathView"
	_death_view.bind(subject, rig.camera, rig.collision_mask, death_tint_color)
	add_child(_death_view)
	if _is_directed():
		_opening.on_life_failed()
	else:
		objective_changed.emit("guard_failed", "")


func _advance_death_view(delta: float) -> void:
	if _death_view == null:
		return
	if _death_elapsed < _death_duration:
		var progress := smoothstep(0.0, _death_duration, _death_elapsed)
		var step := minf(_death_duration - _death_elapsed, delta * lerpf(1.0, death_slow_motion_rate, progress))
		_death_elapsed += step
		if _mother_death_driver != null:
			var actor: AnimalActor = mother._motor.body
			_mother_death_driver.prepare(actor, _death_intent, step)
			_mother_death_driver.sample(actor, step)
			if _death_elapsed >= _death_duration:
				_mother_death_driver = null
		elif _dying_juvenile != null:
			_dying_juvenile.advance_death(step)
	_death_view.frame(_death_elapsed / _death_duration if _death_duration > 0.0 else 1.0)
	if _death_elapsed >= _death_duration and not _death_hold_started:
		_death_hold_started = true
		var hold := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		hold.tween_interval(death_final_hold_seconds)
		hold.tween_callback(_request_frontend_scene.bind(MAIN_MENU_SCENE))


func debug_text() -> String:
	return ("%s | %s\n母鳄 %s/%s | 咬击 %s #%d\n%s\n%s\n%s") % [
		"平静守护" if life.active else "守护失败", life.health_text(),
		mother.Motion.keys()[mother.motion_state], mother._motor.body.state.locomotion,
		combat.Stage.keys()[combat.stage], combat.attack_id, jaguar.playtest_status(),
		splash.debug_text(), feedback.debug_text()]


func _toggle_movement_noise() -> void:
	noise.movement_muted = not noise.movement_muted


func _is_directed() -> bool:
	return _opening != null and not opening_completed


func _dispatch_reset() -> void:
	if _is_directed() and life.active:
		_opening._reset_actions()
	else:
		request_restart()


func _dispatch_interrupt() -> void:
	if _is_directed():
		clear_jaguar_audio()
		_opening._interrupt_actions()
	else:
		_interrupt_motion()


func request_restart() -> void:
	_request_round_exit()


func _request_frontend_scene(scene_path: String) -> void:
	var scene := get_tree().current_scene
	if scene == self or (scene != null and scene.is_ancestor_of(self)):
		_request_round_exit(scene_path)


func _request_round_exit(scene_path := "") -> void:
	if not _restart_pending:
		_restart_pending = true
		_leave_round.call_deferred(scene_path)


func _leave_round(scene_path: String) -> void:
	var tree := get_tree()
	var result := tree.reload_current_scene() if scene_path.is_empty() else tree.change_scene_to_file(scene_path)
	if result != OK:
		_restart_pending = false
		push_error("Could not leave the guard round (%s)" % error_string(result))


func _can_splash() -> bool:
	return map.surface_at(mother.global_position).get("medium") == &"water"


func _interrupt_motion() -> void:
	clear_jaguar_audio()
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
