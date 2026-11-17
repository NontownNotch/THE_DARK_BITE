class_name AnimalAnimationSettings
extends Resource
## E transition proposals, seconds. P06 experiment only; no invulnerability.
@export var start_blend_s: float = 0.12
@export var gait_blend_s: float = 0.18
@export var stop_blend_s: float = 0.15
@export var turn_blend_s: float = 0.10
@export var wade_blend_s: float = 0.25
@export var swim_blend_s: float = 0.30
@export var dive_blend_s: float = 0.25
@export var action_blend_s: float = 0.04
@export var hurt_blend_s: float = 0.06
@export var death_blend_s: float = 0.08
@export var bank_blend_s: float = 0.20
@export var turn_idle_threshold_radps: float = 0.05
## Initial viewing direction; orbit distance/zoom is fitted to the selected rig.
@export var preview_camera_position_m := Vector3(4, 1.5, 3)
@export var preview_sun_degrees := Vector3(-55, -25, 0)
@export_group("Adaptive support gait (Hz / m / ratios)")
@export var gait_preferred_cadence_hz: float = 2.5
@export var gait_support_fraction: float = 0.55
@export var gait_reach_ratio: float = 0.94
@export var gait_foot_lift_m: float = 0.04
@export var foot_sole_clearance_m: float = 0.025
@export var foot_probe_distance_m: float = 0.75
@export_group("P06 walk / simulated surface water")
@export var walk_speed_mps: float = 0.7
@export var walk_cadence_hz: float = 1.25
@export var swim_water_level_m: float = 0.35
@export var swim_axis_depth_m: float = 0.025
@export var swim_surface_color := Color(0.02, 0.25, 0.32, 0.45)
## P06 skin-rest nose tip calibrated offline; head-only surface alignment.
@export var swim_snout_tip_model_m := Vector3(-0.07709823, 0.39817619, -1.4000001)
@export var swim_head_max_pitch_rad: float = 0.35
@export_group("Local pose limits (radians)")
@export var look_yaw_limit_rad: float = 0.45
@export var look_pitch_limit_rad: float = 0.25
@export var idle_jaw_open_rad: float = 0.35
