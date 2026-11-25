extends Node3D
## Read-only overlay for the current guard encounter.

const TeguPack = preload("res://scripts/guard_loop/guard_tegu_pack.gd")
const RING_HALF_WIDTH_M := 0.24
const WATER_LIFT_M := 0.04
const LABEL_GAP_M := 2.0

var _pack: TeguPack
var _water: Node3D
var _danger: MeshInstance3D
var _spawn: MeshInstance3D
var _spawn_inner: MeshInstance3D


func bind(pack: TeguPack, water: Node3D) -> void:
	_pack = pack
	_water = water


func _ready() -> void:
	_danger = _make_ring(&"DangerRange", Color("#ff8656"))
	_spawn = _make_ring(&"TeguSpawnRange", Color("#54e4d7"))
	_spawn_inner = _make_ring(&"TeguSpawnInnerRange", Color("#54e4d7"))
	set_enabled(false)


func set_enabled(enabled: bool) -> void:
	visible = enabled
	set_process(enabled)
	if enabled:
		_update_ranges()


func _process(_delta: float) -> void:
	_update_ranges()


func _update_ranges() -> void:
	var center := _pack.center()
	global_position = Vector3(center.x, _water.global_position.y + WATER_LIFT_M, center.z)
	_fit_ring(_danger, _pack.danger_radius(), "巢区警戒")
	_fit_ring(_spawn, _pack.spawn_radius_m, "泰加蜥刷新外界")
	_fit_ring(_spawn_inner, _pack.spawn_min_radius_m, "泰加蜥刷新内界")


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


func _fit_ring(ring: MeshInstance3D, radius: float, title: String) -> void:
	ring.visible = radius > 0.0
	if not ring.visible:
		return
	var label: Label3D = ring.get_node("RangeLabel")
	if is_equal_approx(-label.position.z, radius + LABEL_GAP_M):
		return
	var mesh := ring.mesh as TorusMesh
	mesh.outer_radius = radius + RING_HALF_WIDTH_M
	mesh.inner_radius = maxf(0.0, radius - RING_HALF_WIDTH_M)
	label.position = Vector3(0.0, 0.18, -radius - LABEL_GAP_M)
	label.text = "%s  %.1f m" % [title, radius]
