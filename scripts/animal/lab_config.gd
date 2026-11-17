class_name AnimalLabConfig
extends Resource
@export var enabled := true # Standalone lab only. Production never loads this.
@export var profiles: Array[AnimalProfile] = []
@export_group("Collision matrix (bit masks, isolated lab)")
@export_flags_3d_physics var world_layer: int = 32
@export_flags_3d_physics var actor_layer: int = 64
@export_flags_3d_physics var target_layer: int = 128
@export_group("Layout (m / rad)")
@export var spawn_points_m: Array[Vector3] = [Vector3(-6, 0.6, 5), Vector3(-2, 0.6, 5), Vector3(3, 0.6, 5), Vector3(7, 0.6, 5), Vector3(10, 0.6, 5), Vector3(13, 0.6, 5)]
@export var fixture_names: PackedStringArray = ["Flat", "Ramp", "CornerA", "CornerB", "ChannelA", "ChannelB", "LowStep", "ShallowBed", "DeepBed", "Bank", "Occluder"]
@export var fixture_sizes_m: Array[Vector3] = [Vector3(36, 0.4, 24), Vector3(5, 0.4, 4), Vector3(0.4, 2, 4), Vector3(4, 2, 0.4), Vector3(0.4, 1, 6), Vector3(0.4, 1, 6), Vector3(3, 0.2, 2), Vector3(5, 0.4, 5), Vector3(5, 0.4, 5), Vector3(0.4, 1, 5), Vector3(3, 2, 0.4)]
@export var fixture_positions_m: Array[Vector3] = [Vector3(0, -0.2, 0), Vector3(-10, 0.399973, -5), Vector3(-4, 1, -7), Vector3(-2, 1, -9), Vector3(3, 0.5, -5), Vector3(7.2, 0.5, -5), Vector3(-7, 0.1, -1), Vector3(10, 0.15, -4), Vector3(15, 0.15, -4), Vector3(7.5, 0.5, -4), Vector3(0, 1, -3)]
@export var ramp_angle_rad: float = 0.3
@export var water_sizes_m: Array[Vector3] = [Vector3(5, 0.05, 5), Vector3(5, 0.05, 5)]
@export var water_positions_m: Array[Vector3] = [Vector3(10, 0.45, -4), Vector3(15, 1.05, -4)]
@export var target_positions_m: Array[Vector3] = [Vector3(-6, 0.5, -3), Vector3(0, 0.5, -5)]
@export var target_size_m := Vector3(0.6, 1, 0.6)
@export_group("Debug camera (m / degrees)")
@export var camera_position_m := Vector3(22, 25, 29)
@export var camera_target_m := Vector3.ZERO
@export var camera_fov_degrees: float = 60.0
@export var camera_orbit_rad_per_px: float = 0.003
