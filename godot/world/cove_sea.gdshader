shader_type spatial;
render_mode unshaded, cull_disabled;

// 358: the Cove sea, tuned after the 357 audit. Unshaded (no PBR lighting or
// specular pass) with one ripple sine instead of three sines plus glint and
// emission. The mesh carries the shore-to-horizon colour bands as vertex
// colours (pale foam, shallow turquoise, teal, deep blue); the factor keeps
// the same brightness the lit 356 shader showed under the Low preset. It never
// changes fog or exposure.

varying vec3 sea_color;
varying vec3 world_point;

void vertex() {
	sea_color = COLOR.rgb;
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ripple = sin(world_point.x * 0.42 + world_point.z * 0.37 + TIME * 0.55);
	float glint = smoothstep(0.78, 0.99, ripple);
	vec3 base = sea_color * (1.12 + ripple * 0.05);
	ALBEDO = base + glint * vec3(0.07, 0.10, 0.10);
}
