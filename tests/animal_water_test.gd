extends SceneTree
const Lab = preload("res://scenes/tests/animal_water_lab.tscn")
const Adapter = preload("res://scripts/animal/intent_adapter.gd")
var lab: Node3D
var actor: AnimalActor
var checks := 0
var failures := 0
var tick := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func step(count: int, forward := 0.0) -> void:
	for index in range(count):
		await physics_frame
		tick += 1
		actor.adapter.submit(Adapter.from_legacy({"forward": forward}))
		actor.advance(1.0 / 60, tick)

func place(point: Vector3) -> void:
	actor.spawn_pose = Transform3D(Basis.IDENTITY, point)
	actor.reset_actor()

func run() -> void:
	lab = Lab.instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	for other: AnimalActor in lab.actors:
		other.motor.reset_pose(other, Transform3D(Basis.IDENTITY, Vector3(100 + other.get_index() * 10, 2, 0)))
	var water: AnimalWaterVolume = lab.volume
	await physics_frame
	check(water.sample_at(Vector3(0, 0, 9)).bottom_known, "actual collision bed sampled")
	check(water.sample_at(Vector3(100, 0, 9)).is_empty(), "outside volume is not water")
	var mask := water.bottom_mask
	water.bottom_mask = 0
	var unknown := water.sample_at(Vector3(0, 0, 9))
	check(not unknown.bottom_known and unknown.depth_m == null and unknown.bottom_m == null, "unknown bottom/depth stays unknown")
	water.bottom_mask = mask
	# Exercise the actual default spawn and gateway with one key-down event.
	actor = lab.actors[0]
	actor.reset_actor()
	var press := InputEventKey.new()
	press.physical_keycode = KEY_W
	press.pressed = true
	lab.gateway._unhandled_key_input(press)
	var saw_bank := false
	var shore_min_mps := INF
	for index in range(480):
		await physics_frame
		tick += 1
		actor.adapter.submit(lab.gateway.read_intent())
		actor.advance(1.0 / 60, tick)
		saw_bank = saw_bank or actor.motor.bank.active
		if actor.motor.bank.active or actor.motor.bank.reason == "bank_complete" and actor.position.z > -5:
			shore_min_mps = minf(shore_min_mps, -actor.motor.actual_velocity_mps.z)
		if actor.position.z < -9:
			break
	check(saw_bank and actor.position.z < -9 and actor.state.locomotion == &"Ground" and actor.motor.actual_velocity_mps.z < -lab.water_settings.bank_speed_mps, "one held W crosses default bank and restores ground speed")
	print("HELD_W_SHORE_MIN_MPS=", shore_min_mps)
	check(saw_bank and shore_min_mps >= lab.water_settings.speed_mps * 0.8, "held W maintains forward speed across waterline and settling")
	var total_length := 0.0
	for name in ["BodyCollision", "HeadCollision", "TailCollision"]:
		var shape: CollisionShape3D = actor.get_node(name)
		total_length += shape.shape.size.z
	check(absf(total_length - 2.84) < 0.10 and absf(actor.get_node("BodyCollision").shape.size.x - 0.74) < 0.05, "actual collision boxes fit measured caiman reference bounds")
	lab.gateway.release_input()
	for species in range(3):
		actor = lab.actors[species * 2]
		actor.adapter.set_control_owner(&"Player")
		place(Vector3(0, 0.3, 9))
		var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
		await step(7)
		check(probe.mode != &"SurfaceSwim", "enter hysteresis %s" % species)
		await step(173)
		var target: float = water.position.y + actor.profile.body_size_m.y * (0.5 - lab.water_settings.float_fraction)
		check(actor.state.locomotion == &"SurfaceSwim", "deep water state %s" % species)
		check(absf(actor.position.y - target) < 0.03, "damped float equilibrium %s" % species)
		check(not actor.motor.grounded(actor), "swim no ground %s" % species)
		check(actor.get_node("AnimationDriver").clip == &"SurfaceSwim", "swim no walk clip %s" % species)
		if species == 0:
			var driver = actor.get_node("AnimationDriver")
			check(driver.available and driver.base.get_current_node() == &"SurfaceSwim", "P06 tree follows live water")
			check(is_equal_approx(driver.parameters.submerge, probe.snapshot.fraction) and actor.get_node("GroundingSolver").contact.is_empty(), "skeletal swim consumes submerge and releases feet")
		check(probe.ik_weight < 0.01 and probe.water_weight > 0.99, "IK/animation weights %s" % species)
		check(probe.samples.size() == 3, "three body samples %s" % species)
		var edge := probe.edge_id
		await step(12)
		check(probe.edge_id == edge, "stationary water edge once %s" % species)
		actor.velocity.x = 1
		await step(30)
		check(absf(actor.velocity.x) < 0.2, "independent lateral damping %s" % species)
		water.enabled = false
		await step(36)
		check(probe.mode not in [&"SurfaceSwim", &"BankTransition"] and probe.water_weight == 0, "water removal clears state %s" % species)
		check(probe.edge_id == edge + 1, "water exit edge once %s" % species)
		actor.reset_actor()
		check(probe.snapshot.is_empty() and probe.water_weight == 0 and not actor.motor.bank.active, "reset clears water/bank %s" % species)
		check(probe.edge_id >= edge + 1, "reset retains monotonic ID %s" % species)
		water.enabled = true
		place(Vector3(100 + species * 10, 2, 0))
	actor = lab.actors[0]
	place(Vector3(12, 0.5, 9))
	await step(60)
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	check(probe.mode == &"Wade" and probe.snapshot.supported, "shallow supported wading")
	# Repeated water boundary traversal via explicit resets tests edge state, not gameplay teleport.
	for repeat in range(2):
		place(Vector3(0, 0.3, 9))
		await step(30)
		check(probe.mode == &"SurfaceSwim", "repeat shallow to deep %s" % repeat)
		place(Vector3(12, 0.5, 9))
		await step(30)
		check(probe.mode == &"Wade", "repeat deep to shallow %s" % repeat)
	place(Vector3(-12, 0.3, 6))
	await step(30)
	await step(120, 1)
	var head: CollisionShape3D = actor.get_node("HeadCollision")
	var wall_front: float = lab.layout.fixture_positions_m[3].z + lab.layout.fixture_sizes_m[3].z / 2
	check(head.global_position.z - head.shape.size.z / 2 >= wall_front - actor.safe_margin * 2, "whole body wall collision prevents penetration")
	check(not actor.motor.bank.active and probe.mode == &"SurfaceSwim", "failed bank recovers float")
	place(Vector3(12, 0.3, 6))
	await step(30)
	var roof_bank_ticks := 0
	for index in range(120):
		await step(1, 1)
		roof_bank_ticks += int(actor.motor.bank.active)
	var roof_front: float = lab.layout.fixture_positions_m[4].z + lab.layout.fixture_sizes_m[4].z / 2
	check(head.global_position.z - head.shape.size.z / 2 >= roof_front - actor.safe_margin * 2, "low ceiling blocks head/body")
	check(roof_bank_ticks == 0, "low ceiling rejects bank throughout held input")
	# Clear central route, entire physical ascent then descent; count state edges.
	place(Vector3(0, 0.3, 9))
	await step(30)
	var seen_bank := false
	var seen_ground := false
	var seen_bank_animation := false
	var last := probe.mode
	var changes := 0
	for index in range(800):
		await step(1, 1)
		seen_bank = seen_bank or probe.mode == &"BankTransition"
		seen_bank_animation = seen_bank_animation or actor.get_node("AnimationDriver").base.get_current_node() == &"BankTransition"
		seen_ground = seen_ground or probe.mode == &"Ground"
		if probe.mode != last:
			changes += 1
			last = probe.mode
		if actor.position.z < -9:
			break
	print("ASCENT bank=%s ground=%s changes=%s position=%s reason=%s" % [seen_bank, seen_ground, changes, actor.position, actor.motor.bank.reason])
	check(seen_ground and actor.position.z < -6, "actual ramp ascent reaches land")
	check(seen_bank, "validated BankTransition actually exercised")
	check(seen_bank_animation and actor.motor.bank.reason == "bank_complete", "P06 Bank follows Motor through successful landing")
	check(changes <= 6, "ascent no state chatter")
	# Reverse down same ramp to water (Legacy reverse does not snap yaw).
	await step(300, -1)
	check(probe.mode == &"SurfaceSwim", "actual descent returns swim")
	check(not actor.motor.bank.active, "descent no bank residue")
	check(not actor.motor.bank.request(actor, lab.water_settings), "no bank on deep underwater destination")
	for interruption in [&"remove", &"block", &"reset"]:
		place(Vector3(0, 0.3, 9))
		await step(30)
		for index in range(480):
			await step(1, 1)
			if actor.motor.bank.active:
				break
		check(actor.motor.bank.active, "reached bank before %s" % interruption)
		if interruption == &"remove":
			water.enabled = false
			await step(1)
			check(not actor.motor.bank.active and probe.mode != &"BankTransition", "volume disable cancels before bank motor step")
			water.enabled = true
		elif interruption == &"block":
			var body := StaticBody3D.new()
			body.collision_layer = lab.config.world_layer
			var shape := CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			shape.shape.size = Vector3(5, 3, 0.2)
			body.add_child(shape)
			body.position = actor.position + Vector3.FORWARD * (actor.profile.body_size_m.z / 2 + actor.profile.head_extent_m.z + 0.3)
			root.add_child(body)
			await step(50, 1)
			check(not actor.motor.bank.active and actor.position.z > body.position.z, "new wall interrupts bank without crossing")
			body.free()
		else:
			actor.reset_actor()
			check(not actor.motor.bank.active and probe.snapshot.is_empty(), "reset during bank clears session")
	var generation := actor.spawn_generation
	actor.reset_actor()
	check(actor.spawn_generation == generation + 1 and probe.mode == &"Ground", "generation reset invalidates water state")
	place(Vector3(100, 2, 0))
	for species in [2, 4]:
		actor = lab.actors[species]
		actor.adapter.set_control_owner(&"Player")
		place(Vector3(0, 0.3, 9))
		probe = actor.get_node("WaterProbe")
		await step(30)
		var states := PackedStringArray([probe.mode])
		for index in range(720):
			await step(1, 1)
			if states[-1] != str(probe.mode):
				states.append(probe.mode)
			if actor.position.z < -9:
				break
		check(not probe.snapshot.wet and probe.snapshot.supported and probe.mode == &"Ground", "proxy %s climbs to dry ground at %s: %s" % [species, actor.position, states])
		for index in range(440):
			await step(1, -1)
			if states[-1] != str(probe.mode):
				states.append(probe.mode)
			if probe.mode == &"SurfaceSwim" and actor.position.z > 7:
				break
		check(probe.mode == &"SurfaceSwim" and actor.position.z > 7 and states.size() <= 9, "proxy %s round trip without chatter: %s" % [species, states])
		place(Vector3(100 + species * 10, 2, 0))
	# Same shore, reverse input in both travel directions. Physical state must
	# agree with the post-move sample in every supported land/wade tick.
	actor = lab.actors[0]
	actor.adapter.set_control_owner(&"Player")
	probe = actor.get_node("WaterProbe")
	place(Vector3(0, 1.0, -9))
	await step(20)
	var stale_wade_ticks := 0
	var saw_supported_wet := false
	for index in range(420):
		await step(1, -1)
		if probe.snapshot.wet and probe.snapshot.supported:
			saw_supported_wet = true
			stale_wade_ticks += int(probe.mode == &"Ground")
		if probe.mode == &"SurfaceSwim" and actor.position.z > 6:
			break
	check(saw_supported_wet and stale_wade_ticks == 0 and probe.mode == &"SurfaceSwim", "reverse entry updates supported Wade immediately and reaches swim")
	actor.spawn_pose = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.3, 9))
	actor.reset_actor()
	await step(100)
	var reverse_bank := false
	for index in range(650):
		await step(1, -1)
		reverse_bank = reverse_bank or actor.motor.bank.active
		if actor.position.z < -9:
			break
	print("REVERSE_SHORE stale_wade_ticks=", stale_wade_ticks, " bank=", reverse_bank, " result=", probe.mode, " z=", actor.position.z)
	check(reverse_bank and actor.motor.bank.reason == "bank_complete" and probe.mode == &"Ground" and actor.position.z < -9, "reverse approach validates and completes bank without turning")
	check(is_zero_approx(angle_difference(actor.rotation.y, PI)), "reverse bank preserves facing")
	lab.free()
	print("P07_WATER checks=%s failures=%s" % [checks, failures])
	quit(0 if failures == 0 else 1)
