class_name AnimalActor
extends CharacterBody3D
signal resetting
@export var profile: AnimalProfile
var actor_id: StringName
var spawn_generation: int = 0
var spawn_pose := Transform3D.IDENTITY
var last_rejection: StringName = &""
var last_tick: int = -1
@onready var state: AnimalState = $AnimalState
@onready var motor: AnimalMotor = $AnimalMotor
@onready var adapter = $IntentAdapter

func _ready() -> void:
	actor_id = StringName(str(get_instance_id()))
	spawn_pose = transform
	motor.configure(self, profile)
	$VisualRoot.build(profile)
	reset_actor()

func advance(delta: float, tick: int, reaction_locked := false) -> void:
	assert(tick > last_tick, "Duplicate AnimalActor physical tick")
	last_tick = tick
	var intent: AnimalIntent = adapter.consume()
	if intent.motion_paused:
		release_control()
	last_rejection = &""
	var animation = $AnimationDriver
	var owns_clock: bool = animation.has_method("prepare")
	var can_move := true
	if owns_clock:
		can_move = animation.prepare(self, intent, delta)
	elif intent.action != &"None":
		last_rejection = &"action_pending"
	# Intent -> capability/interruption -> authoritative time -> Motor -> sampling
	if not owns_clock and state.action != &"None" and state.life == &"Alive":
		state.action_time_s += delta
	var interaction := $InteractionParticipant
	if reaction_locked or (interaction.has_method("locks_motion") and interaction.locks_motion()):
		motor.stop(self)
	elif animation.has_method("has_action_motion") and animation.has_action_motion():
		if motor.advance_action(self, animation.motion, profile, tick, delta):
			animation.cancel_motion(motor.last_rejection)
	elif can_move:
		motor.advance(self, intent, profile, tick, delta)
	elif motor.action_airborne:
		motor.advance_fall(self, profile, tick, delta)
	else:
		motor.stop(self)
	$WaterProbe.sample(self, delta)
	var motion := {"actual_velocity_mps": motor.actual_velocity_mps,
		"distance_m": motor.distance_m, "grounded": motor.grounded(self), "tick": tick}
	$AnimationDriver.snapshot = motion.duplicate()
	$EventBridge.snapshot = motion.duplicate()
	$AnimationDriver.sample(self, delta)
	$GroundingSolver.sample(self, delta)
	# Combat -> interaction -> final events are inert, explicit unavailable ports.
	$CombatAdapter.sample(self, delta)
	$InteractionParticipant.sample(self, delta)
	$EventBridge.sample(self, delta)
	if $WaterProbe.has_method("commit_edge"):
		$WaterProbe.commit_edge(self)
	if last_rejection == &"":
		last_rejection = motor.last_rejection

func release_control() -> void:
	adapter.clear()
	state.release()
	motor.stop(self)
	for port in [&"CombatAdapter", &"InteractionParticipant", &"AnimationDriver", &"EventBridge"]:
		get_node(NodePath(port)).clear()

func reset_actor() -> void:
	resetting.emit()
	release_control()
	state.reset_state()
	spawn_generation += 1
	motor.reset_pose(self, spawn_pose)
	last_rejection = &""

func identity() -> Dictionary:
	return {"actor_id": actor_id, "spawn_generation": spawn_generation,
		"attack_id": state.attack_id, "interaction_id": state.interaction_id}

func accepts_identity(event: Dictionary) -> bool:
	return event.get("actor_id") == actor_id and event.get("spawn_generation") == spawn_generation
