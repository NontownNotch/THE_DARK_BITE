shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

#include "res://resources/ui/crt_scanlines.gdshaderinc"

uniform vec2 frame_size;
uniform float halo_margin;
uniform float fill_ratio;
uniform bool right_anchored_fill = false;
uniform vec4 frame_color : source_color;
uniform vec4 fill_color : source_color;
uniform vec4 track_color : source_color;

float rounded_box_distance(vec2 point, vec2 origin, vec2 size, float radius) {
	vec2 edge = abs(point - origin - size * 0.5) - size * 0.5 + radius;
	return length(max(edge, vec2(0.0))) + min(max(edge.x, edge.y), 0.0) - radius;
}

float coverage(float distance_to_edge, float aa) {
	return 1.0 - smoothstep(-aa, aa, distance_to_edge);
}

float phosphor_spread(float distance_to_beam, float width) {
	float offset = distance_to_beam / width;
	return exp(-0.5 * offset * offset);
}

void fragment() {
	vec2 p = UV * (frame_size + 2.0 * halo_margin) - halo_margin;
	float pixel_size = max(fwidth(p.x), fwidth(p.y));
	float frame_distance = rounded_box_distance(p, vec2(0.0), frame_size, 1.35);
	float track = coverage(frame_distance + 0.65, max(0.78, pixel_size * 0.58));

	// A focused phosphor trace with separate near and far light spread.
	float rim_distance = frame_distance + 0.70;
	float rim_core = phosphor_spread(rim_distance, max(0.69, pixel_size * 0.52));
	float rim_glow = 0.28 * phosphor_spread(rim_distance, 1.45)
		+ 0.12 * phosphor_spread(rim_distance, 3.65);

	vec2 inset = vec2(3.0, 3.5);
	vec2 fill_size = frame_size - inset * 2.0;
	fill_size.x *= fill_ratio;
	vec2 fill_origin = inset;
	if (right_anchored_fill) {
		fill_origin.x = frame_size.x - inset.x - fill_size.x;
	}
	float fill_distance = rounded_box_distance(p, fill_origin, fill_size, min(1.15, fill_size.x * 0.5));
	float fill_softness = max(1.02, pixel_size * 0.65);
	float fill_active = smoothstep(0.0, fill_softness * 2.0, fill_size.x);
	float fill = coverage(fill_distance, fill_softness) * fill_active;
	float fill_glow = 0.24 * phosphor_spread(max(fill_distance, 0.0), 1.85) * fill_active;
	float scan = crt_scanline(p.y, 3.0);
	float grain = crt_grain(floor(p));
	float fill_edge = phosphor_spread(fill_distance + 0.75, 0.82);
	vec3 phosphor = min(fill_color.rgb * (1.035 + 0.13 * fill_edge - 0.045 * scan + 0.025 * grain), vec3(1.0));
	vec3 slot = track_color.rgb * (1.0 - 0.10 * scan + 0.08 * grain);
	vec3 rim = mix(frame_color.rgb, fill_color.rgb, 0.14) * (1.0 + 0.02 * grain);

	vec4 light = mix(vec4(slot * track, track), vec4(frame_color.rgb, 1.0), rim_glow);
	light = mix(light, vec4(fill_color.rgb, 1.0), fill_glow);
	light = mix(light, vec4(phosphor, 1.0), fill);
	COLOR = mix(light, vec4(rim, 1.0), rim_core);
}
