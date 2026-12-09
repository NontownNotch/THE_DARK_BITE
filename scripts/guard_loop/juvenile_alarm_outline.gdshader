shader_type canvas_item;
render_mode unshaded;

#include "res://resources/ui/crt_scanlines.gdshaderinc"

uniform vec4 outline_color : source_color = vec4(1.0, 0.42, 0.08, 1.0);
uniform float width_px = 2.0;

vec4 neighbor_alpha(sampler2D mask, vec2 uv, vec2 offset) {
	return vec4(
		texture(mask, uv + vec2(offset.x, 0.0)).a,
		texture(mask, uv - vec2(offset.x, 0.0)).a,
		texture(mask, uv + vec2(0.0, offset.y)).a,
		texture(mask, uv - vec2(0.0, offset.y)).a);
}

void fragment() {
	vec2 pixel = fwidth(UV);
	float center = texture(TEXTURE, UV).a;
	vec4 neighbors = neighbor_alpha(TEXTURE, UV, pixel * width_px);
	float core = max(0.0, max(max(neighbors.x, neighbors.y), max(neighbors.z, neighbors.w)) - center);
	vec4 spread = neighbor_alpha(TEXTURE, UV, pixel * (width_px + 2.0));
	float halo = max(0.0, dot(spread, vec4(0.25)) - center) * 0.60;

	float scan = crt_scanline(FRAGCOORD.y, 4.0) * 0.30;
	float grain = crt_grain(floor(FRAGCOORD.xy)) * 0.06;
	vec3 phosphor = mix(outline_color.rgb, vec3(1.0), 0.14 * core);
	vec3 color = clamp(phosphor * (1.0 - scan + grain), vec3(0.0), vec3(1.0));
	COLOR = vec4(color, outline_color.a * mix(halo, 1.0, core));
}
