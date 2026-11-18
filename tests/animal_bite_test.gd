extends SceneTree
const Adapter = preload("res://scripts/animal/bite_adapter.gd")
const Receiver = preload("res://scripts/animal/bite_target.gd")
const Events = preload("res://scripts/animal/bite_event_bridge.gd")
var checks := 0
var failures := 0
var fixture: Node3D
var actor: Attacker
var port
var bridge
var target
var areas: Array = []

class Attacker extends Node3D:
	var spawn_generation := 1
	var state = preload("res://scripts/animal/animal_state.gd").new()
	func identity() -> Dictionary:
		return {"actor_id": "mother", "spawn_generation": spawn_generation, "attack_id": 0}
	func accepts_identity(value: Dictionary) -> bool:
		return value.get("actor_id") == "mother" and value.get("spawn_generation") == spawn_generation

func _initialize() -> void:
	call_deferred("run")

func setup_case() -> void:
	if is_instance_valid(fixture):
		fixture.free()
	fixture = Node3D.new()
	root.add_child(fixture)
	actor = Attacker.new()
	fixture.add_child(actor)
	actor.add_child(actor.state)
	port = Adapter.new()
	actor.add_child(port)
	port.settings = port.settings.duplicate(true)
	port.configure(actor)
	bridge = Events.new()
	bridge.bind_identity(actor.identity())
	port.resolver.attack_resolved.connect(func(result): bridge.consume(result, port.identity))
	target = Receiver.new()
	fixture.add_child(target)
	target.position = port.settings.mouth_offset_m
	areas = [add_area(target, Vector3.ZERO), add_area(target, Vector3.ZERO)]
	port.register_target(target, areas, "target_a", target.spawn_generation)
	await physics_frame
	await physics_frame

func add_area(owner_node: Node3D, offset: Vector3) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = port.settings.hurtbox_mask
	area.collision_mask = 0
	owner_node.add_child(area)
	area.position = offset
	var collision := CollisionShape3D.new()
	collision.shape = SphereShape3D.new()
	collision.shape.radius = port.settings.target_radius_m
	area.add_child(collision)
	return area

func fire(delta := -1.0, grade := "weak") -> void:
	var payload := actor.identity()
	payload.grade = grade
	check(port.request(payload), "request accepted")
	port.sample(actor, port.resolver.windup_seconds if delta < 0 else delta)

func check(value: bool, caption: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ", caption)
	else:
		print("PASS ", caption)

func run() -> void:
	await setup_case()
	fire()
	check(target.accepted_hits == 1, "initial overlap and multiple hurtboxes settle once")
	check(bridge.results == 1 and bridge.noise == 1 and bridge.major_feedback == 1, "one result noise major feedback")
	var hit: Dictionary = target.last_hit.duplicate()
	check(hit.has_all(["attack_id", "attacker_id", "world_position", "hit_position", "strength", "grade"]), "legacy fields preserved")
	port.resolver._resolve(actor, [])
	check(target.accepted_hits == 1 and bridge.results == 1, "duplicate resolver ID rejected")
	check(not target.receive_attack(hit), "legacy receiver replay rejected")
	check(not bridge.consume(port.resolver.last_result, port.identity), "result replay rejected")
	port.clear()
	check(port.resolver.attack_id == hit.attack_id, "reset does not rewind resolver ID")
	fire(-1, "strong")
	check(target.last_hit.attack_id > hit.attack_id and target.last_hit.grade == "normal" and target.last_hit.strength == hit.strength, "legacy strong input maps to same uniform attack after reset")
	await setup_case()
	target.position.z -= port.resolver.attack_radius * 2
	await physics_frame
	fire()
	port.sample(actor, port.resolver._duration())
	check(target.accepted_hits == 0 and bridge.major_feedback == 0 and bridge.feedback == 1, "far miss emits one minor feedback")
	await setup_case()
	port.settings.mouth_offset_m.z *= -1
	target.position = port.settings.mouth_offset_m
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "backwards mouth contact rejected by arc")
	await setup_case()
	var wall := StaticBody3D.new()
	wall.collision_layer = port.resolver.obstacle_mask
	fixture.add_child(wall)
	wall.position = target.position / 2
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3.ONE * port.settings.mouth_radius_m
	wall.add_child(collision)
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "World wall always checked")
	await setup_case()
	target.position.x = 2
	await physics_frame
	check(port.request(actor.identity()), "sweep start")
	actor.position.x = 4
	port.sample(actor, port.resolver.windup_seconds)
	check(target.accepted_hits == 1, "fast translation casts through target")
	await setup_case()
	target.position.x = 2
	await physics_frame
	check(port.request(actor.identity()), "low fps start")
	actor.position.x = 4
	port.sample(actor, port.resolver._duration() * 2)
	check(target.accepted_hits == 1, "low fps sweeps full action instead of old impact point")
	await setup_case()
	check(port.request(actor.identity()), "cross entire window start")
	port.sample(actor, port.resolver._duration() * 2)
	check(target.accepted_hits == 1 and bridge.results == 1, "low fps crossing entire window still one impact")
	await setup_case()
	check(port.request(actor.identity()), "grade freeze start")
	port.resolver.strong_strength = 0
	port.sample(actor, port.resolver.windup_seconds)
	check(target.last_hit.strength == 1.0 and target.last_hit.grade == "normal", "uniform strength frozen on trigger frame")
	await setup_case()
	target.spawn_generation += 1
	fire()
	check(target.accepted_hits == 0, "stale target generation rejected")
	await setup_case()
	check(port.request(actor.identity()), "stale actor start")
	var old_stamp: Dictionary = port.identity.duplicate()
	actor.spawn_generation += 1
	bridge.bind_identity(actor.identity())
	port.sample(actor, port.resolver.windup_seconds)
	check(target.accepted_hits == 0 and bridge.results == 0, "reset cancels pending old impact")
	check(not bridge.consume({"attack_id": 99, "hits": 1}, old_stamp), "reset old callback rejected")
	await setup_case()
	target.queue_free()
	fire()
	port.sample(actor, port.resolver._duration())
	check(bridge.results == 1 and bridge.major_feedback == 0, "queued destruction rejected safely")
	await setup_case()
	var candidates: Array = port.sweep.collect(actor, actor.global_transform, actor.global_transform)
	target.free()
	port.resolver.contact_candidates = func(): return candidates
	port.resolver.request_attack()
	port.resolver.advance(port.resolver.windup_seconds, actor, [])
	port.resolver.advance(port.resolver._duration(), actor, [])
	check(port.resolver.last_result.hits == 0, "target destroyed between collect and commit rejected")
	await setup_case()
	var second = Receiver.new()
	second.actor_id = "target_b"
	fixture.add_child(second)
	second.position = target.position
	port.register_target(second, [add_area(second, Vector3.ZERO)], second.actor_id, second.spawn_generation)
	port.sweep.bindings.reverse()
	await physics_frame
	fire()
	check(target.accepted_hits == 1 and second.accepted_hits == 0, "tie uses stable actor ID independent of registration order")
	await setup_case()
	target.position = Basis(Vector3.UP, PI / 4) * port.settings.mouth_offset_m
	await physics_frame
	check(port.request(actor.identity()), "rotation sweep start")
	actor.rotation.y = PI / 2
	port.sample(actor, port.resolver.windup_seconds)
	check(target.accepted_hits == 1, "rotation interpolation follows mouth arc")
	await setup_case()
	add_area(actor, port.settings.mouth_offset_m)
	target.position.x = 5
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "all attacker child RIDs excluded")
	await setup_case()
	var unrelated := Node3D.new()
	fixture.add_child(unrelated)
	unrelated.position = target.position
	add_area(unrelated, Vector3.ZERO)
	target.position.x = 5
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "unregistered Area cannot impersonate mapped target")
	await setup_case()
	fire()
	var second_port = Adapter.new()
	actor.add_child(second_port)
	second_port.configure(actor)
	second_port.register_target(target, areas, "target_a", target.spawn_generation)
	check(second_port.request(actor.identity()), "second bridge request")
	second_port.sample(actor, second_port.resolver.windup_seconds)
	check(target.accepted_hits == 2, "legacy IDs monotonic across actor bridges")
	var pending_id: int = port.resolver.attack_id
	check(not port.request(actor.identity()) and port.resolver.attack_id == pending_id, "busy request cannot rewrite in-flight ID after another bridge attacks")
	await setup_case()
	fire(0.01)
	check(target.accepted_hits == 1, "charge start is inside full-action window")
	await setup_case()
	target.position = Vector3(0, 0, -5)
	await physics_frame
	check(port.request(actor.identity()), "late window start")
	port.sample(actor, 0.6)
	check(bridge.results == 0, "early empty samples do not publish miss")
	target.position = Vector3(0, 0, -1.5)
	await physics_frame
	port.sample(actor, 0.3)
	check(target.accepted_hits == 1 and bridge.major_feedback == 1, "late recovery target can still hit")
	port.sample(actor, 0.5)
	check(bridge.results == 1 and target.accepted_hits == 1, "full window never repeats hit or feedback")
	await setup_case()
	target.position = Vector3(0, 0, -5)
	await physics_frame
	check(port.request(actor.identity()), "end-only miss start")
	port.sample(actor, port.resolver.contact_window_seconds - 0.01)
	check(bridge.results == 0, "miss withheld until full action end")
	port.sample(actor, 0.02)
	check(bridge.results == 1 and bridge.feedback == 1 and bridge.major_feedback == 0, "end publishes exactly one miss")
	target.position = port.settings.mouth_offset_m
	await physics_frame
	port.sample(actor, 0.1)
	check(target.accepted_hits == 0 and bridge.results == 1, "no late damage after action window")
	await setup_case()
	target.position = Basis(Vector3.UP, deg_to_rad(-40)) * Vector3(0, 0, -1.7)
	await physics_frame
	fire(0.01)
	check(target.accepted_hits == 1, "40 degree assist hits without strict mouth overlap")
	await setup_case()
	target.position = Basis(Vector3.UP, deg_to_rad(-40)) * Vector3(0, 0, -1.7)
	var side_wall := StaticBody3D.new()
	side_wall.collision_layer = port.resolver.obstacle_mask
	fixture.add_child(side_wall)
	side_wall.position = target.position / 2
	var side_shape := CollisionShape3D.new()
	side_shape.shape = BoxShape3D.new()
	side_shape.shape.size = Vector3.ONE * port.settings.mouth_radius_m
	side_wall.add_child(side_shape)
	await physics_frame
	fire(0.01)
	check(target.accepted_hits == 0, "forgiving sector still checks wall along actual target direction")
	await setup_case()
	target.position = Basis(Vector3.UP, deg_to_rad(-75)) * Vector3(0, 0, -1.7)
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "outside assist half-angle is rejected")
	await setup_case()
	target.position = Vector3(0, 0, 1.5)
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "rear target rejected")
	await setup_case()
	target.position = port.settings.mouth_offset_m + Vector3(0, 0, port.settings.mouth_rear_tolerance_m / 2)
	await physics_frame
	fire()
	check(target.accepted_hits == 1, "small mouth-rear tolerance still permitted")
	await setup_case()
	target.position = port.settings.mouth_offset_m + Vector3(0, 0, port.settings.mouth_rear_tolerance_m + 0.15)
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "rear cap rejects sphere overlap and sector assistance behind sampled mouth")
	await setup_case()
	port.settings.assist_range_m = 0
	target.position.x = 0.5
	await physics_frame
	fire()
	check(target.accepted_hits == 1, "expanded mouth radius forgives lateral gap")
	await setup_case()
	target.position.y = 2
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "vertical tolerance remains bounded")
	await setup_case()
	for area in areas:
		area.collision_layer = 0
	await physics_frame
	fire()
	check(target.accepted_hits == 0, "assist respects hurtbox layer enablement")
	# Exercise the actual P06 skeletal scene through P08's input/pipeline.
	fixture.free()
	var lab = load("res://scenes/tests/animal_bite_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	await physics_frame
	await physics_frame
	var driver = lab.driver()
	var origin: Vector3 = lab.actors[0].global_position
	lab._bite = true
	lab._physics_process(1.0 / 60)
	check(driver.clock.alias == &"charge_lunge" and lab.ports[0].resolver.attack_id > 0, "keyboard starts updated P06 land attack")
	check(driver.clock.identity.attack_id == lab.ports[0].resolver.attack_id and lab.actors[0].state.attack_id == lab.ports[0].resolver.attack_id, "animation and authority share mapped attack ID")
	check(driver.motion.active and driver.motion.identity.attack_id == lab.actors[0].state.attack_id, "P06 motor trajectory starts with the mapped attack identity")
	check(lab.target.accepted_hits == 1, "full action includes trigger tick with one legal hit")
	for index in range(20):
		lab._physics_process(1.0 / 60)
	check(is_equal_approx(driver.clock.time_s, lab.ports[0].resolver._elapsed), "one shared physical delta keeps visual and impact clocks aligned")
	check(lab.events[0].results == 1 and lab.events[0].major_feedback == 1 and lab.target.accepted_hits == 1, "real scene one contact result and major feedback")
	for index in range(48):
		lab._physics_process(1.0 / 60)
	check(is_equal_approx(origin.z - lab.actors[0].global_position.z, -lab.actors[0].profile.attack_profile.trajectory_meters[-1].z), "land attack executes full P06 motor trajectory")
	lab.actors[0].reset_actor()
	check(lab.ports[0].identity.is_empty() and driver.clock.alias == &"", "real actor reset clears action and pending query")
	driver.simulated_water = &"SurfaceSwim"
	lab._bite = true
	lab._physics_process(1.0 / 60)
	check(driver.clock.alias == &"surface_charge_lunge" and driver.motion.water, "surface uses updated P06 leap attack")
	var profile: AnimalAttackProfile = lab.actors[0].profile.attack_profile
	check(is_equal_approx(lab.ports[0].resolver.windup_seconds, profile.phases_seconds[0]) and is_equal_approx(lab.ports[0].resolver._duration(), profile.duration_seconds()), "resolver phases derive from P06 single resource")
	lab.actors[0].release_control()
	check(not driver.motion.active and driver.clock.alias == &"" and lab.ports[0].identity.is_empty(), "release cancels P06 movement and contact together")
	lab.actors[0].reset_actor()
	var water_origin: Vector3 = lab.actors[0].global_position
	var hits_before_leap: int = lab.target.accepted_hits
	var arc_test_height: float = lab.ports[0].settings.mouth_radius_m + lab.ports[0].settings.target_radius_m + profile.water_trajectory_meters[1].y / 2
	lab.target.position = water_origin + Vector3(0, arc_test_height, -2)
	await physics_frame
	lab._bite = true
	lab._physics_process(profile.duration_seconds())
	var peak := water_origin.y
	for pose in lab.actors[0].motor.action_path:
		peak = maxf(peak, pose.origin.y)
	check(peak > water_origin.y and lab.actors[0].motor.action_path.size() > 2, "low fps Motor exposes executed water arc knots")
	check(lab.target.accepted_hits == hits_before_leap + 1, "low fps whole leap hits a target along the arc beyond endpoint coverage")
	var chord: Array = lab.ports[0].sweep.collect(lab.actors[0], Transform3D(Basis.IDENTITY, water_origin), lab.actors[0].global_transform)
	check(chord.is_empty(), "arc-only target is outside the straight endpoint sweep")
	lab.free()
	print("P08 checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
