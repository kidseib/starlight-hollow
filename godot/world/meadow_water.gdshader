shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.30, 0.72, 0.74, 0.72);
uniform vec4 deep_color : source_color = vec4(0.10, 0.33, 0.45, 0.82);
uniform float wave_scale = 18.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float ripple = sin(UV.x * wave_scale + TIME * 0.8) * 0.5 + sin(UV.y * wave_scale * 1.3 - TIME * 0.65) * 0.5;
	float glint = pow(max(0.0, ripple), 5.0);
	vec3 color = mix(shallow_color.rgb, deep_color.rgb, smoothstep(0.2, 1.0, radius));
	color += glint * 0.10;
	ALBEDO = color;
	ALPHA = mix(shallow_color.a, deep_color.a, smoothstep(0.0, 0.9, radius));
	ROUGHNESS = 0.10;
	SPECULAR = 0.85;
	EMISSION = vec3(0.035, 0.12, 0.10) + glint * vec3(0.10, 0.14, 0.10);
}
