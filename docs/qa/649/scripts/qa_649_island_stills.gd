extends "res://tools/qa/qa_base.gd"

## 649 look pass: one still per island from the same fixed camera spot, at
## 1200x690. The before and after runs use the same script and camera numbers;
## the tag (STARLIGHT_649_TAG) only changes the file name prefix and the zone
## order is fixed so each island is freshly loaded before its shot.
## Run in the project (dev tree):
##   STARLIGHT_QA_GRABBER=0 STARLIGHT_649_TAG=before \
##     Godot ... --path godot --windowed --rendering-driver d3d12 \
##     --resolution 1200x690 --position 0,0 \
##     --script <this file> -- <out dir>

const ZONES := ["meadow", "grove", "falls", "peaks", "words"]


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 6:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _scenario() -> void:
	var tag := OS.get_environment("STARLIGHT_649_TAG")
	if tag.is_empty():
		tag = "shot"
	# qa_base._run already booted the one game and pressed Play; do not boot a
	# second instance here. A windowed boot finishes the cold open behind its
	# veil: wait for control the same way the build's own still probe does.
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(explorer) and not explorer.active and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(is_instance_valid(explorer) and explorer.active, "control arrives before the stills")
	if not is_instance_valid(explorer) or not explorer.active:
		_complete()
		return
	explorer.set_active(true)
	# The stills are of the place, not of the caption band.
	game.hud.visible = false
	await _seconds(0.5)
	for zone in ZONES:
		game._load_island(zone)
		# Every travel runs the handover veil with its loading splash and can
		# queue behind it: wait until the island is the one asked for, then
		# until the splash has faded and freed itself, then let the camera settle.
		await _seconds(0.4)
		var wait_until := Time.get_ticks_msec() + 30000
		var steady_since := 0
		while Time.get_ticks_msec() < wait_until:
			var now := Time.get_ticks_msec()
			var ready: bool = is_instance_valid(game.island) and game.island.id == zone \
				and explorer.active and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and game.find_child("LoadingSplash", true, false) == null
			if ready:
				if steady_since == 0:
					steady_since = now
				elif now - steady_since >= 1500:
					break
			else:
				steady_since = 0
			await process_frame
		await _seconds(0.4)
		_check(is_instance_valid(game.island) and game.island.id == zone, "%s is the loaded island for its still" % zone)
		_check(explorer.active, "%s hands control back before its still" % zone)
		var def: Dictionary = game.island.definition
		var spawn := AdventureContent.vec(def.spawn)
		var center := AdventureContent.vec(def.center)
		var dir := center - spawn
		dir.y = 0.0
		dir = dir.normalized()
		explorer.global_position = spawn
		explorer.rotation.y = atan2(-dir.x, -dir.z)
		explorer.look_pitch = 0.0
		explorer._chase_started = false
		await _frames(45)
		# The viewport camera right after a direct load is not always the child's
		# chase camera; make it current so the still is the player's own view.
		explorer.camera.make_current()
		await _frames(10)
		var cam: Camera3D = explorer.camera
		var p := cam.global_position
		var name := "%s-%s-px%.1f_py%.1f_pz%.1f" % [tag, zone, p.x, p.y, p.z]
		var env: Environment = game.get_node("Air").environment
		var sky := env.sky.sky_material as ProceduralSkyMaterial
		var sun: DirectionalLight3D = game.get_node("Sun")
		var fill: DirectionalLight3D = game.get_node_or_null("SkyFill") as DirectionalLight3D
		var key := game.island.get_node_or_null("ZoneKey") as DirectionalLight3D
		game.hud.visible = false
		if is_instance_valid(game.hud.caption_card):
			game.hud.caption_card.visible = false
		for i in 2:
			await process_frame
		print("QA649_LOOK island=%s zone=%s hour=%s cam=(%.2f, %.2f, %.2f) yaw=%.3f pitch=%.3f exp=%.3f fog_on=%s fog_density=%.6f fog=%s ambient=%s ambient_e=%.3f sun=%s sun_e=%.2f sun_rot=(%.0f, %.0f) sky_top=%s sky_horizon=%s fill=%s fill_e=%.2f key=%s key_e=%.2f" % [
			game.island.id, zone, game.island.hour.hour_key, p.x, p.y, p.z, explorer.rotation.y, explorer.look_pitch,
			env.tonemap_exposure, str(env.fog_enabled), env.fog_density, env.fog_light_color.to_html(false),
			env.ambient_light_color.to_html(false), env.ambient_light_energy,
			sun.light_color.to_html(false), sun.light_energy, sun.rotation_degrees.x, sun.rotation_degrees.y,
			sky.sky_top_color.to_html(false) if sky else "-", sky.sky_horizon_color.to_html(false) if sky else "-",
			fill.light_color.to_html(false) if fill else "-", fill.light_energy if fill else 0.0,
			key.light_color.to_html(false) if is_instance_valid(key) and key.visible else "-",
			key.light_energy if is_instance_valid(key) and key.visible else 0.0,
		])
		await _snap(name)
	_check(ZONES.size() == 5, "All five islands were shot")
	_complete()
