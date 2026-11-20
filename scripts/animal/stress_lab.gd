extends "res://scripts/animal/terrain_pose_lab.gd"
## Repeatable six-rig workload using the existing lab's authoritative physics tick.
enum Inertia { BASELINE, HEAVY, AGILE }
@export_group("Tegu land inertia")
@export var land_inertia: Inertia = Inertia.BASELINE

# Retain the damage lab's primary pairing slots (0, 2, 4).
const PROFILE_SLOTS := [0, 2, 1, 2, 2, 2]
const LegacyIntent = preload("res://scripts/animal/intent_adapter.gd")
const WARMUP_S := 2.0
const SAMPLE_S := 10.0
const DRIVE_INTERVAL_S := 0.5
var _benchmark := false
var _elapsed_s := 0.0
var _last_frame_us := 0
var _physics_ms: Array[float] = []
var _pose_ms: Array[float] = []
var _frame_ms: Array[float] = []
var _render_cpu_ms: Array[float] = []
var _render_gpu_ms: Array[float] = []
var _render_frame := -1
var _travel_m: Array[float] = []

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_benchmark = "--p15-benchmark" in args
	if "--p15-heavy" in args:
		land_inertia = Inertia.HEAVY
	elif "--p15-agile" in args:
		land_inertia = Inertia.AGILE
	super._ready()
	_reset_grid()
	_travel_m.resize(actors.size())
	_travel_m.fill(0.0)
	if _benchmark and DisplayServer.get_name() != "headless":
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

func profile_for_slot(index: int) -> AnimalProfile:
	var profile := config.profiles[PROFILE_SLOTS[index]]
	if profile.species_id != &"tegu" or land_inertia == Inertia.BASELINE:
		return profile
	# Reuse the existing experimental pairs, keeping all dimensions and attack settings.
	var donor := config.profiles[0 if land_inertia == Inertia.HEAVY else 1]
	var tuned := profile.duplicate() as AnimalProfile
	tuned.acceleration_mps2 = donor.acceleration_mps2
	tuned.braking_mps2 = donor.braking_mps2
	return tuned

func _reset_grid() -> void:
	terrain_actor = -1
	gateway.release_input()
	var platform: Vector3 = layout.fixture_sizes_m[2]
	var center: Vector3 = layout.fixture_positions_m[2]
	var deck_y := center.y + platform.y / 2.0
	for index in actors.size():
		var actor := actors[index]
		var hull: AABB = collision_fit.hull_bounds(actor.profile.species_id)
		var x: float = config.spawn_points_m[index].x
		actor.spawn_pose = Transform3D(Basis.IDENTITY,
			Vector3(x, deck_y - hull.position.y + actor.safe_margin, center.z))
		actor.reset_actor()
		actor.force_update_transform()
	var camera: Camera3D = gateway.camera
	camera.position = center + Vector3(0, platform.z, platform.z)
	camera.look_at(center)

func read_actor_intent(actor: AnimalActor, locked: bool) -> AnimalIntent:
	if locked or (actor == actors[0] and not _benchmark):
		return super.read_actor_intent(actor, locked)
	var forward := 1.0 if floori(_elapsed_s / DRIVE_INTERVAL_S) % 2 == 0 else -1.0
	return LegacyIntent.from_legacy({"forward": forward}, actor.adapter.owner_mode)

func _unhandled_input(event: InputEvent) -> void:
	if not _benchmark and event is InputEventKey and event.pressed and event.physical_keycode == KEY_R:
		_elapsed_s = 0.0
		_reset_grid()

func _physics_process(delta: float) -> void:
	var start_us := Time.get_ticks_usec()
	_elapsed_s += delta
	super._physics_process(delta)
	if _benchmark and _elapsed_s >= WARMUP_S:
		_physics_ms.append((Time.get_ticks_usec() - start_us) / 1000.0)
		for index in actors.size():
			_travel_m[index] += actors[index].motor.distance_m
		if _elapsed_s >= WARMUP_S + SAMPLE_S:
			set_physics_process(false)
			_report.call_deferred()

func post_pose(delta: float) -> void:
	var start_us := Time.get_ticks_usec()
	super.post_pose(delta)
	if _benchmark and _elapsed_s >= WARMUP_S:
		_pose_ms.append((Time.get_ticks_usec() - start_us) / 1000.0)

func _process(_delta: float) -> void:
	if not _benchmark or DisplayServer.get_name() == "headless":
		return
	var now := Time.get_ticks_usec()
	if _elapsed_s >= WARMUP_S and _last_frame_us > 0:
		_frame_ms.append((now - _last_frame_us) / 1000.0)
		var rendered := Engine.get_frames_drawn()
		if rendered != _render_frame:
			_render_frame = rendered
			var viewport := get_viewport().get_viewport_rid()
			var cpu := RenderingServer.viewport_get_measured_render_time_cpu(viewport)
			var gpu := RenderingServer.viewport_get_measured_render_time_gpu(viewport)
			if cpu > 0.0:
				_render_cpu_ms.append(cpu)
			if gpu > 0.0:
				_render_gpu_ms.append(gpu)
	_last_frame_us = now

func build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(panel)

func update_panel() -> void:
	panel.text = "P15 | 1 caiman + 1 jaguar + 4 tegu | WASD / R reset | Tegu %s" % Inertia.keys()[land_inertia]

func _stats(samples: Array[float]) -> Dictionary:
	if samples.is_empty():
		return {}
	samples.sort()
	var total := 0.0
	for sample in samples:
		total += sample
	return {"n": samples.size(), "mean": total / samples.size(),
		"p95": samples[ceili(samples.size() * 0.95) - 1], "peak": samples[-1]}

func _report() -> void:
	var roster: Dictionary = {}
	var valid := true
	for index in actors.size():
		var actor := actors[index]
		var species := str(actor.profile.species_id)
		roster[species] = int(roster.get(species, 0)) + 1
		valid = valid and actor.last_tick == tick and _travel_m[index] > 0.0
	var tegu := actors[4].profile
	valid = valid and roster == {"caiman": 1, "jaguar": 1, "tegu": 4}
	print("P15_STRESS ", JSON.stringify({"valid": valid, "roster": roster,
		"travel_m_by_slot": _travel_m, "inertia": Inertia.keys()[land_inertia], "tegu_accel_mps2": tegu.acceleration_mps2,
		"tegu_brake_mps2": tegu.braking_mps2, "display": DisplayServer.get_name(),
		"gpu": RenderingServer.get_video_adapter_name(), "viewport": str(get_viewport().get_visible_rect().size),
		"physics_script_ms": _stats(_physics_ms), "pose_sampling_ms": _stats(_pose_ms),
		"frame_interval_ms": _stats(_frame_ms), "viewport_render_cpu_ms": _stats(_render_cpu_ms),
		"viewport_render_gpu_ms": _stats(_render_gpu_ms)}))
	get_tree().quit(0 if valid else 1)
