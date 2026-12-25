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

## 304, the second grade. The new backend (Forward+) reads the sky for ambient and
## applies both fog and the cool fill harder than the shipped one, so the same
## numbers gave a colder picture there: blue-green shaded plants at dusk, a green
## rim on the warm lamp globes, a lavender bench, a sign that bloomed white and a
## thinner light shaft and hill fog at night. These factors apply ONLY when the
## backend is Forward+; on the shipped backend every one of them is 1.0 (or the
## untouched constant), so its picture is the same picture.
##
## The grade keeps the hour's own colours and re-balances how hard the renderer
## reads them: less sky in the ambient, less blue in the fill, a warmer and
## thicker air, and a touch more light to hold the small label.
const FP_AMBIENT_FILL_MIX := 0.12
const FP_FILL_ENERGY := 0.09
const FP_SKY_CONTRIBUTION := 0.13
const FP_EXPOSURE := 0.96
const FP_SATURATION := 0.98
const FP_FOG_SCALE := 1.9
const FP_FOG_WARM := Color("#ffe4c6")
## 304: a warm prop's glow reads yellow-green on the new backend where the shipped
## one has it cream. Emission is pulled a little toward this cream, and dimmed a
## little, only there.
const FP_LAMP_CREAM := Color("#fff1d8")
const FP_LAMP_CREAM_MIX := 0.45
const FP_LAMP_ENERGY := 0.86
const FP_FOG_WARM_MIX := 0.34

## 306/308, the fog ceiling one check measures against, one exact pin per grade.
## `0.0010` was written for the shipped GL grade and did not move. The second
## backend multiplies island fog by FP_FOG_SCALE on purpose, so its ceiling is
## set against what the game really writes there and not against the product:
## the highest density on the switched tree is 0.001425 (Falls, mist hour,
## measured from the engine's own STORY_NIGHT lines in the piece 307 audit), and
## the ceiling is that value plus 0.000075, 5.3 % over it. It sits just under the
## graded product of 0.0008 x 1.9 = 0.00152 on purpose: a ceiling set from the
## product would let a denser hour through without anything saying so.
const FOG_CEILING := 0.0010
const FP_FOG_CEILING := 0.0015

static var _shadow_shader: Shader
static var _shadow_material: ShaderMaterial
static var _forward_plus := -1


## True on the new backend. Cached once: the rendering method cannot change while
## the game runs.
static func is_forward_plus() -> bool:
        if _forward_plus < 0:
                var method := str(RenderingServer.get_current_rendering_method())
                _forward_plus = 1 if method.begins_with("forward") else 0
        return _forward_plus == 1


static func apply_environment(environment: Environment, meadow: bool, horizon: Color) -> void:
        var fp := is_forward_plus()
        environment.background_energy_multiplier = 0.82 if meadow else 0.84
        environment.ambient_light_energy = AMBIENT_ENERGY * (1.18 if fp else 1.0)
        environment.ambient_light_sky_contribution = FP_SKY_CONTRIBUTION if fp else SKY_CONTRIBUTION
        environment.reflected_light_source = 2
        environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
        environment.tonemap_exposure = FP_EXPOSURE if fp else EXPOSURE
        environment.adjustment_enabled = false
        environment.adjustment_brightness = 1.0
        environment.adjustment_contrast = CONTRAST
        environment.adjustment_saturation = FP_SATURATION if fp else SATURATION
        environment.fog_enabled = false
        environment.fog_light_color = _grade_fog_colour(horizon, fp)
        environment.fog_density = (FOG_DENSITY_MEADOW if meadow else FOG_DENSITY_ISLAND) * (FP_FOG_SCALE if fp else 1.0)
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
        var mix := FP_AMBIENT_FILL_MIX if is_forward_plus() else AMBIENT_FILL_MIX
        if mix <= 0.0:
                return ambient
        var mixed := ambient.lerp(AMBIENT_FILL, mix)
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
        fill.light_energy = FP_FILL_ENERGY if is_forward_plus() else FILL_ENERGY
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


## The hour code sets the fog directly after `apply_environment`, so it asks here
## for the graded colour and the graded density instead of doing its own maths.
static func _grade_fog_colour(horizon: Color, fp: bool) -> Color:
        if not fp:
                return horizon
        return horizon.lerp(FP_FOG_WARM, FP_FOG_WARM_MIX)


static func fog_density_for(density: float) -> float:
        return density * (FP_FOG_SCALE if is_forward_plus() else 1.0)


static func exposure_for() -> float:
        return FP_EXPOSURE if is_forward_plus() else EXPOSURE


## 306: the fog ceiling for the backend that is running, read the same way as
## exposure_for(). The check asks this instead of a bare literal, so it pins one
## exact value per grade rather than one grade's value for every backend.
static func fog_ceiling_for() -> float:
        return FP_FOG_CEILING if is_forward_plus() else FOG_CEILING


static func fog_colour_for(colour: Color) -> Color:
        return _grade_fog_colour(colour, is_forward_plus())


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
        # 462: 18 -> 22 mm so a conformed shadow whose support mesh sits 1.5 mm
        # above its old height (cove-tide ContactShadow vs StaticBatch1) clears it.
        shadow.position = Vector3(0, 0.022, 0)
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

## 594 (item 12): a dark ink ring with a thin warm lip around a small pale
## target in the dusk lands, so the stone reads against pink or brown ground.
## The ring is a torus laid flat: a painted ink outline with a rim-light lip,
## never a box or a flat colour over the art.
static func contrast_ink(parent: Node3D, at: Vector3, radius: float, thickness: float, y: float, lip_radius: float, lip_thickness: float, lip_y: float) -> void:
        var ink_surface := Scenery.material(Color("#0b0710"), 0.0)
        ink_surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        var ink_ring := Scenery.ring(parent, radius, thickness, at + Vector3(0, y, 0), ink_surface)
        ink_ring.rotation.x = PI * 0.5
        ink_ring.name = "ContrastInk"
        ink_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var lip_ring := Scenery.ring(parent, lip_radius, lip_thickness, at + Vector3(0, lip_y, 0), Scenery.material(Color("#fff1cf"), 0.35))
        lip_ring.rotation.x = PI * 0.5
        lip_ring.name = "ContrastLip"
        lip_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## 594 (item 12): a warm rim light with a dark inner ink line around a small
## pale target on the night land (Lantern Hollow), like a lantern catching the
## stone edge: an unshaded warm ring and an ink line, no boxes or fills.
static func contrast_rim(parent: Node3D, at: Vector3, radius: float, thickness: float, y: float, ink_radius: float, ink_thickness: float, ink_y: float) -> void:
        var rim_surface := Scenery.material(Color("#ffe2a8"), 0.0)
        rim_surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        var rim_ring := Scenery.ring(parent, radius, thickness, at + Vector3(0, y, 0), rim_surface)
        rim_ring.rotation.x = PI * 0.5
        rim_ring.name = "ContrastRim"
        rim_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var ink_surface := Scenery.material(Color("#0b0710"), 0.0)
        ink_surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        var ink_ring := Scenery.ring(parent, ink_radius, ink_thickness, at + Vector3(0, ink_y, 0), ink_surface)
        ink_ring.rotation.x = PI * 0.5
        ink_ring.name = "ContrastInk"
        ink_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
