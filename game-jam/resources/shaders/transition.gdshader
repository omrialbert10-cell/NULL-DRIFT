shader_type canvas_item;

uniform float radius : hint_range(0.0, 1.5) = 1.5;
uniform vec2 center = vec2(0.5, 0.5);   // in UV space (0..1)
uniform vec4 color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	// Correct for aspect ratio so the circle isn't an ellipse
	float aspect =  SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = (UV - center) * vec2(aspect, 1.0);

	float dist = length(p);

	// 0 inside the circle (transparent), 1 outside (solid color).
	// The tiny range gives a bit of anti-aliasing but still looks hard-edged.
	float mask = smoothstep(radius, radius + 0.002, dist);

	COLOR = vec4(color.rgb, color.a * mask);
}