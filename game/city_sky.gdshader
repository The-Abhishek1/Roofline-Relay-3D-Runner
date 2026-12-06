shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled;

uniform vec4 zenith : source_color = vec4(0.16, 0.19, 0.34, 1.0);
uniform vec4 horizon : source_color = vec4(0.91, 0.60, 0.45, 1.0);
uniform vec4 sun_color : source_color = vec4(1.0, 0.83, 0.59, 1.0);
uniform vec3 sun_direction = vec3(0.33, 0.12, -0.93);
uniform bool clouds_enabled = true;
uniform bool stars_enabled = false;

varying vec3 sky_ray;

void vertex() {
	sky_ray = VERTEX;
	vec4 clip = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX, 1.0);
	// Keep the backdrop behind distant geometry regardless of camera position.
	clip.z = (CLIP_SPACE_FAR + 0.00001) * clip.w;
	POSITION = clip;
}

float hash_value(vec2 point) {
	return fract(sin(dot(point, vec2(129.4, 311.7))) * 43758.5);
}

float sky_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 edge = fract(point);
	edge = edge * edge * (3.0 - 2.0 * edge);
	return mix(mix(hash_value(cell), hash_value(cell + vec2(1.0, 0.0)), edge.x),
		mix(hash_value(cell + vec2(0.0, 1.0)), hash_value(cell + vec2(1.0, 1.0)), edge.x), edge.y);
}

void fragment() {
	vec3 direction = normalize(sky_ray);
	float altitude = direction.y;
	float gradient = pow(clamp(altitude, 0.0, 1.0), 0.43);
	vec3 color = mix(horizon.rgb, zenith.rgb, gradient);
	color = mix(color, zenith.rgb * 0.72, smoothstep(0.0, 0.55, -altitude));

	float near_sun = dot(direction, normalize(sun_direction));
	float halo = pow(max(near_sun, 0.0), 20.0);
	float disc = smoothstep(0.9982, 0.9985, near_sun);
	color = mix(color, sun_color.rgb, halo * 0.33);
	color = mix(color, sun_color.rgb * 1.06, disc * 0.90);

	if (clouds_enabled) {
		vec2 cloud_position = vec2(atan(direction.x, -direction.z) * 7.0, altitude * 23.0);
		float layers = sky_noise(cloud_position) * 0.72 + sky_noise(cloud_position * 2.16 + 3.2) * 0.28;
		float clouds = smoothstep(0.47, 0.74, layers) * smoothstep(-0.03, 0.13, altitude);
		clouds *= 1.0 - smoothstep(0.39, 0.75, altitude);
		vec3 glaze = mix(zenith.rgb * 0.91, mix(horizon.rgb, sun_color.rgb, 0.6), 0.31 + halo * 0.5);
		color = mix(color, glaze, clouds * 0.63);
	}
	if (stars_enabled) {
		vec2 star_position = vec2(atan(direction.x, -direction.z), altitude) * vec2(112.0, 69.0);
		vec2 star_cell = floor(star_position);
		float star_id = hash_value(star_cell);
		vec2 center = vec2(hash_value(star_cell + vec2(1.0, 0.0)),
			hash_value(star_cell + vec2(0.0, 1.0))) * 0.48 + 0.24;
		float star = (1.0 - smoothstep(0.03, 0.088, length(fract(star_position) - center)))
			* step(0.974, star_id) * smoothstep(0.08, 0.25, altitude);
		color = mix(color, vec3(0.70, 0.85, 1.0), star * 0.56);
	}
	ALBEDO = color;
}
