extends SceneTree
var checks := 0
var failures := 0
var lab
var a: AnimalActor
var d
var tick := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P06_REMAINING_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(dt := 0.05, intent: AnimalIntent = null) -> void:
	tick += 1
	a.adapter.submit(intent if intent != null else AnimalIntent.create(Vector2.ZERO, &"Player"))
	a.advance(dt, tick)

func pose(bone: String) -> Transform3D:
	return d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone(bone))

func run() -> void:
	lab = load("res://scenes/tests/animal_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	a = lab.actors[0]
	d = a.get_node("AnimationDriver")
	await physics_frame
	step()
	check(d.available, "all nested paths and masks valid")
	var input := AnimalIntent.create(Vector2.ZERO, &"Player")
	input.crouch = true
	for i in range(8): step(0.05, input)
	check(d._ground_name == "Low", "crouch enters separate low subtree")
	check(d.tree.get("parameters/Base/Ground/Low/playback").get_current_node() == &"Idle", "low idle holds compatible crawl stance")
	var phase: float = d.gait_phase
	input.legacy = true
	input.forward = 0.1
	for i in range(8): step(0.05, input)
	check(d.tree.get("parameters/Base/Ground/Low/playback").get_current_node() == &"Move", "low actual movement advances crawl")
	check(d.gait_phase != phase, "crawl uses continuous actual contact phase")
	step()
	check(d._ground_name != "Low", "release low posture returns normal subtree")
	for i in range(8): step()
	var identity: Transform3D = a.transform
	var neck_before := pose("neck_01")
	var root_before := pose("root")
	input = AnimalIntent.create(Vector2.ZERO, &"Player")
	input.look_delta = Vector2(1, 0)
	for i in range(4): step(0.05, input)
	check(not pose("neck_01").is_equal_approx(neck_before), "look control changes actual neck pose")
	check(pose("root").is_equal_approx(root_before), "look does not change skeleton root")
	check(d.tree.get("parameters/Look/blend_amount") == 1, "look filter enabled")
	check(lab.actors[1].get_node("AnimationDriver").tree.get("parameters/Look/blend_amount") == 0, "local layer values independent")
	var jaw_before := pose("jaw")
	input.jaw_open = 1
	step(0.05, input)
	check(not pose("jaw").is_equal_approx(jaw_before), "idle jaw request changes actual jaw")
	a.state.interaction_peer = lab.actors[1] # Only an interface fixture, no capture gameplay.
	step(0.05, input)
	check(d.tree.get("parameters/Look/blend_amount") == 0 and d.tree.get("parameters/Jaw/blend_amount") == 0, "valid captured peer suppresses local controls")
	a.state.interaction_peer = null
	check(d.request(&"bite_snap"), "attack accepted after local controls")
	step(0.05, input)
	check(d.tree.get("parameters/Jaw/blend_amount") == 0 and d.tree.get("parameters/Look/blend_amount") == 0, "attack owns head and jaw tracks")
	d.clear()
	for i in range(8): step()
	d.local_hurt("R")
	step()
	check(d.tree.get("parameters/HurtRight/blend_amount") == 1 and d.tree.get("parameters/Hurt/blend_amount") == 0, "right local hurt uses right clip and mask")
	d.local_hurt("L")
	step()
	check(d.tree.get("parameters/HurtRight/blend_amount") == 0 and d.tree.get("parameters/Hurt/blend_amount") == 1, "left local hurt independent of right")
	d.simulated_water = &"Dive"
	step()
	check(d._base_name == "Ground" and d.simulated_water == &"Ground", "direct dive SIM request rejected on land")
	check(not "dive" in a.profile.capabilities, "lab does not advertise diving")
	input = AnimalIntent.create(Vector2.ZERO, &"Player")
	input.dive = true
	step(0.05, input)
	check(d._base_name == "Ground", "legacy dive intent is inactive")
	input.surface = true
	step(0.05, input)
	check(d._base_name == "Ground", "legacy surface intent does not enable diving transitions")
	check(not d.request(&"dive_enter", true) and not d.request(&"dive_loop", true) and not d.request(&"surface", true), "dive clips cannot bypass mode guard through action requests")
	var spec: Dictionary = d.animation_set.gait_metadata.clips
	d.simulated_water = &"SurfaceSwim"
	step()
	check(d._base_name == "SurfaceSwim", "basic surface swim still available")
	d.simulated_water = &"Dive"
	step(0.05, input)
	check(d._base_name == "SurfaceSwim" and d.simulated_water == &"SurfaceSwim" and d.context.stage == "", "dive request while swimming preserves basic swim without markers")
	check(lab.actors[1].get_node("AnimationDriver").simulated_water == &"Ground", "water mode remains instance independent")
	d.simulate_bank(false)
	step()
	check(d.context.stage == "Enter" and d.context.bank_origin == "SurfaceSwim", "water to land selects bank_enter")
	for i in range(ceili(float(spec.bank_enter.duration_s) / 0.05) + 2): step()
	check(d._base_name == "Ground", "bank_enter completes to ground SIM")
	d.simulate_bank(true)
	step()
	check(d.context.stage == "Exit", "land to water selects bank_exit")
	d.cancel_bank()
	step()
	check(d._base_name == "Ground", "blocked bank cancels to prior safe animation state")
	d.simulate_bank(true)
	step()
	for i in range(ceili(float(spec.bank_exit.duration_s) / 0.05) + 2): step()
	check(d._base_name == "SurfaceSwim", "bank_exit completes to swim SIM")
	check(d.clock.events.is_empty(), "base transitions do not emit action markers")
	check(a.transform.is_equal_approx(identity), "SIM modes and local layers never translate root while idle")
	a.state.life = &"Dead"
	step(0.05, input)
	for i in range(15): step()
	check(d._base_name == "Dead" and d.tree.get("parameters/Look/blend_amount") == 0 and d.tree.get("parameters/Jaw/blend_amount") == 0, "death holds and disables idle layers")
	a.reset_actor()
	d.simulated_water = &"Ground"
	step()
	check(d._base_name == "Ground" and d.context.look == Vector2.ZERO, "explicit reset restores life and clears controls")
	a.state.life = &"Dead"
	step()
	check(is_equal_approx(d._death_time_s, 0.05), "new generation restarts death time instead of retaining prior final pose")
	var actor: AnimalActor = load("res://scenes/tests/animal_actor.tscn").instantiate()
	actor.profile = a.profile.duplicate(true)
	actor.profile.animation_set.gait_metadata.clips.hurt_R.output_version = "P06_TEST_MISSING"
	actor.profile.animation_set.clips.erase(&"crawl")
	actor.get_node("AnimationDriver").set_script(load("res://scripts/animal/skeletal_animation_driver.gd"))
	actor.get_node("GroundingSolver").set_script(load("res://scripts/animal/adaptive_gait.gd"))
	root.add_child(actor)
	var fallback = actor.get_node("AnimationDriver")
	fallback.build(actor)
	check(fallback.available and "hurt_R" in fallback.loader.missing and "crawl" in fallback.loader.missing, "missing file and alias get compatible rest fallback with explicit diagnostics")
	check(not fallback.request(&"hurt_R", true), "missing action cannot run disguised as fallback")
	check(a.profile.animation_set.clips.has(&"crawl") and a.profile.animation_set.gait_metadata.clips.hurt_R.output_version != "P06_TEST_MISSING", "fallback preparation never mutates shared source")
	actor.free()
	print("P06_REMAINING_RESULT checks=%s failures=%s" % [checks, failures])
	lab.free()
	quit(1 if failures else 0)
