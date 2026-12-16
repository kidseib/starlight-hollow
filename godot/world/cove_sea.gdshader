shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// 356: the Cove sea. The mesh carries the shore-to-horizon colour bands as
// vertex colours (pale foam, shallow turquoise, teal, deep blue), so the
// shallow water reads as sea and not as sky. This shader only adds a slow
// swell and a small glint; it never changes fog or exposure.

varying vec3 sea_color;
varying vec3 world_point;

void vertex() {
	sea_color = COLOR.rgb;
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ripple = sin(world_point.x * 0.42 + TIME * 0.55) * 0.5
		+ sin(world_point.z * 0.37 - TIME * 0.42) * 0.5;
	float glint = smoothstep(0.55, 0.95, ripple);
	float swell = sin(world_point.x * 0.11 + world_point.z * 0.09 + TIME * 0.25) * 0.5 + 0.5;
	vec3 base = sea_color * (0.94 + swell * 0.08);
	ALBEDO = base + glint * vec3(0.10, 0.14, 0.14);
	ROUGHNESS = 0.26;
	SPECULAR = 0.55;
	EMISSION = base * 0.05 + glint * vec3(0.04, 0.07, 0.07);
}
