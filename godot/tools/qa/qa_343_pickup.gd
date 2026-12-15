extends "res://tools/qa/qa_base.gd"

## Piece 343: frame-by-frame pickup measurement.
## Same boot, preset and three-pickup sequence as qa_331_perf.gd, plus:
##   - one QA343_FRAME line per pickup-window frame (dt, measured viewport
##     CPU/GPU render time, draws, primitives, HUD star/tally state, burst and
##     guide state, event markers)
##   - QA343_TAKE_CALLS with the synchronous cost of each _take_pickup call
##   - QA343_CACHE with the run's cache state
## Run windowed:
##   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
##     -Scenario tools/qa/qa_343_pickup.gd -Out build/qa/343-probe

const BUDGET_MS := 1000.0 / 45.0
const PICKUP_WINDOW := 3.4
const PICKUP_STEP := 0.38

var _timer_on := false


func _dir_count(path: String) -> int:
	var dir := DirAccess.open(path)
	if dir == null:
		return -1
	var count := 0
	for name in dir.get_files():
		count += 1
	for name in dir.get_directories():
		count += _dir_count(path.path_join(name))
	return count


func _stats(tag: String, frames: Array[float], event_frames: Array[int] = []) -> void:
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	var under75 := 0
	var max_idx := 0
	for i in frames.size():
		var value: float = frames[i]
		total += value
		if value * 1000.0 > BUDGET_MS:
			over += 1
		if 1.0 / maxf(value, 0.00001) < 75.0:
			under75 += 1
		if value > float(frames[max_idx]):
			max_idx = i
	var mean := total / maxf(float(frames.size()), 1.0)
	var worst: float = sorted[sorted.size() - 1]
	var p95: float = sorted[int(round(0.95 * float(sorted.size() - 1)))]
	var p99: float = sorted[int(round(0.99 * float(sorted.size() - 1)))]
	var worst_events := []
	for i: int in event_frames:
		if i >= 0 and i < frames.size():
			worst_events.append("%d:%.1fms" % [i, float(frames[i]) * 1000.0])
	print("QA343_STAT %s frames=%d fps_mean=%.1f ms_mean=%.2f ms_p95=%.2f ms_p99=%.2f ms_max=%.2f over22=%d under75=%d max_at=%d event_frames=[%s]" % [
		tag, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0, p95 * 1000.0,
		p99 * 1000.0, worst * 1000.0, over, under75, max_idx, ", ".join(worst_events),
	])


func _render_cpu() -> float:
	if not _timer_on:
		return -1.0
	return float(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))


func _render_gpu() -> float:
	if not _timer_on:
		return -1.0
	return float(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.hud.set_quality("low")
	root.size = Vector2i(1920, 1080)
	Engine.max_fps = 0
	_timer_on = RenderingServer.has_method("viewport_set_measure_render_time")
	if _timer_on:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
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
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	var cold := "--qa-cold" in args
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("QA343_RUN quality=%s window=%dx%d viewport=%dx%d measure_timer=%s" % [
		game.hud.quality, root.size.x, root.size.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y, str(_timer_on),
	])
	print("QA343_CACHE cold=%s imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		str(cold), imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])

	var fun = game.island.fun_pass
	_check(fun != null, "Meadow fun layer exists")
	if fun == null:
		return
	var p0: Node3D = fun.pickups[0].node
	var stand := Vector3(p0.global_position.x + 1.6, 0.0, p0.global_position.z + 1.6)
	stand.y = game.island._ground_at(stand.x, stand.z) + 0.08
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await _frames(10)
	_aim_at(p0.global_position)
	await _frames(14)

	var idle: Array[float] = []
	var last := Time.get_ticks_usec()
	var start := last
	while float(Time.get_ticks_usec() - start) / 1000000.0 < 1.2:
		await process_frame
		var now := Time.get_ticks_usec()
		idle.append(float(now - last) / 1000000.0)
		last = now
	_stats("idle", idle)

	var frames: Array[float] = []
	var row: Array[String] = []
	var take_at: Array[int] = []
	var take_ms: Array[float] = []
	last = Time.get_ticks_usec()
	start = last
	var next_take := 0
	var last_landed := int(game.hud.star_flights_landed)
	var last_guide := int(fun.get("guide_pulses")) if fun.get("guide_pulses") != null else 0
	while float(Time.get_ticks_usec() - start) / 1000000.0 < PICKUP_WINDOW:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var elapsed := float(now - start) / 1000000.0
		frames.append(delta)
		var frame_index := frames.size() - 1
		var hud = game.hud
		var landed_now := int(hud.star_flights_landed) - last_landed
		var event := ""
		if landed_now > 0:
			last_landed = int(hud.star_flights_landed)
			event = "LAND n=%d streak='%s'" % [landed_now, hud.streak_text]
		var guide_now := int(fun.get("guide_pulses")) if fun.get("guide_pulses") != null else 0
		if guide_now > last_guide:
			last_guide = guide_now
			event += (" " if not event.is_empty() else "") + "GUIDE n=%d" % guide_now
		if next_take < 3 and elapsed >= float(next_take) * PICKUP_STEP:
			take_at.append(frame_index)
			var call_start := Time.get_ticks_usec()
			fun._take_pickup(next_take)
			var call_ms := float(Time.get_ticks_usec() - call_start) / 1000.0
			take_ms.append(call_ms)
			event += (" " if not event.is_empty() else "") + "TAKE%d call_ms=%.2f" % [next_take, call_ms]
			next_take += 1
		row.append("QA343_FRAME i=%d dt_ms=%.2f rcpu_ms=%.2f rgpu_ms=%.2f draws=%d prims=%d flights=%d tally=%d bump=%.2f streak_t=%.2f burst=%s guide=%s event='%s'" % [
			frame_index, delta * 1000.0, _render_cpu(), _render_gpu(),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			hud.star_flights.size(), int(hud.pickup_tally), float(hud.tally_bump),
			float(hud.streak_timer), str(fun.burst.emitting if is_instance_valid(fun.burst) else false),
			str(fun.guide_particles.emitting if is_instance_valid(fun.guide_particles) else false), event,
		])
	for line in row:
		print(line)
	print("QA343_TAKE_CALLS count=%d call_ms=[%s]" % [take_ms.size(), ", ".join(take_ms.map(func(v: float) -> String: return "%.2f" % v))])
	var took := int(fun.get("taken_count")) if fun.get("taken_count") != null else -1
	var sound_plays := int(fun.get("sound_plays")) if fun.get("sound_plays") != null else -1
	var streak := int(fun.get("streak")) if fun.get("streak") != null else -1
	print("QA343_TAKES requested=3 took_field=%d sound_plays=%d streak=%d landed=%d started=%d" % [
		took, sound_plays, streak, int(game.hud.star_flights_landed), int(game.hud.star_flights_started),
	])
	_stats("pickups", frames, take_at)
