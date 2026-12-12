extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Resolver = preload("res://scripts/level01/combat_resolver.gd")
const DT := 1.0 / 60.0

var _guard
var _failures := 0
var _checks := 0
var _failed_animals: Array[Node3D] = []
var _healed_on_failure := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check(change_scene_to_file(SCENE) == OK, "load normal guard scene")
	await scene_changed
	_bind_round()
	_guard.juvenile_group._rng.seed = 314159
	var juveniles: Array[Node3D] = _guard.map.juvenile_anchors()
	var starts: Array[Transform3D] = _guard.map.juvenile_starts()
	_check(juveniles.size() == 5 and _guard.guard_status().juveniles == 5, "five juveniles on normal entry")
	_check_health_labels(false, 9, 3)
	await _frames(180)
	_check_juvenile_camera_shortcut()
	var positions: PackedVector3Array = _guard.juvenile_positions()
	var distance_swum := 0.0
	for index in juveniles.size():
		distance_swum = maxf(distance_swum, positions[index].distance_to(starts[index].origin))
	_check(distance_swum > 0.25 and distance_swum < _guard.juvenile_group.swim_speed_mps * 3.0,
		"normal entry eases the members into a slow swim")
	var group_health = _guard.life.receiver_for(juveniles[0]).health
	var center := _center(positions)
	var relative_changed := false
	for index in juveniles.size():
		relative_changed = relative_changed or (positions[index] - positions[0]).distance_to(
			starts[index].origin - starts[0].origin) > 0.10
		_check(positions[index].distance_to(center) <= _guard.juvenile_group.effective_member_radius() + 0.001,
			"juvenile %d stays within the shoal radius" % index)
		_check(_guard.map.surface_at(positions[index]).medium == &"water"
			and juveniles[index].has_node("JuvenileVisual"), "juvenile %d stays in water and has the opening visual" % index)
		_check(_guard.life.receiver_for(juveniles[index]).health == group_health,
			"juvenile %d shares the same health object" % index)
	_check(relative_changed, "members change their relative positions")
	_guard.juvenile_group.set_safe_approach(true, 0.0)
	_guard.juvenile_group.set_alarm_frozen(true)
	positions = _guard.juvenile_positions()
	await _frames(20)
	_check(_guard.juvenile_positions() == positions, "alarm freeze takes priority")
	var mother_position: Vector3 = _guard.mother.global_position
	var distance := _center(positions).distance_to(mother_position)
	_guard.juvenile_group.set_alarm_frozen(false)
	await _frames(480)
	_check(_center(_guard.juvenile_positions()).distance_to(mother_position) < distance - 0.2,
		"safe approach follows live mother position")
	_guard.juvenile_group.set_safe_approach(false)
	var resume_center := _center(_guard.juvenile_positions())
	await _frames(240)
	_check(_center(_guard.juvenile_positions()).distance_to(resume_center) > 0.2,
		"the five resume roaming after safe approach")

	tap(KEY_F1)
	tap(KEY_M)
	await _frames(2)
	var start_hp := _health()
	_check(start_hp == [9, 3], "initial mother and group health")
	_check_health_labels(true, 9, 3)
	tap(KEY_M)
	await _frames(2)
	_check_health_labels(false, 9, 3)
	tap(KEY_M)
	for expected in [2, 1, 0]:
		if expected == 0:
			tap(KEY_F7)
			await _frames(30)
		tap(KEY_1)
		await _frames(51)
		_check(_health() == [9, expected], "keyboard tegu preview reduces group health to %d" % expected)
		_check_health_labels(true, 9, expected)
	_check(_failed_animals == [juveniles[0]] and not _guard.can_spawn() and not _healed_on_failure,
		"group depletion emits once and gates same-frame heal and spawn")
	var first = _guard._juvenile_displays[0]
	_check(first._death_age > 0.0 and first._death_age < first.death_seconds
		and first._fear > 0.5 and not first._loader.player.is_playing(),
		"the lethal contact replaces the first juvenile's alarm playback with collapse")
	_check_death_view(first, first._loader.skeleton, "first juvenile")
	var shot := root.get_camera_3d()
	var tint: ColorRect = shot.get_node("DeathTint/Tint")
	var first_alpha := tint.color.a
	_check(first_alpha > 0.0 and first_alpha < _guard.death_tint_color.a
		and tint.get_rect().is_equal_approx(tint.get_viewport_rect()),
		"the juvenile close-up starts filling the whole viewport with a light tint")
	tap(KEY_F4)
	tap(KEY_C)
	_check(root.get_camera_3d() == shot, "debug views do not interrupt the death shot")
	var first_roll: float = first.rotation.z
	for index in range(1, _guard._juvenile_displays.size()):
		_check(_guard._juvenile_displays[index]._death_age < 0.0, "surviving juvenile %d stays alive" % index)
	_check_no_death_subtitle("juvenile with diagnostics shown")
	tap(KEY_F1)
	_check_no_death_subtitle("juvenile with diagnostics hidden")
	var mother_transform: Transform3D = _guard.mother.global_transform
	positions = _guard.juvenile_positions()
	tap(KEY_3)
	await _frames(51)
	_check(tint.color.a > first_alpha and tint.color.a < _guard.death_tint_color.a,
		"the tint deepens while the juvenile collapse is playing")
	_check(_health() == [9, 0] and _guard.mother.global_transform == mother_transform
		and _guard.juvenile_positions() == positions and _failed_animals.size() == 1, "failure freezes the round")
	await _frames(90)
	var juvenile_pose := _death_pose(first._loader.skeleton)
	_check(absf(first.rotation.z - first_roll) > 0.2 and is_equal_approx(absf(first.rotation.z), first.death_roll_rad)
		and first.visible and not first.is_processing(), "the juvenile rolls onto its side and completes the collapse")
	var juvenile_drop: float = first._death_origin_y - first.global_position.y
	_check(juvenile_drop > 0.0 and juvenile_drop <= first.death_sink_m + 0.001,
		"the juvenile settles lower in the water within the display's sink limit")
	print("DEATH juvenile roll_rad=", first.rotation.z, " drop_m=", juvenile_drop, " time_s=", first._death_age)
	await _frames(30)
	_check(_death_pose(first._loader.skeleton) == juvenile_pose,
		"the juvenile stays in the final pose without swimming or breathing")
	_check_death_view(first, first._loader.skeleton, "settled juvenile")
	_check_no_death_subtitle("settled juvenile")
	_check(tint.color.is_equal_approx(_guard.death_tint_color) and tint.color.a < 1.0
		and tint.color.r > tint.color.g and tint.color.g > tint.color.b,
		"the final juvenile pose holds a translucent orange tint")
	await _restart()

	tap(KEY_F1)
	tap(KEY_M)
	for expected in [6, 3, 0]:
		tap(KEY_3)
		await _frames(51)
		_check(_health() == [expected, 3], "keyboard jaguar preview targets mother at HP %d" % expected)
		_check_health_labels(true, expected, 3)
	_check(_failed_animals == [_guard.mother], "mother death fails once")
	var actor: AnimalActor = _guard.mother._motor.body
	var driver = actor.get_node("AnimationDriver")
	_check(actor.state.life == &"Dead" and driver.clip == &"Dead"
		and driver._death_time_s > 0.0 and driver.loader.has_clip(&"death"), "mother plays the authored death clip")
	var mother_pose := _death_pose(driver.loader.skeleton)
	var mother_root := actor.global_transform
	_check_death_view(actor.get_node("VisualRoot"), driver.loader.skeleton, "water mother")
	_check_no_death_subtitle("mother")
	tint = root.get_camera_3d().get_node("DeathTint/Tint")
	_check(tint.color.a > 0.0 and tint.color.a < _guard.death_tint_color.a,
		"the mother close-up starts with a light tint")
	var time_before: float = driver._death_time_s
	await _frames(12)
	var early_step: float = driver._death_time_s - time_before
	await _frames(132)
	time_before = driver._death_time_s
	await _frames(12)
	var late_step: float = driver._death_time_s - time_before
	_check(late_step > 0.0 and late_step < early_step * 0.75 and is_equal_approx(Engine.time_scale, 1.0),
		"death playback slows progressively on its own clock")
	await _frames(90)
	var final_pose := _death_pose(driver.loader.skeleton)
	_check(final_pose != mother_pose and _guard._mother_death_driver == null
		and actor.global_transform == mother_root, "mother completes the clip while the body remains in place")
	print("DEATH mother time_s=", driver._death_time_s, " medium=", _guard.map.surface_at(mother_root.origin).get("medium"))
	await _frames(30)
	_check(_death_pose(driver.loader.skeleton) == final_pose and driver.clock.alias == &"",
		"mother holds the final pose and no attack motion resumes")
	_check(tint.color.is_equal_approx(_guard.death_tint_color), "the mother keeps the final tint")
	await _restart()

	tap(KEY_M)
	tap(KEY_2)
	await _frames(20)
	_check(_health() == [9, 0] and _failed_animals == [_guard.map.juvenile_anchors().back()],
		"one jaguar strike at the fifth juvenile depletes the group")
	_check(_guard._juvenile_displays.back()._death_age > 0.0 and _guard._juvenile_displays[0]._death_age < 0.0,
		"death playback follows the struck member on the shared pool")
	var fifth = _guard._juvenile_displays.back()
	_check_death_view(fifth, fifth._loader.skeleton, "fifth juvenile")
	var restart: Button = _guard.get_node("PlaytestMenu").find_child("RestartQuietGuard", true, false)
	restart.pressed.emit()
	await _check_reloaded()

	await _contacts()
	await _mother_bank_death()
	print("G02 checks=", _checks, " failures=", _failures)
	quit(int(_failures != 0))


func _contacts() -> void:
	_guard.juvenile_group.set_alarm_frozen(true)
	var anchors: Array[Node3D] = _guard.map.juvenile_anchors()
	var mother: Node3D = _guard.life.receiver_for(_guard.mother)
	var first: Node3D = _guard.life.receiver_for(anchors[0])
	var second: Node3D = _guard.life.receiver_for(anchors.back())
	var tegu := _attacker(&"tegu")
	var other_tegu := _attacker(&"tegu")
	var attack: Resolver = tegu.get_child(0)
	var other_attack: Resolver = other_tegu.get_child(0)
	_check(not first.receive_attack({"attacker_id": tegu.get_instance_id(), "attack_id": 1}),
		"a forged contact is rejected")
	tegu.global_position = first.global_position + Vector3.BACK * (attack.attack_radius + 1.0)
	_strike(tegu, [first])
	_check(_health() == [9, 3] and attack.last_result.reason == "out_of_range", "out of range does no damage")
	tegu.global_position = first.global_position + Vector3.FORWARD
	_strike(tegu, [first])
	_check(_health() == [9, 3] and attack.last_result.reason == "outside_arc", "wrong facing does no damage")
	tegu.global_position = first.global_position + Vector3.BACK
	var cover := StaticBody3D.new()
	cover.collision_layer = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1, 1, 0.2)
	shape.shape = box
	cover.add_child(shape)
	_guard.add_child(cover)
	cover.global_position = tegu.global_position.lerp(first.global_position, 0.5)
	await _frames(2)
	_strike(tegu, [first])
	_check(_health() == [9, 3] and attack.last_result.reason == "occluded", "cover prevents damage")
	cover.queue_free()
	await _frames(2)
	tegu.global_position = mother.global_position + Vector3.BACK
	_strike(tegu, [mother])
	_check(_health() == [9, 3] and attack.last_result.reason == "target_rejected", "tegu cannot damage mother")

	# Keep both receivers inside the same attack arc to test the life-level single-target gate.
	tegu.global_position = (first.global_position + second.global_position) * 0.5 + Vector3.BACK * 1.5
	_strike(tegu, [first, first, second])
	_check(attack.last_result.hits == 1 and _health() == [9, 2], "contact with two juveniles deducts once")
	attack.advance(attack.windup_seconds, tegu, [first, second])
	_check(_health() == [9, 2], "repeated active contact cannot damage again")
	other_attack.attack_id = attack.attack_id - 1
	other_tegu.global_position = second.global_position + Vector3.BACK
	_strike(other_tegu, [second])
	_check(other_attack.attack_id == attack.attack_id and _health() == [9, 1],
		"another attacker hitting the fifth juvenile deducts from the same pool")
	_check(_guard.life.heal(anchors.back(), 99) and _health() == [9, 3], "group heal clamps to full")
	_check(not _guard.life.heal(anchors[0], -1) and _health() == [9, 3], "negative heal rejected")
	other_tegu.global_position = second.global_position + Vector3.BACK
	for index in 3:
		_strike(other_tegu, [second])
	_check(_health() == [9, 0] and _failed_animals == [anchors.back()], "fifth juvenile contact can deplete the group")
	tegu.global_position = first.global_position + Vector3.BACK
	_strike(tegu, [first])
	_check(_health() == [9, 0] and _failed_animals.size() == 1 and not _guard.life.heal(anchors[0], 1),
		"real contact and heal rejected after failure")


func _mother_bank_death() -> void:
	await _restart()
	var actor: AnimalActor = _guard.mother._motor.body
	var pose := actor.global_transform
	var shore: Dictionary = {}
	for offset in range(-20, 21):
		var point := pose.origin + Vector3.RIGHT * float(offset)
		var sample: Dictionary = _guard.map.surface_at(point)
		var approach: Dictionary = _guard.map.surface_at(point + Vector3.BACK * 0.3)
		if (sample.get("medium") == &"land" and approach.get("medium") == &"land"
				and absf(sample.position.y - approach.position.y) < 0.08):
			shore = sample
			break
	_check(shore.get("medium") == &"land", "the test places the mother on the guard map's bank")
	if shore.get("medium") != &"land":
		return
	pose.origin = shore.position + Vector3.UP * actor.profile.body_size_m.y * 0.5
	_guard.mother._motor.reset_main_at(pose)
	await _frames(3)
	var jaguar := _attacker(&"jaguar")
	var receiver: Node3D = _guard.life.receiver_for(_guard.mother)
	jaguar.global_position = receiver.global_position + Vector3(0.0, 0.12, 0.3)
	var driver = actor.get_node("AnimationDriver")
	var before := _death_pose(driver.loader.skeleton)
	var root_pose := actor.global_transform
	for index in 3:
		_strike(jaguar, [receiver])
	var resolver: Resolver = jaguar.get_child(0)
	print("DEATH bank fixture=", _guard.map.surface_at(root_pose.origin).get("medium"),
		" actual=", _health(), " contact=", resolver.last_result)
	await _frames(240)
	_check(_failed_animals == [_guard.mother] and _guard._mother_death_driver == null
		and driver.clip == &"Dead" and _death_pose(driver.loader.skeleton) != before
		and actor.global_transform == root_pose, "a lethal contact on the bank completes the mother's in-place death")
	_check_death_view(actor.get_node("VisualRoot"), driver.loader.skeleton, "bank mother")


func _check_no_death_subtitle(label: String) -> void:
	var subtitle: Label = _guard.get_node("ObjectiveUI").find_child("Objective", true, false)
	_check(subtitle.text.is_empty() and not subtitle.get_parent().visible,
		"death subtitle is cleared for the " + label)


func _check_death_view(subject: Node3D, skeleton: Skeleton3D, label: String) -> void:
	var shot = _guard.get_node_or_null("GuardDeathView")
	_check(shot != null and root.get_camera_3d() == shot and shot._subject == subject,
		"the active death camera selects the " + label)
	if shot != null:
		var points := _death_pose(skeleton)
		_check(not points.is_empty() and shot.is_position_in_frustum(points[0]) and shot.is_position_in_frustum(points[1]),
			"the death camera frames the pelvis and head of the " + label)


func _attacker(species: StringName) -> Node3D:
	var actor := Node3D.new()
	var resolver := Resolver.new()
	actor.add_child(resolver)
	_guard.add_child(actor)
	_check(_guard.life.register_attacker(actor, resolver, species), "register independent %s attacker" % species)
	return actor


func _strike(actor: Node3D, targets: Array) -> void:
	var resolver: Resolver = actor.get_child(0)
	resolver.advance(resolver.remaining, actor, [])
	if resolver.request_attack():
		resolver.advance(resolver.windup_seconds, actor, targets)


func _restart() -> void:
	_guard.request_restart()
	await _check_reloaded()


func _check_reloaded() -> void:
	var old: WeakRef = weakref(_guard)
	await _frames(2)
	_bind_round()
	_check(old.get_ref() == null and _guard.scene_file_path == SCENE and _guard.can_spawn(),
		"restart uses same normal entry and resets failed state")
	_check(_health() == [9, 3], "restart restores both pools")
	_check_health_labels(false, 9, 3)
	_check(_guard.mother._motor.body.state.life == &"Alive"
		and _guard._juvenile_displays.all(func(display): return display._death_age < 0.0 and display.is_processing()),
		"restart removes both death poses")
	_check(root.get_camera_3d() == _guard.get_node("CameraRig").camera and _guard._death_view == null,
		"restart restores the normal follow camera")
	_check(root.find_child("DeathTint", true, false) == null, "restart removes the tint canvas")
	_check(_guard.juvenile_positions()[0].distance_to(_guard.map.juvenile_starts()[0].origin) <= 2.0 * DT,
		"restart starts the cohort at its authored positions")


func _bind_round() -> void:
	_guard = current_scene
	_failed_animals.clear()
	_healed_on_failure = false
	_guard.life.failed.connect(func(animal, _name):
		_failed_animals.append(animal)
		_healed_on_failure = _guard.life.heal(animal, 99))


func _health() -> Array[int]:
	return [_guard.life.receiver_for(_guard.mother).health.hp,
		_guard.life.receiver_for(_guard.map.juvenile_anchors()[0]).health.hp]


func _check_juvenile_camera_shortcut() -> void:
	var follow := root.get_camera_3d()
	tap(KEY_F8)
	_check(root.get_camera_3d() == follow, "F8 is free of the guard camera binding")
	follow.make_current()
	tap(KEY_C, true)
	_check(root.get_camera_3d() == follow, "Ctrl+C is not consumed by the guard camera")
	tap(KEY_C)
	_check(root.get_camera_3d().name == &"JuvenilePreviewCamera", "C opens the juvenile camera")
	tap(KEY_C)
	_check(root.get_camera_3d() == follow, "C returns to the original camera")
	tap(KEY_F4)
	var overview := root.get_camera_3d()
	tap(KEY_C)
	_check(overview != follow and root.get_camera_3d().name == &"JuvenilePreviewCamera",
		"C can open the juvenile camera from the overview")
	tap(KEY_C)
	_check(root.get_camera_3d() == overview, "C can return to the overview")
	tap(KEY_F4)


func _check_health_labels(shown: bool, mother_hp: int, group_hp: int) -> void:
	var mother_label: Label3D = _guard.mother.get_node("MotherHealth")
	var group_label: Label3D = _guard.get_node("JuvenileGroupHealth")
	_check(mother_label.is_visible_in_tree() == shown and group_label.is_visible_in_tree() == shown,
		"both world labels follow menu visibility")
	if not shown:
		return
	_check(mother_label.text == "母鳄 %d/9" % mother_hp and group_label.text == "幼体群 %d/3" % group_hp,
		"both world labels show their own live health pool")
	var center := _center(_guard.juvenile_positions())
	var offset := group_label.global_position - center
	_check(offset.y > 0.0 and offset.slide(Vector3.UP).length() <= _guard.juvenile_group.swim_speed_mps * DT + 0.001,
		"the shared label follows the moving shoal above its center")


func _center(points: PackedVector3Array) -> Vector3:
	var sum := Vector3.ZERO
	for point in points:
		sum += point
	return sum / points.size()


func _death_pose(skeleton: Skeleton3D) -> PackedVector3Array:
	var points := PackedVector3Array()
	for label in [&"pelvis", &"head", &"tail_08", &"forearm.L"]:
		var index := skeleton.find_bone(label)
		if index >= 0:
			points.append(skeleton.global_transform * skeleton.get_bone_global_pose(index).origin)
	return points


func _frames(count: int) -> void:
	for index in count:
		await physics_frame


func tap(code: Key, ctrl_pressed := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.ctrl_pressed = ctrl_pressed
	event.pressed = true
	Input.parse_input_event(event)
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL ", description, " HP=", _health() if is_instance_valid(_guard) else [])
