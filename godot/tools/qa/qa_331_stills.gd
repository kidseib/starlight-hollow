extends "res://tools/qa/qa_base.gd"

## Piece 331 stills for the first-five-minutes feel pass. Run windowed through
## the normal wrapper:
##   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
##     -Scenario tools/qa/qa_331_stills.gd -Out build/qa/331/stills
## Captures immediate frames (one frame_post_draw, no 0.5 s settle) so the orb
## flash/pop, the flying star, the counter bump, the 3-in-a-row flourish, the
## relight flash/ring, and the portal ring pulse are actually in the picture.


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	await _wait_clear_warmup()
	await _seconds(0.4)
	_ensure_playing()
	await _shot("331-meadow-first-minute")
	await _shoot_takes_and_streak()
	await _shoot_relight()
	await _shoot_portal_pulse()
	print("STILL331_DONE")
	_check(true, "All still331 shots were requested")


func _wait_clear_warmup() -> void:
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await _frames(1)


func _shot(name: String, crop_name := "", crop := Rect2i()) -> void:
	_ensure_playing()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var png := out_dir.path_join(name + ".png")
	var result := img.save_png(png)
	print("STILL331 %s %dx%d save=%d hud_tally=%d bump=%.2f streak=%s" % [
		name, img.get_width(), img.get_height(), result,
		int(game.hud.get("pickup_tally")), float(game.hud.get("tally_bump")),
		str(game.hud.get("streak_text")),
	])
	_check(result == OK, "still331 saved %s" % name)
	_save_preview(img, name)
	if not crop_name.is_empty():
		var cropped := img.get_region(crop)
		var crop_png := out_dir.path_join(crop_name + ".png")
		var crop_result := cropped.save_png(crop_png)
		print("STILL331 %s %dx%d save=%d" % [crop_name, cropped.get_width(), cropped.get_height(), crop_result])
		_check(crop_result == OK, "still331 saved %s" % crop_name)
		_save_preview(cropped, crop_name)


func _save_preview(img: Image, name: String) -> void:
	var dir := out_dir.path_join("previews")
	DirAccess.make_dir_recursive_absolute(dir)
	var preview := img.duplicate() as Image
	if preview.get_width() > 1024:
		var h := int(round(float(preview.get_height()) * 1024.0 / float(preview.get_width())))
		preview.resize(1024, h, Image.INTERPOLATE_BILINEAR)
	preview.save_jpg(dir.path_join(name + ".jpg"), 0.85)


func _stand_for(node: Node3D, dist := 3.0) -> void:
	# Pick the direction around the orb that keeps clear of every other pickup,
	# so a still never starts with an accidental walk-in take before the frame.
	var fun = game.island.fun_pass
	var best := Vector3.BACK
	var best_gap := -1.0
	for i in 16:
		var angle := TAU * float(i) / 16.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var candidate: Vector3 = node.global_position + dir * dist
		var closest := 99.0
		for item: Dictionary in fun.pickups:
			if item.taken:
				continue
			var other: Node3D = item.node
			if not is_instance_valid(other) or other == node:
				continue
			closest = minf(closest, Vector2(candidate.x - other.global_position.x, candidate.z - other.global_position.z).length())
		if closest > best_gap:
			best_gap = closest
			best = dir
	var stand: Vector3 = node.global_position + best * dist
	stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await _frames(14)
	print("STILL331 stand node=%s gap_other=%.2f stand=(%.2f,%.2f,%.2f)" % [String(node.name), best_gap, stand.x, stand.y, stand.z])


func _shoot_takes_and_streak() -> void:
	var fun = game.island.fun_pass
	var p0: Node3D = fun.pickups[0].node
	await _stand_for(p0, 3.0)
	_aim_at(p0.global_position + Vector3.UP * 0.12)
	await _frames(8)
	await _shot("331-orb-before")
	_check(fun.taken_count == 0, "No orb was taken before the stilled take (%d)" % fun.taken_count)
	fun._take_pickup(0)
	await _frames(4)
	print("STILL331 orb_take taken=%d streak=%d shows=%d flight=%d" % [fun.taken_count, fun.streak, fun.sound_plays, game.hud.star_flights.size()])
	await _shot("331-orb-take")
	await _seconds(0.26)
	await _shot("331-star-flight")
	var guard := 0
	while game.hud.tally_bumps < 1 and guard < 120:
		await physics_frame
		guard += 1
	await _shot("331-counter-bump", "331-counter-bump-hud-crop", Rect2i(940, 0, 340, 170))
	# Two more quick takes build the 3-in-a-row flourish. The last take is
	# FunPickup1, whose stand looks back along the open path.
	var p2: Node3D = fun.pickups[2].node
	await _stand_for(p2, 2.4)
	_aim_at(p2.global_position + Vector3.UP * 0.10)
	await _frames(4)
	_check(fun.taken_count == 1, "Exactly one orb is taken before the streak pair (%d)" % fun.taken_count)
	fun._take_pickup(2)
	var p1: Node3D = fun.pickups[1].node
	await _stand_for(p1, 2.4)
	_aim_at(p1.global_position + Vector3.UP * 0.10)
	await _frames(4)
	_check(fun.taken_count == 2, "Exactly two orbs are taken before the third streak take (%d)" % fun.taken_count)
	fun._take_pickup(1)
	await _frames(3)
	await _shot("331-streak-take")
	guard = 0
	while game.hud.streak_text.is_empty() and guard < 120:
		await physics_frame
		guard += 1
	print("STILL331 streak streak=%d last=%d text=%s tally=%d" % [fun.streak, fun.last_streak, str(game.hud.streak_text), game.hud.pickup_tally])
	await _shot("331-streak", "331-streak-hud-crop", Rect2i(900, 0, 380, 170))


func _shoot_relight() -> void:
	var lantern = game.island.zone_lantern
	var at: Vector3 = lantern.global_position
	var stand := at + Vector3(0.0, 0.0, 2.7)
	stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await _frames(14)
	# 589: since 491 the third-person shot follows the chase camera centre ray;
	# aim the shot the way the game aims it, not the old head ray.
	_aim_shot_at(at + Vector3.UP * 1.72)
	await _frames(10)
	Input.action_press("zap")
	var waited := 0
	while not lantern.is_lantern_lit() and waited < 180:
		await physics_frame
		waited += 1
	Input.action_release("zap")
	print("STILL331 relight_lit=%s waited=%d beat=%.2f ring=%s burst=%s" % [str(lantern.is_lantern_lit()), waited, explorer.beat_look_time, str(lantern.flash_ring.visible), str(lantern.relight_burst.visible)])
	await _frames(2)
	await _shot("331-relight-flash")
	await _seconds(0.35)
	await _shot("331-relight-beat")
	await _seconds(1.15)
	await _shot("331-relight-settled")
	_check(explorer.beat_look_time <= 0.0, "The relight beat returned control by the settled shot")


func _shoot_portal_pulse() -> void:
	# A second fresh Meadow puts the camera at the Grove arch, then the lantern's
	# real relight call opens it while we watch: the portal ring pulse is a frame
	# in the picture instead of having finished while the camera held the lantern.
	await _shutdown()
	base = "user://qa-331b-%d-%d" % [Time.get_unix_time_from_system(), Time.get_ticks_usec() % 100000]
	await _boot(true)
	await _skip_cinematic()
	await _wait_control()
	await _wait_clear_warmup()
	await _seconds(0.3)
	_ensure_playing()
	var portal: Node3D = null
	for p: Node3D in game.island.portals:
		if String(p.get_meta("destination")) == "grove":
			portal = p
	if portal == null:
		_check(false, "still331 found the Grove arch in Meadow")
		return
	_check(true, "still331 found the Grove arch in Meadow")
	var front := portal.global_transform.basis.z
	front.y = 0.0
	front = front.normalized()
	var stand := portal.global_position - front * 6.0
	stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await _frames(16)
	print("STILL331 portal at=(%.2f,%.2f,%.2f) front=(%.2f,%.2f,%.2f) swirl_y=%.2f" % [
		portal.global_position.x, portal.global_position.y, portal.global_position.z,
		front.x, front.y, front.z, portal.get_meta("swirl").global_position.y,
	])
	# A raised QA camera clears the rock ring around the arch so the opening
	# ring pulse is not hidden behind the foreground stones.
	var cam := Camera3D.new()
	cam.name = "Still331PortalCam"
	cam.fov = 58.0
	root.add_child(cam)
	cam.global_position = portal.global_position - front * 7.2 + Vector3.UP * 4.4
	cam.look_at(portal.global_position + Vector3.UP * 1.9, Vector3.UP)
	cam.make_current()
	await _frames(4)
	await _shot("331-portal-locked")
	game.island.zone_lantern._pay()
	var guard := 0
	while float(portal.get_meta("open_pulse", -1.0)) >= 0.0 and float(portal.get_meta("open_pulse", -1.0)) < 0.30 and guard < 60:
		await physics_frame
		guard += 1
	print("STILL331 portal pulse_meta=%.2f events=%d" % [float(portal.get_meta("open_pulse", -1.0)), game.island.portal_open_events])
	await _shot("331-portal-pulse")
	await _seconds(1.05)
	cam.make_current()
	await _shot("331-portal-open")
	cam.queue_free()
	_cleanup_saves()
