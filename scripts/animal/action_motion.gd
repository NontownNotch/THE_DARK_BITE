extends RefCounted
## Per-instance trajectory sampler. Motor alone consumes the world segments.
var active := false
var contact_stopped := false
var water := false
var origin_y: float = 0.0
var segments: Array[Vector3] = []
var profile: AnimalAttackProfile
var identity: Dictionary = {}
var _basis := Basis.IDENTITY

func begin(actor: AnimalActor, data: AnimalAttackProfile, surface: bool) -> void:
	profile = data
	water = surface
	active = true
	contact_stopped = false
	origin_y = actor.global_position.y
	identity = actor.identity()
	_basis = actor.global_basis
	segments.clear()

func advance(previous: float, time_s: float) -> void:
	segments.clear()
	if not active:
		return
	var times: Array[float] = []
	for phase in profile.trajectory_phases:
		var at := float(profile.phases_seconds[0]) + phase * (profile.duration_seconds() - profile.phases_seconds[0])
		if previous < at and at < time_s:
			times.append(at)
	times.append(time_s)
	var point := profile.sample_trajectory(previous, water)
	for at in times:
		var next := profile.sample_trajectory(at, water)
		segments.append(_basis * (next - point))
		point = next

func cancel() -> void:
	active = false
	contact_stopped = false
	segments.clear()
