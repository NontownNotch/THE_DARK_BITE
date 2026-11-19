extends SceneTree
var checks := 0
var failures := 0
var lab
var a: AnimalActor
var b: AnimalActor
var d
var e
var tick := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P06_CHECK_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(dt := 1.0 / 60.0, forward := 0.0) -> void:
	tick += 1
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.legacy = true
	intent.forward = forward
	a.adapter.submit(intent)
	a.advance(dt, tick)

func sample(speed: float, dt := 0.05) -> void:
	d.snapshot = {"actual_velocity_mps": -a.global_basis.z * speed, "grounded": true}
	d.sample(a, dt)

func run() -> void:
	lab = load("res://scenes/tests/animal_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	a = lab.actors[0]
	b = lab.actors[1]
	# This fixture exercises swimming even when the editor profile is land-only.
	var profile := a.profile.duplicate() as AnimalProfile
	if not "swim" in profile.capabilities:
		profile.capabilities.append("swim")
	a.profile = profile
	b.profile = profile
	d = a.get_node("AnimationDriver")
	e = b.get_node("AnimationDriver")
	await physics_frame
	check(d.available and e.available, "all clips, paths and bone masks validated on both instances")
	check(a.profile == b.profile and d.settings == e.settings, "shared immutable resources")
	check(d.tree.tree_root != e.tree.tree_root and d.base != e.base and d.clock != e.clock, "graphs/playbacks/clocks independent")
	check(d.loader.player.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL and not d.loader.player.is_playing(), "AnimationPlayer does not compete with tree")
	sample(0)
	var idle_before: Transform3D = d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("pelvis"))
	sample(0, 0.5)
	check(not idle_before.is_equal_approx(d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("pelvis"))), "idle breathing continues while actual speed is zero")
	var original := a.profile.animation_set.gait_metadata.duplicate(true)
	var b_pose: Transform3D = e.loader.skeleton.get_bone_pose(e.loader.skeleton.find_bone("jaw"))
	check(d.request(&"bite_snap"), "accepted bite")
	var total := 0
	for dt in [0.1, 0.1, 0.2]:
		step(dt)
		total += d.clock.events.size()
	check(total == 2, "each active boundary marker delivered exactly once")
	check(not d.clock.query_open, "window closes after active end")
	check(e.clock.alias == &"" and e.loader.skeleton.get_bone_pose(e.loader.skeleton.find_bone("jaw")) == b_pose, "other instance unaffected")
	check(d.request(&"hurt_L", true), "heavy hurt interrupts committed bite")
	check(not d.clock.query_open and not d.clock.swept_active and d.clock.displacement_m == Vector3.ZERO, "interrupt closes query and displacement")
	check(d.clock.events.is_empty(), "old pending markers cleared")
	d.clear()
	check(d.request(&"bite_snap"), "restart attack")
	step(0.05)
	check(d.clock.ordinary_cancel_allowed(), "early ordinary cancel permitted")
	step(0.12)
	check(not d.clock.ordinary_cancel_allowed(), "committed bite rejects ordinary cancel")
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.attack_released = true
	check(not d.prepare(a, intent, 0.01), "release cannot cancel active bite")
	d.clear()
	check(d.request(&"bite_snap"), "low frame bite accepted")
	step(0.4)
	check(d.clock.swept_active and not d.clock.query_open and d.clock.events.size() == 2, "large dt crosses entire window without losing bounded sweep request")
	var stale: Dictionary = d.clock.identity.duplicate()
	var seq: int = d.clock.sequence
	var attack: int = a.state.attack_id
	a.reset_actor()
	check(not a.accepts_identity(stale) and a.state.attack_id == attack and d.clock.sequence == seq, "reset invalidates generation, retains monotonic IDs")
	step()
	check(d.clock.events.is_empty() and not d.clock.query_open, "reset does not replay faded marker")
	for i in range(100):
		sample(0.1)
	check(d._ground_name == "Move" and d.playback_rate >= a.profile.gait_min_rate, "acceleration enters Start then Move")
	var phase: float = d.gait_phase
	sample(0.5)
	check(d.gait_phase != 0 and d.gait_phase != phase, "gait change retains progressing phase")
	for i in range(10):
		sample(-0.15)
	check(d.clip == &"reverse" and d._move_blend < 0, "resolved reverse selects reverse blend")
	for i in range(100):
		sample(0)
	check(d._ground_name == "Idle" and d.playback_rate == 0, "resolved blocked zero speed stops gait")
	a.motor.angular_velocity_radps = 0.2
	sample(0)
	check(d._ground_name == "Idle" and d.ground_turn_weight > 0.0 and d.ground_turn_weight < 1.0,
		"resolved turn blends into the existing locomotion state")
	a.motor.angular_velocity_radps = 0
	for mode in [&"Wade", &"SurfaceSwim", &"Dive", &"Airborne", &"BankTransition", &"Ground"]:
		d.simulated_water = mode
		sample(0)
		var expected := "SurfaceSwim" if mode == &"Dive" else str(mode)
		check(d._base_name == expected, "simulated state " + str(mode) + " respects disabled diving")
	d.light_hurt_time_s = 0
	sample(0)
	check(d.tree.get("parameters/Hurt/blend_amount") == 1, "local hurt layer active")
	check(d.request(&"bite_snap"), "skeletal sampling bite accepted")
	step(0.05)
	var pose_before: Transform3D = d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("jaw"))
	step(0.15)
	var pose_after: Transform3D = d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("jaw"))
	check(not pose_before.is_equal_approx(pose_after), "AnimationTree actually samples skeletal bite")
	a.state.life = &"Dead"
	step(0.5)
	check(d._base_name == "Dead" and d.clock.alias == &"" and not d.clock.query_open, "death interrupts action and closes window")
	check(d.tree.get("parameters/Action/blend_amount") == 0 and d.tree.get("parameters/Hurt/blend_amount") == 0, "death suppresses full and local layers")
	for i in range(12):
		step(0.5, 1)
	var death_pose: Transform3D = d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("chest"))
	step(0.5, 1)
	check(d.base.get_current_node() == &"Dead" and death_pose.is_equal_approx(d.loader.skeleton.get_bone_pose(d.loader.skeleton.find_bone("chest"))), "death holds final skeletal pose and cannot return Idle")
	check(not d.request(&"bite_snap"), "dead rejects attack")
	a.reset_actor()
	step()
	check(d._base_name == "Ground" and a.state.life == &"Alive", "only reset revives")
	check(original == a.profile.animation_set.gait_metadata, "no writes to shared clip metadata")
	print("P06_ANIMATION_RESULT checks=", checks, " failures=", failures)
	lab.free()
	quit(1 if failures else 0)
