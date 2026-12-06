shader_type spatial;

uniform vec4 surface_color : source_color = vec4(0.15, 0.19, 0.27, 1.0);
uniform bool detail_enabled = true;
uniform bool wet = false;
varying vec2 rooftop;

void vertex() {
	rooftop = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float grain(vec2 cell) {
	vec3 hash = fract(vec3(cell.xyx) * 0.1031);
	hash += dot(hash, hash.yzx + 33.33);
	return fract((hash.x + hash.y) * hash.z);
}

float surface_noise(vec2 at) {
	vec2 whole = floor(at);
	vec2 edge = smoothstep(0.0, 1.0, fract(at));
	return mix(mix(grain(whole), grain(whole + vec2(1.0, 0.0)), edge.x),
		mix(grain(whole + vec2(0.0, 1.0)), grain(whole + vec2(1.0, 1.0)), edge.x), edge.y);
}

void fragment() {
	vec3 color = surface_color.rgb;
	ROUGHNESS = 0.90;
	if (detail_enabled) {
		vec2 grit = rooftop * 48.0;
		float fade_out = 1.0 - smoothstep(0.3, 1.3, length(fwidth(grit)));
		float dust = (grain(floor(grit)) - 0.47) * fade_out;
		color *= 1.0 + dust * 0.20;
		vec2 surface_wear = rooftop * vec2(1.3, 0.30);
		float repair = step(0.31, grain(floor(surface_wear)));
		float edge = smoothstep(0.0, 0.11, fract(surface_wear.y));
		color *= mix(0.94, 1.06, mix(0.5, repair, edge));
		if (wet) {
			float pool = surface_noise(rooftop * vec2(1.7, 0.51));
			pool = pool * 0.82 + surface_noise(rooftop * 2.7) * 0.18;
			float puddle = smoothstep(0.59, 0.78, pool);
			color = mix(color, color * vec3(0.82, 0.97, 1.20), puddle * 0.81);
			ROUGHNESS = mix(0.73, 0.19, puddle);
		}
	}
	ALBEDO = color;
}
