shader_type spatial;
render_mode cull_disabled;
uniform vec4 deep : source_color = vec4(0.13, 0.27, 0.46, 1.0);
uniform vec4 gleam : source_color = vec4(0.58, 0.82, 0.82, 1.0);
varying vec3 world_point;

void vertex() {
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_point.xz * 1.35;
	float ripples = sin(p.x * 2.7 + sin(p.y * 2.0 + TIME * 0.32) + TIME * 0.7);
	ripples *= cos(p.y * 2.1 - p.x + TIME * 0.35);
	float veins = smoothstep(0.48, 0.82, ripples);
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	ALBEDO = mix(deep.rgb, gleam.rgb, veins * 0.52 + rim * 0.35);
	EMISSION = gleam.rgb * (0.08 + veins * 0.14);
	ROUGHNESS = 0.22;
	METALLIC = 0.23;
}
