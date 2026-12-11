extends "res://tools/qa/qa_base.gd"

## Piece 180: the three cold-start events that each force new draws — the first
## change of view, the first pad bounce and the first lantern zap. Each is timed
## from a cold start (its run boots, then does that one thing first).

const FPS_BUDGET_MS := 1000.0 / 45.0


func _time(tag: String, frames: int) -> void:
	var total := 0.0
	var worst := 0.0
	var over := 0
	var last := Time.get_ticks_usec()
	for i in frames:
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		total += ms
		worst = maxf(worst, ms)
		if ms > FPS_BUDGET_MS:
			over += 1
	print("FIRSTS180 %s frames=%d ms_mean=%.2f ms_worst=%.1f over22=%d" % [
		tag, frames, total / float(frames), worst, over,
	])


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	# The first change of view: the camera moves for the first time, which draws
	# surfaces the opening shot never had.
	await _time("before_view", 10)
	_mouse_move(30.0, 0.0)
	await _time("first_view_change", 40)
	# The first pad bounce. The Falls is a different island, so this also pays the
	# first travel: the number is for the cold case a player meets.
	if not await _go("falls", true):
		_check(false, "The probe reaches the Falls")
		return
	await _frames(10)
	var pad = game.island.bounce_pads[2] if not game.island.bounce_pads.is_empty() else null
	if is_instance_valid(pad):
		explorer.global_position = Vector3(pad.position.x, pad.ground + 0.10, pad.position.z)
		await _time("first_pad_bounce", 60)
	else:
		_check(false, "The Falls carries a pad")
	# The first lantern zap from a cold start: back to the Meadow, the dark lantern
	# in view, and the zap that relights it.
	if not await _go("meadow", true):
		_check(false, "The probe returns to the Meadow")
		return
	await _frames(10)
	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow lantern exists")
		return
	var at: Vector3 = lantern.global_position
	explorer.global_position = at + Vector3(0.0, 0.0, 2.2)
	explorer.camera.global_position = at + Vector3(0.0, 1.7, 2.6)
	explorer.camera.look_at(at + Vector3(0.0, 1.7, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(8)
	if not lantern.is_lantern_lit():
		lantern._pay()
	await _time("first_lantern_zap", 120)
