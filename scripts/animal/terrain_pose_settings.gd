extends Resource

@export_group("Procedural layers")
@export var feet_enabled := true
@export var body_enabled := true
@export var look_enabled := true
@export var tail_enabled := true
@export_group("Body tilt (rad)")
@export_range(0.0, 0.5) var max_body_tilt_rad := 0.14
@export_group("Tail (rad / rad per second / m / s)")
@export_range(0.0, 1.0) var max_tail_bend_rad := 0.32
@export_range(0.1, 10.0) var tail_rate_radps := 2.0
@export_range(1.0, 100.0) var distant_tail_m := 24.0
@export_range(0.0, 1.0) var distant_tail_period_s := 0.12
@export_group("Death physics (deg / m per second / rad per second)")
@export var death_physics_enabled := true
@export_range(1.0, 90.0) var death_joint_span_deg := 22.0
@export_range(0.1, 10.0) var death_speed_mps := 2.5
@export_range(0.1, 10.0) var death_spin_radps := 3.0
