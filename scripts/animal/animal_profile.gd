class_name AnimalProfile
extends Resource
@export var species_id: StringName = &"caiman"
@export var capabilities: PackedStringArray = []
@export_group("Dimensions (m)")
## P00 mother logical dimensions preserved as experimental default.
@export var body_size_m := Vector3(1.6, 0.55, 2.8)
@export var head_extent_m := Vector3(0.7, 0.3, 0.8)
@export var tail_length_m: float = 1.4
@export var limb_size_m := Vector3(0.25, 0.3, 0.5)
@export var navigation_clearance_m: float = 0.0
@export var camera_offset_m := Vector3.ZERO
@export var feet_max_reach_m: float = 0.0
@export_group("LandMotion (m/s)")
## Same starting proposal as old Mother.move_speed; not a production override.
@export var requested_speed_mps: float = 3.0
## Empty = exact production Mother exported defaults; no duplicate seed table.
@export var main_movement_overrides: Dictionary = {}
## P05 experimental seeds; old requested_speed remains unchanged for all species.
@export var acceleration_mps2: float = 1.8
@export var braking_mps2: float = 2.8
@export var burst_speed_mps: float = 4.5
@export var burst_duration_s: float = 0.6
@export var burst_recovery_s: float = 1.2
@export_group("Body physics (m / s / radians)")
@export var gravity_mps2: float = 9.8
@export var max_slope_rad: float = 0.785398
@export var floor_snap_m: float = 0.15
@export var collision_margin_m: float = 0.001
@export var rotation_sweep_step_m: float = 0.025
## Input-directed contact release, not free-space strafing or teleportation.
@export var contact_release_speed_mps: float = 0.8
@export_group("Local avoidance (Mother baseline; m / s / rad)")
@export var avoidance_enabled := true
@export var look_ahead_m: float = 1.5
@export var anticipation_s: float = 0.9
@export var avoidance_angle_rad: float = 0.8
@export var avoidance_turn_limit_rad: float = 0.8
@export var avoidance_min_speed_ratio: float = 0.4
@export var avoidance_samples: int = 8
@export var corner_release_distance_m: float = 0.25
@export_group("Motion feedback (proxy only; m / s / rad)")
@export var gait_reference_speed_mps: float = 1.5
@export var gait_cycle_s: float = 1.0
@export var gait_swing_rad: float = 0.35
@export var gait_min_rate: float = 0.65
@export var gait_max_rate: float = 1.45
@export var motion_idle_speed_mps: float = 0.1
@export var movement_noise_radius_m: float = 8.0
@export var movement_noise_interval_s: float = 0.4
@export_group("WaterMotion")
## Empty groups are unavailable, not implicit movement defaults.
@export var water_motion: Dictionary = {}
@export_group("Turn")
@export var turn_rules: Dictionary = {}
@export var turn_speed_radps: float = 1.134464
@export var turn_accel_radps2: float = 3.403392
@export var turn_brake_radps2: float = 4.537856
@export var min_turn_radius_m: float = 2.5
@export var pivot_speed_mps: float = 0.15
@export var braking_angle_rad: float = 1.570796
@export_group("Animation")
@export var rig_map: AnimalRigMap
@export var animation_set: AnimalAnimationSet
@export_group("Combat")
@export var attack_profile: AnimalAttackProfile
@export_group("Interaction")
@export var interaction_profile: AnimalInteractionProfile
@export_group("Debug")
@export var placeholder_color := Color(0.03, 0.28, 0.34)

## Derived transverse half-width and longitudinal length; never a second default.
var body_radius_m: float:
	get:
		return body_size_m.x / 2.0
var body_length_m: float:
	get:
		return body_size_m.z
