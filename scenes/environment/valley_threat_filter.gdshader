shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(0.88, 0.34, 0.08, 1.0);
uniform float waterline_y;
// World XZ, radius in meters, and current alarm opacity.
uniform vec4 regions[24];
uniform int region_count = 0;
const float CORE_RADIUS_SQUARED = 0.18;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float depth = texture(scene_depth, SCREEN_UV).r;
	if (depth <= 0.000001) {
		discard;
	}
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ndc.z = ndc.z * 2.0 - 1.0;
#endif
	vec4 hit = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 point = (INV_VIEW_MATRIX * vec4(hit.xyz / hit.w, 1.0)).xyz;
	if (point.y < waterline_y) {
		// Transparent water leaves the bed in the depth texture. Use the water hit.
		vec4 near_hit = INV_PROJECTION_MATRIX * vec4(ndc.xy, 1.0, 1.0);
		vec3 near_point = (INV_VIEW_MATRIX * vec4(near_hit.xyz / near_hit.w, 1.0)).xyz;
		if (near_point.y > waterline_y) {
			float fraction = (near_point.y - waterline_y) / (near_point.y - point.y);
			point = mix(near_point, point, fraction);
		}
	}

	float opacity = 0.0;
	for (int index = 0; index < region_count; index++) {
		vec4 region = regions[index];
		vec2 offset = (point.xz - region.xy) / region.z;
		float coverage = 1.0 - smoothstep(CORE_RADIUS_SQUARED, 1.0, dot(offset, offset));
		// Blend neighboring regions through their shared feathered edges.
		opacity += (1.0 - opacity) * region.w * coverage;
	}
	float low_canopy = 1.0 - smoothstep(7.0, 15.0, point.y - waterline_y);
	ALBEDO = tint.rgb;
	ALPHA = opacity * low_canopy;
}
