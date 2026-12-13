shader_type spatial;

uniform sampler2D arrow_tex : source_color, filter_nearest, repeat_enable;
uniform vec2 scroll_speed = vec2(0.0, -3.0);
uniform vec2 uv_scale = vec2(1.0, 1.0);

void fragment() {
	vec2 scrolled_uv = UV * uv_scale + scroll_speed * TIME;
	ALBEDO = texture(arrow_tex, scrolled_uv).rgb;
}