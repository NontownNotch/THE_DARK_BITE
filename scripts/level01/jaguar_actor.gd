extends MeshInstance3D
## Production composition only. Encounter exclusively advances all behavior.
signal mother_struck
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
var _loop: Node3D
var _mother: Node3D
var _noises: Array[Dictionary] = []
var _nose := MeshInstance3D.new()

func _ready() -> void:
	_loop = get_parent()
	_mother = _loop.get_node("MotherPlaceholder")
	motion.name = "JaguarMotion"
	add_child(motion)
	motion.setup(self, _mother.routes, _loop.offspring)
	territory.setup(_mother.routes, _loop.get_node("GameplayZones"), _loop.offspring)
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
	reset_actor()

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
	investigation.reset(_loop.noise.current_time())
	routine.zone_id = "F"
	routine.completed = 0
	routine.setup(self, territory, selector, motion)
	_nose.rotation.x = 0

func begin_encounter() -> void:
	# Routine is autonomous already; the director request never supplies a target.
	encounter_requested = true

func receive_noise(event: Dictionary) -> void:
	# Flush after the shared clock/pose update, preserving the emission snapshot.
	_noises.append(event.duplicate(true))

func advance(delta: float) -> void:
	if not active_in_level or not is_finite(delta) or delta <= 0:
		return
	var clock: float = _loop.noise.current_time()
	investigation.now = clock - delta
	receiver.global_transform = _mother.global_transform
	var context: Dictionary = _loop.get_node("GameplayZones").get_exposure_at(_mother.global_position)
	context.now = clock
	perception.observe(self, _mother, delta, context)
	encounter.advance(delta)
	for event in _noises:
		# NoiseEmitter has already applied environment propagation to loudness.
		perception.receive_noise(event, self, clock, {}, get_instance_id())
	_noises.clear()
	_nose.rotation.x = -0.6 if encounter.state == "ATTACK_WINDUP" else 0.0

func is_chasing() -> bool:
	return encounter.state in ["STALK_MOTHER", "CHASE", "ATTACK_WINDUP", "ATTACK", "ATTACK_RECOVERY", "LOST_SIGHT", "SEARCH"]

func debug_text() -> String:
	return "jaguar: %s / %s | routine %s:%s\nvision %s %.2fs | heard %s | hits %d\nsearch %.1fs %s | frozen %s @ %.2f | checked %d | end %s" % [encounter.state, encounter.reason, routine.zone_id, routine.state, perception.reason, perception.continuous_visible, perception.last_heard_position, receiver.accepted_hits, encounter.search.elapsed, encounter.search.phase, encounter.search.last_known_position, encounter.search.last_seen_time, encounter.search.checked_positions.size(), encounter.search.search_end_reason]
