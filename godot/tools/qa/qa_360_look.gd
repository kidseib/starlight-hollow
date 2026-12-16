extends "res://tools/qa/qa_base.gd"

## Piece 360 look probe: the same design as 359's audit look probe. Stamps
## `_complete()` on its last line under the universal completion guard.
## At the five 356 stands, captures:
##   current1, current2 (animation baseline), hidden (sea hidden), old356 (356 lit shader)
## and, at the three sea stands, nofog (Environment.fog_enabled=false) and expo150
## (tonemap_exposure=1.50) to test fog/exposure on the unshaded shader.
## Read-only except temporary runtime material/visibility/env toggles.

const OLD_SHADER := """shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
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
"""

var island
var sea_node: Node3D
var sea_mesh: MeshInstance3D
var orig_mat: Material
var old_mat: ShaderMaterial
var env: Environment


func _env() -> Environment:
	var air := game.get_node_or_null("Air")
	if air is WorldEnvironment:
		return (air as WorldEnvironment).environment
	for node in game.find_children("*", "WorldEnvironment", true, false):
		if node is WorldEnvironment:
			return (node as WorldEnvironment).environment
	return null


func _find_sea_mesh(root: Node3D) -> MeshInstance3D:
	if root is MeshInstance3D:
		return root as MeshInstance3D
	var list := root.find_children("*", "MeshInstance3D", true, false)
	if list.is_empty():
		return null
	return list[0] as MeshInstance3D


func _envline(tag: String) -> void:
	if env == null:
		return
	print("AUD359_LOOK_ENV tag=%s fog=%s density=%.7f fog_sky=%.3f exposure=%.4f tonemap=%d ambient=%.4f" % [
		tag, str(env.fog_enabled), env.fog_density, env.fog_sky_affect,
		env.tonemap_exposure, env.tonemap_mode, env.ambient_light_energy,
	])


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1
	var img: Image = Image.load_from_file(png) if FileAccess.file_exists(png) else null
	_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
		name + " still 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))


func _restore() -> void:
	if sea_node != null:
		sea_node.visible = true
	if sea_mesh != null:
		sea_mesh.material_override = orig_mat
	if env != null:
		env.fog_enabled = true
		env.tonemap_exposure = RenderStyle.exposure_for()


func _wait_stand(at: Vector3, look: Vector3) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)


func _stand(tag: String, at: Vector3, look: Vector3, sea_stand: bool) -> void:
	await _wait_stand(at, look)
	_restore()
	await _frames(3)
	print("AUD359_LOOK_STAND tag=%s at=%s look=%s" % [tag, str(at.round()), str(look.round())])
	# Freeze animation (shader TIME, grass sway, idle bob) so a still pair differs
	# only by the sea visibility/material toggle, not by animation between grabs.
	Engine.time_scale = 0.0
	await _frames(3)
	await _snap(tag + "-current1")
	await _snap(tag + "-current2")
	sea_node.visible = false
	await _frames(3)
	await _snap(tag + "-hidden")
	sea_node.visible = true
	await _frames(3)
	sea_mesh.material_override = old_mat
	await _frames(3)
	await _snap(tag + "-old356")
	var was := env.tonemap_exposure if env != null else 1.0
	if sea_stand:
		env.fog_enabled = false
		await _frames(3)
		await _snap(tag + "-old356-nofog")
		env.fog_enabled = true
		await _frames(3)
		env.tonemap_exposure = 1.50
		await _frames(3)
		await _snap(tag + "-old356-expo150")
		env.tonemap_exposure = was
		await _frames(3)
	sea_mesh.material_override = orig_mat
	await _frames(3)
	if sea_stand:
		_envline(tag + "-before")
		env.fog_enabled = false
		await _frames(3)
		_envline(tag + "-nofog")
		await _snap(tag + "-nofog")
		env.fog_enabled = true
		await _frames(3)
		env.tonemap_exposure = 1.50
		await _frames(3)
		_envline(tag + "-expo150")
		await _snap(tag + "-expo150")
		env.tonemap_exposure = was
		await _frames(3)
		_envline(tag + "-restored")
	Engine.time_scale = 1.0
	await _frames(3)


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	island = game.island
	env = _env()
	_restore()
	explorer.third_person = true
	sea_node = island.find_child("CoveSea", true, false) as Node3D
	_check(sea_node != null, "CoveSea exists")
	if sea_node == null:
		return
	sea_mesh = _find_sea_mesh(sea_node)
	_check(sea_mesh != null, "CoveSea mesh node exists")
	if sea_mesh == null:
		return
	orig_mat = sea_mesh.material_override
	if not (orig_mat is ShaderMaterial):
		_check(false, "CoveSea uses a ShaderMaterial")
		return
	var old_shader := Shader.new()
	old_shader.code = OLD_SHADER
	old_mat = ShaderMaterial.new()
	old_mat.shader = old_shader

	await _stand_loop()
	_complete()


func _stand_loop() -> void:
	await _stand("arrival",
		Vector3(0.0, float(island._ground_at(0.0, 30.0)) + 0.12, 30.0),
		Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0), false)
	await _stand("harbour",
		Vector3(4.5, float(island._ground_at(4.5, 27.5)) + 0.12, 27.5),
		Vector3(8.5, float(island._ground_at(8.5, 20.0)) + 1.0, 20.0), false)
	await _stand("shore",
		Vector3(0.0, float(island._ground_at(0.0, -40.0)) + 0.12, -40.0),
		Vector3(4.0, 0.0, -52.0), true)
	await _stand("strand-east",
		Vector3(30.0, float(island._ground_at(30.0, 14.0)) + 0.12, 14.0),
		Vector3(44.0, -0.5, 18.0), true)
	await _stand("strand-west",
		Vector3(-28.0, float(island._ground_at(-28.0, 14.0)) + 0.12, 14.0),
		Vector3(-44.0, -0.5, 16.0), true)
	_restore()
	Engine.time_scale = 1.0
	print("AUD359_LOOK_DONE")
