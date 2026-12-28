class_name IslandHour
extends Node3D
## Every island keeps one authored hour and one little hourglass. The child
## finds the glass, zaps it, and the whole island tries the next hour: sky,
## sun, fog, stars, fireflies and the lamps all move together. This is a toy,
## not a lesson: there is no wrong hour, no timer and no loss.

signal changed(hour_key: String, line: Array)
signal hinted(line: Array)
signal turned

const HOURGLASS_RADIUS := 2.55
const HINT_RADIUS := 5.4
const HINT_COOLDOWN := 24.0

var catalog: AdventureContent
var environment: Environment
var sun: DirectionalLight3D
var host: Node
var zone_id := ""
var hour_key := "dawn"
var target: ZapTarget
var stand: Node3D
var stars: MultiMeshInstance3D
var star_material: StandardMaterial3D
var fireflies: CPUParticles3D
var lamp_material: StandardMaterial3D
var lamp_light: OmniLight3D
var fog_cards: Array[MeshInstance3D] = []
var hint_cooldown := 0.0
## 560 (D35): seconds the hint must still hold off. Another part of the game
## (the Hollow bell-stone card) keeps it positive, so the one-shot hint fires
## the first quiet time the child is near the hourglass instead of landing on
## top of a lesson caption.
var hint_hold := 0.0
var hinted_once := false
var applied_once := false
var rng := RandomNumberGenerator.new()


static func stand_position(definition: Dictionary) -> Vector3:
	if definition.has("hour_at") and definition.hour_at is Array and definition.hour_at.size() >= 3:
		return AdventureContent.vec(definition.hour_at)
	# A dependable side-of-arrival spot, just off the main path. It is close
	# enough to be discovered on the first walk and far enough that it never
	# blocks a station, a portal or the landmark.
	var spawn := AdventureContent.vec(definition.spawn)
	var center := AdventureContent.vec(definition.center)
	var direction := (center - spawn)
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3.FORWARD
	direction = direction.normalized()
	var side := Vector3(-direction.z, 0.0, direction.x)
	return spawn + direction * 8.5 + side * 5.8


func setup(data: AdventureContent, runtime: Node, id: String) -> void:
	catalog = data
	host = runtime
	zone_id = id
	hour_key = HourRules.default_for(catalog, zone_id)
	rng.seed = hash(zone_id + "-hourglass")


func build(definition: Dictionary) -> void:
	var at := stand_position(definition)
	at.y = float(host._ground_at(at.x, at.z))
	_build_stand(at)
	_build_stars()
	_build_fireflies(at)
	_build_fog_cards(at)


func enter(env: Environment, sun_node: DirectionalLight3D) -> void:
	environment = env
	sun = sun_node
	var saved: String = host.checkpoint.hour_for(zone_id)
	if HourRules.is_known(catalog, saved):
		hour_key = saved
	apply_hour(hour_key, false)


func current_hour() -> String:
	return hour_key


## 560 (D35): hold the hint off for `seconds` (the longest call wins). The
## caller sets it again each tick it wants the hint quiet.
func hold_hint(seconds: float) -> void:
	hint_hold = maxf(hint_hold, seconds)


func tick(delta: float, player: Node3D) -> void:
	hint_cooldown = maxf(0.0, hint_cooldown - delta)
	hint_hold = maxf(0.0, hint_hold - delta)
	if hinted_once or not is_instance_valid(player) or not is_instance_valid(stand):
		return
	if hint_hold > 0.0:
		return
	if player.global_position.distance_to(stand.global_position) > HINT_RADIUS:
		return
	if hint_cooldown > 0.0:
		return
	hinted_once = true
	hint_cooldown = HINT_COOLDOWN
	var line: Array = catalog.hour_hint
	if line is Array and line.size() >= 2:
		hinted.emit(line)


func apply_hour(key: String, announce := true) -> void:
	if not HourRules.is_known(catalog, key):
		return
	var spec: Dictionary = catalog.hours[key]
	hour_key = key
	var top := AdventureContent.color(int(spec.get("sky_top", 0x6aa9e8)))
	var horizon := AdventureContent.color(int(spec.get("sky_bottom", 0xe4f3ff)))
	var grass := AdventureContent.color(int(spec.get("grass", 0x6f9b58)))
	var ambient := AdventureContent.color(int(spec.get("ambient", 0xd8e6ff)))
	var sun_color := AdventureContent.color(int(spec.get("sun", 0xfff2d2)))
	var fog_color := AdventureContent.color(int(spec.get("fog", 0xdceeff)))
	var fog_density := float(spec.get("fog_density", 0.0))
	var lamp := clampf(float(spec.get("lamp", 0.0)), 0.0, 1.0)
	var star_strength := clampf(float(spec.get("stars", 0.0)), 0.0, 1.0)
	var sky: ProceduralSkyMaterial = null
	if environment and environment.sky:
		sky = environment.sky.sky_material as ProceduralSkyMaterial
	if sky:
		sky.sky_top_color = top.darkened(float(spec.get("sky_darken", 0.16)))
		sky.sky_horizon_color = horizon
		sky.ground_horizon_color = horizon.darkened(0.07)
		sky.ground_bottom_color = grass.darkened(0.28)
		sky.sky_curve = float(spec.get("sky_curve", 0.20))
		sky.sun_angle_max = 22.0
	RenderStyle.apply_environment(environment, zone_id == "meadow", horizon)
	# The story's light: every zone lantern the child relights thins the fog and
	# lifts the ambient a little, everywhere, until the night visibly pulls back.
	# The multiplier is computed from the save each time, never accumulated.
	var lit := 0
	if host != null and host.get("checkpoint") != null:
		lit = host.checkpoint.story_lantern_count()
	var fog_far := maxf(0.55, 1.0 - 0.06 * float(lit))
	var ambient_lift := 1.0 + 0.04 * float(lit)
	# 643: once the story's ending has played, the night pulls back further than
	# any relight. With all seven lanterns lit the relight alone gives 0.58 fog
	# and 1.28 ambient; the ending gives 0.46 and 1.38 (-20.7% fog, +7.8% ambient).
	var ending_boost: bool = host != null and host.get("checkpoint") != null and host.checkpoint.story_ending_done()
	if ending_boost:
		fog_far = maxf(0.42, fog_far - 0.12)
		ambient_lift += 0.10
	environment.ambient_light_color = RenderStyle.cool_ambient(ambient)
	environment.ambient_light_energy = float(spec.get("ambient_energy", RenderStyle.AMBIENT_ENERGY)) * ambient_lift
	environment.background_energy_multiplier = float(spec.get("background_energy", 0.82))
	# Exposure stays on the shared baseline; the hour changes colour, sun and
	# atmosphere rather than re-grading the whole game and breaking the style
	# gate.
	environment.tonemap_exposure = RenderStyle.exposure_for()
	environment.fog_enabled = fog_density > 0.0
	environment.fog_light_color = RenderStyle.fog_colour_for(fog_color)
	environment.fog_density = RenderStyle.fog_density_for(minf(fog_density, 0.0010) * fog_far)
	print("STORY_NIGHT zone=%s hour=%s lit=%d fog=%.6f ambient=%.3f%s" % [zone_id, key, lit, environment.fog_density, environment.ambient_light_energy, " ending=1" if ending_boost else ""])
	environment.fog_sky_affect = float(spec.get("fog_sky_affect", 0.10))
	environment.fog_aerial_perspective = float(spec.get("fog_aerial", 0.0))
	if is_instance_valid(sun):
		var angle: Array = spec.get("sun_angle", [-31.0, -43.0])
		sun.rotation_degrees = Vector3(float(angle[0]), float(angle[1]), 0.0)
		sun.light_color = sun_color
		sun.light_energy = float(spec.get("sun_energy", 0.82))
		sun.light_angular_distance = float(spec.get("sun_size", RenderStyle.SUN_ANGULAR))
		# 189: the cool fill swings opposite whatever sun this hour puts up.
		RenderStyle.apply_fill(sun.get_parent().get_node_or_null("SkyFill") as DirectionalLight3D, sun)
	# 213: a zone may take its own shadow side back after the shared hour is in.
	# The zone owns the numbers; this only hands it the hour's own ambient colour,
	# before the cool fill mixed it, so the zone can come back toward it.
	if host != null and host.has_method("apply_zone_light"):
		host.apply_zone_light(environment, sun, ambient)
	if is_instance_valid(star_material):
		star_material.emission_energy_multiplier = 0.15 + star_strength * 2.1
		star_material.albedo_color = Color("#fff3c4")
	if is_instance_valid(stars):
		stars.visible = star_strength > 0.02
	if is_instance_valid(fireflies):
		fireflies.visible = star_strength > 0.10
		fireflies.emitting = star_strength > 0.10
	if is_instance_valid(lamp_material):
		lamp_material.emission_energy_multiplier = 0.08 + lamp * 2.2
		lamp_material.albedo_color = Color("#ffe5a6")
	if is_instance_valid(lamp_light):
		lamp_light.visible = lamp > 0.02
		lamp_light.light_energy = lamp * 1.5
	for card in fog_cards:
		if not is_instance_valid(card):
			continue
		card.visible = fog_density > 0.0
		var surface := card.material_override as ShaderMaterial
		if surface:
			surface.set_shader_parameter("tint", Color(fog_color, 0.045 + minf(fog_density * 28.0, 0.10)))
	applied_once = true
	if announce:
		var line: Array = spec.get("line", [])
		if line is Array and line.size() >= 2:
			changed.emit(key, line)


func _cycle() -> void:
	var next := HourRules.next(hour_key)
	if not host.checkpoint.set_hour(zone_id, next):
		return
	host.checkpoint.write()
	apply_hour(next, true)
	turned.emit()


func _build_stand(at: Vector3) -> void:
	stand = Node3D.new()
	stand.name = "Hourglass"
	stand.position = at
	add_child(stand)
	var wood := Scenery.material(Color("#6a4733"))
	var brass := Scenery.material(Color("#d6a35b"))
	var stone := Scenery.material(Color("#786f86"))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.76, 0.92, 1.0, 0.30)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.roughness = 0.06
	glass.metallic = 0.0
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	var sand := Scenery.material(Color("#ffc96b"), 0.42)
	Scenery.column(stand, 0.92, 0.14, Vector3(0, 0.07, 0), stone, 12)
	Scenery.ring(stand, 0.98, 0.08, Vector3(0, 0.16, 0), brass)
	for side in [-1.0, 1.0]:
		Scenery.column(stand, 0.10, 2.06, Vector3(side * 0.66, 1.12, 0), wood, 8)
		Scenery.orb(stand, 0.13, Vector3(side * 0.66, 2.16, 0), brass)
	Scenery.box(stand, Vector3(1.58, 0.16, 0.24), Vector3(0, 0.28, 0), wood)
	Scenery.box(stand, Vector3(1.58, 0.16, 0.24), Vector3(0, 2.08, 0), wood)
	Scenery.box(stand, Vector3(0.56, 0.12, 0.22), Vector3(0, 0.38, 0), brass)
	Scenery.box(stand, Vector3(0.56, 0.12, 0.22), Vector3(0, 1.98, 0), brass)
	var upper := Scenery.orb(stand, 0.42, Vector3(0, 1.62, 0), glass)
	upper.scale = Vector3(0.82, 1.06, 0.82)
	var lower := Scenery.orb(stand, 0.42, Vector3(0, 0.80, 0), glass)
	lower.scale = Vector3(0.82, 1.06, 0.82)
	Scenery.column(stand, 0.12, 0.34, Vector3(0, 1.20, 0), glass, 10)
	var top_sand := Scenery.orb(stand, 0.30, Vector3(0, 1.47, 0), sand)
	top_sand.scale = Vector3(1.0, 0.55, 1.0)
	# No body here on purpose: `island_hours` checks that the explorer capsule
	# sweeps through the stand, because it is a zap object, not a wall. The
	# sweep's walk-through verdict is by design for this prop.
	var bottom_sand := Scenery.orb(stand, 0.32, Vector3(0, 0.96, 0), sand)
	bottom_sand.scale = Vector3(1.10, 0.42, 1.10)
	Scenery.column(stand, 0.035, 0.48, Vector3(0, 1.23, 0), sand, 8)
	Scenery.ring(stand, 0.48, 0.035, Vector3(0, 1.20, 0), brass)
	lamp_material = Scenery.material(Color("#ffe5a6"), 0.2)
	for i in 3:
		var angle := TAU * i / 3.0 + 0.3
		var foot := Vector3(cos(angle) * HOURGLASS_RADIUS, 0, sin(angle) * HOURGLASS_RADIUS)
		Scenery.column(stand, 0.055, 1.12, foot + Vector3.UP * 0.56, wood, 6)
		Scenery.orb(stand, 0.16, foot + Vector3.UP * 1.16, lamp_material)
	lamp_light = OmniLight3D.new()
	lamp_light.light_color = Color("#ffd98f")
	lamp_light.light_energy = 0.0
	lamp_light.omni_range = 7.5
	lamp_light.position = Vector3(0, 1.5, 0)
	stand.add_child(lamp_light)
	target = ZapTarget.new(Vector3(1.16, 1.9, 1.16))
	stand.add_child(target)
	target.position = Vector3(0, 1.22, 0)
	target.zapped.connect(_cycle)


func _build_stars() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.12
	mesh.height = 0.24
	mesh.radial_segments = 4
	mesh.rings = 2
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = 150
	for i in multi.instance_count:
		var angle := rng.randf() * TAU
		var radius := rng.randf_range(16.0, 62.0)
		var at := Vector3(cos(angle) * radius, rng.randf_range(18.0, 48.0), sin(angle) * radius)
		var size := rng.randf_range(0.45, 1.35)
		multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), at))
	stars = MultiMeshInstance3D.new()
	stars.name = "HourStars"
	stars.multimesh = multi
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_material = StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.albedo_color = Color("#fff3c4")
	star_material.emission_enabled = true
	star_material.emission = Color("#ffe6a0")
	stars.material_override = star_material
	stars.visible = false
	add_child(stars)


func _build_fireflies(at: Vector3) -> void:
	fireflies = CPUParticles3D.new()
	fireflies.name = "HourFireflies"
	fireflies.amount = 24
	fireflies.lifetime = 4.2
	fireflies.local_coords = false
	fireflies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fireflies.emission_box_extents = Vector3(6.0, 1.4, 6.0)
	fireflies.position = at + Vector3.UP * 1.6
	fireflies.direction = Vector3.UP
	fireflies.spread = 180.0
	fireflies.initial_velocity_min = 0.05
	fireflies.initial_velocity_max = 0.28
	fireflies.gravity = Vector3(0, -0.04, 0)
	fireflies.scale_amount_min = 0.35
	fireflies.scale_amount_max = 0.85
	var mesh := SphereMesh.new()
	mesh.radius = 0.035
	mesh.height = 0.07
	mesh.radial_segments = 5
	mesh.rings = 3
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("#fff2a6")
	glow.emission_enabled = true
	glow.emission = Color("#ffe37b")
	glow.emission_energy_multiplier = 1.7
	mesh.material = glow
	fireflies.mesh = mesh
	fireflies.emitting = false
	add_child(fireflies)


func _build_fog_cards(at: Vector3) -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.86, 0.90, 0.94, 0.05);
void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = tint.rgb;
	ALPHA = tint.a * smoothstep(1.0, 0.10, d);
}
"""
	for i in 2:
		var card := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(13.0, 3.8)
		card.mesh = quad
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var surface := ShaderMaterial.new()
		surface.shader = shader
		surface.set_shader_parameter("tint", Color(0.9, 0.92, 0.92, 0.06))
		card.material_override = surface
		card.position = at + Vector3(-5.5 + i * 11.0, 2.2 + i * 0.4, -3.5 + i * 1.5)
		card.visible = false
		add_child(card)
		fog_cards.append(card)
