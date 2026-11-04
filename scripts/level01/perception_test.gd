extends Node3D
## Independent E01 fixture: authored terrain + unchanged mother/InputGateway.
## No enemy brain, Director, audio or hardware feedback is created here.

@export var slow_test_speed := 1.0
@export var normal_test_speed := 3.0
@export var fast_test_speed := 6.0
@export var ui_interval := 0.15
@onready var mother = $MotherPlaceholder
@onready var gateway = $InputGateway
@onready var observer: Node3D = $Observer
@onready var perception = $Observer/PerceptionComponent
@onready var noise = $NoiseEmitter
@onready var zones = $GameplayZones
var test_case := 1
var noise_enabled := true
var measured_speed := 0.0
var _ui_elapsed := 0.0
var _lines := MeshInstance3D.new()
var _material := StandardMaterial3D.new()


func _ready() -> void:
	gateway.reset_requested.connect(func(): reset_case(test_case))
	noise.noise_emitted.connect(func(event: Dictionary):
		perception.hear_noise(event, observer.global_position, observer.get_instance_id()))
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.vertex_color_use_as_albedo = true
	_material.no_depth_test = true
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lines)
	reset_case(1)


func reset_case(id: int) -> void:
	test_case = id
	mother.reset_actor()
	mother.move_speed = normal_test_speed
	mother.rotation.y = 0.0
	noise_enabled = true
	measured_speed = 0.0
	if id == 1:
		observer.position = Vector3(-13, 0.35, -28)
		mother.position = Vector3(-5, 0.35, -28)
		observer.look_at(observer.position + Vector3.RIGHT)
	elif id == 2:
		observer.position = Vector3(21, 0.35, -25)
		mother.position = Vector3(21, 0.35, -17)
		observer.look_at(observer.position + Vector3.BACK)
	else:
		observer.position = Vector3(21, 0.35, -18)
		mother.position = Vector3(21, 0.35, -28)
		mother.rotation.y = PI
		observer.look_at(observer.position + Vector3.BACK)
	var center: Vector3 = (observer.position + mother.position) * 0.5
	$Camera.position = center + Vector3(0, 24, 12)
	$Camera.look_at(center)
	perception.reset()
	noise.reset()
	_ui_elapsed = ui_interval


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
	var before: Vector3 = mother.global_position
	mother.advance(intent, delta)
	measured_speed = before.distance_to(mother.global_position) / maxf(delta, 0.00001)
	var context: Dictionary = zones.get_exposure_at(mother.global_position)
	perception.observe(observer, mother, delta, context)
	# Even muted ticks advance the emitter clock; unmuting cannot burst old noise.
	noise.sample(mother.global_position, measured_speed if noise_enabled else 0.0,
		bool(intent.attack_pressed) and noise_enabled, delta, context.noise_multiplier, mother.get_instance_id())
	_ui_elapsed += delta
	if _ui_elapsed >= ui_interval:
		_ui_elapsed = 0.0
		_refresh(context)


func _refresh(context: Dictionary) -> void:
	$DebugOverlay/Panel/Status.text = (
		"E01 independent | 1: D log cover  2: C open  3: C hearing (behind observer)\n"
		+ "W/S swim  A/D turn  Space attack noise | Z/X/C speed 1/3/6 | N noise | R reset\n"
		+ "F1 HUD  F3 spatial debug | case=%d input=%s noise=%s\n"
		+ "Observer: %s  suspicion=%.1f  confirmed=%s  visible_now=%s\n"
		+ "reason=%s mask=%d | speed=%.2f cover=%.2f noise_multiplier=%.2f\n"
		+ "last_seen=%s age=%.1f | last_heard=%s kind=%s age=%.1f\n"
		+ "last_known=%s valid=%s memory_remaining=%.1f | noise events=%d\n%s") % [
		test_case, gateway.source, str(noise_enabled), perception.Awareness.keys()[perception.state],
		perception.suspicion, str(perception.target_confirmed), str(perception.visible_now),
		perception.reason, perception.occluder_mask, measured_speed, context.cover_multiplier,
		context.noise_multiplier, str(perception.last_seen_position), perception.time_since_seen,
		str(perception.last_heard_position), perception.heard_noise_kind, perception.time_since_heard,
		str(perception.last_known_position), str(perception.has_last_known),
		maxf(0.0, perception.memory_seconds - minf(perception.time_since_seen, perception.time_since_heard)),
		noise.emitted_count, _ray_text()]
	_lines.visible = OS.is_debug_build() and zones.debug_volumes
	if _lines.visible:
		_draw()


func _ray_text() -> String:
	var result := "body rays: "
	for ray: Dictionary in perception.rays:
		result += ("BLOCKED " + ray.collider if ray.blocked else "CLEAR") + " | "
	return result


func _draw() -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, _material)
	var origin: Vector3 = observer.to_global(perception.eye_offset)
	var forward: Vector3 = -observer.global_basis.z.normalized()
	var orange := Color(1.0, 0.3, 0.05)
	var cyan := Color(0.1, 0.8, 1.0)
	var previous: Vector3 = origin + forward.rotated(Vector3.UP, -deg_to_rad(perception.fov_degrees * 0.5)) * perception.sight_distance
	_segment(mesh, origin, previous, orange)
	for i in range(1, 33):
		var next: Vector3 = origin + forward.rotated(Vector3.UP,
			deg_to_rad(lerpf(-perception.fov_degrees * 0.5, perception.fov_degrees * 0.5, i / 32.0))) * perception.sight_distance
		_segment(mesh, previous, next, orange)
		previous = next
	_segment(mesh, origin, previous, orange)
	for ray: Dictionary in perception.rays:
		_segment(mesh, ray.from, ray.hit, orange if ray.blocked else cyan)
		if ray.blocked:
			_segment(mesh, ray.hit, ray.to, Color(1, 0.85, 0.1))
	if not noise.last_event.is_empty():
		var event: Dictionary = noise.last_event
		for i in 48:
			_segment(mesh, event.world_position + Vector3.UP * 0.1 + Vector3(cos(i * TAU / 48), 0, sin(i * TAU / 48)) * event.radius,
				event.world_position + Vector3.UP * 0.1 + Vector3(cos((i+1) * TAU / 48), 0, sin((i+1) * TAU / 48)) * event.radius, cyan)
	if perception.has_last_known:
		var point: Vector3 = perception.last_known_position + Vector3.UP
		_segment(mesh, point - Vector3.RIGHT, point + Vector3.RIGHT, Color.YELLOW)
		_segment(mesh, point - Vector3.FORWARD, point + Vector3.FORWARD, Color.YELLOW)
	mesh.surface_end()
	_lines.mesh = mesh


func _segment(mesh: ImmediateMesh, a: Vector3, b: Vector3, color: Color) -> void:
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(a)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(b)


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1: reset_case(1)
		KEY_2: reset_case(2)
		KEY_3: reset_case(3)
		KEY_Z: mother.move_speed = slow_test_speed
		KEY_X: mother.move_speed = normal_test_speed
		KEY_C: mother.move_speed = fast_test_speed
		KEY_N: noise_enabled = not noise_enabled
		KEY_F1: $DebugOverlay.visible = not $DebugOverlay.visible
