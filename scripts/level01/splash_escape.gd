extends Node
## Semantic ability, independent of mother movement and all hardware APIs.
signal splashed(position: Vector3)
@export var windup_seconds := 0.2
@export var interference_seconds := 2.5
@export var cooldown_seconds := 9.0
@export var noise_radius := 24.0
@export var water_height := 0.0
@export var play_audio := true
var surface_plane: Node3D
@export var allowed_zones := PackedStringArray(["A", "B", "C", "D", "E", "F", "G"])
@export var pose_settings: Resource = preload("res://resources/animal/splash_escape_pose.tres")
var cooldown := 0.0
var windup := 0.0
var pending := false
var hit_target := "none"
var reason := "ready"
var last_noise: Dictionary = {}
var mother: Node3D
var zones: Node3D
var emitter: Node
var targets: Array = []
var _effects: Node
var pose: Node
var visual_phase := -1.0
var _recovery_elapsed_s := 0.0
var _water_check: Callable

func setup(actor: Node3D, environment: Node3D, noise: Node, candidates: Array, water_check := Callable()) -> void:
	mother = actor
	zones = environment
	emitter = noise
	targets = candidates
	_water_check = water_check
	_effects = preload("res://scripts/level01/splash_escape_effects.gd").new()
	add_child(_effects)
	pose = preload("res://scripts/level01/splash_escape_pose.gd").new()
	pose.settings = pose_settings
	add_child(pose)
	pose.bind_rigid(actor)

func reset() -> void:
	cooldown = 0
	cancel_windup()
	hit_target = "none"
	reason = "ready"
	last_noise.clear()
	if is_instance_valid(_effects):
		_effects.reset()

func water_allowed() -> bool:
	if _water_check.is_valid():
		return _water_check.call()
	var context: Dictionary = zones.get_exposure_at(mother.global_position)
	# Routes samples actual collision tops: raised rock/root/log is not water.
	var surface: Vector3 = mother.routes._surface(mother.global_position)
	return context.zone_id in allowed_zones and surface.y - mother.routes.jaguar_height <= water_height

func surface_height_m() -> float:
	return surface_plane.global_position.y if is_instance_valid(surface_plane) else water_height

func request() -> bool:
	if pending or cooldown > 0:
		reason = "cooldown"
		return false
	if not water_allowed():
		reason = "not_water"
		return false
	pending = true
	windup = maxf(0, windup_seconds)
	cooldown = maxf(0, cooldown_seconds)
	hit_target = "none"
	reason = "windup"
	_set_pose(0.0)
	return true

func advance(intent: Dictionary, delta: float, enabled: bool = true) -> void:
	if not is_finite(delta) or delta <= 0:
		return
	cooldown = maxf(0, cooldown - delta)
	if not enabled:
		cancel_windup()
		return
	# An accepted press starts a full windup, without consuming this frame twice.
	if pending:
		windup = maxf(0, windup - delta)
		if windup <= 0:
			pending = false
			if water_allowed():
				_release()
			else:
				reason = "left_water"
				_set_pose(-1.0)
		else:
			_set_pose(1.0 - windup / windup_seconds)
	elif intent.get("splash_escape", false):
		if request():
			return
	if not pending and visual_phase >= 1.0 and _recovery_elapsed_s < _effects.pose_duration_s():
		# Begin recovery on the tick after emission, leaving the impact pose visible.
		if _recovery_elapsed_s > 0.0:
			var progress: float = _recovery_elapsed_s / _effects.pose_duration_s()
			_set_pose(1.0 + progress)
		_recovery_elapsed_s += delta
	elif visual_phase >= 1.0:
		_set_pose(-1.0)

func cancel_windup() -> void:
	pending = false
	windup = 0.0
	_set_pose(-1.0)

func _set_pose(phase: float) -> void:
	visual_phase = phase
	if is_instance_valid(pose):
		pose.sample(phase)

func _release() -> void:
	var point := mother.global_position
	var forward := -mother.global_basis.z
	reason = "released"
	_recovery_elapsed_s = 0.0
	_set_pose(1.0)
	for target in targets:
		if is_instance_valid(target) and target.has_method("receive_splash") and target.receive_splash(point, forward, interference_seconds):
			hit_target = str(target.name)
	var context: Dictionary = zones.get_exposure_at(point) if zones != null else {"noise_multiplier": 1.0}
	last_noise = emitter.emit_splash(point, noise_radius * context.noise_multiplier, mother.get_instance_id())
	_effects.play(Vector3(point.x, surface_height_m(), point.z), forward, play_audio)
	splashed.emit(point)

func debug_text() -> String:
	return "splash cooldown %.1fs | windup %.2fs | hit %s | %s\nnoise %s @ %s" % [cooldown, windup, hit_target, reason, last_noise.get("event_id", "none"), last_noise.get("position", "none")]
