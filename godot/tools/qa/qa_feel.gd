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

	# Land: jump, wait for the land, then read the camera's dip and the time it
	# takes to return to its standing height.
	await _seconds(0.8)
	var cam_rest: float = ex.camera.global_position.y
	var landed_at := [0]
	ex.landed.connect(func() -> void: landed_at[0] = Time.get_ticks_msec(), CONNECT_ONE_SHOT)
	ex.pending_jump = true
	for i in 240:
		await physics_frame
		if landed_at[0] != 0:
			break
	var cam_min: float = ex.camera.global_position.y
	var land_ms := -1
	var min_scale := 1.0
	var min_dip := 0.0
	var dust_at_land := false
	var clip_at_land := ""
	for i in 150:
		await physics_frame
		cam_min = minf(cam_min, ex.camera.global_position.y)
		min_scale = minf(min_scale, ex.body.scale.y)
		min_dip = minf(min_dip, ex.landing_dip)
		if i < 12:
			dust_at_land = dust_at_land or ex.get_node_or_null("LandDust").emitting
			clip_at_land = ex.current_clip
		if i > 6 and absf(ex.camera.global_position.y - cam_rest) < 0.02:
			land_ms = Time.get_ticks_msec() - landed_at[0]
			break
	print("FEEL land settle_ms=%d cam_dip=%.3f clip=%s scale_min=%.3f dip_min=%.3f dust=%s" % [land_ms,
		cam_rest - cam_min, clip_at_land, min_scale, min_dip, str(dust_at_land)])
	_check(land_ms > 0 and land_ms < 500, "the camera settles a land in %d ms" % land_ms)
	_check(cam_rest - cam_min > 0.03, "the chase camera dips %.3f m on a land" % (cam_rest - cam_min))
	_check(min_scale < 0.98, "the body squashes to %.3f on a land" % min_scale)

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
	await _seconds(0.6)
	var jump_from: float = ex.global_position.y
	var apex := jump_from
	var air := 0
	ex.pending_jump = true
	for i in 200:
		await physics_frame
		air = i
		apex = maxf(apex, ex.global_position.y)
		if i > 20 and ex.is_on_floor():
			break
	print("FEEL jump apex=%.2f air=%.2fs clip=%s" % [apex - jump_from, air / 60.0, ex.current_clip])
	await _seconds(0.5)
	print("FEEL land rumble=%d" % _counter("rumble_events"))

	# A still of the land puff, taken outside every timed loop.
	var landed2 := [false]
	ex.landed.connect(func() -> void: landed2[0] = true, CONNECT_ONE_SHOT)
	ex.pending_jump = true
	for i in 240:
		await physics_frame
		if landed2[0]:
			break
	await _frames(4)
	await _capture("05-land-puff")

	# A zap that hits: a clean target 3 m ahead, one use press.
	var clean := ZapTarget.new(Vector3(0.4, 0.4, 0.4))
	clean.name = "FeelTarget"
	game.add_child(clean)
	var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
	clean.global_position = head + Basis(Vector3.UP, ex.rotation.y) * Vector3(0, 0, -3.0)
	await _frames(2)
	_aim_at(clean.global_position)
	await _frames(3)
	_check(ex.current_target == clean, "the zap target is in aim")
	var rumble_before := _counter("rumble_events")
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(4)
	print("FEEL zap rumble_before=%d after=%d" % [rumble_before, _counter("rumble_events")])
	clean.queue_free()
