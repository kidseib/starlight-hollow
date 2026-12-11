class_name RenderStyle
extends RefCounted

## Shared, deliberately simple look for every island. Advanced effects are
## switched off here and can be reintroduced behind their own module later.

const AMBIENT_ENERGY := 0.52
const SKY_CONTRIBUTION := 0.28
const EXPOSURE := 0.86
const CONTRAST := 1.0
const SATURATION := 1.04
const FOG_DENSITY_MEADOW := 0.0004
const FOG_DENSITY_ISLAND := 0.0008
const SHADOW_DISTANCE := 48.0
const SHADOW_BLUR := 4.2
const SUN_ANGULAR := 3.2

## 189, the second colour in the light. The sun is the warm key every hour
## authors; these two are the cool fill opposite it. A frame reads richer when
## the lit faces are warm and the shaded faces are cool, and the warm look is
## unchanged because neither of these touches the sun.
const FILL_COLOR := Color("#9fc4e8")
const FILL_ENERGY := 0.22
const FILL_PITCH := -34.0
const FILL_SWING := 148.0
const AMBIENT_FILL := Color("#8fb6d8")
const AMBIENT_FILL_MIX := 0.35

static var _shadow_shader: Shader
static var _shadow_material: ShaderMaterial


static func apply_environment(environment: Environment, meadow: bool, horizon: Color) -> void:
        environment.background_energy_multiplier = 0.82 if meadow else 0.84
        environment.ambient_light_energy = AMBIENT_ENERGY
        environment.ambient_light_sky_contribution = SKY_CONTRIBUTION
        environment.reflected_light_source = 2
        environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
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


## The ambient half of the cool fill: shaded faces take their colour from the
## ambient, so a cool ambient is what turns them blue-green without touching a
## single lit face.
static func cool_ambient(ambient: Color) -> Color:
        if AMBIENT_FILL_MIX <= 0.0:
                return ambient
        var mixed := ambient.lerp(AMBIENT_FILL, AMBIENT_FILL_MIX)
        # Same luminance: the fill changes hue, never brightness.
        var was := 0.2126 * ambient.r + 0.7152 * ambient.g + 0.0722 * ambient.b
        var now := 0.2126 * mixed.r + 0.7152 * mixed.g + 0.0722 * mixed.b
        if now > 0.001:
                mixed = Color(mixed.r * was / now, mixed.g * was / now, mixed.b * was / now).clamp()
        return mixed


## The directional half: a weak light from above and opposite the sun, so a
## face the sun cannot see is filled from the sky's side. It never casts.
static func apply_fill(fill: DirectionalLight3D, sun: DirectionalLight3D) -> void:
        if fill == null:
                return
        fill.light_color = FILL_COLOR
        fill.light_energy = FILL_ENERGY
        fill.light_specular = 0.0
        fill.shadow_enabled = false
        fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
        if sun != null:
                fill.rotation_degrees = Vector3(FILL_PITCH, sun.rotation_degrees.y + FILL_SWING, 0.0)
        else:
                fill.rotation_degrees = Vector3(FILL_PITCH, FILL_SWING, 0.0)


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
