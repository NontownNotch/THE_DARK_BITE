extends Node3D
## Sole owner of GUARD -> ALERT -> APPROACH -> DISENGAGE -> RETURN transitions.

enum State { GUARD, ALERT, APPROACH, DISENGAGE, RETURN }

@export var guard_seconds: float = 2.0
@export var return_distance: float = 8.0
@export var return_home_radius: float = 3.2
@export var pursuit_return_enabled: bool = false
@export var pursuit_seconds: float = 1.2
@export_range(0.0, 1.0) var pursuit_alignment: float = 0.75
@export_range(0.0, 1.0) var safe_threat: float = 0.15
@export var water_haptics: Resource = preload("res://scripts/feedback/water_feedback.gd").new()
## Choose the planar Mother Motor when this Main instance starts.
@export var use_mother_motor := false
## Use the P06 animated bite on the Main Motor and the existing CombatResolver.
@export var use_mother_p06 := false
@export var use_mother_p07_water := false
@export var use_mother_p13_pose := false
@export var use_tegu_p10 := false
@export var tegu_p10_visual_scale := preload("res://scripts/animal/tegu_actor_setup.gd").MAIN_VISUAL_SCALE
@export var tegu_p10_pace_scale := 1.35
@export var use_jaguar_p09 := false
@export var mother_p13_pose_settings: Resource = preload("res://resources/animal/p13_terrain_pose.tres")
@export var mother_p06_visual_scale := 2.5
@export_range(0.1, 1.0, 0.01) var mother_p06_body_width_scale := 0.65
## Local Z coordinates of the front and rear faces, in metres.
@export var mother_p06_body_z_bounds_m := Vector2(-1.75, -0.15)
@export var use_juvenile_visuals := true:
	set(value):
		if use_juvenile_visuals == value:
			return
		use_juvenile_visuals = value
		if is_node_ready():
			_apply_juvenile_visuals()

@onready var gateway = $InputGateway
@onready var mother = $MotherPlaceholder
@onready var enemy = $EnemyPlaceholder
@onready var offspring: Vector3 = ($Offspring1Placeholder.position + $Offspring2Placeholder.position) / 2.0
@onready var warning: Label3D = $OffspringWarning

var state: State = State.GUARD
var completed_cycles: int = 0
var attack_message: String = "Space: attack when in range"
var _guard_elapsed: float = 0.0
var _pulse_time: float = 0.0
var _pursuit_elapsed: float = 0.0
var feedback = preload("res://scripts/feedback/feedback_manager.gd").new()
var _ripple_elapsed := 0.0
var _fade_elapsed := 0.0
var _feedback_state: State = State.GUARD
var _fading := false
var director = preload("res://scripts/level01/level_director.gd").new()
var noise = preload("res://scripts/level01/noise_emitter.gd").new()
var splash = preload("res://scripts/level01/splash_escape.gd").new()
var combat = preload("res://scripts/level01/combat_resolver.gd").new()
var jaguar = preload("res://scenes/level01/jaguar_actor.tscn").instantiate()
var weak_threat_cleared := false
var weak_outcome: Dictionary = {}
var weak_events: Array[String] = []
var _enemy_template := PackedScene.new()
var _noise_debug_button: Button
var jaguar_integration = preload("res://scripts/level01/jaguar_integration.gd").new()
var _juvenile_visuals: Array[Node3D] = []
var _mother_bite
var _bite_reactions
var _main_tegu_requested := false


func _enter_tree() -> void:
	_main_tegu_requested = use_tegu_p10 or "--main-tegu-p10" in OS.get_cmdline_user_args()
	if _main_tegu_requested:
		$EnemyPlaceholder.set_script(preload("res://scripts/animal/tegu_ai_port.gd"))


func _ready() -> void:
	var terrain_pose := use_mother_p13_pose or "--main-mother-p13-pose" in OS.get_cmdline_user_args()
	var physical_water := terrain_pose or use_mother_p07_water or "--main-mother-p07-water" in OS.get_cmdline_user_args()
	var p06 := physical_water or use_mother_p06 or "--main-mother-p06" in OS.get_cmdline_user_args()
	var jaguar_p09 := use_jaguar_p09 or "--main-jaguar-p09" in OS.get_cmdline_user_args()
	var water: AnimalWaterSettings = preload("res://resources/animal/p07_water_settings.tres")
	if p06 or use_mother_motor or "--main-mother-motor" in OS.get_cmdline_user_args():
		mother._motor = preload("res://scripts/animal/main_mother_motor.gd").install(
			mother, p06, mother_p06_body_width_scale, mother_p06_body_z_bounds_m, physical_water)
	if physical_water or _main_tegu_requested or jaguar_p09:
		var plane: MeshInstance3D = $TerrainRoot/Water/FloodWater_NoCollision
		var volume := AnimalWaterVolume.new()
		volume.name = "MotherWaterVolume"
		volume.settings = water
		volume.size_m = (plane.mesh as PlaneMesh).size
		volume.bottom_mask = mother.obstacle_mask if physical_water else 0
		if _main_tegu_requested:
			volume.bottom_mask |= enemy.obstacle_mask
		if jaguar_p09:
			volume.bottom_mask |= mother.routes.obstacle_mask
		plane.add_child(volume)
		if physical_water:
			mother._motor.restrict_to_water(volume.allows_water_move)
	director.name = "LevelDirector"
	add_child(director)
	var objective_ui = preload("res://scripts/ui/objective_ui.gd").new()
	objective_ui.name = "ObjectiveUI"
	objective_ui.director = director
	add_child(objective_ui)
	var overlay: CanvasLayer = $DebugOverlay
	objective_ui.bind_visibility(overlay)
	# The alert's local visibility still supplies the director and the juvenile cues.
	var warning_display := Node3D.new()
	warning_display.name = "WarningDisplay"
	add_child(warning_display)
	warning.reparent(warning_display, false)
	warning_display.visible = overlay.visible
	overlay.visibility_changed.connect(func(): warning_display.visible = overlay.visible)
	feedback.name = "FeedbackManager"
	feedback.adapter = gateway.controller
	feedback.water_feedback = water_haptics
	add_child(feedback)
	director.semantic_event.connect(feedback.emit_event)
	noise.name = "NoiseEmitter"
	add_child(noise)
	jaguar.name = "Jaguar"
	add_child(jaguar)
	if jaguar_p09:
		jaguar.install_main_motor(water)
	noise.noise_emitted.connect(jaguar.receive_noise)
	splash.name = "SplashEscape"
	add_child(splash)
	splash.play_audio = false
	splash.setup(mother, $GameplayZones, noise, [jaguar])
	splash.splashed.connect(feedback.splash_released)
	director.search_encounter_requested.connect(jaguar.begin_encounter)
	jaguar.mother_struck.connect(_on_mother_struck)
	jaguar.jaguar_killed.connect(director.report_jaguar_killed)
	jaguar.strong_encounter_bypassed.connect(director.report_strong_encounter_bypassed)
	jaguar_integration.name = "JaguarIntegration"
	add_child(jaguar_integration)
	jaguar_integration.setup(self)
	# Combat already gates accepted impacts; rejected presses must not emit noise.
	noise.attack_interval = 0.0
	combat.name = "CombatResolver"
	add_child(combat)
	combat.attack_resolved.connect(_on_attack_resolved)
	if p06:
		_mother_bite = preload("res://scripts/animal/main_mother_bite.gd").new()
		add_child(_mother_bite)
		if not _mother_bite.bind_main(self, mother._motor):
			_mother_bite.queue_free()
			_mother_bite = null
		elif terrain_pose:
			_mother_bite.bind_terrain_pose(mother_p13_pose_settings)
	if jaguar.main_motor != null:
		var mother_visual: Node3D = _mother_bite.actor.get_node("VisualRoot") if _mother_bite != null else mother.get_node("VisualRoot")
		jaguar.main_motor.bind_display(mother, mother_visual)
	if _mother_bite != null and physical_water and (jaguar.main_motor != null or _main_tegu_requested):
		_bite_reactions = preload("res://scripts/animal/main_bite_reactions.gd").new()
		add_child(_bite_reactions)
		_bite_reactions.setup(self, mother_p13_pose_settings if terrain_pose else null)
	assert(_enemy_template.pack(enemy) == OK)
	_wire_enemy()
	if OS.is_debug_build():
		var button := Button.new()
		button.name = "EarlyTeguFlee"
		button.text = "U: 弱敌提前撤离"
		button.position = Vector2(900, 12)
		button.pressed.connect(_debug_flee)
		$DebugOverlay.add_child(button)
		_noise_debug_button = Button.new()
		_noise_debug_button.name = "MovementNoiseToggle"
		_noise_debug_button.position = button.position + Vector2(0, 36)
		_noise_debug_button.pressed.connect(_toggle_movement_noise)
		$DebugOverlay.add_child(_noise_debug_button)
		if mother._motor != null:
			var collision_button := Button.new()
			collision_button.name = "MotherCollisionToggle"
			collision_button.text = "B: 母体碰撞箱"
			collision_button.tooltip_text = "青色：身体碰撞盒。橙色：吻部避障探测。"
			collision_button.position = _noise_debug_button.position + Vector2(0, 36)
			collision_button.pressed.connect(mother._motor.toggle_collision_debug)
			$DebugOverlay.add_child(collision_button)
	gateway.movement_noise_toggle_requested.connect(_toggle_movement_noise)
	gateway.reset_requested.connect(reset_loop)
	gateway.recalibration_requested.connect(_interrupt_motion)
	gateway.motion_interrupted.connect(_interrupt_motion)
	_apply_juvenile_visuals()
	reset_loop()


func _interrupt_motion() -> void:
	if _bite_reactions != null:
		_bite_reactions.clear_main()
	mother.clear_motion()
	jaguar.interrupt_main()
	if _main_tegu_requested and _has_enemy():
		enemy.interrupt_main()
	feedback.stop()
	if mother._motor != null:
		combat.advance(0.0, mother, [], false)
		splash.cancel_windup()
	if _mother_bite != null:
		_mother_bite.clear_terrain()
		_mother_bite.clear_water_request()


func _apply_juvenile_visuals() -> void:
	if use_juvenile_visuals and _juvenile_visuals.is_empty():
		var scene := preload("res://scenes/level01/juvenile_visual.tscn")
		for anchor in [$Offspring1Placeholder, $Offspring2Placeholder]:
			var display := scene.instantiate() as Node3D
			anchor.add_child(display)
			_juvenile_visuals.append(display)
	for display in _juvenile_visuals:
		display.set_enabled(use_juvenile_visuals, warning.visible)


func reset_loop() -> void:
	if _bite_reactions != null:
		_bite_reactions.reset_main()
	director.reset_level()
	feedback.reset()
	_ripple_elapsed = 0.0
	_fade_elapsed = 0.0
	_feedback_state = State.GUARD
	_fading = false
	mother.reset_actor()
	if not _has_enemy():
		enemy = _enemy_template.instantiate()
		enemy.name = "EnemyPlaceholder"
		add_child(enemy)
		_wire_enemy()
	enemy.reset_actor()
	jaguar.reset_actor()
	jaguar_integration.reset()
	noise.reset()
	_update_noise_debug()
	splash.reset()
	combat.reset()
	if _mother_bite != null:
		_mother_bite.clear()
	weak_threat_cleared = false
	weak_outcome.clear()
	weak_events.clear()
	state = State.GUARD
	completed_cycles = 0
	_guard_elapsed = 0.0
	_pulse_time = 0.0
	_pursuit_elapsed = 0.0
	warning.visible = false
	for display in _juvenile_visuals:
		display.reset_display()
	attack_message = "Space: attack when in range"


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
	var can_attack: bool = state != State.RETURN and director.phase in [director.Phase.GUARD, director.Phase.WARNING, director.Phase.APPROACH, director.Phase.FIRST_RESOLVED, director.Phase.SEARCH_ENCOUNTER]
	if not can_attack and _mother_bite != null and not _mother_bite.identity.is_empty():
		mother.clear_motion()
		_mother_bite.clear()
	if _mother_bite != null and (not can_attack or intent.get("motion_paused", false) or intent.source == "unfocused"):
		_mother_bite.clear_water_request()
	feedback.update_attack_controls(can_attack and gateway.mode == "live_hardware"
		and intent.source != "unfocused" and not intent.get("motion_paused", false),
		intent.get("attack_released", false))
	if director.phase == director.Phase.INTRO:
		combat.advance(delta, mother, [], false)
		if _mother_bite != null:
			mother.advance({"side": 0, "forward": 0.0}, delta)
			_mother_bite.sample_terrain(delta)
		return
	if director.phase == director.Phase.LEARN:
		combat.advance(delta, mother, [], false)
		var before: Vector3 = mother.position
		mother.advance(intent, delta)
		if _mother_bite != null:
			_mother_bite.sample_terrain(delta, intent.get("motion_paused", false) or intent.source == "unfocused")
		mother.take_chained_attack() # Learning cannot retain an attack for the next phase.
		director.observe_motion(mother.position.distance_to(before), mother.distance_to_offspring(offspring), intent)
		_update_environment(delta, before, not intent.get("motion_paused", false) and intent.source != "unfocused")
		return
	_pulse_time += delta
	if _has_enemy() and state == State.GUARD and enemy.behavior == enemy.Behavior.WANDER:
		_guard_elapsed += delta
		if _guard_elapsed >= guard_seconds:
			enemy.start_approach()
	if _has_enemy():
		if _main_tegu_requested:
			enemy.advance_main(offspring, delta)
		else:
			enemy.advance(offspring, delta)
	if _has_enemy() and enemy.behavior in [enemy.Behavior.HIT_REACT, enemy.Behavior.DEAD, enemy.Behavior.FLEE, enemy.Behavior.EXITED] and state in [State.ALERT, State.APPROACH]:
		state = State.DISENGAGE
		attack_message = "Weak enemy killed" if not enemy.last_hit.is_empty() else "Threat abandoning target"
	if state == State.ALERT and not is_zero_approx(float(intent.forward)):
		state = State.APPROACH
	var previous_position: Vector3 = mother.position
	var arrived: bool = mother.advance(intent, delta)
	var context: Dictionary = $GameplayZones.get_exposure_at(mother.global_position)
	noise.sample(mother.global_position, mother.position.distance_to(previous_position) / maxf(delta, 0.001),
		false, delta, context.noise_multiplier, mother.get_instance_id())
	var splash_available: bool = _mother_bite == null or combat.stage == combat.Stage.READY
	splash.advance(intent, delta, can_attack and splash_available and intent.source != "unfocused" and not intent.get("motion_paused", false))
	jaguar.advance(delta)
	if _mother_bite != null:
		_mother_bite.advance_main(delta)
		if _bite_reactions != null:
			_bite_reactions.sample_main(delta, intent.get("motion_paused", false) or intent.source == "unfocused")
		_mother_bite.sample_terrain(delta, intent.get("motion_paused", false) or intent.source == "unfocused")
	else:
		combat.advance(delta, mother, [enemy, jaguar] if _has_enemy() else [jaguar], can_attack)
	jaguar.bypass.advance()
	var chained_attack: String = mother.take_chained_attack()
	if can_attack:
		if not chained_attack.is_empty():
			_try_attack(chained_attack)
		elif _mother_bite != null and _mother_bite.take_water_request():
			_try_attack()
		elif intent.attack_pressed and not mother.is_dashing():
			_try_attack(intent.get("attack_strength", "weak"))
	if state == State.RETURN:
		if arrived:
			_finish_cycle()
	elif state == State.DISENGAGE:
		_update_pursuit(intent, previous_position, delta)
	jaguar_integration.advance(delta, intent, previous_position)
	var imminent: bool = _has_enemy() and enemy.behavior in [enemy.Behavior.ATTACK_PREPARE, enemy.Behavior.ATTACK_NEST]
	warning.visible = jaguar_integration.nest_danger or (not weak_threat_cleared and (state == State.ALERT or state == State.APPROACH)) or imminent or (_has_enemy() and enemy.threat_to_offspring)
	warning.text = "OFFSPRING ALERT!"
	if jaguar_integration.nest_danger:
		warning.text = "幼体危险：美洲豹进入巢穴区域！"
	if _has_enemy() and enemy.behavior == enemy.Behavior.ATTACK_PREPARE:
		warning.text = "幼体危险！泰加蜥准备扑咬 %.1fs\n立即接近阻断 / Space 干预" % enemy.attack_prepare_remaining
	elif _has_enemy() and enemy.behavior == enemy.Behavior.ATTACK_NEST:
		warning.text = "幼体正在遭受威胁！\n立即返回干预"
	warning.modulate = Color(1.0, 0.2, 0.05) if imminent else Color.WHITE
	if warning.visible:
		director.report_offspring_danger()
	for display in _juvenile_visuals:
		display.show_alarm(warning.visible)
	director.observe_zone($GameplayZones.get_exposure_at(mother.global_position).zone_id)
	director.advance(delta)
	warning.modulate.a = 0.7 + 0.3 * sin(_pulse_time * 8.0)
	_update_feedback(delta, previous_position, not intent.get("motion_paused", false) and intent.source != "unfocused")


func _update_feedback(delta: float, previous_position: Vector3, environment_allowed: bool = true) -> void:
	_ripple_elapsed += delta
	_fade_elapsed += delta
	var weak_threat: float = enemy.threat_level if _has_enemy() else 0.0
	if state == State.DISENGAGE and weak_threat > 0.0 and not jaguar.encounter_requested:
		_fading = true
		if _fade_elapsed >= feedback.fade_interval:
			feedback.emit_event("threat_fade", weak_threat)
			_fade_elapsed = 0.0
	elif _fading and not jaguar.encounter_requested:
		feedback.emit_event("threat_fade", 0.0)
		_fading = false
	if state == State.RETURN and _feedback_state != State.RETURN:
		feedback.emit_event("return_home")
	var actual_speed: float = mother.position.distance_to(previous_position) / maxf(delta, 0.001)
	var pcm_active := _update_environment(delta, previous_position, environment_allowed)
	if not pcm_active and actual_speed > feedback.minimum_motion_speed:
		if _ripple_elapsed >= feedback.ripple_interval:
			feedback.emit_event("water_ripple", clampf(actual_speed / maxf(mother.move_speed, 0.001), 0.0, 1.0))
			_ripple_elapsed = 0.0
	_feedback_state = state


func _update_environment(delta: float, before: Vector3, allowed: bool) -> bool:
	var distance := Vector2(mother.position.x-before.x, mother.position.z-before.z).length()
	var reference: float = maxf(mother.move_speed * mother.forward_speed_multiplier, 0.001)
	return feedback.update_environment(delta, distance / maxf(delta, 0.001), reference,
		$GameplayZones.get_exposure_at(mother.global_position), allowed)


func _update_pursuit(intent: Dictionary, previous_position: Vector3, delta: float) -> void:
	var motion: Vector3 = mother.position - previous_position
	var to_enemy: Vector3 = (enemy.position if _has_enemy() else weak_outcome.get("position", mother.position)) - mother.position
	var from_nest: Vector3 = mother.position - offspring
	to_enemy.y = 0.0
	from_nest.y = 0.0
	# Existing boundary configuration stays off. Completion requires an actual
	# resolved outcome; a fading/missing actor alone is insufficient.
	var safe: bool = weak_threat_cleared and not jaguar.guard_context().direct and not jaguar_integration.nest_danger
	var retreating: bool = enemy.behavior in [enemy.Behavior.FLEE, enemy.Behavior.EXITED] if _has_enemy() else weak_outcome.get("reason") == "exited"
	var pursuing: bool = (pursuit_return_enabled and safe and retreating
		and mother.distance_to_offspring(offspring) > return_distance
		and intent.forward > 0.0 and motion.length_squared() > 0.000001
		and motion.normalized().dot(to_enemy.normalized()) >= pursuit_alignment
		and motion.dot(from_nest.normalized()) > 0.0)
	_pursuit_elapsed = _pursuit_elapsed + delta if pursuing else 0.0
	if pursuing and _pursuit_elapsed >= pursuit_seconds:
		state = State.RETURN
		mother.begin_return(offspring, return_home_radius)
	elif safe and mother.distance_to_offspring(offspring) <= return_home_radius:
		_finish_cycle()
	elif safe:
		attack_message = "Threat faded; free steering"
		if pursuit_return_enabled:
			attack_message += ". Sustained distant pursuit triggers return"


func _try_attack(strength: String = "weak") -> void:
	if state == State.RETURN or director.phase not in [director.Phase.GUARD, director.Phase.WARNING, director.Phase.APPROACH, director.Phase.FIRST_RESOLVED, director.Phase.SEARCH_ENCOUNTER]:
		return
	if _mother_bite != null:
		if _mother_bite.request_main():
			attack_message = "WINDUP: charge bite"
			feedback.attack_triggered("normal")
		return
	if combat.request_attack(strength):
		attack_message = "WINDUP: short frontal attack"
		feedback.attack_triggered(strength)
	else:
		attack_message = "Recovering (%.1fs)" % combat.remaining


func _on_attack_resolved(result: Dictionary) -> void:
	var context: Dictionary = $GameplayZones.get_exposure_at(mother.global_position)
	noise.sample(mother.global_position, 0.0, true, 0.0, context.noise_multiplier, mother.get_instance_id())
	if result.hits > 0:
		feedback.emit_event("attack_strong" if result.grade == "strong" else "attack_weak", result.strength)
		if director.phase in [director.Phase.GUARD, director.Phase.WARNING, director.Phase.APPROACH]:
			state = State.DISENGAGE
			_pursuit_elapsed = 0.0
		attack_message = "HIT #%d: threat recoils" % result.attack_id
	else:
		feedback.emit_event("water_ripple", 1.0)
		attack_message = "MISS #%d: %s; splash noise" % [result.attack_id, result.reason]


func _finish_cycle() -> void:
	if director.phase == director.Phase.RETURN:
		director.report_mother_returned()
	completed_cycles += 1
	state = State.GUARD
	_guard_elapsed = 0.0
	_pursuit_elapsed = 0.0
	attack_message = "Weak threat resolved; R restarts"


func _on_mother_struck() -> void:
	attack_message = "Jaguar contact: escape window"
	feedback.emit_event("attack_weak")
	if _mother_bite != null and jaguar.main_motor != null:
		_mother_bite.show_jaguar_contact(jaguar.global_position)


func _on_nest_threat() -> void:
	if state == State.GUARD:
		state = State.ALERT
		director.report_offspring_danger()


func _on_weak_resolved(actor: Node3D, method: String) -> void:
	if actor != enemy or weak_threat_cleared or not actor.resolved:
		return
	if method != "killed" and not (actor.has_abandoned_target and actor.exit_confirmed):
		return
	weak_threat_cleared = true
	director.report_weak_threat_resolved(actor.enemy_id, method)
	if state in [State.ALERT, State.APPROACH]:
		state = State.DISENGAGE


func _debug_flee() -> void:
	if _has_enemy() and director.phase not in [director.Phase.INTRO, director.Phase.LEARN]:
		enemy.debug_flee()


func _toggle_movement_noise() -> void:
	if OS.is_debug_build():
		noise.movement_muted = not noise.movement_muted
		_update_noise_debug()


func _update_noise_debug() -> void:
	if is_instance_valid(_noise_debug_button):
		_noise_debug_button.text = "H: 移动噪声%s" % ("关（静音）" if noise.movement_muted else "开")


func debug_text() -> String:
	var status := ("AUTONOMOUS_RETURN: %s at %s" % [mother.return_path_reason, mother.position]) if state == State.RETURN else attack_message
	var weak_debug: String = enemy.debug_text() if _has_enemy() else "tegu: REMOVED | outcome: %s | cause: %s | attempts: %d" % [weak_outcome.get("reason", "none"), weak_outcome.get("abandon_reason", ""), weak_outcome.get("attempt_count", 0)]
	weak_debug += "\nweak events: " + " > ".join(weak_events.slice(0, 3))
	weak_debug += "\n" + jaguar_integration.debug_text()
	return director.debug_text() + "\n" + weak_debug + "\n" + jaguar.debug_text() + "\n" + splash.debug_text() + "\ncombat: %s #%d (%.2fs)\n" % [combat.Stage.keys()[combat.stage], combat.attack_id, combat.remaining] + ("state: %s | cycles: %d\nmotion: %s | heading: %.0f deg | pursuit: %.1f/%.1fs\n"
		+ "enemy present: %s\nattack distance: %s / %.1f | nest distance: %.1f\n%s") % [
		State.keys()[state], completed_cycles, mother.Motion.keys()[mother.motion_state],
		rad_to_deg(mother.rotation.y), _pursuit_elapsed, pursuit_seconds,
		_has_enemy(), "%.1f" % mother.position.distance_to(enemy.position) if _has_enemy() else "--", combat.attack_radius,
		mother.distance_to_offspring(offspring), status + "\n" + feedback.debug_text(),
	]


func _has_enemy() -> bool:
	return is_instance_valid(enemy) and not enemy.is_queued_for_deletion()


func _wire_enemy() -> void:
	if _main_tegu_requested:
		enemy.install_main(tegu_p10_visual_scale, tegu_p10_pace_scale, mother.continuous_speed_limit_mps())
		if _bite_reactions != null and enemy.body != null:
			_bite_reactions.bind_tegu(enemy.body)
	noise.noise_emitted.connect(enemy.receive_noise)
	enemy.enemy_started_threatening_nest.connect(_on_nest_threat)
	enemy.enemy_attack_preparing.connect(func(): feedback.emit_event("offspring_warning"))
	for event in ["enemy_evaded", "enemy_repositioned", "enemy_repelled", "enemy_exited_threat_zone"]:
		enemy.connect(event, _record_weak_event.bind(event, enemy))
	enemy.enemy_exited_threat_zone.connect(_on_weak_resolved.bind(enemy, "repelled"))
	enemy.enemy_removed.connect(_on_enemy_removed.bind(enemy))


func _on_enemy_removed(reason: String, actor: Node3D) -> void:
	if actor != enemy:
		return
	if reason == "killed":
		_on_weak_resolved(actor, "killed")
	_record_weak_event("enemy_removed:" + reason, actor)
	weak_outcome = {"enemy_id": actor.enemy_id, "reason": reason, "position": actor.global_position,
		"abandoned": actor.has_abandoned_target, "exit_confirmed": actor.exit_confirmed,
		"attempt_count": actor.attempt_count, "abandon_reason": actor.abandon_reason, "last_hit": actor.last_hit.duplicate()}
	noise.noise_emitted.disconnect(actor.receive_noise)
	if _bite_reactions != null:
		_bite_reactions.unbind_tegu(reason == "killed")
	remove_child(actor)
	actor.queue_free()
	enemy = null


func _record_weak_event(event: String, actor: Node3D) -> void:
	if actor == enemy:
		weak_events.push_front(event)
		weak_events.resize(mini(weak_events.size(), 8))


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_J:
			reset_loop()
			director.start_level()
		KEY_K:
			director.finish_learning(true)
		KEY_L:
			if _has_enemy() and director.report_offspring_danger():
				enemy.start_approach(true)
				state = State.ALERT
		KEY_U:
			_debug_flee()
		KEY_B:
			if mother._motor == null:
				return
			mother._motor.toggle_collision_debug()
		_:
			return
	get_viewport().set_input_as_handled()
