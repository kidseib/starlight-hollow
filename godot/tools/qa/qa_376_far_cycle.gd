extends "res://tools/qa/qa_base.gd"

## Piece 376 Far gate look pass paired perf probe: same file in the old clean
## extract of 5d567b2 and in the new tree. One fresh process per run, Sunbeam
## Meadow hub (the boot zone), Low preset, 1920x1080 window, warm cache, vsync
## disabled and max_fps 0 re-asserted before every sample. Two stands on the
## Pond bridge crossing / far-bank path, third-person chase camera:
##   approach  on path 4, 8.6 m before the bridge centre, aiming at the far gate
##   through   on the far-bank path 4.2 m beyond the gate, aiming down the path
##             where the new FarGateWaystars family stands
## 150 frames per sample, host CPU load logged before and after, cache counts
## printed once. The 60.5 Hz Radeon Chill cap signature is retried in the same
## slot up to 6 attempts and every retry is logged. Read-only.

const STANDS := [
	["approach", 8.6, "ground"],
	["through", -4.2, "through"],
]
const FRAMES := 150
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


func _sample(tag: String, stand_name: String) -> Dictionary:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(10)
	var vs := DisplayServer.window_get_vsync_mode() if DisplayServer.get_name() != "headless" else 0
	var max_fps_val := Engine.max_fps
	var focused := DisplayServer.window_is_focused() if DisplayServer.get_name() != "headless" else false
	var refresh := DisplayServer.screen_get_refresh_rate() if DisplayServer.get_name() != "headless" else 0.0
	var host_before := host_load_text()
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
	var host_after := host_load_text()
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for v in frames:
		total += v
		if v * 1000.0 > 21.5:
			over += 1
	var mean := total / float(FRAMES)
	var fps := 1.0 / maxf(mean, 0.00001)
	var ms := mean * 1000.0
	var p95_ms: float = sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0
	var mx_ms: float = sorted[sorted.size() - 1] * 1000.0
	var capped := fps >= 60.0 and fps <= 61.0 and ms >= 16.20 and ms <= 17.00 and mx_ms <= 18.0
	var valid := (not capped) and vs == 0 and max_fps_val == 0 and frames.size() == FRAMES
	var line := "AUD376_CYCLE_SAMPLE tag=%s stand=%s valid=%s capped=%s vsync=%d max_fps=%d focused=%s refresh=%.0f fps=%.1f ms=%.2f p95=%.2f max=%.2f over22=%d draws=%d prims=%d before=[%s] after=[%s]" % [
		tag, stand_name, str(valid), str(capped), vs, max_fps_val, str(focused), refresh,
		fps, ms, p95_ms, mx_ms, over,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		host_before, host_after,
	]
	if valid:
		print(line)
	else:
		print("AUD376_CYCLE_RETRY " + line)
	return {"valid": valid, "fps": fps, "ms": ms, "capped": capped}


func _place_stand(island: Node3D, stand: Array) -> void:
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var arch: Vector3 = game.world.arch_point()
	var at: Vector3
	var look: Vector3
	if str(stand[2]) == "through":
		at = arch - along * absf(float(stand[1]))
		at.y = float(game.world.height_at(at.x, at.z)) + 0.12
		# Down the far-bank path (path 3 runs south-west from the gate).
		var fwd := Vector3(-0.5812, 0.0, -0.8137)
		look = at + fwd * 8.0
		look.y = float(game.world.height_at(look.x, look.z)) + 1.0
	else:
		at = PondBridgeFrame.CENTRE + along * float(stand[1])
		at.y = float(game.world.height_at(at.x, at.z)) + 0.12
		look = Vector3(arch.x, float(game.world.height_at(arch.x, arch.z)) + 2.35, arch.z)
	explorer.third_person = true
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	_aim_at(look)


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
	await _seconds(1.2)
	_check(game.island.id == "meadow", "The probe is in the Meadow hub")
	_check(game.world != null, "The Meadow world is present")
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("AUD376_CYCLE_CACHE cold=false imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])
	var island: Node3D = game.island
	for stand: Array in STANDS:
		var stand_name: String = str(stand[0])
		_place_stand(island, stand)
		await _seconds(0.9)
		await _frames(20)
		# One discarded warm-up sample per stand.
		Engine.max_fps = 0
		for i in 20:
			await process_frame
		var got := false
		for attempt in 6:
			var tag := "%s-attempt%d" % [stand_name, attempt + 1]
			var res := await _sample(tag, stand_name)
			if bool(res.valid):
				print("AUD376_CYCLE_ACCEPT stand=%s attempt=%d tag=%s" % [stand_name, attempt + 1, tag])
				got = true
				break
		_check(got, "stand %s produced a valid uncapped sample" % stand_name)
	print("AUD376_CYCLE_DONE stands=%d" % STANDS.size())
	_complete()
