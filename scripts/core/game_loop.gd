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
var combat = preload("res://scripts/level01/combat_resolver.gd").new()
var jaguar = preload("res://scripts/behavior/jaguar.gd").new()
var weak_threat_cleared := false


func _ready() -> void:
	director.name = "LevelDirector"
	add_child(director)
	var objective_ui = preload("res://scripts/ui/objective_ui.gd").new()
	objective_ui.name = "ObjectiveUI"
	objective_ui.director = director
	add_child(objective_ui)
	feedback.name = "FeedbackManager"
	feedback.adapter = gateway.controller
	add_child(feedback)
	director.semantic_event.connect(feedback.emit_event)
	noise.name = "NoiseEmitter"
	add_child(noise)
	noise.noise_emitted.connect(enemy.receive_noise)
	jaguar.name = "Jaguar"
	add_child(jaguar)
	noise.noise_emitted.connect(jaguar.receive_noise)
	director.search_encounter_requested.connect(jaguar.begin_encounter)
	jaguar.strong_encounter_cleared.connect(director.report_strong_encounter_cleared)
	jaguar.mother_struck.connect(_on_mother_struck)
	# Combat already gates accepted impacts; rejected presses must not emit noise.
	noise.attack_interval = 0.0
	combat.name = "CombatResolver"
	add_child(combat)
	combat.attack_resolved.connect(_on_attack_resolved)
	enemy.enemy_started_threatening_nest.connect(_on_nest_threat)
	enemy.weak_threat_resolved.connect(_on_weak_resolved)
	if OS.is_debug_build():
		var button := Button.new()
		button.name = "EarlyTeguFlee"
		button.text = "U: 弱敌提前撤离"
		button.position = Vector2(900, 12)
		button.pressed.connect(_debug_flee)
		$DebugOverlay.add_child(button)
	gateway.reset_requested.connect(reset_loop)
	reset_loop()


func reset_loop() -> void:
	director.reset_level()
	feedback.reset()
	_ripple_elapsed = 0.0
	_fade_elapsed = 0.0
	_feedback_state = State.GUARD
	_fading = false
	mother.reset_actor()
	enemy.reset_actor()
	jaguar.reset_actor()
	noise.reset()
	combat.reset()
	weak_threat_cleared = false
	state = State.GUARD
	completed_cycles = 0
	_guard_elapsed = 0.0
	_pulse_time = 0.0
	_pursuit_elapsed = 0.0
	warning.visible = false
	attack_message = "Space: attack when in range"


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
	if director.phase == director.Phase.INTRO:
		combat.advance(delta, mother, [], false)
		return
	if director.phase == director.Phase.LEARN:
		combat.advance(delta, mother, [], false)
		var before: Vector3 = mother.position
		mother.advance(intent, delta)
		director.observe_motion(mother.position.distance_to(before), mother.distance_to_offspring(offspring), intent)
		return
	_pulse_time += delta
	if state == State.GUARD and enemy.behavior == enemy.Behavior.WANDER:
		_guard_elapsed += delta
		if _guard_elapsed >= guard_seconds:
			enemy.start_approach()
	enemy.advance(offspring, delta)
	if enemy.behavior in [enemy.Behavior.HIT_REACT, enemy.Behavior.FLEE, enemy.Behavior.EXITED] and state in [State.ALERT, State.APPROACH]:
		state = State.DISENGAGE
		attack_message = "Threat fleeing; no attack needed"
	if state == State.ALERT and not is_zero_approx(float(intent.forward)):
		state = State.APPROACH
	var previous_position: Vector3 = mother.position
	var arrived: bool = mother.advance(intent, delta)
	var context: Dictionary = $GameplayZones.get_exposure_at(mother.global_position)
	noise.sample(mother.global_position, mother.position.distance_to(previous_position) / maxf(delta, 0.001),
		false, delta, context.noise_multiplier, mother.get_instance_id())
	jaguar.advance(delta)
	var can_attack: bool = state != State.RETURN and director.phase in [director.Phase.GUARD, director.Phase.WARNING, director.Phase.APPROACH, director.Phase.FIRST_RESOLVED, director.Phase.SEARCH_ENCOUNTER]
	combat.advance(delta, mother, [enemy, jaguar], can_attack)
	if intent.attack_pressed and can_attack:
		_try_attack(intent.get("attack_strength", "weak"))
	if state == State.RETURN:
		if arrived:
			_finish_cycle()
	elif state == State.DISENGAGE:
		_update_pursuit(intent, previous_position, delta)
	warning.visible = state == State.ALERT or state == State.APPROACH
	if warning.visible:
		director.report_offspring_danger()
	director.observe_zone($GameplayZones.get_exposure_at(mother.global_position).zone_id)
	director.advance(delta)
	warning.modulate.a = 0.7 + 0.3 * sin(_pulse_time * 8.0)
	_update_feedback(delta, previous_position)


func _update_feedback(delta: float, previous_position: Vector3) -> void:
	_ripple_elapsed += delta
	_fade_elapsed += delta
	if state == State.DISENGAGE and enemy.threat_level > 0.0:
		_fading = true
		if _fade_elapsed >= feedback.fade_interval:
			feedback.emit_event("threat_fade", enemy.threat_level)
			_fade_elapsed = 0.0
	elif _fading:
		feedback.emit_event("threat_fade", 0.0)
		_fading = false
	if state == State.RETURN and _feedback_state != State.RETURN:
		feedback.emit_event("return_home")
	if mother.position.distance_to(previous_position) / maxf(delta, 0.001) > feedback.minimum_motion_speed:
		if _ripple_elapsed >= feedback.ripple_interval:
			feedback.emit_event("water_ripple")
			_ripple_elapsed = 0.0
	_feedback_state = state


func _update_pursuit(intent: Dictionary, previous_position: Vector3, delta: float) -> void:
	var motion: Vector3 = mother.position - previous_position
	var to_enemy: Vector3 = enemy.position - mother.position
	var from_nest: Vector3 = mother.position - offspring
	to_enemy.y = 0.0
	from_nest.y = 0.0
	# Keep the original fading/return timing; the 3s semantic event gates F03,
	# while actual danger occupancy prevents return during an unresolved close threat.
	var safe: bool = not enemy.threat_to_offspring and enemy.threat_level <= safe_threat and jaguar.behavior != jaguar.Behavior.CHASE
	var pursuing: bool = (pursuit_return_enabled and safe and enemy.behavior in [enemy.Behavior.FLEE, enemy.Behavior.EXITED]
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
	attack_message = "WINDUP: short frontal attack" if combat.request_attack(strength) else "Recovering (%.1fs)" % combat.remaining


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
	completed_cycles += 1
	state = State.GUARD
	_guard_elapsed = 0.0
	_pursuit_elapsed = 0.0
	attack_message = "Weak threat resolved; R restarts"


func _on_mother_struck() -> void:
	attack_message = "Jaguar contact: escape window"
	feedback.emit_event("attack_weak")


func _on_nest_threat() -> void:
	if state == State.GUARD:
		state = State.ALERT
		director.report_offspring_danger()


func _on_weak_resolved() -> void:
	weak_threat_cleared = true
	# E02 owns the continuous outside/non-approaching dwell, not combat results.
	director.report_weak_threat_resolved(enemy.enemy_id, "attack_flee" if not enemy.last_hit.is_empty() else "retreat")
	if state in [State.ALERT, State.APPROACH]:
		state = State.DISENGAGE


func _debug_flee() -> void:
	if director.phase not in [director.Phase.INTRO, director.Phase.LEARN]:
		enemy.debug_flee()


func debug_text() -> String:
	var status := ("AUTONOMOUS_RETURN: %s at %s" % [mother.return_path_reason, mother.position]) if state == State.RETURN else attack_message
	return director.debug_text() + "\n" + enemy.debug_text() + "\n" + jaguar.debug_text() + "\ncombat: %s #%d (%.2fs)\n" % [combat.Stage.keys()[combat.stage], combat.attack_id, combat.remaining] + ("state: %s | cycles: %d\nmotion: %s | heading: %.0f deg | pursuit: %.1f/%.1fs\n"
		+ "enemy: %s | threat: %.2f\nattack distance: %.1f / %.1f | nest distance: %.1f\n%s") % [
		State.keys()[state], completed_cycles, mother.Motion.keys()[mother.motion_state],
		rad_to_deg(mother.rotation.y), _pursuit_elapsed, pursuit_seconds,
		enemy.Behavior.keys()[enemy.behavior], enemy.threat_level,
		mother.position.distance_to(enemy.position), combat.attack_radius,
		mother.distance_to_offspring(offspring), status + "\n" + feedback.debug_text(),
	]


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
			if director.report_offspring_danger():
				enemy.start_approach(true)
				state = State.ALERT
		KEY_U:
			_debug_flee()
		_:
			return
	get_viewport().set_input_as_handled()
