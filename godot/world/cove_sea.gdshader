shader_type spatial;
render_mode unshaded, cull_disabled;

// 360: the Cove sea, tuned toward the 356 look without the lit PBR cost.
// Unshaded (no lighting or specular pass). Crossed ripples (two sines moving
// against each other), a slow swell and a wider specular-style glint bring back
// the 356 texture. Per-channel gains match the lit base colour, and a cheap
// grazing-angle (Fresnel) sky tint brings back the brighter 356 mid and far
// water. The mesh carries the shore-to-horizon colour bands as vertex colours
// (pale foam, shallow turquoise, teal, deep blue). Fog and exposure untouched.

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
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	vec3 base = sea_color * vec3(1.29, 1.23, 1.085) * (0.94 + swell * 0.08);
	ALBEDO = base + glint * vec3(0.18, 0.24, 0.23) + fresnel * vec3(0.145, 0.16, 0.09);
}
