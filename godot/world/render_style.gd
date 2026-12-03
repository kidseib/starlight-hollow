class_name RenderStyle
extends RefCounted

## Shared, deliberately simple look for every island. Advanced effects are
## switched off here and can be reintroduced behind their own module later.

const AMBIENT_ENERGY := 0.78
const SKY_CONTRIBUTION := 0.34
const EXPOSURE := 1.02
const CONTRAST := 1.0
const SATURATION := 1.04
const FOG_DENSITY_MEADOW := 0.0004
const FOG_DENSITY_ISLAND := 0.0008
const SHADOW_DISTANCE := 48.0
const SHADOW_BLUR := 4.2
const SUN_ANGULAR := 3.2

static var _shadow_shader: Shader
static var _shadow_material: ShaderMaterial


static func apply_environment(environment: Environment, meadow: bool, horizon: Color) -> void:
        environment.background_energy_multiplier = 0.82 if meadow else 0.84
        environment.ambient_light_energy = AMBIENT_ENERGY
        environment.ambient_light_sky_contribution = SKY_CONTRIBUTION
        environment.reflected_light_source = 2
        environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
        environment.tonemap_exposure = EXPOSURE
        environment.adjustment_enabled = false
        environment.adjustment_brightness = 1.0
        environment.adjustment_contrast = CONTRAST
        environment.adjustment_saturation = SATURATION
        environment.fog_enabled = false
        environment.fog_light_color = horizon
        environment.fog_density = FOG_DENSITY_MEADOW if meadow else FOG_DENSITY_ISLAND
        environment.fog_sky_affect = 0.08
        environment.glow_enabled = false
        environment.ssao_enabled = false
        environment.ssil_enabled = false
        environment.sdfgi_enabled = false
        environment.volumetric_fog_enabled = false


static func apply_sun(sun: DirectionalLight3D, meadow: bool, hollow: bool, color: Color) -> void:
        sun.light_energy = 0.72 if hollow else (0.88 if meadow else 0.80)
        sun.light_color = color
        sun.light_angular_distance = SUN_ANGULAR
        sun.shadow_enabled = false
        sun.shadow_blur = SHADOW_BLUR
        sun.directional_shadow_max_distance = SHADOW_DISTANCE
        sun.directional_shadow_fade_start = 0.72


static func matte(color: Color, roughness := 0.94, emission := 0.0) -> StandardMaterial3D:
        var result := StandardMaterial3D.new()
        result.albedo_color = color
        result.roughness = roughness
        result.metallic = 0.0
        result.metallic_specular = 0.08
        if emission > 0.0:
                result.emission_enabled = true
                result.emission = color
                result.emission_energy_multiplier = emission
        return result


static func blob_shadow(parent: Node3D, radius: float, opacity := 0.22) -> MeshInstance3D:
        var plane := PlaneMesh.new()
        plane.size = Vector2(radius * 2.0, radius * 2.0)
        var shadow := MeshInstance3D.new()
        shadow.name = "ContactShadow"
        shadow.mesh = plane
        shadow.material_override = _shadow_surface(opacity)
        shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        shadow.position = Vector3(0, 0.018, 0)
        shadow.add_to_group("contact_shadow")
        parent.add_child(shadow)
        return shadow


static func _shadow_surface(opacity: float) -> ShaderMaterial:
        if _shadow_shader == null:
                _shadow_shader = Shader.new()
                _shadow_shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.16, 0.13, 0.20, 0.24);
void fragment() {
        float d = length(UV - vec2(0.5)) * 2.0;
        float soft = smoothstep(1.0, 0.08, d);
        ALBEDO = tint.rgb;
        ALPHA = tint.a * soft;
}
"""
        if _shadow_material == null:
                _shadow_material = ShaderMaterial.new()
                _shadow_material.shader = _shadow_shader
        var surface := _shadow_material.duplicate() as ShaderMaterial
        surface.set_shader_parameter("tint", Color(0.16, 0.13, 0.20, opacity))
        return surface
