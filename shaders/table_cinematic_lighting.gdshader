shader_type canvas_item;
render_mode unshaded;

uniform float exposure : hint_range(0.8, 1.4) = 1.06;
uniform float center_lift : hint_range(0.0, 0.35) = 0.14;
uniform float edge_falloff : hint_range(0.0, 0.35) = 0.16;
uniform vec2 key_light_pos = vec2(0.50, 0.38);
uniform float key_light_radius : hint_range(0.2, 1.2) = 0.58;
uniform vec3 key_tint : source_color = vec3(1.0, 0.95, 0.84);
uniform float felt_saturation : hint_range(0.6, 1.4) = 1.08;
uniform vec3 shadow_tint : source_color = vec3(0.02, 0.05, 0.04);

void fragment() {
	vec4 source = COLOR;
	// Elliptical overhead lantern spotlight centered over the table compass
	vec2 light_delta = (UV - key_light_pos) * vec2(0.86, 1.12);
	float light_dist = length(light_delta) / max(0.001, key_light_radius);
	float key_glow = smoothstep(1.15, 0.0, light_dist);
	float key_core = key_glow * key_glow;
	float center_light = key_core * center_lift;

	// Subtle radial velvet vignette framing the rosewood border
	vec2 centered = (UV - vec2(0.50, 0.50)) * vec2(0.92, 1.06);
	float vignette = smoothstep(0.32, 0.84, length(centered)) * edge_falloff;

	// Subtle directional top-down studio grazing light across the jade baize
	float grazing = (1.0 - UV.y) * 0.035;

	vec3 lit = source.rgb * exposure;
	// Luminance-preserving saturation richness for jade velvet
	float luma = dot(lit, vec3(0.2126, 0.7152, 0.0722));
	lit = mix(vec3(luma), lit, felt_saturation);
	// Warm lantern highlight in the playing zone
	lit *= mix(vec3(1.0), key_tint, center_light * 1.15);
	lit *= 1.0 + center_light + grazing;
	// Rich jade-ink corner falloff instead of dull gray darkening
	lit = mix(lit, shadow_tint, vignette * 0.42);
	lit *= 1.0 - vignette * 0.55;

	COLOR = vec4(clamp(lit, 0.0, 1.0), source.a);
}
