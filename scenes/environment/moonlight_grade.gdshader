shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scene_color : hint_screen_texture, filter_nearest, repeat_disable;
uniform float strength : hint_range(0.0, 1.0) = 0.24;

void fragment() {
	vec3 source = texture(scene_color, SCREEN_UV).rgb;
	float luminance = dot(source, vec3(0.2126, 0.7152, 0.0722));
	float level = 0.86 * pow(luminance, 1.14);
	// Deep teal in shadows, shifting toward blue where the sky lights the scene.
	vec3 shadow_tint = vec3(0.30, 0.88, 1.33);
	vec3 sky_tint = vec3(0.12, 0.88, 1.53);
	vec3 moonlight = level * mix(shadow_tint, sky_tint, smoothstep(0.03, 0.32, luminance));

	float red_over_blue = source.r - source.b;
	float red_over_green = source.r - source.g;
	float warmth = smoothstep(0.0, 0.20, red_over_blue)
		* smoothstep(-0.025, 0.08, red_over_green);
	// Cool the sunset midtones, then taper the extra grade off in saturated orange light.
	float warm_midtones = smoothstep(0.0, 0.075, red_over_blue)
		* (1.0 - smoothstep(0.11, 0.23, red_over_blue))
		* smoothstep(0.0, 0.025, red_over_green);
	float blend = min(1.0, strength * (1.0 - 0.85 * warmth + 0.75 * warm_midtones));
	COLOR = vec4(mix(source, moonlight, blend), 1.0);
}
