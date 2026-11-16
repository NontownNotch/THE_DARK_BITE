extends "res://scripts/level01/jaguar_encounter_test.gd"
const NoiseEvent = preload("res://scripts/level01/noise_event.gd")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not ready_for_encounter:
		return
	var search = encounter.search
	$RoutineUI/Panel/Status.text = "J07 | arrows: mother | V: visibility | B: roots | P: heard clue | R: reset\n%s / %s %.1f/%.1fs | checked %d | end %s\nfrozen %s @ %.2fs | seen %s | heard %s\nHide after CHASE; moving hidden mother must not move frozen evidence. Main unchanged." % [encounter.state, search.phase, search.elapsed, search.search_seconds, search.checked_positions.size(), search.search_end_reason, search.last_known_position, search.last_seen_time, encounter.last_seen, perception.last_heard_position]

func _unhandled_key_input(event: InputEvent) -> void:
	if ready_for_encounter and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		var noise := NoiseEvent.create("lab:%s" % investigation.now, "ENVIRONMENT_DISTURBANCE", mother.global_position, 80.0, investigation.now)
		perception.receive_noise(noise, fixture.probe, investigation.now)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_key_input(event)
