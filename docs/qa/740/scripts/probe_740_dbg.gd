extends "qa_base.gd"

## Piece 740 audit debug probe: first-person aim at ring_orb3 from arc170 on the
## packed build. Prints the aim geometry and what happens to the camera pitch
## over frames (grep tag QA740DBG).

func _scenario() -> void:
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	print("QA740DBG window packed=%s version=%s display=%s" % [str(packed), str(ProjectSettings.get_setting("application/config/version", "?")), DisplayServer.get_name()])
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.5)
	game._load_island("hollow")
	await _wait_island("hollow")
	_play()
	game.hud.visible = false
	await _frames(8)
	var island = game.island
	print("QA740DBG loaded=%s" % str(island != null and island.id == "hollow"))
	var geo := _moon_geo(island)
	var orb3: Vector3 = (geo["orbs"][3] as Dictionary)["pos"]
	var px := 7.05
	var pz := 23.52
	_play()
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
	await _seconds(0.25)
	_play()
	var eye: Vector3 = explorer.camera.global_position
	var off := orb3 - eye
	var want_pitch := atan2(off.y, Vector2(off.x, off.z).length())
	print("QA740DBG geom orb3=(%.3f,%.3f,%.3f) eye=(%.3f,%.3f,%.3f) off=(%.3f,%.3f,%.3f) want_pitch=%.4f rad (%.2f deg) limit=%.3f" % [
		orb3.x, orb3.y, orb3.z, eye.x, eye.y, eye.z, off.x, off.y, off.z, want_pitch, rad_to_deg(want_pitch), explorer.LOOK_PITCH_LIMIT])
	explorer.rotation.y = atan2(-off.x, -off.z)
	explorer.look_pitch = want_pitch
	explorer.camera.rotation.x = explorer.look_pitch
	await _dbg_line(0, orb3)
	await _frames(3)
	await _dbg_line(3, orb3)
	await _frames(5)
	await _dbg_line(8, orb3)
	await _frames(6)
	await _dbg_line(14, orb3)
	await _frames(4)
	await _dbg_line(18, orb3)
	_check(true, "740dbg finished")
	_complete()


func _dbg_line(k: int, orb3: Vector3) -> void:
	var cam: Camera3D = explorer.camera
	var fwd: Vector3 = -cam.global_basis.z
	var fwd_pitch: float = rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
	var need: Vector3 = (orb3 - cam.global_position).normalized()
	print("QA740DBG frame=%d look_pitch=%.4f (%.2f deg) rot_y=%.4f cam_rot_x=%.4f cam=(%.3f,%.3f,%.3f) fwd_pitch=%.2f deg angle_to_orb3=%.2f deg" % [
		k, explorer.look_pitch, rad_to_deg(explorer.look_pitch), explorer.rotation.y, cam.rotation.x,
		cam.global_position.x, cam.global_position.y, cam.global_position.z, fwd_pitch,
		rad_to_deg(acos(clampf(fwd.dot(need), -1.0, 1.0)))])


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_play()
	game.hud.visible = false


func _gy(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _moon_geo(island) -> Dictionary:
	var lm: Node3D = island.get("landmark") as Node3D
	var xf: Transform3D = lm.global_transform
	var sc: float = xf.basis.get_scale().x
	var centre: Vector3 = xf * Vector3(0.0, 2.30, 0.0)
	var r: float = 1.26 * sc
	var orbs: Array = []
	for k in 7:
		var ang := TAU * float(k) / 7.0
		orbs.append({"pos": xf * Vector3(cos(ang) * 2.52, 2.30 + sin(ang) * 2.52, 0.0), "r": 0.12 * sc})
	return {"lm": lm, "xf": xf, "scale": sc, "centre": centre, "r": r, "orbs": orbs}
