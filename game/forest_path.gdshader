shader_type spatial;
render_mode cull_disabled;

uniform vec4 surface_color : source_color = vec4(0.27, 0.32, 0.22, 1.0);
uniform bool timber = false;
uniform bool detail_enabled = true;
varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec3 color = surface_color.rgb;
	if (timber) {
		float plank = floor(ground.y / 0.56);
		float seam = smoothstep(0.015, 0.10, fract(ground.y / 0.56));
		color *= mix(0.58, 0.93 + 0.16 * fract(sin(plank) * 713.14), seam);
	}
	if (detail_enabled) {
		vec2 cell = floor(ground * (timber ? vec2(16.0, 2.0) : vec2(7.0)));
		float variation = fract(sin(dot(cell, vec2(43.7, 25.1))) * 4792.41);
		color *= 0.92 + 0.15 * variation;
	}
	ALBEDO = color;
	ROUGHNESS = 0.91;
}
