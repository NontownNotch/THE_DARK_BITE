class_name AnimalAttackProfile
extends Resource
## Data interface only. No attack windows/damage are invented in P01.
@export var action_id: StringName = &"None"
@export var phases_seconds: PackedFloat32Array = []
@export var trajectory_meters: PackedVector3Array = []
@export var hit_rules: Dictionary = {}
@export var cancel_rules: PackedStringArray = []
## P06 optional port; phases_seconds = windup/active/recovery durations.
@export var water_action_id: StringName = &"None"
## Normalized trajectory knots AFTER windup; positions are cumulative actor metres.
@export var trajectory_phases: PackedFloat32Array = []
@export var water_trajectory_meters: PackedVector3Array = []

func duration_seconds() -> float:
	var total := 0.0
	for seconds in phases_seconds:
		total += seconds
	return total

func apply_timing(metadata: Dictionary) -> void:
	if phases_seconds.size() != 3:
		return
	for alias in [action_id, water_action_id]:
		if not metadata.clips.has(str(alias)):
			continue
		var spec: Dictionary = metadata.clips[str(alias)]
		spec["duration_s"] = duration_seconds()
		spec["charge_s"] = float(phases_seconds[0])
		spec["close_s"] = float(phases_seconds[0] + phases_seconds[1])
		spec["markers_s"] = {"active_start": spec.charge_s, "active_end": spec.close_s, "recovery_end": spec.duration_s}

func valid() -> bool:
	if phases_seconds.size() != 3 or trajectory_phases.size() < 2:
		return false
	var water_points := trajectory_for(true)
	if trajectory_meters.size() != trajectory_phases.size() or water_points.size() != trajectory_phases.size():
		return false
	if phases_seconds[0] <= 0 or phases_seconds[1] <= 0 or phases_seconds[2] <= 0:
		return false
	if trajectory_phases[0] != 0 or trajectory_phases[-1] != 1:
		return false
	for index in range(1, trajectory_phases.size()):
		if trajectory_phases[index] <= trajectory_phases[index - 1]:
			return false
	return trajectory_meters[0].is_zero_approx() and water_points[0].is_zero_approx() and is_zero_approx(water_points[-1].y)

func trajectory_for(water: bool) -> PackedVector3Array:
	return water_trajectory_meters if water and not hit_rules.get("reuse_land_trajectory_on_surface", false) else trajectory_meters

func sample_trajectory(time_s: float, water: bool) -> Vector3:
	var points := trajectory_for(water)
	var phase := clampf((time_s - phases_seconds[0]) / (duration_seconds() - phases_seconds[0]), 0.0, 1.0)
	for index in range(trajectory_phases.size() - 1):
		if phase <= trajectory_phases[index + 1]:
			var weight := inverse_lerp(trajectory_phases[index], trajectory_phases[index + 1], phase)
			return points[index].lerp(points[index + 1], smoothstep(0, 1, weight))
	return points[-1]
