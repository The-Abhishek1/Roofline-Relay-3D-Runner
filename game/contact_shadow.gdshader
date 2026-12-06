shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;

uniform float opacity = 0.50;

void fragment() {
	vec2 centered = (UV - vec2(0.5)) * 2.0;
	ALBEDO = vec3(0.025, 0.023, 0.049);
	ALPHA = (1.0 - smoothstep(0.14, 1.0, dot(centered, centered))) * opacity;
}
