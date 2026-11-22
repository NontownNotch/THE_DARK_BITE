extends Node3D
## O01 traversal fixture. Production movement and encounter state belong to later tasks.

const WaterSettings = preload("res://resources/animal/p07_water_settings.tres")
const ROUTE_DASH_SPACING_M := 0.85

@export_flags_3d_physics var water_bottom_mask := 2
@export var probe_speed_mps := 4.0
@export var probe_turn_deg_per_s := 135.0

@onready var gateway = $Bay/InputGateway
@onready var probe: CharacterBody3D = $Bay/MotherProbe
@onready var hull: CollisionShape3D = $Bay/MotherProbe/Hull
@onready var cave_cue: Label3D = $Bay/MotherProbe/CaveCue
@onready var mud_bank: CSGPolygon3D = $Bay/Terrain/MudBank
@onready var water: AnimalWaterVolume = $Bay/Water
@onready var depth_label: Label = $Overlay/Depth
@onready var spawn_pose := probe.transform


func _ready() -> void:
	_setup_bay()
	gateway.reset_requested.connect(_reset_probe)


func _setup_bay() -> void:
	water.settings = WaterSettings
	water.size_m = ($Bay/Water/Surface.mesh as PlaneMesh).size
	water.bottom_mask = water_bottom_mask
	_draw_route($Bay/Routes/Juveniles, Color("#72d0cd"))
	_draw_route($Bay/Routes/JaguarRetreat, Color("#ff9d60"))
	_draw_route($Bay/Routes/MudBypass, Color("#96b6b0"))
	_draw_route($Bay/Routes/CaveReturn, Color("#d4d6a3"))
	_draw_route($Bay/Routes/Downstream, Color("#94b9d1"))


func _physics_process(delta: float) -> void:
	var intent: Dictionary = gateway.read_intent()
	var turn := float(intent.get("turn", 0.0))
	var yaw := probe.rotation.y - turn * deg_to_rad(probe_turn_deg_per_s) * delta
	if not is_zero_approx(turn) and _room_to_turn(yaw):
		probe.rotation.y = yaw
	probe.velocity = -probe.global_basis.z * float(intent.forward) * probe_speed_mps
	probe.move_and_slide()
	_update_bay_readouts(probe, probe.collision_mask)


func _update_bay_readouts(body: Node3D, obstacle_mask: int) -> void:
	var cue_position := body.global_position + Vector3.UP * cave_cue.position.y
	var roof_ray := PhysicsRayQueryParameters3D.create(body.global_position, cue_position, obstacle_mask)
	var overhead := get_world_3d().direct_space_state.intersect_ray(roof_ray)
	cave_cue.visible = overhead.get("collider") == mud_bank
	var sample: Dictionary = water.sample_at(body.global_position)
	if sample.get("bottom_known", false):
		var depth := float(sample.depth_m)
		depth_label.text = "水深 %.2f 米" % depth if depth > 0.0 else "岸上"
	else:
		depth_label.text = "水深未知"


func _room_to_turn(yaw: float) -> bool:
	var pose := probe.transform
	pose.basis = Basis(Vector3.UP, yaw)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = hull.shape
	query.transform = probe.get_parent_node_3d().global_transform * pose * hull.transform
	query.exclude = [probe.get_rid()]
	query.collision_mask = probe.collision_mask
	query.margin = probe.safe_margin
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _reset_probe() -> void:
	probe.transform = spawn_pose
	probe.velocity = Vector3.ZERO


func _draw_route(route: Path3D, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var dash := BoxMesh.new()
	dash.size = Vector3(0.12, 0.014, 0.48)
	dash.material = material
	var curve := route.curve
	for index in range(1, int(curve.get_baked_length() / ROUTE_DASH_SPACING_M)):
		var offset := index * ROUTE_DASH_SPACING_M
		var point := curve.sample_baked(offset)
		var next := curve.sample_baked(offset + 0.1)
		var marker := MeshInstance3D.new()
		marker.mesh = dash
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		route.add_child(marker)
		marker.position = point
		marker.look_at(route.to_global(Vector3(next.x, point.y, next.z)))
