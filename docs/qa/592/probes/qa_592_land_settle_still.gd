# Piece 592: hand check that the camera settles after a land on the sealed EXE.
# Clicks the real Play button, presses Enter once to leave the cold open, waits
# for control, then jumps once with a real Space key on the open spawn stand.
# It grabs one still early in the land dip and one after SETTLE_WAIT_MS = 400 ms
# (the 591 fix measured a settle in 181 ms over 10 frames), and prints the
# camera height error and landing_dip at both moments.
#
#   <console godot> --main-pack <sealed EXE> --windowed --rendering-driver d3d12 \
#     --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
#     --data-root=<fresh> --script <copy> -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const SETTLE_WAIT_MS := 400  # named timeout between the mid-dip and settled stills
const CONTROL_CAP_FRAMES := 1800  # 30 s at 60 Hz (same cap as qa_591_start_control)


func boot_with_play() -> bool:
	# The probe clicks the real Play button itself, the way a player does.
	return false


func _grab(name: String) -> void:
	# One drawn frame, no extra wait: the still shows the camera as it is now.
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	_ensure_playing()
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1


func _scenario() -> void:
	for i in 30:
		if is_instance_valid(game.hud) and is_instance_valid(game.hud.start_card) and game.hud.start_card.visible:
			break
		await _frames(1)
	await _press_play()
	await _frames(6)
	await _tap(KEY_ENTER)
	var frames := 0
	while frames < CONTROL_CAP_FRAMES:
		await physics_frame
		frames += 1
		if not (is_instance_valid(game.cinematic) and game.cinematic.playing) and explorer.active:
			break
	_check(explorer.active, "the explorer is in control after Enter (%d frames)" % frames)
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(20)
	var ex = game.explorer
	_check(ex.third_person, "the hand check runs in third person")
	await _seconds(0.8)
	var cam_rest: float = ex.camera.global_position.y
	var dip_rest: float = ex.landing_dip
	print("P592 rest cam_rest=%.3f dip_rest=%.3f pos=%s yaw=%.2f" % [
		cam_rest, dip_rest, str(ex.global_position), ex.rotation.y,
	])
	# Land from the usual jump, the way a player presses Space.
	var landed_at := [0]
	ex.landed.connect(func() -> void: landed_at[0] = Time.get_ticks_msec(), CONNECT_ONE_SHOT)
	await _tap(KEY_SPACE)
	for i in 240:
		await physics_frame
		if landed_at[0] != 0:
			break
	_check(landed_at[0] != 0, "a Space jump lands within 240 frames")
	var t_land: int = landed_at[0]
	await _frames(1)
	var mid_ms := Time.get_ticks_msec() - t_land
	var mid_dip: float = ex.landing_dip
	var mid_err: float = ex.camera.global_position.y - cam_rest
	print("P592 mid_dip ms_after_land=%d dip=%.3f cam_err=%.3f" % [mid_ms, mid_dip, mid_err])
	await _grab("592-land-mid-dip")
	var cap_mid_ms := Time.get_ticks_msec() - t_land
	var cap_mid_dip: float = ex.landing_dip
	var cap_mid_err: float = ex.camera.global_position.y - cam_rest
	print("P592 mid_dip_still ms_after_land=%d dip=%.3f cam_err=%.3f" % [cap_mid_ms, cap_mid_dip, cap_mid_err])
	# Wait the named settle timeout from the land, then check the view is level.
	while Time.get_ticks_msec() - t_land < SETTLE_WAIT_MS:
		await physics_frame
	var settled_ms := Time.get_ticks_msec() - t_land
	var end_dip: float = ex.landing_dip
	var end_err: float = ex.camera.global_position.y - cam_rest
	print("P592 settled ms_after_land=%d timeout_ms=%d dip=%.3f cam_err=%.3f" % [
		settled_ms, SETTLE_WAIT_MS, end_dip, end_err,
	])
	await _grab("592-land-settled")
	var cap_end_ms := Time.get_ticks_msec() - t_land
	var cap_end_dip: float = ex.landing_dip
	var cap_end_err: float = ex.camera.global_position.y - cam_rest
	print("P592 settled_still ms_after_land=%d dip=%.3f cam_err=%.3f" % [cap_end_ms, cap_end_dip, cap_end_err])
	_check(cap_mid_dip < -0.02 or cap_mid_err < -0.02, "the camera is dipped in the mid-dip still (dip %.3f, cam_err %.3f)" % [cap_mid_dip, cap_mid_err])
	_check(absf(end_dip) < 0.02 and absf(end_err) < 0.02, "the view is level again %d ms after the land (dip %.3f, cam_err %.3f)" % [SETTLE_WAIT_MS, end_dip, end_err])
	_check(absf(cap_end_dip) < 0.02 and absf(cap_end_err) < 0.02, "the settled still shows the level view (dip %.3f, cam_err %.3f)" % [cap_end_dip, cap_end_err])
	_complete()
