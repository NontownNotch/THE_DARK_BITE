@tool
extends Area3D
## Environmental context only; visibility still requires real occlusion checks.

@export_enum("A", "B", "C", "D", "E", "F", "G") var zone_id: String = "A"
@export var zone_priority: int = 10
@export_enum("Neutral", "CoverZone", "ExposureZone") var environment_kind: String = "Neutral"
@export_enum("OpenWater", "RootWater") var haptic_environment: String = "OpenWater"
@export_range(0.05, 2.0, 0.05) var cover_multiplier: float = 1.0
@export_range(0.05, 2.0, 0.05) var noise_multiplier: float = 1.0
@export var debug_visible: bool = false:
	set(value):
		debug_visible = value
		if is_instance_valid(_debug_mesh):
			_debug_mesh.visible = value

var _debug_mesh: MeshInstance3D


func _ready() -> void:
	var collision := get_node("CollisionShape3D") as CollisionShape3D
	_debug_mesh = MeshInstance3D.new()
	_debug_mesh.name = "DebugVolume_VisualOnly"
	_debug_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.05, 0.6, 0.8, 0.13)
	if environment_kind == "ExposureZone":
		material.albedo_color = Color(1.0, 0.25, 0.05, 0.16)
	elif environment_kind == "Neutral":
		material.albedo_color = Color(0.55, 0.6, 0.65, 0.06)
	_debug_mesh.material_override = material
	add_child(_debug_mesh)
	_debug_mesh.visible = debug_visible
	_update_debug_shape()
	collision.shape.changed.connect(_update_debug_shape)


func _update_debug_shape() -> void:
	var collision := get_node("CollisionShape3D") as CollisionShape3D
	var box := BoxMesh.new()
	box.size = (collision.shape as BoxShape3D).size
	_debug_mesh.mesh = box
	_debug_mesh.transform = collision.transform


func contains_point(world_position: Vector3) -> bool:
	var collision := get_node("CollisionShape3D") as CollisionShape3D
	if collision.disabled or collision.shape == null:
		return false
	var point := collision.to_local(world_position).abs()
	var half_size := (collision.shape as BoxShape3D).size * 0.5
	return point.x <= half_size.x and point.y <= half_size.y and point.z <= half_size.z
