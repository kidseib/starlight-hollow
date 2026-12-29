# Piece 677: look check across every island at every hour the game has.
#
# The hour ring is HourRules.ORDER (seven hours: dawn, green-noon, mist,
# golden, dusk, low-tide, night). The probe reuses the game's own hour switch:
# IslandHour.apply_hour(key, false) - the same call the hourglass cycle
# (`_cycle` -> `apply_hour(next, true)`) and the campaign probe's `_set_hour`
# fallback use. Nothing new is invented here.
#
# For each island (loaded with game._load_island, the 649 look probe's path)
# and each hour, two stills at 1200x690 with the HUD visible (task card,
# control strip, reticle):
#   <zone>-<hour>-arrival.png  the player's eye at the zone's arrival spot
#                              (spawn + 0.06 up, spawn_yaw, level look: the
#                              same pose meadow.gd::_enter_island sets)
#   <zone>-<hour>-walk.png     8 m along the arrival-to-centre line, facing
#                              the centre (one walking view per island-hour)
#
# Run (dev tree, real window, D3D12):
#   STARLIGHT_QA_GRABBER=0 Godot ... --path godot --windowed
#     --rendering-driver d3d12 --resolution 1200x690 --position 0,0
#     --script <this file> -- <out dir>
extends "res://tools/qa/qa_base.gd"

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const WALK_STEP := 8.0
## The walk view looks slightly down along the path so the child and the ground
## in front of her stay in frame where the path drops (Hollow).
const WALK_PITCH := -0.22


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 6:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _hud_on() -> void:
	# Keep the real play HUD (task card, control strip, reticle) and clear only
	# the narration caption card so it does not hide the view being judged.
	game.hud.visible = true
	game.hud.caption_time = 0.0
	if is_instance_valid(game.hud.caption_card):
		game.hud.caption_card.visible = false


func _log(zone: String, key: String, view: String) -> void:
	var cam: Camera3D = explorer.camera
	var p := cam.global_position
	var env: Environment = game.get_node("Air").environment
	var sky := env.sky.sky_material as ProceduralSkyMaterial
	var sun: DirectionalLight3D = game.get_node("Sun")
	var ep := explorer.global_position
	print("QA677_LOOK zone=%s hour=%s view=%s cam=(%.2f, %.2f, %.2f) eye=(%.2f, %.2f, %.2f) yaw=%.3f pitch=%.3f camdist=%.2f camsafe=%.2f body=%s exp=%.3f fog_on=%s fog_density=%.6f fog=%s ambient=%s ambient_e=%.3f sun=%s sun_e=%.2f sun_rot=(%.0f, %.0f) sky_top=%s sky_horizon=%s third=%s reticle=%s hud=%s" % [
		zone, key, view, p.x, p.y, p.z, ep.x, ep.y, ep.z, explorer.rotation.y, explorer.look_pitch,
		explorer.camera_distance, explorer._cam_safe, str(explorer.visible),
		env.tonemap_exposure, str(env.fog_enabled), env.fog_density, env.fog_light_color.to_html(false),
		env.ambient_light_color.to_html(false), env.ambient_light_energy,
		sun.light_color.to_html(false), sun.light_energy, sun.rotation_degrees.x, sun.rotation_degrees.y,
		sky.sky_top_color.to_html(false) if sky else "-", sky.sky_horizon_color.to_html(false) if sky else "-",
		str(explorer.third_person), game.hud.third_reticle_state(), str(game.hud.visible),
	])


func _scenario() -> void:
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(explorer) and not explorer.active and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(is_instance_valid(explorer) and explorer.active, "control arrives before the stills")
	if not is_instance_valid(explorer) or not explorer.active:
		_complete()
		return
	await _skip_cinematic()
	explorer.set_active(true)
	await _seconds(0.5)
	# Optional `--zones=a,b` flag: a comma-separated zone filter, so a re-capture
	# after a fix can cover only the islands that changed. (A plain second arg
	# is not used: qa_base reads the last plain arg as the out dir.)
	var zones: Array = ZONES.duplicate()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--zones="):
			zones = Array(arg.trim_prefix("--zones=").split(","))
			for z in zones:
				_check(ZONES.has(z), "zone filter %s is an island" % z)
	var total := 0
	for zone: String in zones:
		game._load_island(zone)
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
		_check(is_instance_valid(game.island) and game.island.id == zone, "%s is the loaded island for its stills" % zone)
		_check(explorer.active, "%s hands control back before its stills" % zone)
		var hour = game.island.hour
		_check(hour != null, "%s has an hourglass" % zone)
		if hour == null:
			continue
		var def: Dictionary = game.island.definition
		var spawn := AdventureContent.vec(def.spawn)
		var center := AdventureContent.vec(def.center)
		var dir := center - spawn
		dir.y = 0.0
		dir = dir.normalized()
		for key: String in HourRules.ORDER:
			hour.apply_hour(key, false)
			await _frames(2)
			_check(hour.hour_key == key, "%s hour is %s" % [zone, key])
			# Arrival view: the pose meadow.gd::_enter_island sets.
			explorer.set_active(true)
			explorer.position = spawn + Vector3.UP * 0.06
			explorer.rotation.y = float(def.get("spawn_yaw", 0.0))
			explorer.look_pitch = 0.0
			explorer.camera.rotation.x = -0.02
			explorer.velocity = Vector3.ZERO
			explorer._chase_started = false
			await _frames(26)
			explorer.camera.make_current()
			_hud_on()
			await _frames(6)
			_log(zone, key, "arrival")
			await _snap("%s-%s-arrival" % [zone, key])
			total += 1
			# Walking view: 8 m along the arrival-to-centre line. Hollow's path
			# drops into a cut where the chase boom collapses onto the child
			# (reticle=blocked, the child leaves the frame) at 4 m and 8 m, so its
			# walking view takes 2 m of the descent, where the boom is still free.
			var step := 2.0 if zone == "hollow" else WALK_STEP
			var at := spawn + dir * step
			at.y = float(game.island._ground_at(at.x, at.z)) + 0.06
			explorer.set_active(true)
			explorer.position = at
			explorer.rotation.y = atan2(-dir.x, -dir.z)
			var pitch := -0.32 if zone == "hollow" else WALK_PITCH
			explorer.look_pitch = pitch
			explorer.camera.rotation.x = pitch
			explorer.velocity = Vector3.ZERO
			explorer._chase_started = false
			await _frames(26)
			explorer.camera.make_current()
			_hud_on()
			await _frames(6)
			_log(zone, key, "walk")
			await _snap("%s-%s-walk" % [zone, key])
			total += 1
	_check(total == zones.size() * HourRules.ORDER.size() * 2, "every island was shot at every hour (%d stills)" % total)
	print("QA677_HOURS order=%s zones=%s stills=%d" % [str(HourRules.ORDER), str(zones), total])
	_complete()
