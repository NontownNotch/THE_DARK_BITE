extends Node3D
## Sole owner of GUARD -> ALERT -> APPROACH -> DISENGAGE -> RETURN transitions.

enum State { GUARD, ALERT, APPROACH, DISENGAGE, RETURN }

@export var guard_seconds: float = 2.0
@export var warning_radius: float = 7.0
@export var attack_radius: float = 2.4
@export var attack_cooldown: float = 0.8
@export var return_distance: float = 8.0
@export var return_home_radius: float = 3.2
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
var _cooldown: float = 0.0
var _pulse_time: float = 0.0
var _pursuit_elapsed: float = 0.0
var feedback = preload("res://scripts/feedback/feedback_manager.gd").new()
var _warning_elapsed := 0.0
var _ripple_elapsed := 0.0
var _fade_elapsed := 0.0
var _feedback_state: State = State.GUARD
var _fading := false
var director = preload("res://scripts/level01/level_director.gd").new()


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
	gateway.reset_requested.connect(reset_loop)
	reset_loop()


func reset_loop() -> void:
	director.reset_level()
	feedback.reset()
	_warning_elapsed = 0.0
	_ripple_elapsed = 0.0
	_fade_elapsed = 0.0
	_feedback_state = State.GUARD
	_fading = false
	mother.reset_actor()
	enemy.reset_actor()
	state = State.GUARD
	completed_cycles = 0
	_guard_elapsed = 0.0
	_cooldown = 0.0
	_pulse_time = 0.0
	_pursuit_elapsed = 0.0
	warning.visible = false
	attack_message = "Space: attack when in range"


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
	if director.phase == director.Phase.INTRO:
		return
	if director.phase == director.Phase.LEARN:
		var before: Vector3 = mother.position
		mother.advance(intent, delta)
		director.observe_motion(mother.position.distance_to(before), mother.distance_to_offspring(offspring))
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	_pulse_time += delta
	if state == State.GUARD and enemy.behavior == enemy.Behavior.PATROL:
		_guard_elapsed += delta
		if _guard_elapsed >= guard_seconds:
			enemy.start_approach()
	enemy.advance(offspring, delta)
	if state == State.GUARD and enemy.threat_level > safe_threat:
		if enemy.position.distance_to(offspring) <= warning_radius:
			state = State.ALERT
	if state == State.ALERT and not is_zero_approx(float(intent.forward)):
		state = State.APPROACH
	var previous_position: Vector3 = mother.position
	var arrived: bool = mother.advance(intent, delta)
	if state == State.RETURN:
		if arrived:
			_finish_cycle()
	elif state == State.DISENGAGE:
		_update_pursuit(intent, previous_position, delta)
	elif intent.attack_pressed:
		_try_attack(intent.get("attack_strength", "weak"))
	warning.visible = state == State.ALERT or state == State.APPROACH
	if warning.visible:
		director.report_offspring_danger()
	warning.modulate.a = 0.7 + 0.3 * sin(_pulse_time * 8.0)
	_update_feedback(delta, previous_position)


func _update_feedback(delta: float, previous_position: Vector3) -> void:
	_warning_elapsed += delta
	_ripple_elapsed += delta
	_fade_elapsed += delta
	if warning.visible and (_feedback_state == State.GUARD or _warning_elapsed >= feedback.warning_interval):
		feedback.emit_event("offspring_warning")
		_warning_elapsed = 0.0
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
	var safe: bool = enemy.threat_level <= safe_threat
	var pursuing: bool = (safe and enemy.behavior == enemy.Behavior.FLEE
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
		attack_message = "Threat faded; free steering. Sustained distant pursuit triggers return"


func _try_attack(strength: String = "weak") -> void:
	if _cooldown > 0.0:
		attack_message = "Recovering (%.1fs)" % _cooldown
		return
	_cooldown = attack_cooldown
	if enemy.behavior != enemy.Behavior.APPROACH:
		attack_message = "No active threat"
	elif mother.position.distance_to(enemy.position) > attack_radius:
		attack_message = "Out of range: steer with A/D and approach with W"
	else:
		feedback.emit_event("attack_strong" if strength == "strong" else "attack_weak")
		enemy.receive_attack(mother.position)
		state = State.DISENGAGE
		_pursuit_elapsed = 0.0
		attack_message = "Threat fleeing; returning is optional unless pursuit becomes excessive"


func _finish_cycle() -> void:
	completed_cycles += 1
	state = State.GUARD
	_guard_elapsed = 0.0
	_pursuit_elapsed = 0.0
	enemy.reset_actor()
	attack_message = "Safe again; next threat after guard interval"


func debug_text() -> String:
	var status := "AUTONOMOUS_RETURN: protecting offspring" if state == State.RETURN else attack_message
	return director.debug_text() + "\n" + ("state: %s | cycles: %d\nmotion: %s | heading: %.0f deg | pursuit: %.1f/%.1fs\n"
		+ "enemy: %s | threat: %.2f\nattack distance: %.1f / %.1f | nest distance: %.1f\n%s") % [
		State.keys()[state], completed_cycles, mother.Motion.keys()[mother.motion_state],
		rad_to_deg(mother.rotation.y), _pursuit_elapsed, pursuit_seconds,
		enemy.Behavior.keys()[enemy.behavior], enemy.threat_level,
		mother.position.distance_to(enemy.position), attack_radius,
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
				enemy.start_approach()
				state = State.ALERT
		_:
			return
	get_viewport().set_input_as_handled()
