class_name AnimalWaterProbe
extends Node
signal water_edge(event: Dictionary)
var available := true
var settings: AnimalWaterSettings
var sample_center_m := Vector3.ZERO
var commit_during_actor_tick := true
var swim_only := false
var snapshot: Dictionary = {}
var samples: Array[Dictionary] = []
var mode: StringName = &"Ground"
var candidate: StringName = &"Ground"
var timer_s: float = 0.0
var water_weight: float = 0.0
var ik_weight: float = 1.0
var edge_id: int = 0 # Monotonic through resets.
var _wet := false

func measure(actor: AnimalActor) -> Dictionary:
	samples.clear()
	var total := 0.0
	var wet := 0
	var supported := 0
	var height := 0.0
	var shallow_points := 0
	var p := actor.profile
	var torso: CollisionShape3D = actor.get_node("BodyCollision")
	var torso_size: Vector3 = (torso.shape as BoxShape3D).size
	for fraction in [-1.0 / 3, 0.0, 1.0 / 3]:
		var point := actor.global_transform * (sample_center_m + Vector3(0, 0, p.body_size_m.z * fraction))
		var water: Dictionary = {}
		for volume in get_tree().get_nodes_in_group(&"animal_water_volumes"):
			var found: Dictionary = volume.surface_at(point) if swim_only else volume.sample_at(point, [actor.get_rid()])
			if not found.is_empty() and (water.is_empty() or found.height_m > water.height_m):
				water = found
		var foot := point - Vector3.UP * p.body_size_m.y / 2
		var support := false
		if not swim_only:
			# Ground support follows the fitted torso, including its offset from the root.
			var support_point := torso.global_transform * Vector3(0, 0, torso_size.z * fraction)
			var support_foot := support_point - Vector3.UP * torso_size.y / 2
			var ray := PhysicsRayQueryParameters3D.create(support_point, support_foot - Vector3.UP * p.floor_snap_m, actor.motor.world_mask(actor), [actor.get_rid()])
			var hit := actor.get_world_3d().direct_space_state.intersect_ray(ray)
			# Contact below the usable floating waterline is deep bed, not Wade.
			var support_height := support_foot.y
			if not water.is_empty():
				support_height = maxf(support_height, float(water.height_m) - p.body_size_m.y * settings.float_fraction)
				if water.bottom_known and float(water.bottom_m) >= support_height - p.floor_snap_m:
					shallow_points += 1
			support = not hit.is_empty() and hit.normal.dot(Vector3.UP) >= cos(p.max_slope_rad) and hit.position.y >= support_height - p.floor_snap_m
			supported += int(support)
		var immersion := 0.0
		if not water.is_empty():
			immersion = clampf((water.height_m - foot.y) / p.body_size_m.y, 0, 1)
			if immersion > 0:
				wet += 1
				height += float(water.height_m)
			total += immersion
		samples.append({"point": point, "water": water, "support": support, "immersion": immersion})
	# A tail resting on a ledge is not chest/pelvis support. Compound torso
	# contacts cover slopes whose front edge lifts the horizontal body.
	var torso_floor := false
	if not swim_only and actor.is_on_floor() and (wet == 0 or shallow_points >= 2):
		for index in range(actor.get_slide_collision_count()):
			var contact := actor.get_slide_collision(index)
			var owner: Object = contact.get_local_shape()
			var collider := contact.get_collider() as CollisionObject3D
			var ground := (collider != null and collider.collision_layer & actor.motor.world_mask(actor)
				and contact.get_normal().dot(Vector3.UP) >= cos(p.max_slope_rad))
			if owner == actor.get_node("BodyCollision") and ground:
				torso_floor = true
	return {"wet": wet > 0, "fraction": total / samples.size(), "supported": supported >= 2 or torso_floor,
		"surface_m": height / wet if wet > 0 else null, "points": samples.duplicate(true)}

func prepare(actor: AnimalActor, dt: float) -> void:
	snapshot = measure(actor)
	if swim_only:
		_update_swim_mode()
		return
	var desired: StringName = &"Ground" if snapshot.supported else &"Airborne"
	if snapshot.wet:
		desired = &"Wade" if snapshot.supported else &"Airborne"
		if mode in [&"SurfaceSwim", &"BankTransition"]:
			desired = &"Wade" if snapshot.supported and snapshot.fraction < settings.exit_fraction else &"SurfaceSwim"
		elif snapshot.fraction > settings.enter_fraction and not snapshot.supported:
			desired = &"SurfaceSwim"
	if not "swim" in actor.profile.capabilities and desired == &"SurfaceSwim":
		desired = &"Airborne"
	if desired != candidate:
		candidate = desired
		timer_s = 0
	timer_s += dt
	var delay := settings.enter_s if desired == &"SurfaceSwim" else settings.exit_s
	if mode != &"BankTransition" and timer_s >= delay:
		mode = desired
	# Losing all water and support is an immediate safety edge, not Wade.
	if mode != &"BankTransition" and not snapshot.supported and (not snapshot.wet or mode in [&"Ground", &"Wade"]):
		mode = &"Airborne"

func sample(actor: AnimalActor, dt: float) -> Dictionary:
	# Refresh final pose diagnostics; never advance timers twice in a tick.
	snapshot = measure(actor)
	if swim_only:
		_update_swim_mode()
	elif mode != &"BankTransition":
		if not snapshot.wet and not snapshot.supported:
			mode = &"Airborne"
		elif mode != &"SurfaceSwim" and snapshot.supported:
			var supported_mode: StringName = &"Wade" if snapshot.wet else &"Ground"
			if mode != supported_mode:
				transition_to(supported_mode)
	actor.state.locomotion = mode
	var target_weight := 1.0 if mode in [&"SurfaceSwim", &"BankTransition"] and snapshot.wet else 0.0
	if mode == &"BankTransition" and snapshot.wet:
		var bank = actor.motor.bank
		if bank.start_distance_m > 0:
			target_weight = clampf(actor.global_position.distance_to(bank.target) / bank.start_distance_m, 0.0, 1.0)
	water_weight = move_toward(water_weight, target_weight, dt / settings.blend_s)
	ik_weight = 1.0 - water_weight
	snapshot.reason = "%s -> %s %.3fs support=%s" % [mode, candidate, timer_s, snapshot.supported]
	snapshot.water_weight = water_weight
	snapshot.ik_weight = ik_weight
	return snapshot

func _update_swim_mode() -> void:
	var next := &"SurfaceSwim" if snapshot.wet else &"Airborne"
	if mode != next:
		transition_to(next)

func commit_edge(actor: AnimalActor, after_main_resolution := false) -> void:
	if not commit_during_actor_tick and not after_main_resolution:
		return
	if snapshot.wet != _wet:
		_wet = snapshot.wet
		edge_id += 1
		var event := actor.identity()
		event.merge({"water_event_id": edge_id, "kind": &"water_enter" if _wet else &"water_exit", "tick": actor.last_tick})
		water_edge.emit(event)

func transition_to(value: StringName) -> void:
	mode = value
	candidate = value
	timer_s = 0

func clear() -> void:
	mode = &"Airborne" if swim_only else &"Ground"
	candidate = mode
	timer_s = 0
	water_weight = 0
	ik_weight = 1
	_wet = false
	snapshot.clear()
	samples.clear()
