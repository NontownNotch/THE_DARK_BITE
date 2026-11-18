extends Resource
## Isolated P07 world fixtures; metres/radians, not production overrides.
@export_group("Caiman collision (m)")
@export var caiman_body_size_m := Vector3(0.74, 0.55, 1.30)
@export var caiman_head_extent_m := Vector3(0.35, 0.30, 0.80)
@export var caiman_tail_length_m: float = 0.75
@export_group("Water fixtures (m / rad)")
@export var surface_position_m := Vector3(0, 0.35, 4)
@export var surface_size_m := Vector2(32, 20)
@export var spawn_points_m: Array[Vector3] = [Vector3(-10, 0.3, 8), Vector3(-6, 0.3, 8), Vector3(-2, 0.3, 8), Vector3(2, 0.3, 8), Vector3(6, 0.3, 8), Vector3(10, 0.3, 8)]
@export var fixture_sizes_m: Array[Vector3] = [Vector3(36, 0.4, 36), Vector3(32, 0.4, 12), Vector3(32, 0.4, 12), Vector3(3, 2, 1), Vector3(3, 0.2, 4), Vector3(5, 0.4, 5)]
## Landing top/front meet the rotated ramp's upper edge in both directions.
@export var fixture_positions_m: Array[Vector3] = [Vector3(0, -1.6, 0), Vector3(0, -0.4, 0), Vector3(0, 0.4943842, -11.902638), Vector3(-12, 0.5, 2), Vector3(12, 0.4, 2), Vector3(12, -0.05, 9)]
@export var ramp_angle_rad: float = 0.15
