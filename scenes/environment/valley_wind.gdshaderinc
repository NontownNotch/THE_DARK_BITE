uniform vec2 weather_wind = vec2(0.0, -1.0);
uniform float wind_exposure = 0.0;

// A front moves along the reach. Adjusting the lag gives leaves and water
// different responses to the same gust, including across the joined river.
float river_gust(vec2 point, vec2 heading, float elapsed, float lag) {
	float front = dot(point, heading) * 0.17 - (elapsed - lag) * 0.70;
	return smoothstep(-0.55, 0.92, 0.78 * sin(front) + 0.22 * sin(front * 1.83 + 1.7));
}

vec3 wind_displacement(vec3 vertex, mat4 model, float trunk_weight, float tip,
		float tip_travel, float lag, float sag) {
	vec3 point = (model * vec4(vertex, 1.0)).xyz;
	float front = river_gust(point.xz, weather_wind, TIME, 0.0);
	float response = river_gust(point.xz, weather_wind, TIME, lag);
	float recoil = river_gust(point.xz, weather_wind, TIME, lag + 0.38) - response;
	float travel = 0.38 * front * trunk_weight + tip_travel * (response - 0.36 * recoil) * tip;
	vec3 shift = vec3(weather_wind.x * travel * wind_exposure,
		-0.045 * front * trunk_weight * wind_exposure - sag * tip * (0.55 + 0.45 * response),
		weather_wind.y * travel * wind_exposure);
	return inverse(mat3(model)) * shift;
}
