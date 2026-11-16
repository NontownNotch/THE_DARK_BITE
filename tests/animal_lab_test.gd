extends SceneTree
const Lab = preload("res://scenes/tests/animal_lab.tscn")
const Intent = preload("res://scripts/animal/animal_intent.gd")
var checks := 0
var failures := 0

func normalized_resource(path: String) -> String:
	var ids := RegEx.new()
	ids.compile("\\b([0-9]+)_[a-z0-9]+\\b")
	return ids.sub(FileAccess.get_file_as_string(path), "$1", true)

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var lab = Lab.instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	check(lab.actors.size() == 6, "six independently spawned actors")
	var resource_before := "res://logs/agent_workflow/p01/config-before.tres"
	var resource_after := "res://logs/agent_workflow/p01/config-after.tres"
	check(ResourceSaver.save(lab.config, resource_before) == OK, "snapshot shared config")
	for pair in range(3):
		var a = lab.actors[pair * 2]
		var b = lab.actors[pair * 2 + 1]
		check(a.profile == b.profile, "same-species resource is truly shared")
		check(a.state != b.state and a.adapter != b.adapter, "instance component ownership")
		check(a.actor_id != b.actor_id, "unique actor identities")
		a.state.health = 17
		a.state.action = &"Bite"
		a.state.action_time_s = 0.7
		a.state.interaction_peer = b
		a.state.attack_id = 9
		a.state.interaction_id = 4
		check(b.state.health == null and b.state.action_time_s == 0 and b.state.interaction_peer == null, "no cross-instance state writes")
		var stale: Dictionary = a.identity()
		var generation: int = a.spawn_generation
		var pose: Transform3D = a.transform
		a.reset_actor()
		check(a.spawn_generation == generation + 1 and not a.accepts_identity(stale), "reset invalidates stale identity")
		check(a.state.attack_id == 9 and a.state.interaction_id == 4, "reset retains monotonic IDs")
		check(a.state.action == &"None" and a.state.health == null and a.state.interaction_peer == null, "reset releases runtime state")
		check(a.transform == pose and b.spawn_generation == 1, "reset is local")
		check(a.get_node("VisualRoot").get_child_count() >= 12, "articulated placeholder and explicit sockets")
	lab.gateway._keys[KEY_W] = true
	lab.actors[0].adapter.submit(Intent.create(Vector2.UP, &"Player"))
	lab.actors[0].state.interaction_peer = lab.actors[1]
	lab.select_actor(2)
	check(lab.gateway.read_intent().movement == Vector2.ZERO, "species switch releases held input")
	check(lab.actors[0].adapter.owner_mode == &"AI" and lab.actors[0].adapter.consume().movement == Vector2.ZERO, "old owner released")
	check(lab.actors[0].state.interaction_peer == null, "switch releases interaction")
	check(not lab.actors[2].adapter.submit(Intent.create(Vector2.ONE, &"AI")), "mutual player/AI control exclusion")
	lab.actors[2].adapter.submit(Intent.create(Vector2(1, 1), &"Player"))
	check(is_equal_approx(lab.actors[2].adapter.consume().movement.length(), 1), "normalized intent")
	lab.gateway._keys[KEY_D] = true
	lab._physics_process(0.1)
	check(lab.actors[2].motor.desired_velocity_mps.x == lab.actors[2].profile.requested_speed_mps, "expected velocity from profile")
	check(lab.actors[2].motor.actual_velocity_mps == Vector3.ZERO and lab.actors[2].last_rejection == &"motor_pending", "unsupported motor is explicit")
	for actor in lab.actors:
		check(actor.last_tick == lab.tick, "exactly one authoritative tick per actor")
	lab.toggle_owner()
	check(lab.actors[2].adapter.owner_mode == &"AI" and lab.gateway.read_intent().movement == Vector2.ZERO, "control toggle clears input")
	var old_tick: int = lab.tick
	lab.toggle_pause()
	lab._physics_process(0.5)
	check(lab.tick == old_tick, "pause freezes logical clock")
	lab.toggle_pause()
	lab.gateway._keys[KEY_W] = true
	lab._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(lab.gateway.read_intent().movement == Vector2.ZERO, "focus loss cancels input")
	var old_id: StringName = lab.actors[2].actor_id
	lab.respawn_selected()
	check(lab.actors.size() == 6 and lab.actors[2].actor_id != old_id, "independent respawn gives new identity")
	check(ResourceSaver.save(lab.config, resource_after) == OK, "save resource after runtime mutations")
	check(normalized_resource(resource_before) == normalized_resource(resource_after), "shared Resources unchanged")
	for fixture in ["Flat", "Ramp", "CornerA", "CornerB", "ChannelA", "ChannelB", "LowStep", "ShallowWater", "DeepWater", "Bank", "VisibleTarget", "OccludedTarget"]:
		check(lab.has_node(NodePath(fixture)), "required fixture: " + fixture)
	check(lab.get_node("Flat").collision_layer == 32 and lab.actors[0].collision_mask == 96, "isolated collision matrix")
	var off = Lab.instantiate()
	off.config = lab.config.duplicate(true)
	off.config.enabled = false
	root.add_child(off)
	check(off.actors.is_empty() and not off.is_physics_processing(), "feature off creates no simulation")
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/main.tscn", "production entry unchanged")
	lab.free()
	off.free()
	await process_frame
	print("P01_CHECKS=%s FAILURES=%s" % [checks, failures])
	quit(0 if failures == 0 else 1)
