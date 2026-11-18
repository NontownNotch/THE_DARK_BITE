extends PhysicalBone3D

var settings: Resource
var water_settings: AnimalWaterSettings
var water_height_m: Variant
var radius_m := 0.0

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if water_height_m != null and water_settings.float_fraction > 0.0:
		_apply_buoyancy(state, float(water_height_m))
	state.linear_velocity = state.linear_velocity.limit_length(settings.death_speed_mps)
	state.angular_velocity = state.angular_velocity.limit_length(settings.death_spin_radps)

func _apply_buoyancy(state: PhysicsDirectBodyState3D, surface_m: float) -> void:
	var y := state.transform.origin.y
	var diameter := 2.0 * radius_m
	var immersed := clampf((surface_m - y + radius_m) / diameter, 0.0, 1.0)
	if immersed <= 0.0:
		return
	var fraction := water_settings.float_fraction
	var target_y := surface_m + radius_m - diameter * fraction
	var force_per_mass := -state.total_gravity.y * immersed / fraction
	force_per_mass += (target_y - y) * water_settings.spring_per_s2 * immersed
	var wet_step := immersed * state.step
	var lateral := exp(-water_settings.lateral_damping_per_s * wet_step)
	var vertical := exp(-water_settings.vertical_damping_per_s * wet_step)
	var velocity := state.linear_velocity * Vector3(lateral, vertical, lateral)
	velocity.y += force_per_mass * state.step
	state.linear_velocity = velocity
	state.angular_velocity *= lateral
