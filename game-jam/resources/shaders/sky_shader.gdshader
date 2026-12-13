shader_type sky;

uniform vec3 color1 : source_color = vec3(0.4, 0.3, 0.9);
uniform vec3 color2 : source_color = vec3(0.7, 0.15, 0.2);
uniform vec3 outline_color : source_color = vec3(0.05, 0.03, 0.08);

uniform float speed_ratio : hint_range(0.0, 1.0) = 0.0;
uniform float noise_scale = 2.5;
uniform float flow_speed = 0.3;
uniform float steps = 3.0;
uniform float outline_thickness : hint_range(0.0, 0.25) = 0.06;
uniform float sky_phase = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);

	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));

	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void sky() {
	vec2 sky_uv = EYEDIR.xz / (abs(EYEDIR.y) + 0.25);
	vec2 drift = vec2(sky_phase, sky_phase * 0.6);

	float n = value_noise(sky_uv * noise_scale + drift);

	// Quantize noise into cartoon bands
	float band_pos = n * steps;
	float band_id = floor(band_pos) / max(steps - 1.0, 1.0);
	vec3 base_col = mix(color1, color2, clamp(band_id + speed_ratio * 0.2, 0.0, 1.0));

	// Thick outline near cell/band edges using fractional distance to boundary
	float edge_dist = min(fract(band_pos), 1.0 - fract(band_pos));
	float outline_mask = 1.0 - smoothstep(0.0, outline_thickness, edge_dist);

	COLOR = mix(base_col, outline_color, outline_mask);
}