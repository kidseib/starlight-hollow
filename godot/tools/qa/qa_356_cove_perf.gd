extends "res://tools/qa/qa_base.gd"

## Piece 356: frame cost in Pebblecount Cove, before and after the zone-read
## pass. Two stands, both with the child's own third-person camera:
##   arrival  on the main walking line at the arrival, looking ahead
##   shore    north of the memory station at (0, -40), looking at the north
##            shore and the jetty
## Low preset, 1920x1080 window, vsync off, warm cache. Prints mean/p95/max ms,
## frames over the 45 fps budget (22.2 ms), draw calls and primitives, plus
## host CPU load and static memory before and after each stand's frame sample.
##
##   qa.ps1 -Out build/qa/356-before-perf -Scenario tools/qa/qa_356_cove_perf.gd
##   qa.ps1 -Out build/qa/356-after-perf  -Scenario tools/qa/qa_356_cove_perf.gd

const BUDGET_MS := 1000.0 / 45.0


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


func _stats(tag: String, frames: Array[float]) -> void:
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for value in frames:
		total += value
		if value * 1000.0 > BUDGET_MS:
			over += 1
	var mean := total / maxf(float(frames.size()), 1.0)
	var p95: float = sorted[int(round(0.95 * float(sorted.size() - 1)))]
	var worst: float = sorted[sorted.size() - 1]
	print("QA356_PERF %s frames=%d fps_mean=%.1f ms_mean=%.2f ms_p95=%.2f ms_max=%.2f over22=%d draws=%d prims=%d" % [
		tag, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0, p95 * 1000.0,
		worst * 1000.0, over,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.hud.set_quality("low")
	root.size = Vector2i(1920, 1080)
	Engine.max_fps = 0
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
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	var cold := "--qa-cold" in args
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("QA356_PERF quality=%s window=%dx%d viewport=%dx%d" % [
		game.hud.quality, root.size.x, root.size.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y,
	])
	print("QA356_CACHE cold=%s imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		str(cold), imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])
	print("QA356_HOST run=start %s" % host_load_text())

	var island = game.island
	var arrival_ground: float = island._ground_at(0.0, 30.0)
	var shore_ground: float = island._ground_at(0.0, -40.0)
	var look_arrival := Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0)
	var look_shore := Vector3(4.0, 0.0, -52.0)
	var stands := [
		["arrival", Vector3(0.0, arrival_ground + 0.12, 30.0), look_arrival],
		["shore", Vector3(0.0, shore_ground + 0.12, -40.0), look_shore],
	]
	explorer.third_person = true
	for spec in stands:
		var tag: String = spec[0]
		var at: Vector3 = spec[1]
		var look: Vector3 = spec[2]
		explorer.set_active(true)
		explorer.global_position = at
		explorer.velocity = Vector3.ZERO
		_aim_at(look)
		await _seconds(0.8)
		await _frames(20)
		# 358: the warm-up veil can restore the previous vsync mode after the
		# scenario starts, capping some runs at the refresh rate. Force vsync
		# off and an uncapped frame rate again immediately before the sample.
		if DisplayServer.get_name() != "headless":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		await _frames(10)
		print("QA356_VSYNC stand=%s vsync=%d max_fps=%d focused=%s screen_refresh=%.0f" % [
			tag, DisplayServer.window_get_vsync_mode(), Engine.max_fps,
			str(DisplayServer.window_is_focused()), DisplayServer.screen_get_refresh_rate(),
		])
		var host_before := host_load_text()
		var frames: Array[float] = []
		var last := Time.get_ticks_usec()
		for i in 180:
			await process_frame
			var now := Time.get_ticks_usec()
			frames.append(float(now - last) / 1000000.0)
			last = now
		var host_after := host_load_text()
		_stats(tag, frames)
		print("QA356_HOST stand=%s before=[%s] after=[%s]" % [tag, host_before, host_after])
		await _frames(6)
	_complete()
