extends "res://tools/qa/qa_base.gd"

## Piece 184: what the Falls costs on the frame a child plays, at the Falls
## itself, and what the landmark's warm lamp costs, which no cost probe has ever
## measured.
##
## Three parts, one run:
##   1. the fill sample: 300 frames from the arrival stand while she walks in and
##      turns, every frame timed, the worst frame and how many are over the
##      45 fps floor (22.22 ms) named with the draws on screen;
##   2. the lamp: 120 frames with the landmark lamp on, then 120 with it off,
##      twice, so the difference is the cost of that one light;
##   3. the dress: 120 frames with the Falls dress shown, then hidden, twice, so
##      the ground this pass adds is not a guess either.
##
## Vsync is off, so the numbers are real. The floor is 22.22 ms.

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
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	ex.global_position = Vector3(0.0, island._ground_at(0.0, 31.2) + 0.10, 31.2)
	ex.velocity = Vector3.ZERO
	await _frames(8)
	await _turn_to(Vector3(1.0, 0.9, 23.0), 0.05)
	await _seconds(1.2)
	print("F184C view=%dx%d camera=%s lamp=%s" % [
		DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		"chase" if ex.third_person else "first",
		"on" if is_instance_valid(island.beacon_light) and island.beacon_light.visible else "off",
	])

	# 1. The fill sample: walk in and turn, timed frame by frame.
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
			print("F184C_OVER frame=%d ms=%.1f draws=%d obj=%d" % [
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
	print("F184C_FILL frames=%d ms_mean=%.2f fps_mean=%.1f ms_p95=%.1f worst=%.1f at_frame=%d over22=%d" % [
		frames.size(), mean_ms, 1000.0 / mean_ms,
		frames[int(round(0.95 * float(frames.size() - 1)))], worst, worst_at, over,
	])
	_check(worst < FLOOR_MS * 1.5, "the worst Falls frame is not a spike (%.1f ms)" % worst)

	# 2. The landmark lamps, which no cost probe has measured before. They are
	#    children of the landmark node, not of the island, so they are found in
	#    the live tree and switched together: the pair is what the wheel's warm
	#    light costs the frame.
	var lamps: Array[OmniLight3D] = []
	if is_instance_valid(island.landmark):
		for node: Node in island.landmark.find_children("*", "OmniLight3D", true, false):
			lamps.append(node as OmniLight3D)
	var on_ms := 0.0
	var off_ms := 0.0
	if not lamps.is_empty():
		var shown: Array[float] = []
		var hidden: Array[float] = []
		for pass_index in 3:
			for light: OmniLight3D in lamps:
				light.visible = true
			shown.append(await _sample())
			for light: OmniLight3D in lamps:
				light.visible = false
			hidden.append(await _sample())
		for light: OmniLight3D in lamps:
			light.visible = true
		on_ms = _median(shown)
		off_ms = _median(hidden)
		print("F184C_LAMP on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%+.2f runs=%s/%s" % [
			on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, on_ms - off_ms,
			"%s" % [shown], "%s" % [hidden],
		])
	else:
		print("F184C_LAMP missing")

	# 3. The dress this pass adds, shown against hidden.
	var dress_on := 0.0
	var dress_off := 0.0
	var d_shown: Array[float] = []
	var d_hidden: Array[float] = []
	for pass_index in 3:
		island.set_falls_dress_visible(true)
		d_shown.append(await _sample())
		island.set_falls_dress_visible(false)
		d_hidden.append(await _sample())
	island.set_falls_dress_visible(true)
	dress_on = _median(d_shown)
	dress_off = _median(d_hidden)
	print("F184C_DRESS on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%+.2f runs=%s/%s" % [
		dress_on, 1000.0 / dress_on, dress_off, 1000.0 / dress_off, dress_on - dress_off,
		"%s" % [d_shown], "%s" % [d_hidden],
	])
	_check(dress_on < FLOOR_MS, "the Falls frame with its dress is inside the floor (%.2f < %.2f ms)" % [dress_on, FLOOR_MS])
	_check(dress_on - dress_off < 1.5, "the Falls dress costs less than 1.5 ms (%.2f ms)" % (dress_on - dress_off))


## The middle value of a run set, so one slow pass on a busy desktop cannot
## become the answer on its own.
func _median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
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
