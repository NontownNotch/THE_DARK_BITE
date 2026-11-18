extends Resource
## P08 experiment: forgiving swept mouth + front-sector assistance.
@export var mouth_offset_m := Vector3(0, 0, -1.3)
@export var mouth_radius_m := 0.4
@export var rotation_step_rad := 0.08
@export_flags_3d_physics var hurtbox_mask: int = 128
@export var max_rotation_steps: int = 128
@export var assist_range_m := 1.9
@export_range(1.0, 179.0) var assist_arc_degrees := 90.0
## Preserve the original test target geometry while enlarging attack tolerance.
@export var target_radius_m := 0.16
## Both sector and swept sphere reject target centers too far behind sampled mouth.
@export var mouth_rear_tolerance_m := 0.25
