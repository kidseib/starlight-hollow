extends "res://tools/qa/qa_base.gd"

## Piece 489: guards the third-person mouse-look flicker fix.
##
## Two real defects were found in `Explorer` (see docs/qa/489-3p-look-flicker.md):
##   1. `_look()` wrote `camera.rotation.y = camera_lead_yaw` in third person,
##      while the chase camera owns its rotation through `look_at` in
##      `_update_chase_camera()` (each physics tick). On any rendered frame
##      without a physics tick (a machine drawing faster than 60 Hz) the view
##      yawed about 0.21 rad sideways and snapped back on the next tick.
##   2. The chase boom pushed back out in four frames after a post cleared the
##      sphere cast: up to 1.48 m of camera travel in one frame while turning.
##
## Checks:
##   A. A third-person `_look()` leaves the camera's own rotation alone, and a
##      frame with no physics tick keeps the view direction the body turn asked
##      for (deviation ~0.19 rad before the fix, ~0 after). First person still
##      takes the lead yaw.
##   B. A full turn at the Meadow pickup, Grove, Falls and beside an arch post
##      never moves the camera more than 0.35 m in one frame while the boom is
##      extending (before the fix: arch 1.48 m, grove 0.82 m), and the view
##      keeps step with the injected mouse motion.
##
## Not in the game: headless, no rendering; the rendered brightness samples
## live in docs/qa/489-3p-look-flicker.md and build/qa/489-work/.

const SPOTS := ["meadow", "grove", "falls", "arch"]
const SWEEP_FRAMES := 390
const SWEEP_DPX := 8.0
const VIEW_TOL_RAD := 0.02
const EXT_SNAP_M := 0.35


func _setup_spot(spot: String) -> Dictionary:
	var zone := "meadow"
	if spot == "grove" or spot == "falls":
		zone = spot
	if not await _go(zone):
		return {"ok": false}
	await _seconds(1.2)
	if game.island == null:
		return {"ok": false}
	explorer.set_active(true)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.camera_lead_yaw = 0.0
	explorer._apply_view()
	var stand := Vector3.ZERO
	var target := Vector3.ZERO
	if spot == "meadow":
		var fun = game.island.fun_pass
		if fun == null or fun.pickups.is_empty():
			return {"ok": false}
		var p0: Node3D = fun.pickups[0].node
		stand = Vector3(p0.global_position.x + 1.6, 0.0, p0.global_position.z + 1.6)
		stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
		target = p0.global_position
	elif spot == "grove" or spot == "falls":
		var friend: Node3D = game.island.friends_by_id.get("Friend0")
		if friend == null:
			return {"ok": false}
		var fp: Vector3 = friend.global_position
		var sx := fp.x + 0.35
		var sz := fp.z + 3.0
		var g: float = game.island._terrain_height(sx, sz)
		if g == INF:
			g = game.island._ground_at(sx, sz)
		stand = Vector3(sx, g + 0.12, sz)
		target = Vector3(fp.x, fp.y + 0.62, fp.z)
	else:
		var portal: Node3D = null
		for p: Node3D in game.island.portals:
			portal = p
			break
		if portal == null:
			return {"ok": false}
		var pp: Vector3 = portal.global_position
		stand = Vector3(pp.x + 1.7, 0.0, pp.z + 1.7)
		stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
		target = Vector3(pp.x, pp.y + 1.2, pp.z)
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	var off := target - (stand + Vector3(0, 1.45, 0))
	explorer.rotation.y = atan2(-off.x, -off.z)
	explorer.look_pitch = 0.0
	explorer.camera_lead_yaw = 0.0
	explorer.set_physics_process(true)
	for i in 8:
		await physics_frame
	explorer._apply_view()
	return {"ok": true, "zone": game.island.id}


func _yaw_of_camera() -> float:
	var fwd: Vector3 = -explorer.camera.global_basis.z
	return atan2(-fwd.x, -fwd.z)


func _sweep(spot: String) -> Dictionary:
	var info := await _setup_spot(spot)
	if not bool(info.get("ok", false)):
		return {"ok": false}
	explorer.qa_look_input = true
	await _frames(6)
	var gain: float = explorer.look_gain_per_pixel()
	var expected: float = SWEEP_DPX * gain
	var prev_pos: Vector3 = explorer.camera.global_position
	var prev_dist: float = explorer.camera_distance
	var prev_yaw: float = _yaw_of_camera()
	var ext_snaps := 0
	var ext_max := 0.0
	var retract_max := 0.0
	var pos_max := 0.0
	var view_dev_max := 0.0
	var view_jumps := 0
	var body_toggles := 0
	var prev_body: bool = explorer.body.visible
	var blocked := 0
	var dist_min := 99.0
	var first_snap := -1
	for i in SWEEP_FRAMES:
		_mouse_move(SWEEP_DPX, 0.0)
		await physics_frame
		var pos: Vector3 = explorer.camera.global_position
		var dist: float = explorer.camera_distance
		var yaw := _yaw_of_camera()
		var dpos := pos.distance_to(prev_pos)
		var dyaw := wrapf(yaw - prev_yaw, -PI, PI)
		var grow := dist - prev_dist
		pos_max = maxf(pos_max, dpos)
		dist_min = minf(dist_min, dist)
		if grow > 0.05 and dpos > ext_max:
			ext_max = dpos
			if first_snap < 0 and dpos > EXT_SNAP_M:
				first_snap = i
		if grow > 0.05 and dpos > EXT_SNAP_M:
			ext_snaps += 1
		if grow < -0.05:
			retract_max = maxf(retract_max, dpos)
		# One mouse step should move the view by about `expected`; the chase
		# camera's own orbit adds a little as the body turns, so allow 0.04 rad.
		var dev := absf(absf(dyaw) - expected)
		view_dev_max = maxf(view_dev_max, dev)
		if dev > 0.05:
			view_jumps += 1
		if explorer.body.visible != prev_body:
			body_toggles += 1
			prev_body = explorer.body.visible
		if explorer.camera_blocked:
			blocked += 1
		prev_pos = pos
		prev_dist = dist
		prev_yaw = yaw
	return {
		"ok": true, "ext_snaps": ext_snaps, "ext_max": ext_max, "retract_max": retract_max,
		"pos_max": pos_max, "view_dev_max": view_dev_max, "view_jumps": view_jumps,
		"body_toggles": body_toggles, "blocked": blocked, "dist_min": dist_min,
		"first_snap": first_snap,
	}


func _scenario() -> void:
	# Windowed entry: one rendered frame per physics tick at 60 Hz, so the sweep
	# measures the boom and view without depending on the host's refresh rate.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.size = Vector2i(1280, 720)
	Engine.max_fps = 60
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	explorer.set_active(true)
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.camera_lead_yaw = 0.0
	explorer._apply_view()
	await _frames(6)
	explorer.qa_look_input = true

	# A. Third person: _look must not touch the camera's own rotation, and a
	# frame with no physics tick must keep the view the body turn asked for.
	explorer.camera_lead_yaw = 0.0
	await _frames(2)
	var yaw0 := _yaw_of_camera()
	var body_yaw0: float = explorer.rotation.y
	var cam_local_y := explorer.camera.rotation.y
	# One 2 px mouse step through the real _input -> _look chain: small enough
	# that the lead yaw stays near zero, so the old write replaced look_at's
	# ~0.21 rad side-offset yaw wholesale.
	_mouse_move(2.0, 0.0)
	var body_delta := wrapf(explorer.rotation.y - body_yaw0, -PI, PI)
	var cam_local_y_after := explorer.camera.rotation.y
	_check(absf(body_delta) > 0.0005,
		"the injected mouse step reaches the look chain (body turned %.4f rad)" % body_delta)
	_check(absf(cam_local_y_after - cam_local_y) < 0.0001,
		"third person look leaves the camera local yaw alone (was %.4f now %.4f)" % [cam_local_y, cam_local_y_after])
	# This is the rendered frame before the next physics tick: the body has turned
	# and the camera's global direction must turn with it, not yaw sideways by
	# the boom's side offset.
	var expected_yaw: float = yaw0 + body_delta
	var got_yaw := _yaw_of_camera()
	var dev := absf(wrapf(got_yaw - expected_yaw, -PI, PI))
	_check(dev <= VIEW_TOL_RAD,
		"a third-person look before the next physics tick keeps the view direction (off by %.4f rad)" % dev)
	explorer.camera_lead_yaw = 0.0
	await _frames(2)

	# First person still takes the lead yaw.
	explorer.toggle_view()
	await _frames(2)
	explorer.camera_lead_yaw = 0.0
	explorer._look(Vector2(10.0, 0.0))
	var fp_lead: float = explorer.camera.rotation.y
	_check(not explorer.third_person and absf(fp_lead) > 0.001,
		"first person _look still applies the lead yaw (%.4f rad)" % fp_lead)
	explorer.toggle_view()
	explorer.camera_lead_yaw = 0.0
	explorer.look_pitch = 0.0
	await _frames(3)
	_check(explorer.third_person, "the view is back in third person for the turn sweeps")

	# B. Full turn sweeps at the four spots.
	for spot: String in SPOTS:
		var r := await _sweep(spot)
		if not bool(r.get("ok", false)):
			_check(false, "spot %s opened and swept" % spot)
			continue
		print("GUARD spot=%s ext_snaps=%d ext_max=%.3f retract_max=%.3f pos_max=%.3f view_dev_max=%.4f view_jumps=%d body_toggles=%d blocked=%d dist_min=%.2f first_snap=%d" % [
			spot, r["ext_snaps"], r["ext_max"], r["retract_max"], r["pos_max"], r["view_dev_max"],
			r["view_jumps"], r["body_toggles"], r["blocked"], r["dist_min"], r["first_snap"]])
		_check(int(r["ext_snaps"]) == 0,
			"%s turn: the boom never snaps out (max extension step %.2f m/frame, %d over %.2f m)" % [
				spot, r["ext_max"], r["ext_snaps"], EXT_SNAP_M])
		_check(int(r["view_jumps"]) == 0,
			"%s turn: the view keeps step with the mouse (max deviation %.4f rad, %d jumps)" % [
				spot, r["view_dev_max"], r["view_jumps"]])
		if spot == "meadow":
			_check(float(r["dist_min"]) > 3.5,
				"meadow pickup turn keeps the full arm (min %.2f m)" % r["dist_min"])
	_complete()
