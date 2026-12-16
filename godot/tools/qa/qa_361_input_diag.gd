extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: does real OS input (SendInput mouse motion from an
## external helper) change the 60.5 Hz cap? Phases: idle1, active (helper holds
## real mouse motion), idle2. Handshake with the helper through marker files
## in the directory given by STARLIGHT_QA_361_MARKER. Read-only.

var marker_dir := ""


func _marker(name: String, text: String) -> void:
	var f := FileAccess.open(marker_dir.path_join(name), FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()


func _measure(tag: String, frames := 180) -> void:
	var refresh := DisplayServer.screen_get_refresh_rate()
	var focused := DisplayServer.window_is_focused()
	var host_before := host_load_text()
	var arr: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in frames:
		await process_frame
		var now := Time.get_ticks_usec()
		arr.append(float(now - last) / 1000000.0)
		last = now
	var host_after := host_load_text()
	var sorted := arr.duplicate()
	sorted.sort()
	var total := 0.0
	for v in arr:
		total += v
	var mean := total / float(frames)
	var ms_mean := mean * 1000.0
	var p50: float = sorted[int(round(0.50 * float(sorted.size() - 1)))] * 1000.0
	var p95: float = sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0
	var mx: float = sorted[sorted.size() - 1] * 1000.0
	var mn: float = sorted[0] * 1000.0
	print("AUD361_INPUT tag=%s utc=%s frames=%d fps=%.2f ms=%.3f min=%.2f p50=%.2f p95=%.2f max=%.2f vsync=%d max_fps=%d focus=%s refresh=%.0f before=[%s] after=[%s]" % [
		tag, Time.get_datetime_string_from_system(true), frames, 1.0 / maxf(mean, 0.00001), ms_mean, mn, p50, p95, mx,
		DisplayServer.window_get_vsync_mode(), Engine.max_fps, str(focused), refresh, host_before, host_after,
	])


func _scenario() -> void:
	marker_dir = OS.get_environment("STARLIGHT_QA_361_MARKER")
	if marker_dir.is_empty():
		_check(false, "STARLIGHT_QA_361_MARKER is set")
		return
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
	if not await _go("cove"):
		_check(false, "The probe reaches the Cove")
		return
	await _seconds(1.6)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var island = game.island
	explorer.third_person = true
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, float(island._ground_at(0.0, -40.0)) + 0.12, -40.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(4.0, 0.0, -52.0))
	await _seconds(0.8)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(15)
	DisplayServer.window_move_to_foreground()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await _seconds(0.3)

	await _measure("idle1")
	_marker("ready", "1")
	var deadline := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(marker_dir.path_join("go")):
		await physics_frame
	if not FileAccess.file_exists(marker_dir.path_join("go")):
		_check(false, "input helper created the go marker")
		return
	await _measure("active")
	_marker("stop", "1")
	deadline = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(marker_dir.path_join("done")):
		await physics_frame
	await _seconds(0.4)
	await _measure("idle2")
	_check(true, "three input phases ran")
	_complete()
