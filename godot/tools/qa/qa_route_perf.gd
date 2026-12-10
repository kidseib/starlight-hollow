extends "res://tools/qa/qa_base.gd"

## A sustained frame sample of route travel, for the 45 fps floor / 75+ target.
##
## Windowed only: it needs a real GPU and a real window. It walks the meadow path
## for 60 s after a 3 s warm-up, turns to sweep the view, and records every frame
## delta. Reports the low (1 / worst frame), the mean, the number of frames over
## the 45 fps budget (22.2 ms), the number of seconds whose mean is under 45, and
## the p95/p99 frame times. Vsync is off so the 75+ target can be measured at all;
## a 60 Hz cap would hide everything above 60.

const SECONDS := 60.0
const WARMUP := 3.0
const FPS_FLOOR := 45.0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# The preset under test comes from the environment so one probe can sample
	# each level on the same route. Every level is sampled at 1920x1080, the
	# handheld screen, so the numbers answer the 1080p question.
	var want := OS.get_environment("QA_QUALITY").to_lower()
	if want in ["low", "medium", "high"]:
		game.hud.set_quality(want)
	root.size = Vector2i(1920, 1080)
	print("QA_SAMPLE quality=%s window=%dx%d" % [game.hud.quality, root.size.x, root.size.y])
	Engine.max_fps = 0
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing")
	_check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "Vsync is off for the sample")

	var ground: float = game.island._ground_at(0.0, 28.0)
	explorer.global_position = Vector3(0.0, ground + 0.05, 28.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, 1.0, 8.0))
	await _frames(20)
	_key(KEY_W, true)

	var frames: Array[float] = []
	var buckets: Array = []
	var bucket_sum := 0.0
	var bucket_n := 0
	var last := Time.get_ticks_usec()
	var start := last
	var since_check := 0.0
	var previous := explorer.global_position
	var stall := 0.0
	var moved := 0.0
	var turn := 0.0
	var dodge := KEY_A
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var elapsed := float(now - start) / 1000000.0
		if elapsed > WARMUP:
			frames.append(delta)
			bucket_sum += delta
			bucket_n += 1
		var here := explorer.global_position
		since_check += delta
		if since_check >= 1.0:
			var step := Vector2(here.x - previous.x, here.z - previous.z).length()
			if elapsed > WARMUP:
				moved += step
				if step < 1.2:
					stall += 1.0
				# Close a one-second bucket so "constant" and "occasional" differ.
				if bucket_n > 0:
					buckets.append(1.0 / (bucket_sum / float(bucket_n)))
				bucket_sum = 0.0
				bucket_n = 0
			previous = here
			since_check = 0.0
			if elapsed > WARMUP and step < 1.2:
				_key(KEY_W, false)
				_key(dodge, true)
				await _frames(8)
				_key(dodge, false)
				dodge = KEY_D if dodge == KEY_A else KEY_A
				_key(KEY_W, true)
		turn += delta
		if turn > 1.5:
			turn = 0.0
			_mouse_move(18.0, 0.0)
		# Keep on the island and keep the view changing.
		if Vector2(here.x, here.z).length() > 40.0:
			_aim_at(Vector3(0.0, 1.0, 8.0))
		if elapsed > WARMUP + SECONDS:
			break
	_key(KEY_W, false)

	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for value: float in frames:
		total += value
	var mean := total / maxf(float(frames.size()), 1.0)
	var worst: float = sorted[sorted.size() - 1]
	var below := 0
	for value: float in frames:
		if 1.0 / value < FPS_FLOOR:
			below += 1
	var slow_seconds := 0
	for value: float in buckets:
		if value < FPS_FLOOR:
			slow_seconds += 1
	print("ROUTE_PERF window=%dx%d viewport=%dx%d frames=%d seconds=%.1f fps_min=%.1f fps_mean=%.1f below45=%d slow_seconds=%d of=%d ms_p95=%.1f ms_p99=%.1f ms_max=%.1f moved=%.1f creeps=%d" % [
		root.size.x, root.size.y, root.get_visible_rect().size.x, root.get_visible_rect().size.y,
		frames.size(), SECONDS, 1.0 / worst, 1.0 / mean, below, slow_seconds, buckets.size(),
		_pick(sorted, 0.95) * 1000.0, _pick(sorted, 0.99) * 1000.0, worst * 1000.0, moved, int(stall)])
	_check(frames.size() > 2000, "The sample holds enough frames (%d)" % frames.size())
	_check(moved > 40.0, "The child travelled the route (%.1f m)" % moved)


func _pick(sorted: Array, at: float) -> float:
	return float(sorted[int(round(at * float(sorted.size() - 1)))])
