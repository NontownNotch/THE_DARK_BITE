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
var ground_turn_weight: float = 0.0
var _adaptive_turn := false
var swim_phase := 0.0
var turn_phase := 0.0
var encounter_bite_time_s := -1.0
var encounter_bite_weight := 0.0
var _built := false
var simulated_water: StringName = &"Ground"
var light_hurt_time_s: float = -1.0
var hurt_over_action := false
var context = preload("res://scripts/animal/animation_context.gd").new()
var animation_set: AnimalAnimationSet
var _seen_generation: int = -1
var physical_water: AnimalWaterProbe
var visual_scale := 1.0
var prepared_clips: AnimationLibrary

func local_hurt(direction: String, over_action := false) -> void:
	context.hurt_direction = "R" if direction == "R" else "L"
	light_hurt_time_s = 0
	hurt_over_action = over_action

func simulate_bank(to_water: bool) -> void:
	context.bank_destination = "SurfaceSwim" if to_water else "Ground"
	simulated_water = &"BankTransition"

func cancel_bank() -> void:
	if simulated_water == &"BankTransition":
		simulated_water = StringName(context.bank_origin)

func build(actor: AnimalActor) -> void:
	var visual := _prepare_build(actor)
	var loaded: bool = loader.errors.is_empty() and loader.build(visual, animation_set, actor.profile.rig_map, prepared_clips)
	_finish_build(actor, visual, loaded)


func build_staged(actor: AnimalActor) -> void:
	var visual := _prepare_build(actor)
	var loaded := false
	if loader.errors.is_empty():
		loaded = await loader.build_staged(visual, animation_set, actor.profile.rig_map, prepared_clips)
	_finish_build(actor, visual, loaded)


func _prepare_build(actor: AnimalActor) -> Node3D:
	_built = true
	_actor = actor
	physical_water = actor.get_node("WaterProbe") as AnimalWaterProbe
	animation_set = loader.compatible_set(actor.profile.animation_set)
	return actor.get_node("VisualRoot") as Node3D


func _finish_build(actor: AnimalActor, visual: Node3D, loaded: bool) -> void:
	if not loaded:
		errors.append_array(loader.errors)
		return
	for child in visual.get_children():
		if child is GeometryInstance3D or child is Label3D:
			child.visible = false
	# Scale the model before gait support captures its neutral basis and feet.
	loader.model.scale *= visual_scale
	loader.model.position.y = -actor.profile.body_size_m.y / 2
	var support = actor.get_node("GroundingSolver")
	if support.has_method("configure"):
		support.configure(actor, loader.model, loader.skeleton, settings)
	tree = AnimationTree.new()
	loader.model.add_child(tree)
	tree.anim_player = tree.get_path_to(loader.player)
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_adaptive_turn = actor.profile.species_id == &"caiman" and not animation_set.gait_metadata.has("native_clips")
	tree.tree_root = graph.build(animation_set, settings, loader.skeleton, loader.model, loader.player, actor.profile.rig_map, _adaptive_turn)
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
	for path in ["parameters/Base/Ground/Low/playback", "parameters/Base/Dive/playback", "parameters/Base/BankTransition/playback", "parameters/HurtRight/blend_amount", "parameters/LookPose/blend_position"]:
		if not paths.has(path):
			errors.append("missing parameter " + path)
	base = tree.get("parameters/Base/playback")
	ground = tree.get("parameters/Base/Ground/playback")
	actions = tree.get("parameters/Actions/playback")
	available = errors.is_empty()
	if not loader.missing.is_empty():
		push_warning("P06 %s visual INCOMPLETE; rest fallbacks: %s" % [actor.profile.species_id, loader.missing])
	if actor.profile.attack_profile != null and actor.profile.attack_profile.action_id != &"None":
		available = available and actor.profile.attack_profile.valid()
	if not available:
		push_error("P06 %s: %s" % [actor.profile.species_id, errors])
	base.start(&"Ground")
	ground.start(&"Idle")
	actions.start(&"idle_breathe")

func request(alias: StringName, force := false) -> bool:
	# Retain historical clips without allowing diving through the action port.
	if alias in [&"dive_enter", &"dive_loop", &"surface"]:
		return false
	if not available or _actor.state.life != &"Alive" or not loader.has_clip(alias):
		return false
	if not force and (clock.alias != &"" or not clock.ordinary_cancel_allowed()):
		return false
	var attack := _actor.profile.attack_profile
	var moves: bool = attack != null and alias in [attack.action_id, attack.water_action_id]
	if moves and _actor.motor.action_airborne:
		return false
	if moves and attack.hit_rules.get("requires_landing", false):
		var probe = preload("res://scripts/animal/pounce_preflight.gd").new()
		if not probe.check_space(_actor, attack):
			_actor.last_rejection = probe.reason
			return false
	if force and alias in [&"hurt_L", &"hurt_R"]:
		cancel_bank()
	clock.begin(alias, animation_set.gait_metadata.clips[str(alias)], _actor.identity())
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

func follow_encounter_bite(resolver) -> void:
	encounter_bite_time_s = -1.0
	if not available or not animation_set.gait_metadata.has("native_clips"):
		return
	if resolver.stage == resolver.Stage.READY:
		return
	# A cancelled windup has no result for this ID. A genuine miss still animates.
	if resolver.stage != resolver.Stage.WINDUP and int(resolver.last_result.get("attack_id", -1)) != resolver.attack_id:
		return
	var bite: Dictionary = animation_set.gait_metadata.clips.bite
	var elapsed: float = resolver._elapsed
	var impact: float = maxf(0.0, resolver.windup_seconds)
	var close := float(bite.markers_s.close)
	var recovery: float = maxf(0.0, resolver.active_seconds + resolver.recovery_seconds)
	if elapsed < impact:
		encounter_bite_time_s = close * (elapsed / impact)
	elif elapsed <= impact + recovery:
		var phase := clampf((elapsed - impact) / recovery, 0.0, 1.0) if recovery > 0 else 1.0
		encounter_bite_time_s = lerpf(close, float(bite.duration_s), phase)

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
	if _seen_generation != actor.spawn_generation:
		_seen_generation = actor.spawn_generation
		_death_time_s = 0.0
		_action_weight = 0.0
		visual_action_time_s = 0.0
		_base_name = ""
		_ground_name = ""
	context.intent(self, intent)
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
	var spec: Dictionary = animation_set.gait_metadata.clips
	var native := animation_set.gait_metadata.has("native_clips")
	var gait := "reverse" if signed_speed < 0 else "low_walk"
	var nominal_speed: float = actor.motor.avoidance.move_speed * actor.motor.avoidance.forward_speed_multiplier
	if native:
		nominal_speed = float(spec.burst.reference_speed_mps)
		moving = absf(signed_speed) >= actor.profile.motion_idle_speed_mps and snapshot.get("grounded", false)
	if signed_speed >= 0:
		gait = "burst" if speed >= nominal_speed else ("high_walk" if speed >= nominal_speed / 2 else "low_walk")
	var support = actor.get_node("GroundingSolver")
	support.advance_motion(speed, signed_speed, actor.motor.angular_velocity_radps, delta)
	if native:
		gait = support.active_clip
	playback_rate = support.cadence_hz * float(spec[gait].duration_s)
	var previous_phase := gait_phase
	gait_cycle_id = floori(support.phase_total)
	gait_phase = fposmod(support.phase_total, 1.0)
	var target_base: String = context.mode(self, spec, delta)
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
	elif not _adaptive_turn and absf(actor.motor.angular_velocity_radps) > settings.turn_idle_threshold_radps:
		target = "TurnL" if actor.motor.angular_velocity_radps > 0 else "TurnR"
	if native and target_base == "Ground":
		var omega := actor.motor.angular_velocity_radps
		if absf(omega) > settings.turn_idle_threshold_radps and moving and signed_speed > 0:
			var corner_speed: float = absf(omega) * actor.profile.body_radius_m * loader.model.scale.z
			if corner_speed >= signed_speed and spec.has("turn_walk_L") and spec.has("turn_walk_R"):
				target = "ArcL" if omega > 0 else "ArcR"
		var turn_alias := str({"TurnL": "turn_L", "TurnR": "turn_R", "ArcL": "turn_walk_L", "ArcR": "turn_walk_R"}.get(target, ""))
		if not turn_alias.is_empty():
			var angle := absf(float(spec[turn_alias].get("turn_radians_per_cycle", 0.0)))
			if angle > 0.0:
				turn_phase = fposmod(turn_phase + absf(omega) * delta / angle, 1.0)
	if context.crouch and target_base == "Ground" and (not native or (gait != "reverse" and target in ["Idle", "Move", "Starting", "Stop"])):
		target = "Low"
		var low: AnimationNodeStateMachinePlayback = tree.get("parameters/Base/Ground/Low/playback")
		var low_state: StringName = &"Move" if moving else &"Idle"
		if low.get_current_node() != low_state:
			low.start(low_state)
	if target != _ground_name:
		if native and _ground_name == "Starting" and target == "Move" and _ground_time_s >= float(spec.start.duration_s):
			# The new start clip ends at walk phase zero.
			support.phase_total = ceilf(support.phase_total)
			gait_phase = 0.0
		ground.travel(StringName(target))
		_ground_name = target
		_ground_time_s = 0.0
	_ground_time_s += delta
	clip = StringName(gait if target == "Move" else target)
	var blend := -1.0 if signed_speed < 0 else 0.0
	if signed_speed >= 0:
		blend = clampf(speed / nominal_speed, 0.0, 1.0) * 2
	if native:
		blend = support.blend_position
		# Phase and blend use the same stride each tick.
		_move_blend = blend
	_move_blend = move_toward(_move_blend, blend, delta / settings.gait_blend_s)
	tree.set("parameters/Base/Ground/Move/blend_position", _move_blend)
	var swim_reference: float = spec.swim_fast.reference_speed_mps
	var swim_speed := clampf(speed / swim_reference, 0.0, 1.0) if swim_reference > 0 else 0.0
	var swim_turn := clampf(actor.motor.angular_velocity_radps / _swim_turn_limit(actor), -1.0, 1.0)
	if _adaptive_turn:
		var omega := actor.motor.angular_velocity_radps
		var land_limit: float = actor.motor.avoidance.turn_speed
		var land_turn := _turn_amount(omega, land_limit) if target_base in ["Ground", "Wade"] else 0.0
		ground_turn_weight = move_toward(ground_turn_weight, land_turn, delta / settings.turn_blend_s)
		tree.set("parameters/GroundTurnPose/blend_position", -signf(ground_turn_weight))
		tree.set("parameters/GroundTurn/blend_amount", absf(ground_turn_weight))
		var turn_clip: Dictionary = spec.turn_L if ground_turn_weight >= 0.0 else spec.turn_R
		turn_phase = fposmod(turn_phase + absf(land_turn) * delta / float(turn_clip.duration_s), 1.0)
		swim_turn = _turn_amount(omega, _swim_turn_limit(actor)) if target_base == "SurfaceSwim" else 0.0
		if target_base == "SurfaceSwim":
			swim_phase = fposmod(swim_phase + maxf(swim_speed, absf(swim_turn)) * delta / float(spec.swim_slow.duration_s), 1.0)
	if native and target_base == "SurfaceSwim":
		var turn_speed_at_body := absf(actor.motor.angular_velocity_radps) * actor.profile.body_radius_m
		var stroke_rate := clampf(maxf(speed, turn_speed_at_body) / swim_reference, 0, 1) if swim_reference > 0 else 0.0
		swim_phase = fposmod(swim_phase + stroke_rate * delta / float(spec.swim_fast.duration_s), 1.0)
	swim_speed_weight = move_toward(swim_speed_weight, swim_speed, delta / settings.swim_blend_s)
	swim_turn_weight = move_toward(swim_turn_weight, swim_turn, delta / settings.swim_blend_s)
	tree.set("parameters/Base/SurfaceSwim/Speed/blend_position", swim_speed_weight)
	var mix := _swim_turn_mix()
	tree.set("parameters/Base/SurfaceSwim/Turn/blend_position", mix.x)
	tree.set("parameters/Base/SurfaceSwim/TurnWeight/blend_amount", mix.y)
	var duration := settings.hurt_blend_s if clock.alias in [&"hurt_L", &"hurt_R"] else settings.action_blend_s
	_action_weight = move_toward(_action_weight, 1.0 if clock.alias != &"" else 0.0, delta / duration)
	var alive := actor.state.life == &"Alive"
	tree.set("parameters/Action/blend_amount", _action_weight if alive else 0.0)
	if native and spec.has("bite"):
		var biting: bool = alive and clock.alias == &"" and encounter_bite_time_s >= 0.0
		var swimming_bite: bool = spec.has("swim_bite") and target_base == "SurfaceSwim"
		encounter_bite_weight = move_toward(encounter_bite_weight, 1.0 if biting else 0.0, delta / settings.action_blend_s) if alive and clock.alias == &"" else 0.0
		tree.set("parameters/EncounterLandBite/blend_amount", encounter_bite_weight if target_base == "Ground" else 0.0)
		tree.set("parameters/EncounterBite/blend_amount", encounter_bite_weight if target_base != "Ground" and not swimming_bite else 0.0)
		if spec.has("swim_bite"):
			tree.set("parameters/EncounterSwimBite/blend_amount", encounter_bite_weight if swimming_bite else 0.0)
		if biting:
			clip = &"swim_bite" if swimming_bite else &"bite"
	if light_hurt_time_s >= 0:
		light_hurt_time_s += delta
		if light_hurt_time_s >= float(spec.hurt_L.duration_s):
			light_hurt_time_s = -1.0
			hurt_over_action = false
	context.local_layers(self, alive)
	if clock.alias != &"":
		visual_action_time_s = clock.time_s
	for path: String in graph.seeks:
		var alias: String = graph.seeks[path]
		var meta: Dictionary = spec[alias]
		var time := fposmod(_ambient_time_s, float(meta.duration_s)) if meta.loop else minf(_ground_time_s, float(meta.duration_s))
		if path.begins_with("parameters/Base/Ground/Move/"):
			time = gait_phase * float(meta.duration_s)
		elif native and path.begins_with("parameters/Base/Ground/") and meta.has("turn_radians_per_cycle"):
			time = turn_phase * float(meta.duration_s)
		elif native and path.begins_with("parameters/Base/Wade/"):
			time = gait_phase * float(meta.duration_s)
		elif path.begins_with("parameters/GroundTurnPose/"):
			time = turn_phase * float(meta.duration_s)
		elif path.begins_with("parameters/Base/Ground/Low/"):
			time = gait_phase * float(meta.duration_s) if path.contains("/Move/") else 0.0
		elif path.begins_with("parameters/Base/Dive/") or path.begins_with("parameters/Base/BankTransition/"):
			time = fposmod(context.stage_time_s, float(meta.duration_s)) if meta.loop else minf(context.stage_time_s, float(meta.duration_s))
		if path.begins_with("parameters/Actions/"):
			time = visual_action_time_s
		elif path.begins_with("parameters/Encounter"):
			time = encounter_bite_time_s if encounter_bite_time_s >= 0.0 else float(meta.duration_s)
		elif path.begins_with("parameters/Base/SurfaceSwim/"):
			if (native or _adaptive_turn) and alias != "float_idle":
				time = swim_phase * float(meta.duration_s)
			elif not native and not _adaptive_turn:
				time = fposmod(_ambient_time_s / float(spec.swim_slow.duration_s), 1.0) * float(meta.duration_s)
		elif alias == "death":
			time = minf(_death_time_s, float(meta.duration_s))
		elif path.begins_with("parameters/HurtPose") or path.begins_with("parameters/HurtRightPose"):
			time = maxf(light_hurt_time_s, 0.0)
		tree.set(path, time)
	tree.advance(delta)
	parameters = {"actual_speed": speed, "signed_forward_speed": signed_speed, "turn_rate": actor.motor.angular_velocity_radps, "gait_phase": gait_phase, "previous_phase": previous_phase, "water_weight": 0.0 if simulated_water == &"Ground" else 1.0, "submerge": 0.0, "slope_pitch": 0.0, "slope_roll": 0.0, "look_yaw": context.look.x * settings.look_yaw_limit_rad, "look_pitch": context.look.y * settings.look_pitch_limit_rad, "action_kind": clock.alias, "action_time": clock.time_s, "hurt_direction": context.hurt_direction, "alive": alive}
	if physical_water != null:
		parameters.water_weight = physical_water.water_weight
		parameters.submerge = physical_water.snapshot.get("fraction", 0.0)
		parameters.ik_weight = physical_water.ik_weight
		clip = StringName(target_base) if target_base != "Ground" else clip
	return snapshot

func _swim_turn_limit(actor: AnimalActor) -> float:
	if _adaptive_turn and physical_water != null:
		return physical_water.settings.turn_speed_radps
	return actor.motor.avoidance.turn_speed

func _turn_amount(omega: float, limit: float) -> float:
	var threshold := settings.turn_idle_threshold_radps
	if limit <= threshold:
		return 0.0
	return signf(omega) * clampf(inverse_lerp(threshold, limit, absf(omega)), 0.0, 1.0)

func _swim_turn_mix() -> Vector2:
	var direction := signf(swim_turn_weight) if _adaptive_turn else swim_turn_weight
	return Vector2(-direction, absf(swim_turn_weight))

func clear() -> void:
	turn_phase = 0.0
	if _adaptive_turn:
		ground_turn_weight = 0.0
		swim_turn_weight = 0.0
	encounter_bite_time_s = -1.0
	encounter_bite_weight = 0.0
	swim_phase = 0.0
	clock.cancel()
	motion.cancel()
	cancel_bank()
	context.clear()
	light_hurt_time_s = -1.0
	hurt_over_action = false
	if is_instance_valid(_actor) and _actor.state.life == &"Alive":
		_death_time_s = 0.0
		_ground_name = ""
		_base_name = ""
