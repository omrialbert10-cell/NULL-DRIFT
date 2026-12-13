shader_type spatial;

uniform sampler2D brick_tex : source_color, filter_nearest, repeat_enable;
uniform float brick_scale = 0.25; // Higher = more repeats per meter; lower = larger bricks

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 blend = abs(world_nrm);
	blend /= max(blend.x + blend.y + blend.z, 0.0001);

	vec3 x_sample = texture(brick_tex, world_pos.zy * brick_scale).rgb;
	vec3 y_sample = texture(brick_tex, world_pos.xz * brick_scale).rgb;
	vec3 z_sample = texture(brick_tex, world_pos.xy * brick_scale).rgb;

	ALBEDO = x_sample * blend.x + y_sample * blend.y + z_sample * blend.z;
}