# Piece 610 measurement probe: what the game really does with the 60 Hz cap off.
#
#   Item 14 asked for frame reports that also say the vsync mode actually in
#   force, Engine.max_fps, whether the window had focus and the frame time, and
#   for 1% low numbers. The sealed EXE's own `report` command (game code, not
#   changed here) only prints Engine fps / process ms / draws / objects. This
#   probe is the measurement half: it runs the sealed EXE as a main pack
#   (`--main-pack <EXE> --script <copy>`), turns vsync off itself, stands at
#   the Meadow arrival and then travels to the Falls with the game's own
#   `_travel`, records every frame time, and prints one P610 FRAME line per
#   interval with:
#     vsync=<mode> max_fps=<n> focus=<true|false> frame_ms=<last frame>
#     process_ms=<godot TIME_PROCESS> fps=<Engine.get_frames_per_second>
#     counted_fps=<frames in the interval / interval> draws=<n> objects=<n>
#   and one P610 SUMMARY line per land with the median fps, the 1% low fps
#   (the fps the slowest 1% of frames held), the worst frame, and every frame
#   over the 45 fps floor. Every frame is also written to frames-<land>.csv so
#   spikes can be compared across runs by elapsed time and place.
#
#   Probe only: no game code, bar or ceiling is changed here. No assertion
#   moves a bar; the checks are measurement sanity only.
#
#   QA610_INTERVAL (seconds, default 15) and QA610_REPORTS (default 10) can
#   shorten a dry run; the recorded runs use the defaults.
extends "res://tools/qa/qa_base.gd"

const DEFAULT_INTERVAL := 15.0
const DEFAULT_REPORTS := 10
const FLOOR_MS := 1000.0 / 45.0

var report_interval := DEFAULT_INTERVAL
var report_count := DEFAULT_REPORTS


func _initialize() -> void:
	super._initialize()
	var r := OS.get_environment("QA610_REPORTS")
	if r.is_valid_int():
		report_count = maxi(1, r.to_int())
	var iv := OS.get_environment("QA610_INTERVAL")
	if iv.is_valid_float():
		report_interval = maxf(0.5, iv.to_float())


func _vsync_name(mode: int) -> String:
	match mode:
		DisplayServer.VSYNC_DISABLED:
			return "disabled"
		DisplayServer.VSYNC_ENABLED:
			return "enabled"
		DisplayServer.VSYNC_ADAPTIVE:
			return "adaptive"
		DisplayServer.VSYNC_MAILBOX:
			return "mailbox"
	return "other"


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await process_frame


func _pick(sorted_ms: Array[float], at: float) -> float:
	return float(sorted_ms[int(round(at * float(sorted_ms.size() - 1)))])


func _measure_land(land: String) -> void:
	var ex = game.explorer
	var rows: Array[String] = ["frame,t_s,dt_ms,draws,objects,x,y,z,focus,vsync,max_fps"]
	var dts: Array[float] = []
	var times: Array[float] = []
	var detail: Array[String] = []
	var last := Time.get_ticks_usec()
	var start := last
	var next_report := report_interval
	var report_no := 0
	var prev_frames := 0
	var prev_t := 0.0
	var last_ms := 0.0
	var last_draws := 0
	var last_objs := 0
	while report_no < report_count:
		await process_frame
		var now := Time.get_ticks_usec()
		var dt := float(now - last) / 1000000.0
		last = now
		var t := float(now - start) / 1000000.0
		last_ms = dt * 1000.0
		last_draws = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		last_objs = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		var vs := DisplayServer.window_get_vsync_mode()
		var focus := DisplayServer.window_is_focused()
		var pos: Vector3 = ex.global_position if is_instance_valid(ex) else Vector3.ZERO
		dts.append(dt)
		times.append(t)
		detail.append("%.3f|%.3f|%d|%d|%.2f|%.2f|%.2f" % [t, last_ms, last_draws, last_objs, pos.x, pos.y, pos.z])
		rows.append("%d,%.4f,%.3f,%d,%d,%.3f,%.3f,%.3f,%s,%d,%d" % [
			dts.size(), t, last_ms, last_draws, last_objs, pos.x, pos.y, pos.z,
			str(focus), vs, Engine.max_fps,
		])
		while t >= next_report and report_no < report_count:
			report_no += 1
			var counted := float(dts.size() - prev_frames) / maxf(t - prev_t, 0.0001)
			print("P610 FRAME land=%s report=%d t_s=%.2f wall=%s zone=%s pos=(%.3f, %.3f, %.3f) vsync=%d(%s) max_fps=%d focus=%s frame_ms=%.3f process_ms=%.2f fps=%.1f counted_fps=%.1f draws=%d objects=%d" % [
				land, report_no, t, Time.get_datetime_string_from_system(true),
				game.island.id if is_instance_valid(game.island) else "?",
				pos.x, pos.y, pos.z, vs, _vsync_name(vs), Engine.max_fps, str(focus),
				last_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Engine.get_frames_per_second(), counted, last_draws, last_objs,
			])
			prev_frames = dts.size()
			prev_t = t
			next_report += report_interval
	var csv := out_dir.path_join("frames-%s.csv" % land)
	var file := FileAccess.open(csv, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(rows) + "\n")
		file.close()
	var sorted_ms: Array[float] = []
	for value: float in dts:
		sorted_ms.append(value * 1000.0)
	sorted_ms.sort()
	var n := sorted_ms.size()
	var median_ms := _pick(sorted_ms, 0.5)
	var p99_ms := _pick(sorted_ms, 0.99)
	var worst_ms := sorted_ms[n - 1]
	var worst_i := 0
	var over22 := 0
	var over33 := 0
	var over50 := 0
	for i in n:
		var ms := dts[i] * 1000.0
		if ms > FLOOR_MS:
			over22 += 1
		if ms > 33.333:
			over33 += 1
		if ms > 50.0:
			over50 += 1
		if ms >= worst_ms:
			worst_ms = ms
			worst_i = i
	# Slowest frames in time order (the spikes), capped at 24 lines.
	var order: Array = []
	for i in n:
		if dts[i] * 1000.0 > FLOOR_MS:
			order.append([dts[i] * 1000.0, i])
	order.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	for k in mini(order.size(), 24):
		var i: int = int(order[k][1])
		var p: PackedStringArray = detail[i].split("|")
		print("P610 SPIKE land=%s rank=%d frame=%d t_s=%s dt_ms=%s draws=%s objects=%s pos=(%s, %s, %s) fps=%.1f" % [
			land, k + 1, i + 1, p[0], p[1], p[2], p[3], p[4], p[5], p[6], 1000.0 / float(order[k][0]),
		])
	print("P610 SUMMARY land=%s frames=%d seconds=%.2f median_fps=%.2f median_ms=%.3f p99_ms=%.3f low1_fps=%.2f worst_ms=%.3f worst_at_s=%.3f over22=%d over33=%d over50=%d total_over22_s=%.2f" % [
		land, n, times[n - 1] if n > 0 else 0.0, 1000.0 / maxf(median_ms, 0.0001), median_ms,
		p99_ms, 1000.0 / maxf(p99_ms, 0.0001), worst_ms, times[worst_i] if n > 0 else 0.0,
		over22, over33, over50, float(over22) * median_ms / 1000.0,
	])


func _sample_land(land: String) -> bool:
	_ensure_playing()
	# Vsync off from the probe itself as well as the launch flag, set after the
	# first-view warmup has handed control back (that warmup turns vsync off,
	# then restores the mode it found, so setting it earlier could be
	# overwritten). No game code sets either value here.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _seconds(6.0)
	print("P610 SETUP land=%s window=%dx%d vsync=%d(%s) max_fps=%d focus=%s refresh=%.1f quality=%s zone=%s pos=%s interval=%.1f reports=%d engine=%s" % [
		land, DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		DisplayServer.window_get_vsync_mode(), _vsync_name(DisplayServer.window_get_vsync_mode()),
		Engine.max_fps, str(DisplayServer.window_is_focused()),
		DisplayServer.screen_get_refresh_rate(), game.hud.quality,
		game.island.id if is_instance_valid(game.island) else "?",
		str(explorer.global_position) if is_instance_valid(explorer) else "?",
		report_interval, report_count, Engine.get_version_info().string,
	])
	_check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED,
		"610 uncapped: vsync is off for the %s sample" % land)
	_check(Engine.max_fps == 0, "610 uncapped: Engine.max_fps is 0 for the %s sample" % land)
	await _measure_land(land)
	return true


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the uncapped probe needs a window")
		return
	await _skip_cinematic()
	await _wait_control()
	await _wait_veil()
	var order := OS.get_environment("QA610_ORDER").to_lower()
	if order == "falls" or order == "falls_only":
		if not await _go("falls"):
			_check(false, "610 uncapped: the probe reaches the Falls")
			return
		await _wait_veil()
		await _sample_land("falls")
		if order == "falls_only":
			_complete()
			return
		if not await _go("meadow"):
			_check(false, "610 uncapped: the probe returns to the Meadow")
			return
		await _wait_veil()
		await _sample_land("meadow")
		_complete()
		return
	await _sample_land("meadow")
	if order == "meadow_only":
		_complete()
		return
	if not await _go("falls"):
		_check(false, "610 uncapped: the probe reaches the Falls")
		return
	await _wait_veil()
	await _sample_land("falls")
	_complete()
