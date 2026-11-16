extends Node3D
## Keyboard-only perception lab, authentic terrain collision copies; no Main instance.
const Event = preload("res://scripts/level01/noise_event.gd")
@onready var perception = $Perception
@onready var emitter = $NoiseEmitter
@onready var observer = $Observer
@onready var target = $Target
var obstacles: Array[Node3D] = []
var clock := 0.0
var mode := 0
var ready_for_test := false
var _lines := ImmediateMesh.new()

func _ready() -> void:
	var terrain = load("res://scenes/level01/terrain.tscn").instantiate()
	for path in ["Logs/D_WestFallenTrunk", "Roots/B_RootFan1"]:
		var copy: Node3D = terrain.get_node(path).duplicate()
		add_child(copy)
		copy.position = Vector3(30, 0, 0)
		obstacles.append(copy)
	terrain.free()
	$Rays.mesh = _lines
	set_mode(0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	ready_for_test = true

func set_mode(value: int) -> void:
	mode = value
	for obstacle in obstacles:
		obstacle.position.x = 30
	observer.position = Vector3(0, 0, 4)
	target.position = Vector3(0, 0, -4)
	observer.rotation = Vector3.ZERO
	if mode > 0:
		obstacles[mode - 1].position = Vector3.ZERO
	perception.reset()

func _physics_process(delta: float) -> void:
	if not ready_for_test:
		return
	clock += delta
	var movement := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	target.position += Vector3(movement.x, 0, movement.y) * 3 * delta
	perception.observe(observer, target, delta, {"now": clock})
	_lines.clear_surfaces()
	if not perception.rays.is_empty() or not perception.last_sound.is_empty():
		_lines.surface_begin(Mesh.PRIMITIVE_LINES)
		for ray in perception.rays:
			_lines.surface_set_color(Color.ORANGE_RED if ray.blocked else Color.CYAN)
			_lines.surface_add_vertex(ray.from)
			_lines.surface_add_vertex(ray.hit)
		if not perception.last_sound.is_empty():
			var point: Vector3 = perception.last_sound.event.position
			var radius: float = perception.last_sound.radius
			_lines.surface_set_color(Color.YELLOW)
			for i in 32:
				for angle in [i * TAU / 32, (i + 1) * TAU / 32]:
					_lines.surface_add_vertex(point + Vector3(cos(angle), 0, sin(angle)) * radius)
		_lines.surface_end()
	$UI/Status.text = "J04 | 1 Clear / 2 Log / 3 Roots | arrows: target\nS slow / F fast / E environment / M miss / P splash sound / V visual hit\n%s | visible %s | confirmed %s | continuous %.2f\nseen %s (%.2f) | heard %s (%.2f) | known %.2f\nnoise: %s\nSound position is a snapshot; V never emits sound.\nInspector: Perception.last_sound (radius/occlusion/confidence), memory.heard_event" % [perception.reason, perception.visible_now, perception.target_confirmed, perception.continuous_visible, perception.memory.last_seen_position, perception.memory.seen_confidence, perception.memory.last_heard_position, perception.memory.heard_confidence, perception.memory.last_known_confidence, str(perception.last_sound)]

func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_test or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode in [KEY_1, KEY_2, KEY_3]:
		set_mode(event.keycode - KEY_1)
	elif event.keycode in [KEY_S, KEY_F]:
		var noise: Dictionary = emitter.sample(target.position, 1.0 if event.keycode == KEY_S else 5.0, false, 1.0, 1.0, 10)
		# Explicitly convert emitter-local clock to this listener's shared timeline.
		noise.timestamp = clock
		perception.receive_noise(noise, observer, clock)
	elif event.keycode in [KEY_E, KEY_M, KEY_P]:
		var kind := "ENVIRONMENT_DISTURBANCE" if event.keycode == KEY_E else "ATTACK_MISS" if event.keycode == KEY_M else "SPLASH_ESCAPE"
		perception.receive_noise(Event.create(str(clock), kind, target.position, 15, clock), observer, clock)
	elif event.keycode == KEY_V:
		var origin: Vector3 = observer.position + Vector3(0, 0.3, -2)
		perception.apply_visual_interference(observer, origin, Vector3.BACK, 2.5)
