extends Node3D
## Local visual/audio only. Haptics remain exclusively in FeedbackManager.
var _particles := CPUParticles3D.new()
var _audio := AudioStreamPlayer3D.new()
var render_release: Callable

func _ready() -> void:
	add_child(_particles)
	_particles.emitting = false
	_particles.one_shot = true
	_particles.amount = 48
	_particles.lifetime = 0.6
	_particles.explosiveness = 0.9
	_particles.direction = Vector3(0, 1, -1)
	_particles.spread = 50
	_particles.initial_velocity_min = 2
	_particles.initial_velocity_max = 5
	_particles.gravity = Vector3(0, -9.8, 0)
	_particles.local_coords = false
	var drop := SphereMesh.new()
	drop.radius = .06
	drop.height = .12
	_particles.mesh = drop
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(.05, .45, .65)
	_particles.material_override = material
	add_child(_audio)
	_audio.stream = preload("res://assets/haptics/sources/splash_07.ogg")

func play(point: Vector3, forward: Vector3, with_audio := true) -> void:
	global_position = point
	if not forward.is_zero_approx():
		look_at(point + forward)
	if render_release.is_valid():
		render_release.call(point, forward)
	else:
		_particles.restart()
	if with_audio:
		_audio.play()

func reset() -> void:
	_particles.emitting = false
	_audio.stop()

func pose_duration_s() -> float:
	return _particles.lifetime
