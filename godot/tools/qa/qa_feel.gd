# Feel probe for the third-person pass: measures the camera settle after a
# sharp turn and after a land, the stop distance from full run, the start time,
# and the land's rumble and dust counters. Run it windowed, on the real tree.
#
#   ... --script res://tools/qa/qa_feel.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"


func _ideal() -> Vector3:
	var ex = game.explorer
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	var off := Basis(Vector3.RIGHT, clampf(ex.look_pitch, -0.9, 0.9)) * Vector3(0.85, 1.8, 4.0)
	return head + Basis(Vector3.UP, ex.rotation.y) * off


func _err() -> float:
	return game.explorer.camera.global_position.distance_to(_ideal())


func _flat_speed() -> float:
	return Vector2(game.explorer.velocity.x, game.explorer.velocity.z).length()


## 629: a normal jump is a held press, the way a child plays it and the way
## movement_feel_smoke._measure_jump does it: the button is held 32 frames and
## let go after the apex (533 ms), so the jump is the full 1.75 m arc and it
## lands hard. A bare `pending_jump = true` is a one-frame tap; before 629's
## jump-cut fix that was the 2.5-3.1 m floaty jump (HEAD read apex=3.08,
## air=1.48 s), after it a one-frame tap is a small hop whose soft landing
## dips 0.025 m, under the unchanged 0.03 m camera-dip bar. The stimulus is the
## normal jump; no check or bar changed.
func _normal_jump(landed: Array) -> void:
	Input.action_press("jump")
	explorer.pending_jump = true
	for i in 240:
		await physics_frame
		if i == 32:
			Input.action_release("jump")
		if landed[0]:
			break
	Input.action_release("jump")


func _counter(name: String) -> int:
	var value = game.explorer.get(name)
	return value if typeof(value) == TYPE_INT else -1


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(20)
	var ex = game.explorer
	_check(ex.third_person, "the feel pass runs in third person")
	# 591: the open spawn stand, kept for the synthetic-target zap check below.
	var start_spot: Vector3 = ex.global_position
	var start_yaw: float = ex.rotation.y

	# Sharp turn: run, flip 120 degrees, time the camera until the chase offset
	# is within 5 cm.
	Input.action_press("forward")
	await _seconds(1.4)
	var running := _flat_speed()
	var puffs_before_turn: int = _counter("puff_events")
	ex.rotation.y += deg_to_rad(120.0)
	var turn_start := Time.get_ticks_msec()
	var turn_ms := -1
	var err_at := -1.0
	for i in 150:
		await physics_frame
		if _err() < 0.05 and i > 2:
			turn_ms = Time.get_ticks_msec() - turn_start
			err_at = _err()
			break
	var turn_puffs: int = _counter("puff_events")
	Input.action_press("forward")
	await _seconds(1.6)
	var run_puffs: int = _counter("puff_events")
	Input.action_release("forward")
	print("FEEL turn settle_ms=%d err=%.2f run=%.2f m/s turn_puffs=%d run_puffs=%d" % [turn_ms,
		err_at, running, turn_puffs - puffs_before_turn, run_puffs - turn_puffs])
	_check(turn_ms > 0 and turn_ms < 600, "the camera settles a sharp turn in %d ms" % turn_ms)

	# A turn on the pad's look path: a full right stick for three quarters of a
	# second, the same `_look(stick * delta * 2.1)` call the gamepad path makes.
	# 596: `_look` applies the comfort sensitivity, so the printed angle is the
	# yaw actually turned (1.57 rad at sensitivity 1.0, 3.14 rad at the 594
	# default 2.0), not the 2.1 rad/s stick input alone.
	Input.action_press("forward")
	await _seconds(0.8)
	var pad_puffs: int = _counter("puff_events")
	var pad_yaw0: float = ex.rotation.y
	for i in 45:
		ex._look(Vector2((1.0 / 60.0) * 2.1, 0))
		await physics_frame
		if i == 20:
			await _capture("06-pad-turn")
	var pad_turned := absf(angle_difference(pad_yaw0, ex.rotation.y))
	Input.action_release("forward")
	print("FEEL pad_turn %.2f rad puffs=%d sensitivity=%.2f" % [pad_turned, _counter("puff_events") - pad_puffs, ex.sensitivity])
	_check(_counter("puff_events") > pad_puffs, "a pad-speed turn makes a dust puff")

	# Land: jump, wait for the land, then read the camera's dip and the time it
	# takes to return to its standing height.
	# 596: the chase camera's height is `head + CAM_HEIGHT * _cam_safe`, and the
	# boom eases back out (CAM_EXTEND_RATE) after a turn or a run pulls it in, so
	# the pre-jump height can still be 2-3 cm below the settled height and can
	# extend further while she is in the air. Measuring the dip against the
	# settled height AT THE LANDING SPOT (read after the landing, once the camera
	# and the boom have stopped) measures the real dip; the old pre-jump sample
	# mixed the boom's extension into it (at the 11.102 spot `_cam_safe` 0.987 ->
	# 1.000 during the jump shrank the reading 0.054 -> 0.027). The pre-jump
	# height is kept in the log as `cam_rest_pre`.
	await _seconds(0.8)
	var cam_rest: float = ex.camera.global_position.y
	var lr_before: int = _counter("land_rumbles")
	var draws_rest := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prims_rest := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var landed_at := [0]
	ex.landed.connect(func() -> void: landed_at[0] = Time.get_ticks_msec(), CONNECT_ONE_SHOT)
	await _normal_jump(landed_at)
	var cam_min: float = ex.camera.global_position.y
	var min_scale := 1.0
	var min_dip := 0.0
	var dust_at_land := false
	var clip_at_land := ""
	var draws_peak := 0
	var prims_peak := 0
	var samples_y: Array[float] = []
	var samples_ms: Array[int] = []
	for i in 150:
		await physics_frame
		draws_peak = maxi(draws_peak, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		prims_peak = maxi(prims_peak, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		cam_min = minf(cam_min, ex.camera.global_position.y)
		min_scale = minf(min_scale, ex.body.scale.y)
		min_dip = minf(min_dip, ex.landing_dip)
		samples_y.append(ex.camera.global_position.y)
		samples_ms.append(Time.get_ticks_msec() - landed_at[0])
		if i < 12:
			dust_at_land = dust_at_land or ex.get_node_or_null("LandDust").emitting
			clip_at_land = ex.current_clip
		# Record the whole land, then read the settled height at the landing
		# spot: stop once the dip is spent and the camera and boom have held
		# still for five frames (596).
		if i > 6 and ex.landing_dip == 0.0 and samples_y.size() >= 5:
			var span := 0.0
			for j in range(samples_y.size() - 5, samples_y.size()):
				span = maxf(span, absf(samples_y[j] - samples_y[j - 1]))
			if span < 0.0002:
				break
	var cam_rest_land: float = samples_y[samples_y.size() - 1]
	var land_ms := -1
	var land_frames := 0
	# Same settle rule as before (within 2 cm of rest, not before frame 8), now
	# against the settled height at the landing spot.
	for i in range(7, samples_y.size()):
		if absf(samples_y[i] - cam_rest_land) < 0.02:
			land_ms = samples_ms[i]
			land_frames = i + 1
			break
	# 591: name the sample count and the frame time, and record the camera and
	# dip offset left at the end of the window, so a settle time is measured and
	# a missing settle shows what the camera actually did.
	var cam_end_err: float = ex.camera.global_position.y - cam_rest_land
	var dip_end: float = ex.landing_dip
	var frame_ms := 1000.0 / maxf(float(Engine.physics_ticks_per_second), 0.001)
	var avg_frame_ms := (float(land_ms) / float(land_frames)) if land_ms > 0 and land_frames > 0 else -1.0
	print("FEEL land settle_ms=%d settle_frames=%d frame_ms=%.1f avg_frame_ms=%.1f cam_dip=%.3f cam_end_err=%.3f dip_end=%.3f clip=%s scale_min=%.3f dip_min=%.3f dust=%s cam_rest_pre=%.4f cam_rest_land=%.4f samples=%d" % [land_ms,
		land_frames, frame_ms, avg_frame_ms, cam_rest_land - cam_min, cam_end_err, dip_end,
		clip_at_land, min_scale, min_dip, str(dust_at_land), cam_rest, cam_rest_land, samples_y.size()])
	_check(land_ms > 0 and land_ms < 500, "the camera settles a land in %d ms (%d frames)" % [land_ms, land_frames])
	_check(cam_rest_land - cam_min > 0.03, "the chase camera dips %.3f m on a land" % (cam_rest_land - cam_min))
	_check(min_scale < 0.98, "the body squashes to %.3f on a land" % min_scale)
	print("FEEL dust particles=%d draws %d->%d prims %d->%d" % [ex.dust.amount, draws_rest, draws_peak, prims_rest, prims_peak])
	_check(_counter("land_rumbles") == lr_before + 1,
		"one land gives one land rumble (%d -> %d)" % [lr_before, _counter("land_rumbles")])

	# Stop distance and start time from rest.
	await _seconds(0.8)
	var from: Vector3 = ex.global_position
	Input.action_press("forward")
	var launch := Time.get_ticks_msec()
	var start_ms := -1
	for i in 120:
		await physics_frame
		if _flat_speed() >= 6.7:
			start_ms = Time.get_ticks_msec() - launch
			break
	await _seconds(0.6)
	var speed_before := _flat_speed()
	var at_time := Time.get_ticks_msec()
	var at: Vector3 = ex.global_position
	Input.action_release("forward")
	var stop_ms := -1
	for i in 150:
		await physics_frame
		if _flat_speed() < 0.1:
			stop_ms = Time.get_ticks_msec() - at_time
			break
	var stop_dist := Vector2(ex.global_position.x - at.x, ex.global_position.z - at.z).length()
	print("FEEL start_ms=%d stop_ms=%d stop_dist=%.2f m from=%.2f m/s" % [start_ms,
		stop_ms, stop_dist, speed_before])
	_check(stop_dist < 0.8, "a full run stops in %.2f m" % stop_dist)
	_check(start_ms > 0 and start_ms < 400, "a run reaches speed in %d ms" % start_ms)

	# Jump reads: apex, air time, landing clip.
	# 631: this read holds jump for 32 frames like `_normal_jump()`, so it reads
	# the normal held jump (the one the player makes) and not a one-frame tap.
	await _seconds(0.6)
	var jump_from: float = ex.global_position.y
	var apex := jump_from
	var air := 0
	var lag_max := 0.0
	var lag_at_apex := 0.0
	Input.action_press("jump")
	ex.pending_jump = true
	for i in 200:
		await physics_frame
		if i == 32:
			Input.action_release("jump")
		air = i
		var was_apex := apex
		apex = maxf(apex, ex.global_position.y)
		var lag: float = (ex.global_position.y + 1.45 + 1.8) - ex.camera.global_position.y
		lag_max = maxf(lag_max, lag)
		if apex > was_apex:
			lag_at_apex = maxf(lag_at_apex, lag)
		if i > 20 and ex.is_on_floor():
			break
	Input.action_release("jump")
	print("FEEL jump apex=%.2f air=%.2fs lag_max=%.3f lag_apex=%.3f clip=%s" % [apex - jump_from,
		air / 60.0, lag_max, lag_at_apex, ex.current_clip])
	await _seconds(0.5)
	print("FEEL land rumble=%d" % _counter("rumble_events"))

	# A still of the land puff, taken outside every timed loop.
	var landed2 := [false]
	ex.landed.connect(func() -> void: landed2[0] = true, CONNECT_ONE_SHOT)
	await _normal_jump(landed2)
	await _frames(4)
	await _capture("05-land-puff")

	# A zap that hits: a clean target 3 m ahead, one use press. The synthetic
	# target is placed from the open spawn stand the probe started on: the
	# walked-to spot can sit in a hollow where the chase ray meets terrain
	# first (591 diagnostic: aim collider a StaticBody3D 1.5 m from the camera,
	# aim_blocked=true), which is the terrain, not the game.
	ex.velocity = Vector3.ZERO
	ex.global_position = start_spot
	ex.rotation.y = start_yaw
	await _seconds(0.6)
	await _frames(4)
	var clean := ZapTarget.new(Vector3(0.4, 0.4, 0.4))
	clean.name = "FeelTarget"
	game.add_child(clean)
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	clean.global_position = head + Basis(Vector3.UP, ex.rotation.y) * Vector3(0, 0, -3.0)
	await _frames(2)
	# 589: since 491 the third-person shot follows the chase camera centre ray;
	# aim the shot the way the game aims it, not the old head ray.
	_aim_shot_at(clean.global_position)
	await _frames(6)
	print("FEEL zap_setup child=%s cam=%s target=%s aim_collider=%s aim_point=%s blocked=%s current=%s pitch=%.3f yaw=%.3f" % [
		str(ex.global_position), str(ex.camera.global_position), str(clean.global_position),
		str(ex.aim.get_collider()), str(ex.aim_point) if ex.aim_hit_valid else "none",
		str(ex.aim_blocked), str(ex.current_target.name) if is_instance_valid(ex.current_target) else "null",
		ex.look_pitch, ex.rotation.y,
	])
	_check(ex.current_target == clean, "the zap target is in aim")
	var rumble_before := _counter("rumble_events")
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(4)
	print("FEEL zap rumble_before=%d after=%d" % [rumble_before, _counter("rumble_events")])
	clean.queue_free()

	# A first-person still of the land dip, two frames after the land.
	ex.toggle_view()
	_check(not ex.third_person, "the view is first person for the dip still")
	await _frames(10)
	var landed3 := [0]
	ex.landed.connect(func() -> void: landed3[0] = Time.get_ticks_msec(), CONNECT_ONE_SHOT)
	await _normal_jump(landed3)
	var fp_dip := 0.0
	for i in 8:
		fp_dip = minf(fp_dip, ex.landing_dip)
		if i == 2:
			await _capture("07-land-dip-fp")
		await physics_frame
	print("FEEL fp dip_min=%.3f" % fp_dip)
	ex.toggle_view()
	_check(ex.third_person, "the view is back to third person")
	await _frames(10)
	# 591: this older probe predates the completion stamp (piece 401).
	_complete()
