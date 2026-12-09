shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D ground_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_scale = 34.0;
uniform float detail_strength = 0.34;
uniform float macro_scale = 6.0;
// The floor must not be the brightest surface in the frame (look pass 138).
// ground_tint holds it below the sky and the trees, and the macro patch gives
// a value that changes over a few metres, so the sheet has a pattern.
uniform float ground_tint = 0.84;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = texture(ground_texture, UV).rgb;
	vec3 detail = texture(detail_texture, UV * detail_scale).rgb;
	float d = (detail.r + detail.g * 0.7) * 0.5;
	float macro = texture(detail_texture, world_position.xz * 0.018).r;
	float patch = mix(0.80, 1.08, macro);
	ALBEDO = base * (0.70 + d * detail_strength * 0.55) * patch * ground_tint;
	ROUGHNESS = 0.94;
	SPECULAR = 0.04;
}
