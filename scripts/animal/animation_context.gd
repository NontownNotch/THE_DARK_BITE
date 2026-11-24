extends RefCounted
## P06 animation-only local controls and SIM transitions. Never writes Motor/root.
var crouch := false
var walk_speed_limited := false
var look := Vector2.ZERO
var look_allowed := Callable()
var jaw: float = 0.0
var hurt_direction := "L"
var stage := ""
var stage_time_s: float = 0.0
var bank_origin := "Ground"
var bank_destination := "Ground"

func intent(driver, value: AnimalIntent) -> void:
	crouch = value.crouch and "crawl" in driver._actor.profile.capabilities
	walk_speed_limited = value.walk_speed_limited
	look = value.look_delta.clamp(Vector2(-1, -1), Vector2(1, 1))
	look /= maxf(1.0, absf(look.x) + absf(look.y))
	jaw = clampf(value.jaw_open, 0, 1)
	# Legacy dive/surface intent fields remain compatible but are inactive.

func mode(driver, spec: Dictionary, delta: float) -> String:
	if driver.physical_water != null:
		var physical := str(driver._actor.state.locomotion) if driver._actor.state.life == &"Alive" else "Dead"
		if physical == "BankTransition":
			if driver._base_name != physical:
				stage = "Enter"
				driver.tree.get("parameters/Base/BankTransition/playback").start(&"Enter")
			stage_time_s = driver._actor.motor.bank.elapsed_s
		else:
			stage = ""
			stage_time_s = 0
		return physical
	var requested := str(driver.simulated_water)
	# User scope: basic surface swimming only. Reject even direct SIM requests.
	if requested == "Dive":
		requested = driver._base_name if driver._base_name in ["Ground", "SurfaceSwim"] else "Ground"
		driver.simulated_water = StringName(requested)
		stage = ""
	var target := requested
	if driver._actor.state.life != &"Alive":
		stage = ""
		return "Dead"
	var capabilities: PackedStringArray = driver._actor.profile.capabilities
	if requested in ["SurfaceSwim", "Wade", "BankTransition"] and not "swim" in capabilities:
		target = "Ground"
	if driver._base_name == "Dive" and target == "SurfaceSwim":
		if stage != "Surface":
			stage = "Surface"
			stage_time_s = 0
			driver.tree.get("parameters/Base/Dive/playback").start(&"Surface")
		if stage_time_s < float(spec.surface.duration_s):
			target = "Dive"
	if target != driver._base_name:
		stage_time_s = 0
		if target == "Dive":
			stage = "Enter"
			driver.tree.get("parameters/Base/Dive/playback").start(&"Enter")
		elif target == "BankTransition":
			bank_origin = driver._base_name if driver._base_name in ["Ground", "Wade", "SurfaceSwim"] else "Ground"
			stage = "Exit" if bank_destination == "SurfaceSwim" else "Enter"
			driver.tree.get("parameters/Base/BankTransition/playback").start(StringName(stage))
		else:
			stage = ""
	if target == "Dive" and stage == "Enter" and stage_time_s >= float(spec.dive_enter.duration_s):
		stage = "Loop"
		stage_time_s = 0
		driver.tree.get("parameters/Base/Dive/playback").travel(&"Loop")
	if target == "BankTransition":
		var alias := "bank_exit" if stage == "Exit" else "bank_enter"
		if stage_time_s >= float(spec[alias].duration_s):
			target = bank_destination
			driver.simulated_water = StringName(target)
			stage = ""
	stage_time_s += delta
	return target

func local_layers(driver, alive: bool) -> void:
	var free: bool = alive and driver.clock.alias == &"" and driver._action_weight <= 0
	var captured := is_instance_valid(driver._actor.state.interaction_peer)
	var allow_look := not look_allowed.is_valid() or bool(look_allowed.call())
	var hurt: bool = alive and (free or driver.hurt_over_action) and driver.light_hurt_time_s >= 0
	driver.tree.set("parameters/Hurt/blend_amount", 1.0 if hurt and hurt_direction == "L" else 0.0)
	driver.tree.set("parameters/HurtRight/blend_amount", 1.0 if hurt and hurt_direction == "R" else 0.0)
	driver.tree.set("parameters/LookPose/blend_position", look)
	driver.tree.set("parameters/Look/blend_amount", 1.0 if free and not hurt and not captured and allow_look and not look.is_zero_approx() else 0.0)
	driver.tree.set("parameters/Jaw/blend_amount", jaw if free and not hurt and not captured else 0.0)

func surface_fraction(driver) -> float:
	var spec: Dictionary = driver.animation_set.gait_metadata.clips
	if driver._base_name == "Dive":
		if stage == "Enter":
			return 1 - clampf(stage_time_s / float(spec.dive_enter.duration_s), 0, 1)
		if stage == "Surface":
			return clampf(stage_time_s / float(spec.surface.duration_s), 0, 1)
		return 0
	if driver._base_name == "BankTransition":
		var alias := "bank_exit" if stage == "Exit" else "bank_enter"
		var phase := clampf(stage_time_s / float(spec[alias].duration_s), 0, 1)
		return phase if stage == "Exit" else 1 - phase
	return 1 if driver.simulated_water == &"SurfaceSwim" else 0

func clear() -> void:
	crouch = false
	walk_speed_limited = false
	look = Vector2.ZERO
	jaw = 0
	stage = ""
	stage_time_s = 0
