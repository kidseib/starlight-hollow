extends "res://tools/qa/qa_base.gd"

## Piece 178: what the relit lantern's ground pool costs.
##
## One stand, one light path, three phases sampled the same way at Low quality,
## 1920x1080, vsync off:
##   before  - 1.5 s looking at the dark lantern
##   spread  - the 1.2 s from the zap: the pool grows and the glow flares
##   settled - 2.0 s after the spread, pool at rest
##
## Prints mean fps, mean ms, worst ms and frames over the 45 fps budget
## (22.2 ms) for each phase, so a one-off spike can be told from a repeatable one.

const FPS_FLOOR := 45.0
const TARGET_FPS := 75.0
const BEFORE_SECONDS := 1.5
const SPREAD_SECONDS := 1.2
const SETTLED_SECONDS := 2.0


func _sample(seconds: float, tag: String) -> void:
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	# Sample by wall clock, not by frame count: the phase must end when the pool
	# does, whatever the frame rate turns out to be.
	var spent := 0.0
	while spent < seconds:
		await process_frame
		var now := Time.get_ticks_usec()
		var frame := float(now - last) / 1000000.0
		last = now
		spent += frame
		frames.append(frame)
	var total := 0.0
	var over := 0
	var under_target := 0
	for value: float in frames:
		total += value
		if 1.0 / value < FPS_FLOOR:
			over += 1
		if 1.0 / value < TARGET_FPS:
			under_target += 1
	var sorted := frames.duplicate()
	sorted.sort()
	var mean := total / maxf(float(frames.size()), 1.0)
	print("RELIGHT_PERF %s frames=%d fps_mean=%.1f ms_mean=%.2f ms_max=%.2f over22=%.1f%% under75=%.1f%%" % [
		tag, frames.size(), 1.0 / mean, mean * 1000.0,
		float(sorted[sorted.size() - 1]) * 1000.0,
		100.0 * float(over) / float(maxi(frames.size(), 1)),
		100.0 * float(under_target) / float(maxi(frames.size(), 1)),
	])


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
	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow lantern exists")
		return
	if lantern.is_lantern_lit():
		_check(false, "The Meadow lantern starts dark for this run")
		return
	var at: Vector3 = lantern.global_position
	explorer.global_position = at + Vector3(0.0, 0.0, 2.6)
	explorer.camera.global_position = at + Vector3(0.0, 2.2, 3.4)
	explorer.camera.look_at(at + Vector3(0.0, 0.9, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(10)
	await _seconds(0.6)
	_check(explorer.active, "The world is playing")
	print("RELIGHT_PERF quality=%s window=%dx%d" % [game.hud.quality, root.size.x, root.size.y])

	await _sample(BEFORE_SECONDS, "before")
	var pay_start := Time.get_ticks_usec()
	lantern._pay()
	print("RELIGHT_PERF pay_ms=%.2f" % (float(Time.get_ticks_usec() - pay_start) / 1000.0))
	await _sample(SPREAD_SECONDS, "spread")
	await _sample(SETTLED_SECONDS, "settled")
	_check(lantern.is_lantern_lit(), "The lantern is lit")
