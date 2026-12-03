shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D ground_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_scale = 34.0;
uniform float detail_strength = 0.34;
uniform float macro_scale = 6.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = texture(ground_texture, UV).rgb;
	vec3 detail = texture(detail_texture, UV * detail_scale).rgb;
	float d = (detail.r + detail.g * 0.7) * 0.5;
	ALBEDO = base * (0.70 + d * detail_strength * 0.55);
	ROUGHNESS = 0.94;
	SPECULAR = 0.04;
}
