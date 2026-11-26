extends Node3D
## Read-only overlay for the current guard encounter.

const TeguPack = preload("res://scripts/guard_loop/guard_tegu_pack.gd")
const RING_HALF_WIDTH_M := 0.24
const WATER_LIFT_M := 0.04
const LABEL_GAP_M := 2.0
const LABEL_HEIGHT_M := 0.18
const SPAWN_MARKER_RADIUS_M := 0.75

var _pack: TeguPack
var _jaguar
var _water: Node3D
var _danger: MeshInstance3D
var _spawn: MeshInstance3D
var _spawn_inner: MeshInstance3D
var _jaguar_detection: MeshInstance3D
var _jaguar_spawn_limit: MeshInstance3D
var _jaguar_spawn: MeshInstance3D
var _jaguar_spawn_point := Vector3.INF


func bind(pack: TeguPack, jaguar, water: Node3D) -> void:
	_pack = pack
	_jaguar = jaguar
	_water = water


func _ready() -> void:
	_danger = _make_ring(&"DangerRange", Color("#ff8656"))
	_spawn = _make_ring(&"TeguSpawnRange", Color("#54e4d7"))
	_spawn_inner = _make_ring(&"TeguSpawnInnerRange", Color("#54e4d7"))
	var jaguar_color := Color("#ffd166")
	_jaguar_detection = _make_ring(&"JaguarDetectionRange", jaguar_color)
	# Leave teal edges visible where the detection and tegu rings share a radius.
	(_jaguar_detection.material_override as StandardMaterial3D).render_priority = 1
	_jaguar_spawn_limit = _make_ring(&"JaguarSpawnMinimum", jaguar_color)
	_jaguar_spawn = _make_ring(&"JaguarSpawnPoint", jaguar_color)
	_set_ring_radius(_jaguar_spawn.mesh as TorusMesh, SPAWN_MARKER_RADIUS_M)
	var label: Label3D = _jaguar_spawn.get_node("RangeLabel")
	label.position = Vector3(0.0, LABEL_HEIGHT_M, LABEL_GAP_M)
	label.text = "美洲豹刷新点"
	set_enabled(false)


func set_enabled(enabled: bool) -> void:
	visible = enabled
	set_process(enabled)
	set_physics_process(enabled)
	if enabled:
		_jaguar_spawn_point = Vector3.INF
		_update_ranges()


func _process(_delta: float) -> void:
	_update_ranges()


func _physics_process(_delta: float) -> void:
	_jaguar_spawn_point = _jaguar.preview_spawn_point()


func _update_ranges() -> void:
	var center := _pack.center()
	global_position = Vector3(center.x, _water.global_position.y + WATER_LIFT_M, center.z)
	_fit_ring(_danger, _pack.danger_radius(), "巢区警戒")
	_fit_ring(_spawn, _pack.spawn_radius_m, "泰加蜥刷新外界")
	_fit_ring(_spawn_inner, _pack.spawn_min_radius_m, "泰加蜥刷新内界")
	_fit_ring(_jaguar_detection, _jaguar.juvenile_detection_radius_m, "豹感知幼体", Vector3.RIGHT, RING_HALF_WIDTH_M * 0.5)
	_fit_ring(_jaguar_spawn_limit, _jaguar.spawn_min_radius_m, "豹刷新内界", Vector3.BACK)
	_jaguar_spawn.visible = _jaguar_spawn_point.is_finite()
	if _jaguar_spawn.visible:
		var point := _jaguar_spawn_point
		point.y = global_position.y
		_jaguar_spawn.global_position = point


func _make_ring(node_name: StringName, color: Color) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	ring.name = node_name
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mesh := TorusMesh.new()
	mesh.rings = 96
	mesh.ring_segments = 8
	ring.mesh = mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.no_depth_test = true
	material.albedo_color = color
	ring.material_override = material
	add_child(ring)

	var label := Label3D.new()
	label.name = "RangeLabel"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 40
	label.pixel_size = 0.075
	label.outline_size = 8
	label.render_priority = 1
	label.modulate = color
	ring.add_child(label)
	return ring


func _fit_ring(ring: MeshInstance3D, radius: float, title: String, label_direction := Vector3.FORWARD,
		half_width_m := RING_HALF_WIDTH_M) -> void:
	ring.visible = radius > 0.0
	if not ring.visible:
		return
	var label: Label3D = ring.get_node("RangeLabel")
	var label_position := label_direction * (radius + LABEL_GAP_M) + Vector3.UP * LABEL_HEIGHT_M
	if label.position.is_equal_approx(label_position):
		return
	_set_ring_radius(ring.mesh as TorusMesh, radius, half_width_m)
	label.position = label_position
	label.text = "%s  %.1f m" % [title, radius]


func _set_ring_radius(mesh: TorusMesh, radius: float, half_width_m := RING_HALF_WIDTH_M) -> void:
	mesh.outer_radius = radius + half_width_m
	mesh.inner_radius = maxf(0.0, radius - half_width_m)
