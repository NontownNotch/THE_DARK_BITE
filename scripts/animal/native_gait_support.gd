extends Node
## Native baked foot phases; P12 terrain IK remains separate. No pose/root writes.
var available := false
var phase_total := 0.0
var cadence_hz := 0.0
var stride_m := 0.0
var contact: Dictionary = {}
var blend_position := 0.0
var active_clip := "low_walk"
var _actor: AnimalActor
var _model: Node3D
var _settings: AnimalAnimationSettings

func configure(actor: AnimalActor, model: Node3D, _skeleton: Skeleton3D, settings: AnimalAnimationSettings) -> void:
	_actor = actor
	_model = model
	_settings = settings
	available = true

func advance_motion(_speed: float, signed_speed: float, _angular_speed: float, dt: float) -> void:
	var driver = _actor.get_node("AnimationDriver")
	var clips: Dictionary = driver.animation_set.gait_metadata.clips
	var speed := absf(signed_speed)
	var backward := signed_speed <= -_actor.profile.motion_idle_speed_mps
	var walk_speed := float(clips.low_walk.reference_speed_mps)
	var trot_speed := float(clips.high_walk.reference_speed_mps)
	var run_speed := float(clips.burst.reference_speed_mps)
	var wanted := -1.0 if backward else clampf(inverse_lerp(walk_speed, trot_speed, speed), 0, 1)
	if not backward and speed > trot_speed:
		wanted = 1.0 + clampf(inverse_lerp(trot_speed, run_speed, speed), 0, 1)
	# Blend only forward gaits. Mixing reverse with a forward stance pulls feet in opposite directions.
	if dt > 0 and blend_position >= 0 and wanted >= 0 and speed >= _actor.profile.motion_idle_speed_mps:
		blend_position = move_toward(blend_position, wanted, dt / _settings.gait_blend_s)
	else:
		blend_position = wanted
	var lower: String = ["reverse", "low_walk", "high_walk", "burst"][floori(blend_position) + 1]
	var upper: String = ["reverse", "low_walk", "high_walk", "burst"][ceili(blend_position) + 1]
	if _actor.state.locomotion == &"Wade" and not backward:
		lower = "wade"
		upper = lower
	elif driver.context.crouch and not backward:
		lower = "crawl"
		upper = lower
	var weight := fposmod(blend_position, 1.0)
	active_clip = upper if weight >= 0.5 else lower
	var spec: Dictionary = clips[active_clip]
	stride_m = lerpf(float(clips[lower].stride_distance_m), float(clips[upper].stride_distance_m), weight)
	stride_m *= _model.scale.z
	# Rate is actual metres per second divided by authored metres per cycle.
	cadence_hz = speed / stride_m if speed >= _actor.profile.motion_idle_speed_mps and stride_m > 0 else 0.0
	phase_total += dt * cadence_hz
	contact = {"clip": active_clip, "foot_phase": spec.foot_phase, "contact_phase": spec.foot_contact_phase}

func sample(_actor_node: AnimalActor, _dt: float) -> Dictionary:
	return contact

func capture_surface_pose() -> void:
	pass

func clear() -> void:
	cadence_hz = 0
	contact.clear()
