extends "res://tools/qa/qa_base.gd"

## Piece 188: are the Words walk-in frames over 22.2 ms a first-draw cost or the
## walk itself?
##
## The same 300-frame sample as `qa_185_words_cost.gd` (stand at the arrival
## point, walk in, turn every 30 frames), but the view is drawn for 3 s before
## the first sample frame, so every material and shader in the frame has been
## submitted at least once. If the spikes are first-draw, they move to the warm
## window and the sample reads 0 over budget; if they are the walk, they stay.

const FILL_FRAMES := 300
const FLOOR_MS := 1000.0 / 45.0


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the warm probe needs a window")
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	var island = game.island
	var ex = game.explorer
	ex.global_position = Vector3(0.0, island._ground_at(0.0, 31.2) + 0.10, 31.2)
	ex.velocity = Vector3.ZERO
	await _frames(8)
	await _turn_to(Vector3(0.0, 1.1, 23.0), 0.05)
	# The warm window: hold still and let the frame draw, timing it so the cost
	# that would have landed on frame 7 is visible here instead.
	var warm_start := Time.get_ticks_usec()
	var warm_frames: Array[float] = []
	var last_warm := warm_start
	for i in 180:
		await process_frame
		var now := Time.get_ticks_usec()
		warm_frames.append(float(now - last_warm) / 1000.0)
		last_warm = now
	var warm_worst := 0.0
	var warm_at := 0
	var warm_over := 0
	for i in warm_frames.size():
		if warm_frames[i] > warm_worst:
			warm_worst = warm_frames[i]
			warm_at = i
		if warm_frames[i] > FLOOR_MS:
			warm_over += 1
	print("W188_WARM frames=%d ms=%.0f worst=%.1f at_frame=%d over22=%d" % [
		warm_frames.size(), float(last_warm - warm_start) / 1000.0, warm_worst, warm_at, warm_over,
	])

	var frames: Array[float] = []
	var over := 0
	var worst := 0.0
	var worst_at := 0
	var last := Time.get_ticks_usec()
	_key(KEY_W, true)
	for i in FILL_FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		frames.append(ms)
		if i % 30 == 29:
			_mouse_move(14.0, 0.0)
		if ms > FLOOR_MS:
			over += 1
			print("W188_OVER frame=%d ms=%.1f draws=%d obj=%d" % [
				i, ms,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
			])
	_key(KEY_W, false)
	var total := 0.0
	for value: float in frames:
		total += value
		if value > worst:
			worst = value
			worst_at = frames.find(value)
	var mean_ms := total / float(frames.size())
	print("W188_SAMPLE frames=%d ms_mean=%.2f fps_mean=%.1f worst=%.1f at_frame=%d over22=%d" % [
		frames.size(), mean_ms, 1000.0 / mean_ms, worst, worst_at, over,
	])
	_check(true, "the Words warm sample ran (%d frames)" % frames.size())
