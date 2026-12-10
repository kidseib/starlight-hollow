extends "res://tools/qa/qa_base.gd"

## The falls at Low, from the child's landing spot, for 5,280 frames: mean fps
## and how many frames fell under 45 fps. Vsync is off so the number is real.
##
## Run: qa.ps1 -Scenario tools/qa/qa_falls_perf.gd

const FRAMES := 5280
const FPS_FLOOR := 45.0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.hud.set_quality("low")
	root.size = Vector2i(1920, 1080)
	Engine.max_fps = 0
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("falls", true):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(2.0)
	var ex = game.explorer
	var ground: float = game.island._ground_at(0.0, 32.0)
	ex.global_position = Vector3(0.0, ground + 0.05, 32.0)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.12
	await _frames(20)
	_check(ex.active, "the world is playing")
	_check(game.hud.quality == "low", "the sample runs at Low (%s)" % game.hud.quality)
	print("FALLS_PERF quality=%s window=%dx%d frames=%d" % [game.hud.quality, root.size.x, root.size.y, FRAMES])

	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	var turn := 0.0
	while frames.size() < FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
		turn += frames[-1]
		if turn > 2.0:
			turn = 0.0
			_mouse_move(14.0, 0.0)

	var total := 0.0
	var below := 0
	for value: float in frames:
		total += value
		if 1.0 / value < FPS_FLOOR:
			below += 1
	var mean := total / maxf(float(frames.size()), 1.0)
	var sorted := frames.duplicate()
	sorted.sort()
	print("FALLS_PERF frames=%d fps_mean=%.1f fps_min=%.1f below45=%d ms_p95=%.1f ms_max=%.1f" % [
		frames.size(), 1.0 / mean, 1.0 / float(sorted[sorted.size() - 1]), below,
		float(sorted[int(round(0.95 * float(sorted.size() - 1)))]) * 1000.0,
		float(sorted[sorted.size() - 1]) * 1000.0,
	])
	_check(frames.size() >= FRAMES, "the sample holds %d frames" % frames.size())
