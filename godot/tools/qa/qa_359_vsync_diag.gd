extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: present/vsync diagnostic at the Cove shore stand, one
## process. Samples 120 frames in four states in this order: default (do not
## touch vsync/max_fps), off (VSYNC_DISABLED + max_fps 0 + 10 frames),
## off_reassert (same again), on (VSYNC_ENABLED). Prints vsync/focus before and
## after each sample, environment refresh, and frame stats. Read-only.

const BUDGET_MS := 1000.0 / 45.0


func _sample(tag: String) -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(10)


func _measure(tag: String) -> void:
	var before_mode := DisplayServer.window_get_vsync_mode() if DisplayServer.get_name() != "headless" else -1
	var before_fps := Engine.max_fps
	var before_focus := DisplayServer.window_is_focused() if DisplayServer.get_name() != "headless" else false
	var refresh := DisplayServer.screen_get_refresh_rate() if DisplayServer.get_name() != "headless" else 0.0
	var host_before := host_load_text()
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 120:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
	var host_after := host_load_text()
	var after_mode := DisplayServer.window_get_vsync_mode() if DisplayServer.get_name() != "headless" else -1
	var after_focus := DisplayServer.window_is_focused() if DisplayServer.get_name() != "headless" else false
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for v in frames:
		total += v
		if v * 1000.0 > BUDGET_MS:
			over += 1
	var mean := total / 120.0
	var ms := mean * 1000.0
	var p95_ms: float = sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0
	var mx_ms: float = sorted[sorted.size() - 1] * 1000.0
	print("AUD359_VSYNC_DIAG tag=%s before_vsync=%d before_max_fps=%d before_focus=%s after_vsync=%d after_focus=%s refresh=%.0f mode=%d window=%dx%d fps=%.1f ms=%.2f p95=%.2f max=%.2f over22=%d before=[%s] after=[%s]" % [
		tag, before_mode, before_fps, str(before_focus), after_mode, str(after_focus), refresh,
		DisplayServer.window_get_mode() if DisplayServer.get_name() != "headless" else -1,
		DisplayServer.window_get_size().x if DisplayServer.get_name() != "headless" else 0,
		DisplayServer.window_get_size().y if DisplayServer.get_name() != "headless" else 0,
		(1.0 / maxf(mean, 0.00001)), ms, p95_ms, mx_ms, over, host_before, host_after,
	])


func _scenario() -> void:
	game.hud.set_quality("low")
	root.size = Vector2i(1920, 1080)
	await _skip_cinematic()
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing")
	if not await _go("cove"):
		_check(false, "The probe reaches the Cove")
		return
	await _seconds(1.6)
	_check(game.island.id == "cove", "The probe is in the Cove")
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("AUD359_VSYNC_BOOT game_vsync=%d game_max_fps=%d focus=%s refresh=%.0f does_nothing_probe=%s" % [
		DisplayServer.window_get_vsync_mode(), Engine.max_fps,
		str(DisplayServer.window_is_focused()), DisplayServer.screen_get_refresh_rate(),
		"yes",
	])
	var island = game.island
	explorer.third_person = true
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, float(island._ground_at(0.0, -40.0)) + 0.12, -40.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(4.0, 0.0, -52.0))
	await _seconds(0.8)
	await _frames(20)

	# 1. Default: do not touch vsync or max_fps after the game's own boot.
	await _measure("default")

	# 2. Off, wait 10 frames.
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(10)
	await _measure("off")

	# 3. Off again, wait 10 frames.
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(10)
	await _measure("off_reassert")

	# 4. On, wait 10 frames.
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = 0
	await _frames(10)
	await _measure("on")
	print("AUD359_VSYNC_DIAG_DONE")
