extends Node3D
## Sole owner of GUARD -> ALERT -> APPROACH -> DISENGAGE -> RETURN transitions.

enum State { GUARD, ALERT, APPROACH, DISENGAGE, RETURN }

@export var guard_seconds: float = 2.0
@export var warning_radius: float = 7.0
@export var attack_radius: float = 2.4
@export var attack_cooldown: float = 0.8
@export var return_distance: float = 4.0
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


func _ready() -> void:
	gateway.reset_requested.connect(reset_loop)
	reset_loop()


func reset_loop() -> void:
	mother.reset_actor()
	enemy.reset_actor()
	state = State.GUARD
	completed_cycles = 0
	_guard_elapsed = 0.0
	_cooldown = 0.0
	_pulse_time = 0.0
	warning.visible = false
	attack_message = "Space: attack when in range"


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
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
	var arrived: bool = mother.advance(intent, enemy.position, delta)
	if state == State.RETURN:
		if arrived:
			_finish_cycle()
	elif state == State.DISENGAGE:
		if enemy.threat_level <= safe_threat:
			if mother.distance_to_offspring(offspring) > return_distance:
				state = State.RETURN
				mother.begin_return()
			else:
				_finish_cycle()
	elif intent.attack_pressed:
		_try_attack()
	warning.visible = state == State.ALERT or state == State.APPROACH
	warning.modulate.a = 0.7 + 0.3 * sin(_pulse_time * 8.0)


func _try_attack() -> void:
	if _cooldown > 0.0:
		attack_message = "Recovering (%.1fs)" % _cooldown
		return
	_cooldown = attack_cooldown
	if enemy.behavior != enemy.Behavior.APPROACH:
		attack_message = "No active threat"
	elif mother.position.distance_to(enemy.position) > attack_radius:
		attack_message = "Out of range: hold W to approach"
	else:
		enemy.receive_attack(mother.position)
		state = State.DISENGAGE
		attack_message = "Threat fleeing; mother will return when safe"


func _finish_cycle() -> void:
	completed_cycles += 1
	state = State.GUARD
	_guard_elapsed = 0.0
	enemy.reset_actor()
	attack_message = "Safe again; next threat after guard interval"


func debug_text() -> String:
	var status := "AUTONOMOUS_RETURN: protecting offspring" if state == State.RETURN else attack_message
	return ("state: %s | cycles: %d\nroute: %s (neutral keeps route)\n"
		+ "enemy: %s | threat: %.2f\nattack distance: %.1f / %.1f | nest distance: %.1f\n%s") % [
		State.keys()[state], completed_cycles, "LEFT" if mother.route_side < 0 else "RIGHT",
		enemy.Behavior.keys()[enemy.behavior], enemy.threat_level,
		mother.position.distance_to(enemy.position), attack_radius,
		mother.distance_to_offspring(offspring), status,
	]
