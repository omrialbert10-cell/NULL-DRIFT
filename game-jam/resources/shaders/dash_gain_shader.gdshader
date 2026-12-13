shader_type canvas_item;

uniform sampler2D source_texture : source_color;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 tex_color = texture(source_texture, UV);
	COLOR = vec4(tex_color.rgb, tex_color.a * alpha);
}