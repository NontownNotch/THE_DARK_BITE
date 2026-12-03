extends MeshInstance3D
## Production composition only. Encounter exclusively advances all behavior.
signal mother_struck
signal stealth_hit_received(count: int)
signal jaguar_killed
signal strong_encounter_bypassed
signal semantic_event(event: String)
var health = preload("res://scripts/level01/jaguar_stealth_health.gd").new()
var bypass = preload("res://scripts/level01/jaguar_bypass.gd").new()
var species_id := "jaguar"
var enemy_id := "jaguar_01"
var threat_to_offspring := false
var active_in_level := true
var encounter_requested := false
@onready var territory = $JaguarTerritory
@onready var routine = $Routine
@onready var selector = $TerritoryDirector
@onready var perception = $Perception
@onready var investigation = $Investigation
@onready var encounter = $Encounter
@onready var attack = $JaguarAttack
@onready var receiver = $MotherReceiver
var motion = preload("res://scripts/level01/jaguar_motion.gd").new()
var main_motor
var guard_port: Node
var _loop: Node3D
var _mother: Node3D
var _noises: Array[Dictionary] = []
var _nose := MeshInstance3D.new()
var _reported_state := "ROUTINE"
var _reported_confirmed := false

func _ready() -> void:
	_loop = get_parent()
	_mother = _loop.get_node("MotherPlaceholder") if guard_port == null else _loop.mother
	motion.name = "JaguarMotion"
	add_child(motion)
	var nest: Vector3 = _loop.offspring if guard_port == null else guard_port.center()
	motion.setup(self, _mother.routes, nest)
	territory.setup(_mother.routes, _loop.get_node("GameplayZones"), nest)
	if guard_port != null:
		territory.guard_permission = guard_port.on_map
		motion.guard_permission = guard_port.on_map
	# This data-only map moves with the actor; its anchors are terrain-local.
	territory.get_node("TerritoryDebug").hide()
	territory.get_node("TerritoryDebug").set_process_unhandled_key_input(false)
	var shape := SphereMesh.new()
	shape.radius = _mother.routes.jaguar_radius
	shape.height = shape.radius * 2
	mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.23, 0.06)
	material_override = material
	var nose_shape := BoxMesh.new()
	nose_shape.size = Vector3(shape.radius * .5, shape.radius * .5, shape.radius * 2)
	_nose.mesh = nose_shape
	_nose.material_override = material
	_nose.position.z = -shape.radius
	add_child(_nose)
	receiver.top_level = true
	receiver.accepted_hit.connect(func(_data): mother_struck.emit())
	routine.setup(self, territory, selector, motion)
	investigation.setup(routine, perception)
	encounter.setup(routine, perception, investigation, attack, receiver)
	health.name = "StealthHealth"
	add_child(health)
	health.setup(self)
	health.stealth_hit_received.connect(func(count): stealth_hit_received.emit(count))
	health.jaguar_killed.connect(func(): jaguar_killed.emit())
	bypass.name = "Bypass"
	add_child(bypass)
	bypass.setup(self, _mother, _loop.get_node("GameplayZones"))
	bypass.strong_encounter_bypassed.connect(func(): strong_encounter_bypassed.emit())
	if guard_port == null:
		reset_actor()
	else:
		global_position = guard_port.spawn_point
		investigation.reset(_loop.noise.current_time())

func install_main_motor(water: AnimalWaterSettings, prepared_body: AnimalActor = null) -> void:
	var motor = preload("res://scripts/animal/main_jaguar_motor.gd").new()
	if not motor.install(self, water, prepared_body):
		motor.free()
		return
	motion.queue_free()
	motion = motor
	main_motor = motor
	add_child(motor)
	routine.motion = motor
	if guard_port != null:
		motor.guard_permission = guard_port.on_map
		motor.guard_step_permission = guard_port.allows_step
	territory.path_projection = motor.navigation_point
	stealth_hit_received.connect(motor.on_stealth_hit)
	mesh = null
	_nose.hide()

func interrupt_main() -> void:
	if main_motor != null:
		attack.advance(0.0, self, [], false)
		main_motor.body.release_control()

func reset_actor() -> void:
	_noises.clear()
	active_in_level = true
	encounter_requested = false
	global_position = motion.home
	rotation = Vector3.ZERO
	perception.reset()
	attack.reset()
	receiver.global_transform = _mother.global_transform
	receiver.protection_remaining = 0
	receiver.accepted_hits = 0
	encounter.reset()
	health.reset()
	bypass.reset()
	investigation.reset(_loop.noise.current_time())
	routine.zone_id = "F"
	routine.completed = 0
	if main_motor != null:
		main_motor.reset_body()
	routine.setup(self, territory, selector, motion)
	if main_motor != null:
		main_motor.start_opening_patrol(self)
	_nose.rotation.x = 0
	_reported_state = "ROUTINE"
	_reported_confirmed = false

func begin_encounter() -> void:
	# Routine is autonomous already; the director request never supplies a target.
	encounter_requested = true

func receive_noise(event: Dictionary) -> void:
	# Flush after the shared clock/pose update, preserving the emission snapshot.
	if active_in_level:
		_noises.append(event.duplicate(true))

func receive_attack(data: Dictionary) -> bool:
	if guard_port != null:
		var source: Node3D = _loop.bite.actor if _loop._bite_available else _mother
		return guard_port.receive_ambush(data, source)
	var combat = _loop.combat
	if combat.is_committing_contact(self, _mother, data):
		return health.receive_contact(data, combat, self, _mother)
	return health.receive_attack(data)

func receive_splash(origin: Vector3, forward: Vector3, duration: float) -> bool:
	if not active_in_level or encounter.state in ["HURT", "GUARD_WITHDRAW"] or not perception.apply_visual_interference(self, origin, forward, duration):
		return false
	encounter.disruption.begin(origin, duration)
	_report_semantics()
	return true

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0:
		return
	if main_motor != null:
		main_motor.start_step(self)
	if not active_in_level:
		if main_motor != null:
			main_motor.finish_step(self, delta)
		return
	var clock: float = _loop.noise.current_time()
	investigation.now = clock - delta
	receiver.sync_pose(_mother.global_transform, global_position)
	var context: Dictionary = _loop.get_node("GameplayZones").get_exposure_at(_mother.global_position)
	context.now = clock
	perception.observe(self, _mother, delta, context)
	if not health.advance(delta) and (guard_port == null or not guard_port.advance_behavior(delta)):
		encounter.advance(delta)
	for event in _noises:
		# NoiseEmitter has already applied environment propagation to loudness.
		perception.receive_noise(event, self, clock, {}, get_instance_id())
	_noises.clear()
	_nose.rotation.x = -0.6 if encounter.state == "ATTACK_WINDUP" else 0.0
	if main_motor != null:
		main_motor.finish_step(self, delta)
	_report_semantics()

func guard_context() -> Dictionary:
	var direct: bool = active_in_level and not encounter.disruption.active and (
		perception.target_confirmed or encounter.state in ["STALK_MOTHER", "CHASE", "ATTACK_WINDUP", "ATTACK", "ATTACK_RECOVERY", "LOST_SIGHT"])
	direct = direct or (active_in_level and global_position.distance_to(_mother.global_position) <= attack.attack_radius)
	return {"active": active_in_level, "direct": direct, "position": global_position,
		"state": encounter.state, "search_end": encounter.search.search_end_reason}

func _report_semantics() -> void:
	if perception.target_confirmed and not _reported_confirmed:
		semantic_event.emit("jaguar_confirmed")
	_reported_confirmed = perception.target_confirmed
	if encounter.state == _reported_state:
		return
	var events := {"CHASE": "jaguar_chase", "LOST_SIGHT": "jaguar_lost_target",
		"SEARCH": "jaguar_search", "DISORIENTED": "jaguar_splash",
		"RECOVERING": "jaguar_recovering", "ROUTINE": "jaguar_patrol"}
	_reported_state = encounter.state
	if events.has(_reported_state):
		semantic_event.emit(events[_reported_state])

func is_chasing() -> bool:
	if not active_in_level:
		return false
	return encounter.disruption.active or encounter.state in ["STALK_MOTHER", "CHASE", "ATTACK_WINDUP", "ATTACK", "ATTACK_RECOVERY", "LOST_SIGHT", "SEARCH"]

func debug_text() -> String:
	return "bypass %s | visited %s | %s\n" % [bypass.completed, bypass.visited_encounter, bypass.reason] + "stealth %d/%d | reapproach %s | hurt %.2fs\n" % [health.stealth_hit_count, health.required_hits, health.rearmed, health.stagger_remaining] + _behavior_debug()

func _behavior_debug() -> String:
	return "jaguar: %s / %s | routine %s:%s\nvision %s %.2fs | heard %s | hits %d\nsearch %.1fs %s | frozen %s @ %.2f | checked %d | end %s\ndisoriented %.2fs | recovery %.2fs" % [encounter.state, encounter.reason, routine.zone_id, routine.state, perception.reason, perception.continuous_visible, perception.last_heard_position, receiver.accepted_hits, encounter.search.elapsed, encounter.search.phase, encounter.search.last_known_position, encounter.search.last_seen_time, encounter.search.checked_positions.size(), encounter.search.search_end_reason, encounter.disruption.disoriented_remaining, encounter.disruption.recovery_remaining]
