shader_type spatial;
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 haze : source_color = vec4(0.25, 0.34, 0.43, 1.0);
uniform float waterline;
uniform float density;
uniform float drift;
uniform float light_gap;
uniform vec2 heading;

varying vec3 local_position;
varying vec3 world_position;
varying vec3 camera_in_volume;

void vertex() {
	local_position = VERTEX;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	camera_in_volume = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 ray = local_position - camera_in_volume;
	float a = dot(ray, ray);
	float b = dot(camera_in_volume, ray);
	float disc = b * b - a * (dot(camera_in_volume, camera_in_volume) - 1.0);
	if (disc <= 0.0) {
		discard;
	}
	float root = sqrt(disc);
	float near_edge = max(0.0, (-b - root) / a);
	float far_edge = min(1.0, (-b + root) / a);
	vec3 world_ray = world_position - CAMERA_POSITION_WORLD;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, texture(scene_depth, SCREEN_UV).r);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ndc.z = ndc.z * 2.0 - 1.0;
#endif
	vec4 hit = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 world_hit = (INV_VIEW_MATRIX * vec4(hit.xyz / hit.w, 1.0)).xyz;
	float ray_sq = dot(world_ray, world_ray);
	far_edge = min(far_edge, dot(world_hit - CAMERA_POSITION_WORLD, world_ray) / ray_sq);
	// Water is transparent. Clip the layer at the visible water plane as well.
	if (world_ray.y < -0.0001 && CAMERA_POSITION_WORLD.y > waterline) {
		far_edge = min(far_edge, (waterline - CAMERA_POSITION_WORLD.y) / world_ray.y);
	}
	if (far_edge <= near_edge) {
		discard;
	}
	float distance_in_mist = (far_edge - near_edge) * sqrt(ray_sq);
	vec2 across = vec2(-heading.y, heading.x);
	float moved_down = dot(CAMERA_POSITION_WORLD.xz, heading) - TIME * drift * dot(heading, heading);
	float moved_across = dot(CAMERA_POSITION_WORLD.xz, across);
	vec2 braid_phase = vec2(0.63 * moved_across + 0.29 * moved_down,
		0.63 * dot(world_ray.xz, across) + 0.29 * dot(world_ray.xz, heading));
	vec2 sheet_phase = vec2(0.79 * moved_down - 1.37 * CAMERA_POSITION_WORLD.y,
		0.79 * dot(world_ray.xz, heading) - 1.37 * world_ray.y);
	float moisture = 0.0;
	float scattering = 0.0;
	for (int i = 0; i < 4; i++) {
		float t = mix(near_edge, far_edge, (float(i) + 0.5) / 4.0);
		vec3 p = camera_in_volume + ray * t;
		float braid = sin(braid_phase.x + braid_phase.y * t);
		float sheet = sin(sheet_phase.x + sheet_phase.y * t + braid);
		float edge = 1.0 - smoothstep(0.10, 1.0, dot(p, p));
		float air = edge * (0.42 + 0.58 * smoothstep(-0.74, 0.88, sheet));
		float gap = max(0.0, 1.0 - abs(p.x - 0.42 * p.z));
		float gap_squared = gap * gap;
		float glint = light_gap * gap_squared * gap_squared * gap;
		glint *= smoothstep(0.24, 0.95, sheet);
		moisture += air * mix(1.0, glint, light_gap);
		scattering += air * glint;
	}
	float warmth = scattering / max(moisture, 0.001);
	ALBEDO = mix(haze.rgb, haze.rgb * 0.70 + vec3(0.16, 0.082, 0.034), warmth * 0.72);
	ALPHA = min(0.22, 1.0 - exp(-density * distance_in_mist * moisture * 0.25));
}
