extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: present/vsync/refresh diagnostic at the Cove shore stand.
## Read-only: only runtime vsync mode, window mode, window size and max_fps.
## States: default (untouched), off windowed 1920x1080, off reassert,
## fullscreen borderless, exclusive fullscreen, windowed 1280x720, back
## windowed 1920x1080 with vsync on. 180 frames per state; prints percentiles
## and a frame-time histogram.

const BUDGET_MS := 1000.0 / 45.0


func _measure(tag: String, frames := 180) -> void:
	var before_mode := DisplayServer.window_get_vsync_mode()
	var before_fps := Engine.max_fps
	var refresh := DisplayServer.screen_get_refresh_rate()
	var win_mode := DisplayServer.window_get_mode()
	var win_size := DisplayServer.window_get_size()
	var screen := DisplayServer.screen_get_size()
	var focused := DisplayServer.window_is_focused()
	var host_before := host_load_text()
	var arr: Array[float] = []
	var last := Time.get_ticks_usec()
	var t0 := last
	for i in frames:
		await process_frame
		var now := Time.get_ticks_usec()
		arr.append(float(now - last) / 1000000.0)
		last = now
	var wall := float(Time.get_ticks_usec() - t0) / 1000000.0
	var host_after := host_load_text()
	var sorted := arr.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	var buckets := {"<8": 0, "8-12": 0, "12-14": 0, "14-15.5": 0, "15.5-16.0": 0, "16.0-16.8": 0, "16.8-18": 0, "18-22": 0, ">22": 0}
	for v in arr:
		var ms := v * 1000.0
		total += v
		if ms > BUDGET_MS:
			over += 1
		if ms < 8: buckets["<8"] += 1
		elif ms < 12: buckets["8-12"] += 1
		elif ms < 14: buckets["12-14"] += 1
		elif ms < 15.5: buckets["14-15.5"] += 1
		elif ms < 16.0: buckets["15.5-16.0"] += 1
		elif ms < 16.8: buckets["16.0-16.8"] += 1
		elif ms < 18: buckets["16.8-18"] += 1
		elif ms < 22: buckets["18-22"] += 1
		else: buckets[">22"] += 1
	var mean := total / float(frames)
	var ms_mean := mean * 1000.0
	var p50: float = sorted[int(round(0.50 * float(sorted.size() - 1)))] * 1000.0
	var p95: float = sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0
	var p99: float = sorted[int(round(0.99 * float(sorted.size() - 1)))] * 1000.0
	var mx: float = sorted[sorted.size() - 1] * 1000.0
	var mn: float = sorted[0] * 1000.0
	var now_utc := Time.get_datetime_string_from_system(true)
	print("AUD361_DIAG tag=%s utc=%s frames=%d wall_s=%.3f fps=%.2f ms=%.3f min=%.2f p50=%.2f p95=%.2f p99=%.2f max=%.2f over22=%d before_vsync=%d max_fps=%d after_vsync=%d after_max_fps=%d focus=%s refresh=%.0f win_mode=%d win=%dx%d screen=%dx%d hist=%s before=[%s] after=[%s]" % [
		tag, now_utc, frames, wall, 1.0 / maxf(mean, 0.00001), ms_mean, mn, p50, p95, p99, mx, over,
		before_mode, before_fps, DisplayServer.window_get_vsync_mode(), Engine.max_fps,
		str(focused), refresh, win_mode, win_size.x, win_size.y, screen.x, screen.y,
		JSON.stringify(buckets), host_before, host_after,
	])


func _set_state(win_mode: int, size: Vector2i, vsync: int) -> void:
	DisplayServer.window_set_vsync_mode(vsync)
	Engine.max_fps = 0
	if win_mode >= 0:
		DisplayServer.window_set_mode(win_mode)
	if size.x > 0:
		root.size = size
	await _frames(15)
	DisplayServer.window_move_to_foreground()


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
	print("AUD361_BOOT game_vsync=%d game_max_fps=%d focus=%s refresh=%.0f mode=%d win=%dx%d screen=%dx%d name=%s" % [
		DisplayServer.window_get_vsync_mode(), Engine.max_fps, str(DisplayServer.window_is_focused()),
		DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_mode(),
		DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y, DisplayServer.get_name(),
	])
	var island = game.island
	explorer.third_person = true
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, float(island._ground_at(0.0, -40.0)) + 0.12, -40.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(4.0, 0.0, -52.0))
	await _seconds(0.8)
	await _frames(20)

	await _measure("default")
	await _set_state(DisplayServer.WINDOW_MODE_WINDOWED, Vector2i(1920, 1080), DisplayServer.VSYNC_DISABLED)
	await _measure("off_windowed_1920")
	await _set_state(DisplayServer.WINDOW_MODE_WINDOWED, Vector2i(1920, 1080), DisplayServer.VSYNC_DISABLED)
	await _measure("off_windowed_1920_reassert")
	await _set_state(DisplayServer.WINDOW_MODE_FULLSCREEN, Vector2i(-1, -1), DisplayServer.VSYNC_DISABLED)
	await _measure("off_fullscreen_borderless")
	await _set_state(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN, Vector2i(-1, -1), DisplayServer.VSYNC_DISABLED)
	await _measure("off_fullscreen_exclusive")
	await _set_state(DisplayServer.WINDOW_MODE_WINDOWED, Vector2i(1280, 720), DisplayServer.VSYNC_DISABLED)
	await _measure("off_windowed_1280x720")
	await _set_state(DisplayServer.WINDOW_MODE_WINDOWED, Vector2i(1920, 1080), DisplayServer.VSYNC_ENABLED)
	await _measure("on_windowed_1920")
	await _set_state(DisplayServer.WINDOW_MODE_WINDOWED, Vector2i(1920, 1080), DisplayServer.VSYNC_DISABLED)
	await _measure("off_windowed_1920_again")
	print("AUD361_DONE")
	_complete()
