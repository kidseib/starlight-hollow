extends "res://tools/qa/qa_base.gd"

## Piece 185: what the Words glade costs on the frame a child plays, at the
## glade itself. The same shape as `qa_184_falls_cost.gd`: 300 timed frames from
## the arrival stand while she walks in and turns, then the dress shown against
## hidden, three passes, so the ground this pass adds is measured and not
## guessed. Vsync off, so the numbers are real. The floor is 22.22 ms.

const FILL_FRAMES := 300
const SAMPLES := 120
const FLOOR_MS := 1000.0 / 45.0


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the cost probe needs a window")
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
	await _seconds(1.2)
	print("F185C view=%dx%d camera=%s dress=%s" % [
		DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		"chase" if ex.third_person else "first",
		"yes" if is_instance_valid(island.words_dress) else "no",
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
			print("F185C_OVER frame=%d ms=%.1f draws=%d obj=%d" % [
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
	frames.sort()
	var mean_ms := total / float(frames.size())
	print("F185C_FILL frames=%d ms_mean=%.2f fps_mean=%.1f ms_p95=%.1f worst=%.1f at_frame=%d over22=%d" % [
		frames.size(), mean_ms, 1000.0 / mean_ms,
		frames[int(round(0.95 * float(frames.size() - 1)))], worst, worst_at, over,
	])
	_check(worst < FLOOR_MS * 1.5, "the worst glade frame is not a spike (%.1f ms)" % worst)

	var shown: Array[float] = []
	var hidden: Array[float] = []
	for pass_index in 3:
		island.set_words_dress_visible(true)
		shown.append(await _sample())
		island.set_words_dress_visible(false)
		hidden.append(await _sample())
	island.set_words_dress_visible(true)
	var on_ms := _median(shown)
	var off_ms := _median(hidden)
	print("F185C_DRESS on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%+.2f runs=%s/%s" % [
		on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, on_ms - off_ms,
		"%s" % [shown], "%s" % [hidden],
	])
	_check(on_ms < FLOOR_MS, "the glade frame with its dress is inside the floor (%.2f < %.2f ms)" % [on_ms, FLOOR_MS])


func _median(values: Array[float]) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


func _sample() -> float:
	for i in 10:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(SAMPLES)
