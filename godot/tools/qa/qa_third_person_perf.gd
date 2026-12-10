# Branch-only perf probe for iteration 151: samples draw calls, process time
# and frame rate in third person, then in first person, at the same spot.
# It needs a real window and GPU.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --audio-driver Dummy --script res://tools/qa/qa_third_person_perf.gd
extends "res://tools/qa/qa_base.gd"

const SAMPLE_MS := 4000
const SKIP_FRAMES := 60


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(6)
	game.hud.set_quality("medium")
	root.size = Vector2i(1280, 720)
	await _seconds(3.0)
	var ex = game.explorer
	_check(ex.third_person, "the perf sample starts in third person")
	var third: Dictionary = await _sample()
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(40)
	_check(not ex.third_person, "the perf sample switches to first person")
	var first: Dictionary = await _sample()
	print("PERF third draws=%.1f process_ms=%.2f peak=%.2f fps=%.1f" % [third.draws, third.proc, third.peak, third.fps])
	print("PERF first draws=%.1f process_ms=%.2f peak=%.2f fps=%.1f" % [first.draws, first.proc, first.peak, first.fps])
	print("PERF delta draws=%+.1f process_ms=%+.2f fps=%+.1f" % [
		third.draws - first.draws, third.proc - first.proc, third.fps - first.fps])
	_check(third.fps > 1.0 and first.fps > 1.0, "both views render frames")


func _sample() -> Dictionary:
	for i in SKIP_FRAMES:
		await physics_frame
	var draws := 0.0
	var proc := 0.0
	var peak := 0.0
	var frames := 0
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < SAMPLE_MS:
		await physics_frame
		draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var step := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		proc += step
		peak = maxf(peak, step)
		frames += 1
	var elapsed := (Time.get_ticks_msec() - started) / 1000.0
	return {
		"draws": draws / maxf(frames, 1),
		"proc": proc / maxf(frames, 1),
		"peak": peak,
		"fps": frames / maxf(elapsed, 0.001),
	}
