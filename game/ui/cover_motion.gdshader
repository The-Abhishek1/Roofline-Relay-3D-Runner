shader_type canvas_item;
render_mode unshaded;

uniform float motion = 1.0;

void fragment() {
	float clock = TIME * motion;
	vec2 drift = vec2(sin(clock * 0.65), cos(clock * 0.54) - 0.4) * 0.015 * motion;
	vec2 image_uv = (UV - vec2(0.5)) * (1.0 - motion * 0.035) + vec2(0.5) + drift;
	vec4 image = texture(TEXTURE, image_uv);
	float diagonal = UV.y * 22.0 + UV.x * 5.0;
	float row = floor(diagonal);
	float offset = fract(sin(row * 23.73) * 517.2);
	float streak = (1.0 - smoothstep(0.005, 0.032, abs(fract(diagonal) - 0.5)))
		* (1.0 - smoothstep(0.023, 0.075, abs(fract(UV.x + clock * 0.45 + offset) - 0.5)));
	float edge = smoothstep(0.14, 0.49, abs(UV.x - 0.5));
	float glow = streak * edge * smoothstep(0.19, 0.42, UV.y) * (1.0 - smoothstep(0.64, 0.81, UV.y));
	COLOR = vec4(image.rgb + vec3(0.86, 1.0, 0.48) * glow * motion * 0.22, image.a);
}
