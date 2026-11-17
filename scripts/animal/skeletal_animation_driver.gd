extends Node
## P06 opt-in lab driver. Only this component writes AnimationTree parameters.
@export var settings: AnimalAnimationSettings = preload("res://resources/animal/p06_animation_settings.tres")
var available := false
var snapshot: Dictionary = {}
var clip: StringName = &"Idle"
var playback_rate: float = 0.0
var gait_phase: float = 0.0
var gait_cycle_id: int = 0
var parameters: Dictionary = {}
var errors: PackedStringArray = []
var clock = preload("res://scripts/animal/action_clock.gd").new()
var motion = preload("res://scripts/animal/action_motion.gd").new()
var loader = preload("res://scripts/animal/animation_clip_loader.gd").new()
var graph = preload("res://scripts/animal/animation_graph.gd").new()
var tree: AnimationTree
var base: AnimationNodeStateMachinePlayback
var ground: AnimationNodeStateMachinePlayback
var actions: AnimationNodeStateMachinePlayback
var _actor: AnimalActor
var _base_name := ""
var _ground_name := ""
var _ground_time_s: float = 0.0
var _ambient_time_s: float = 0.0
var _death_time_s: float = 0.0
var _action_weight: float = 0.0
var _move_blend: float = 0.0
var visual_action_time_s: float = 0.0
var swim_speed_weight: float = 0.0
var swim_turn_weight: float = 0.0
var _built := false
var simulated_water: StringName = &"Ground"
var light_hurt_time_s: float = -1.0

func build(actor: AnimalActor) -> void:
	_built = true
	_actor = actor
	var visual := actor.get_node("VisualRoot")
	if not loader.build(visual, actor.profile.animation_set):
		errors.append_array(loader.errors)
		return
	for child in visual.get_children():
		if child is GeometryInstance3D or child is Label3D:
			child.visible = false
	# P04 metre model unchanged; no visual rescaling of logical collision.
	loader.model.position.y = -actor.profile.body_size_m.y / 2
	var support = actor.get_node("GroundingSolver")
	if support.has_method("configure"):
		support.configure(actor, loader.model, loader.skeleton, settings)
	tree = AnimationTree.new()
	loader.model.add_child(tree)
	tree.anim_player = tree.get_path_to(loader.player)
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	tree.tree_root = graph.build(actor.profile.animation_set, settings, loader.skeleton, loader.model)
	errors.append_array(graph.errors)
	tree.active = true
	var paths: Dictionary = {}
	for property in tree.get_property_list():
		paths[str(property.name)] = true
	for path in graph.seeks:
		if not paths.has(path):
			errors.append("missing parameter " + path)
	for path in ["parameters/Base/playback", "parameters/Base/Ground/playback", "parameters/Actions/playback", "parameters/Action/blend_amount", "parameters/Hurt/blend_amount", "parameters/Look/blend_amount", "parameters/Jaw/blend_amount", "parameters/Base/Ground/Move/blend_position"]:
		if not paths.has(path):
			errors.append("missing parameter " + path)
	base = tree.get("parameters/Base/playback")
	ground = tree.get("parameters/Base/Ground/playback")
	actions = tree.get("parameters/Actions/playback")
	available = errors.is_empty()
	if actor.profile.attack_profile != null and actor.profile.attack_profile.action_id != &"None":
		available = available and actor.profile.attack_profile.valid()
	if not available:
		push_error("P06 %s: %s" % [actor.profile.species_id, errors])
	base.start(&"Ground")
	ground.start(&"Idle")
	actions.start(&"idle_breathe")

func request(alias: StringName, force := false) -> bool:
	if not available or _actor.state.life != &"Alive" or not _actor.profile.animation_set.clips.has(alias):
		return false
	if not force and (clock.alias != &"" or not clock.ordinary_cancel_allowed()):
		return false
	var attack := _actor.profile.attack_profile
	var moves: bool = attack != null and alias in [attack.action_id, attack.water_action_id]
	if moves and _actor.motor.action_airborne:
		return false
	clock.begin(alias, _actor.profile.animation_set.gait_metadata.clips[str(alias)], _actor.identity())
	if alias in [&"bite_snap", &"lunge_bite"] or moves:
		_actor.state.attack_id += 1
	clock.identity["attack_id"] = _actor.state.attack_id
	_actor.state.action = alias
	visual_action_time_s = 0.0
	actions.start(alias, true)
	motion.cancel()
	if moves:
		motion.begin(_actor, attack, alias == attack.water_action_id)
		if motion.water:
			_actor.get_node("GroundingSolver").capture_surface_pose()
	return true

func has_action_motion() -> bool:
	return motion.active

func cancel_motion(reason: StringName) -> void:
	clock.cancel()
	motion.cancel()
	_actor.state.action = &"None"
	_actor.state.action_time_s = 0.0
	_actor.last_rejection = reason

func prepare(actor: AnimalActor, intent: AnimalIntent, delta: float) -> bool:
	if not _built:
		build(actor)
	if not available:
		return true
	if actor.state.life != &"Alive":
		clock.cancel()
		motion.cancel()
		_death_time_s += delta
		actor.state.action = &"None"
		return false
	if clock.finished():
		clock.cancel()
		motion.cancel()
	if intent.attack_pressed:
		var attack := actor.profile.attack_profile
		if attack != null and attack.action_id != &"None":
			request(attack.water_action_id if simulated_water == &"SurfaceSwim" else attack.action_id)
		else:
			request(&"bite_snap")
	if intent.attack_released and clock.ordinary_cancel_allowed():
		clock.cancel()
		motion.cancel()
	var previous: float = clock.time_s
	clock.advance(delta)
	if motion.active:
		motion.advance(previous, clock.time_s)
	actor.state.action = clock.alias if clock.alias != &"" else &"None"
	actor.state.action_time_s = clock.time_s
	return clock.alias == &""

func sample(actor: AnimalActor, delta: float) -> Dictionary:
	if not available:
		return snapshot
	_ambient_time_s += delta
	var velocity: Vector3 = snapshot.get("actual_velocity_mps", Vector3.ZERO)
	var speed := Vector2(velocity.x, velocity.z).length()
	var signed_speed := velocity.dot(-actor.global_basis.z)
	var moving: bool = speed >= actor.profile.motion_idle_speed_mps and snapshot.get("grounded", false)
	var spec: Dictionary = actor.profile.animation_set.gait_metadata.clips
	var gait := "reverse" if signed_speed < 0 else "low_walk"
	var nominal_speed: float = actor.motor.avoidance.move_speed * actor.motor.avoidance.forward_speed_multiplier
	if signed_speed >= 0:
		gait = "burst" if speed >= nominal_speed else ("high_walk" if speed >= nominal_speed / 2 else "low_walk")
	var support = actor.get_node("GroundingSolver")
	support.advance_motion(speed, signed_speed, actor.motor.angular_velocity_radps, delta)
	playback_rate = support.cadence_hz * float(spec[gait].duration_s)
	var previous_phase := gait_phase
	gait_cycle_id = floori(support.phase_total)
	gait_phase = fposmod(support.phase_total, 1.0)
	var target_base := str(simulated_water)
	if actor.state.life != &"Alive":
		target_base = "Dead"
	elif target_base == "Dive" and not "dive" in actor.profile.capabilities:
		target_base = "Ground"
	if _base_name != target_base:
		base.travel(StringName(target_base))
		_base_name = target_base
	var target := "Idle"
	if moving:
		var start_fits: bool = speed <= float(spec.start.reference_speed_mps) * actor.profile.gait_max_rate
		target = "Starting" if _ground_name in ["", "Idle"] and start_fits else "Move"
		if _ground_name == "Starting" and start_fits and _ground_time_s < float(spec.start.duration_s):
			target = "Starting"
	elif _ground_name in ["Move", "Starting"]:
		target = "Stop"
	elif _ground_name == "Stop" and _ground_time_s < float(spec.stop.duration_s):
		target = "Stop"
	elif absf(actor.motor.angular_velocity_radps) > settings.turn_idle_threshold_radps:
		target = "TurnL" if actor.motor.angular_velocity_radps > 0 else "TurnR"
	if target != _ground_name:
		ground.travel(StringName(target))
		_ground_name = target
		_ground_time_s = 0.0
	_ground_time_s += delta
	clip = StringName(gait if target == "Move" else target)
	var blend := -1.0 if signed_speed < 0 else 0.0
	if signed_speed >= 0:
		blend = clampf(speed / nominal_speed, 0.0, 1.0) * 2
	_move_blend = move_toward(_move_blend, blend, delta / settings.gait_blend_s)
	tree.set("parameters/Base/Ground/Move/blend_position", _move_blend)
	var swim_speed := clampf(speed / float(spec.swim_fast.reference_speed_mps), 0.0, 1.0)
	var swim_turn := clampf(actor.motor.angular_velocity_radps / actor.motor.avoidance.turn_speed, -1.0, 1.0)
	swim_speed_weight = move_toward(swim_speed_weight, swim_speed, delta / settings.swim_blend_s)
	swim_turn_weight = move_toward(swim_turn_weight, swim_turn, delta / settings.swim_blend_s)
	tree.set("parameters/Base/SurfaceSwim/Speed/blend_position", swim_speed_weight)
	tree.set("parameters/Base/SurfaceSwim/Turn/blend_position", -swim_turn_weight)
	tree.set("parameters/Base/SurfaceSwim/TurnWeight/blend_amount", absf(swim_turn_weight))
	var duration := settings.hurt_blend_s if clock.alias in [&"hurt_L", &"hurt_R"] else settings.action_blend_s
	_action_weight = move_toward(_action_weight, 1.0 if clock.alias != &"" else 0.0, delta / duration)
	var alive := actor.state.life == &"Alive"
	tree.set("parameters/Action/blend_amount", _action_weight if alive else 0.0)
	if light_hurt_time_s >= 0:
		light_hurt_time_s += delta
		if light_hurt_time_s >= float(spec.hurt_L.duration_s):
			light_hurt_time_s = -1.0
	tree.set("parameters/Hurt/blend_amount", 1.0 if alive and light_hurt_time_s >= 0 and clock.alias == &"" else 0.0)
	tree.set("parameters/Look/blend_amount", 0.0)
	tree.set("parameters/Jaw/blend_amount", 0.0)
	if clock.alias != &"":
		visual_action_time_s = clock.time_s
	for path: String in graph.seeks:
		var alias: String = graph.seeks[path]
		var meta: Dictionary = spec[alias]
		var time := fposmod(_ambient_time_s, float(meta.duration_s)) if meta.loop else minf(_ground_time_s, float(meta.duration_s))
		if path.begins_with("parameters/Base/Ground/Move/"):
			time = gait_phase * float(meta.duration_s)
		if path.begins_with("parameters/Actions/"):
			time = visual_action_time_s
		elif path.begins_with("parameters/Base/SurfaceSwim/"):
			time = fposmod(_ambient_time_s / float(spec.swim_slow.duration_s), 1.0) * float(meta.duration_s)
		elif alias == "death":
			time = minf(_death_time_s, float(meta.duration_s))
		elif path.begins_with("parameters/HurtPose"):
			time = maxf(light_hurt_time_s, 0.0)
		tree.set(path, time)
	tree.advance(delta)
	parameters = {"actual_speed": speed, "signed_forward_speed": signed_speed, "turn_rate": actor.motor.angular_velocity_radps, "gait_phase": gait_phase, "previous_phase": previous_phase, "water_weight": 0.0 if simulated_water == &"Ground" else 1.0, "submerge": 0.0, "slope_pitch": 0.0, "slope_roll": 0.0, "look_yaw": 0.0, "look_pitch": 0.0, "action_kind": clock.alias, "action_time": clock.time_s, "hurt_direction": "L", "alive": alive}
	return snapshot

func clear() -> void:
	clock.cancel()
	motion.cancel()
	light_hurt_time_s = -1.0
	if is_instance_valid(_actor) and _actor.state.life == &"Alive":
		_death_time_s = 0.0
		_ground_name = ""
