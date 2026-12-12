extends "res://tools/qa/qa_base.gd"

## Piece 213: a sustained frame sample of the Words zone itself.
##
## 212's route sample walked the Meadow and never entered this zone, so it could
## not say anything about the zone's own light. This one travels to the glade,
## stands where the child lands, and walks the zone for 60 s after a 3 s warm-up,
## turning to sweep the view and steering back toward the middle when it nears the
## rim. Every frame delta is recorded, so the mean, the p95/p99, the frames under
## the 45 fps budget and the seconds whose mean is under it are all the zone's own.
##
## Vsync is off so the 75+ target can be measured at all. Windowed only.

const SECONDS := 60.0
const WARMUP := 3.0
const FPS_FLOOR := 45.0


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the route probe needs a window")
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var want := OS.get_environment("QA_QUALITY").to_lower()
	if want in ["low", "medium", "high"]:
		game.hud.set_quality(want)
	root.size = Vector2i(1920, 1080)
	await _wait_control()
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.8)
	print("QA_SAMPLE zone=words quality=%s window=%dx%d" % [game.hud.quality, root.size.x, root.size.y])
	Engine.max_fps = 0
	_check(explorer.active, "The world is playing")
	_check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "Vsync is off for the sample")

	var ground: float = game.island._ground_at(0.0, 31.0)
	explorer.global_position = Vector3(0.0, ground + 0.05, 31.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, 1.0, 12.0))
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
		# Stay in the glade: the rim is at about 40 m from the middle.
		if Vector2(here.x, here.z).length() > 34.0:
			_aim_at(Vector3(0.0, 1.0, 12.0))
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
	print("WORDS_ROUTE zone=words window=%dx%d viewport=%dx%d frames=%d seconds=%.1f fps_min=%.1f fps_mean=%.1f below45=%d slow_seconds=%d of=%d ms_p95=%.1f ms_p99=%.1f ms_max=%.1f moved=%.1f creeps=%d" % [
		root.size.x, root.size.y, root.get_visible_rect().size.x, root.get_visible_rect().size.y,
		frames.size(), SECONDS, 1.0 / worst, 1.0 / mean, below, slow_seconds, buckets.size(),
		_pick(sorted, 0.95) * 1000.0, _pick(sorted, 0.99) * 1000.0, worst * 1000.0, moved, int(stall)])
	_check(frames.size() > 2000, "The sample holds enough frames (%d)" % frames.size())
	_check(moved > 40.0, "The child travelled the zone (%.1f m)" % moved)


func _pick(sorted: Array, at: float) -> float:
	return float(sorted[int(round(at * float(sorted.size() - 1)))])
