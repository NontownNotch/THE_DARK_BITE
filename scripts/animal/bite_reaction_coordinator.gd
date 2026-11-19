extends Node
## One short, attack-clock-driven response. No body/parent/collision changes.
signal reaction_started(event: Dictionary)
signal reaction_released(event: Dictionary)

var settings: AnimalInteractionProfile
var participants: Dictionary = {}
var pending: Dictionary = {}
var active: Dictionary = {}
var last_reason: StringName = &""
var _next_id := 0

func can_attack(source: AnimalActor, victim: AnimalActor) -> bool:
	match source.profile.species_id:
		&"caiman":
			return victim.profile.species_id in [&"jaguar", &"tegu"]
		&"jaguar":
			return victim.profile.species_id == &"caiman"
	return false

func confirm_contact(victim, hit: Dictionary) -> void:
	var source = participants.get(str(hit.attacker_id))
	if not is_instance_valid(source) or not can_attack(source.actor, victim.actor):
		return
	if source.actor.state.attack_id != int(hit.attack_id):
		return
	if not pending.is_empty() or not active.is_empty():
		return
	var clock := _clock(source)
	if clock.is_empty() or clock.attack_id != hit.attack_id:
		return
	var marker: Dictionary = clock.spec.markers_s
	var closure := float(marker.get("land", marker.get("active_end", marker.get("close", clock.time_s))))
	var begin := maxf(clock.time_s, closure)
	var end := minf(begin + settings.bite_reaction_seconds, float(clock.spec.duration_s))
	var grip: Dictionary = victim.closest_grip(source.mouth_position())
	if settings.bite_reaction_seconds <= 0.0 or grip.is_empty():
		return
	pending = {"source": source, "victim": victim, "attacker": source.actor.identity(),
		"target": victim.actor.identity(), "alias": clock.alias, "contact": clock.time_s,
		"begin": begin, "end": end, "grip": grip,
		"surface": clock.surface}

func _clock(participant) -> Dictionary:
	var resolver = participant.encounter_resolver
	if resolver != null:
		var time: float = participant.driver.encounter_bite_time_s
		if time < 0.0:
			return {}
		var surface: bool = participant.actor.state.locomotion == &"SurfaceSwim"
		var alias := &"swim_bite" if surface else &"bite"
		return {"alias": alias, "time_s": time, "attack_id": resolver.attack_id, "surface": surface,
			"spec": participant.driver.animation_set.gait_metadata.clips[String(alias)]}
	var clock = participant.driver.clock
	if clock.alias == &"":
		return {}
	return {"alias": clock.alias, "time_s": clock.time_s, "attack_id": clock.identity.get("attack_id"),
		"spec": clock.spec, "surface": clock.alias == participant.actor.profile.attack_profile.water_action_id}

func locked(participant: Node) -> bool:
	return active.get("victim") == participant

func advance(tick: int, delta: float) -> void:
	if not active.is_empty() and not _valid(active):
		_release(&"interrupted")
	if not pending.is_empty():
		if not _valid(pending):
			_clear_pending()
		elif _clock(pending.source).time_s >= pending.begin:
			if _clock(pending.source).time_s < pending.end:
				_begin(tick)
				pending.clear()
			elif pending.contact >= pending.end and not pending.has("terminal_preview"):
				# A hit on the last sample can nudge the model for this tick.
				# The original attack still ends now, without starting a hold.
				pending.terminal_preview = true
				_place_visual(pending, smoothstep(0.0, settings.bite_reaction_seconds, delta), 0.0, 0.0)
			else:
				_clear_pending()
		else:
			var time: float = _clock(pending.source).time_s
			if not _place_visual(pending, _visual_weight(pending, time, delta), 0.0, 0.0):
				pending.victim.show_reaction(Vector3.ZERO, 0.0, 0.0, 0.0)
	if active.is_empty():
		return
	var time: float = _clock(active.source).time_s
	if time >= float(active.end):
		_release(&"action_release")
		return
	var phase := inverse_lerp(float(active.begin), float(active.end), time)
	if not _place_visual(active, _visual_weight(active, time, delta), phase, sin(PI * phase)):
		_release(&"obstructed")

func _visual_weight(pair: Dictionary, time: float, delta: float) -> float:
	var fade_s := (float(pair.end) - float(pair.begin)) / 2.0
	var approach_s := maxf(fade_s, float(pair.begin) - float(pair.contact))
	var approach := smoothstep(0.0, approach_s, time - float(pair.contact) + delta)
	return approach * smoothstep(0.0, fade_s, float(pair.end) - time)

func _place_visual(pair: Dictionary, weight: float, phase: float, envelope: float) -> bool:
	var source = pair.source
	var victim = pair.victim
	var offset: Vector3 = source.mouth_position() - victim.grip_position(pair.grip)
	if victim.actor.state.locomotion in [&"Ground", &"Wade"]:
		offset.y = maxf(0.0, offset.y)
	offset = offset.limit_length(settings.bite_visual_reach_m) * weight
	if not offset.is_zero_approx() and not victim.actor.motor.bite_offset_is_clear(victim.actor, source.actor, offset):
		return false
	victim.show_reaction(offset, phase, envelope, settings.bite_limp_angle_rad)
	return true

func cancel_actor(participant: Node) -> void:
	if pending.get("source") == participant or pending.get("victim") == participant:
		_clear_pending()
	if active.get("source") == participant or active.get("victim") == participant:
		_release(&"interrupted")

func _valid(pair: Dictionary) -> bool:
	for side in [&"source", &"victim"]:
		var part = pair[side]
		var stamp: Dictionary = pair.attacker if side == &"source" else pair.target
		if not is_instance_valid(part) or not is_instance_valid(part.actor) or not part.is_inside_tree():
			return false
		if part.actor.is_queued_for_deletion() or not part.actor.accepts_identity(stamp) or part.actor.state.life != &"Alive":
			return false
		var probe: AnimalWaterProbe = part.actor.get_node("WaterProbe")
		if probe.mode == &"BankTransition":
			return false
		# Water leaps can be temporarily above the surface. Use volume coverage
		# for their source and physical locomotion for the victim.
		var surface := probe.mode == &"SurfaceSwim"
		if side == &"source" and pair.surface and part.actor.motor.action_airborne:
			for sample in probe.samples:
				surface = surface or not sample.water.is_empty()
		if surface != pair.surface:
			return false
		if side == &"victim" and probe.mode == &"Airborne":
			return false
	var clock := _clock(pair.source)
	return not clock.is_empty() and clock.alias == pair.alias and clock.attack_id == pair.attacker.attack_id

func _begin(tick: int) -> void:
	var source = pending.source
	var victim = pending.victim
	active = pending.duplicate()
	_next_id += 1
	active.merge({"interaction_id": _next_id, "tick": tick})
	victim.driver.cancel_motion(&"bitten")
	victim.clear_attack()
	source.actor.state.interaction_id = _next_id
	source.actor.state.interaction_peer = victim.actor
	victim.actor.state.interaction_id = _next_id
	victim.actor.state.interaction_peer = source.actor
	reaction_started.emit(_event(active, &"contact"))

func _clear_pending() -> void:
	var victim = pending.victim
	pending.clear()
	if is_instance_valid(victim) and is_instance_valid(victim.visual) and is_instance_valid(victim.limp):
		victim.show_reaction(Vector3.ZERO, 0.0, 0.0, 0.0)

func _release(reason: StringName) -> void:
	var previous := active
	active = {}
	last_reason = reason
	for side in [&"source", &"victim"]:
		var part = previous[side]
		if is_instance_valid(part) and is_instance_valid(part.actor):
			part.actor.state.interaction_peer = null
	if is_instance_valid(previous.victim) and is_instance_valid(previous.victim.visual) and is_instance_valid(previous.victim.limp):
		previous.victim.show_reaction(Vector3.ZERO, 0.0, 0.0, 0.0)
	reaction_released.emit(_event(previous, reason))

func _event(pair: Dictionary, reason: StringName) -> Dictionary:
	return {"attacker": pair.attacker.duplicate(), "target": pair.target.duplicate(),
		"interaction_id": pair.interaction_id, "tick": pair.tick, "reason": reason}
