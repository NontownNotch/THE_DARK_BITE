class_name AnimalWaterSettings
extends Resource
## P07 experimental SI seeds. Shared Resource is read-only at runtime.
@export var enter_fraction: float = 0.55
@export var exit_fraction: float = 0.35
@export var enter_s: float = 0.15
@export var exit_s: float = 0.20
@export var spring_per_s2: float = 18.0
@export var vertical_damping_per_s: float = 8.0
@export var vertical_limit_mps: float = 1.5
@export var lateral_damping_per_s: float = 4.0
@export var acceleration_mps2: float = 2.0
@export var speed_mps: float = 2.6
@export var turn_speed_radps: float = 0.8
@export var turn_accel_radps2: float = 2.0
@export var float_fraction: float = 0.65
@export var blend_s: float = 0.30
@export var bottom_range_m: float = 8.0
@export var bank_reach_m: float = 1.0
@export var bank_rise_m: float = 0.6
@export var bank_speed_mps: float = 1.0
@export var bank_timeout_s: float = 5.0
@export var bank_stable_s: float = 0.2
@export var bank_retry_s: float = 0.5
@export var bank_arrival_m: float = 0.1
