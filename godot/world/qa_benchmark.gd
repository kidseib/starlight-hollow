class_name QaBenchmark
extends Node

const StaticBatch := preload("res://world/static_geometry_batch.gd")

## Hardware runtime probe for packaged builds. An exported player is launched as
##   StarlightHollow.exe --qa-benchmark --qa-benchmark-seconds=20 --data-root=<temp>
## It leaves the title screen, finishes the opening cinematic, begins play and
## samples the gameplay view on the real GPU, then writes frame pacing, draw
## calls, primitives and memory to a JSON report and quits. The cinematic path
## is measured separately by the opening capture. It writes no progress: the
## caller points it at a throwaway data root.
##
## This is the only honest way to measure a Windows build's frame pacing; headless
## tests and software rendering cannot answer it.

var game: Node
var target_seconds := 20.0
var warmup_seconds := 4.0
var elapsed := 0.0
var sampling := false
var started_ms := 0
var frames: Array[float] = []
var frame_at: Array[float] = []
var draws: Array[float] = []
var primitives: Array[float] = []
var cove_mode := false
var out_dir := ""
var memory_peak := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-benchmark-seconds="):
			target_seconds = clampf(float(arg.get_slice("=", 1)), 5.0, 300.0)
		elif arg == "--qa-cove-batch":
			cove_mode = true
		elif arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
	await get_tree().create_timer(0.8).timeout
	if cove_mode:
		await _run_cove_batch()
		return
	if is_instance_valid(game) and game.has_method("_enter"):
		game._enter()
	# The cinematic is measured by qa_first_fifteen and the opening capture.
	# This probe is the gameplay floor: put the child in control first, then
	# warm up, so a cinematic line cue cannot masquerade as a gameplay hitch.
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		# finish() emits finished, which calls _begin_play once. Calling it
		# again here was redundant and hid that intended path.
		game.cinematic.finish()
	await get_tree().create_timer(0.8).timeout
	started_ms = Time.get_ticks_msec()
	sampling = true


func _process(delta: float) -> void:
	if not sampling:
		return
	elapsed += delta
	if elapsed < warmup_seconds:
		return
	frames.append(delta)
	frame_at.append(elapsed)
	draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	primitives.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	memory_peak = maxf(memory_peak, Performance.get_monitor(Performance.MEMORY_STATIC_MAX))
	if elapsed >= warmup_seconds + target_seconds:
		_finish()


func _finish() -> void:
	sampling = false
	if frames.is_empty():
		print("QA BENCHMARK: no frames sampled")
		get_tree().quit(1)
		return
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for value: float in frames:
		total += value
	var mean := total / float(frames.size())
	# Keep the worst moments with their clock position. A single cold shader or
	# level transition is very different from a repeated gameplay hitch, and the
	# aggregate max alone cannot tell them apart.
	var worst: Array[Dictionary] = []
	for i in frames.size():
		worst.append({"at": frame_at[i], "ms": frames[i] * 1000.0})
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.ms) > float(b.ms))
	var report := {
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"engine": Engine.get_version_info().string,
		"renderer": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"vendor": RenderingServer.get_video_adapter_vendor(),
		"window_width": DisplayServer.window_get_size().x,
		"window_height": DisplayServer.window_get_size().y,
		"mode": "windowed" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED else str(DisplayServer.window_get_mode()),
		"seconds": target_seconds,
		"phase": "gameplay",
		"started_ms": started_ms,
		"frames": frames.size(),
		"fps_mean": 1.0 / mean,
		"frame_ms_mean": mean * 1000.0,
		"frame_ms_median": _pick(sorted, 0.50) * 1000.0,
		"frame_ms_p95": _pick(sorted, 0.95) * 1000.0,
		"frame_ms_p99": _pick(sorted, 0.99) * 1000.0,
		"frame_ms_max": sorted[sorted.size() - 1] * 1000.0,
		"warmup_seconds": warmup_seconds,
		"frame_ms_worst": worst.slice(0, mini(8, worst.size())),
		"frame_ms_min": sorted[0] * 1000.0,
		"draw_calls_mean": _mean(draws),
		"draw_calls_max": _max(draws),
		"primitives_mean": _mean(primitives),
		"memory_static_bytes": OS.get_static_memory_usage(),
		"memory_static_peak_bytes": memory_peak,
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"data_root": StoragePaths.root(),
		"voice_cached": game.catalog.recordings.size() if is_instance_valid(game) and game.catalog != null else 0,
		"voice_preloaded": game.catalog.voice_preloaded if is_instance_valid(game) and game.catalog != null else 0,
	}
	DirAccess.make_dir_recursive_absolute(StoragePaths.log_dir())
	var path := StoragePaths.log_dir().path_join("benchmark.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "  "))
		file.close()
	print("QA BENCHMARK: %s" % JSON.stringify(report))
	print("QA BENCHMARK: report written to %s" % path)
	get_tree().quit(0)


## Packaged, HUD-visible Cove comparison. Uses the same world, 1920x1010
## resolution and camera as qa_cove_lighthouse_capture, but runs from the
## exported EXE instead of the editor. The still is captured through the real
## game viewport with the HUD left visible.
func _run_cove_batch() -> void:
	if not is_instance_valid(game):
		print("PACKAGED_COVE: no game")
		get_tree().quit(1)
		return
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await get_tree().create_timer(0.5).timeout
	if game.has_method("_begin_play"):
		game._begin_play()
	if game.has_method("_travel"):
		game._travel("cove")
	await get_tree().create_timer(1.0).timeout
	if not is_instance_valid(game.island) or game.island.id != "cove":
		print("PACKAGED_COVE: Cove did not load")
		get_tree().quit(1)
		return
	game.island.hour.apply_hour("low-tide", false)
	game.hud.visible = true
	game.hud.hide_menu()
	# Match the native capture's attributable renderer sample: VSync off.
	# Otherwise the frame time is just the display's 120 Hz cap and is not a
	# renderer number.
	var old_vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var landmark: Node3D = game.island.landmark
	var at: Vector3 = landmark.global_position + Vector3(-5.0, 0, 5.4)
	game.explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	game.explorer.camera.make_current()
	var target: Vector3 = landmark.global_position + Vector3(0, 3.5, 0)
	var offset: Vector3 = target - game.explorer.camera.global_position
	game.explorer.rotation.y = atan2(-offset.x, -offset.z)
	game.explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())
	# Match the native still staging: hide Honey and every particle in both
	# states, and stop the remaining actors/lessons, so authored and merged
	# stills differ by batching rather than animation. The HUD stays visible in
	# both; the packaged HUD-visible count is therefore a separate condition from
	# the hidden-HUD native 690 -> 408 sample.
	if is_instance_valid(game.island.honey):
		game.island.honey.visible = false
		game.island.honey.set_process(false)
	if is_instance_valid(game.island.beachcomber):
		game.island.beachcomber.set_process(false)
	for lesson in game.island.lessons:
		lesson.set_process(false)
	for group in ["CPUParticles3D", "GPUParticles3D"]:
		for node in game.island.find_children("*", group, true, false):
			(node as Node3D).visible = false
	game.island.enabled = false
	# The HUD stays visible, but its transient caption/prompt are dynamic state,
	# not batching state. Freeze the HUD owner and clear those two overlays so
	# the task card, hearts and control legend remain while both stills are
	# photographed at the same HUD moment.
	if is_instance_valid(game.hud):
		game.hud.set_process(false)
		game.hud.caption_time = 0.0
		game.hud.caption_card.visible = false
		game.hud.prompt_text = ""
		game.hud.queue_redraw()
	game.set_process(false)
	await get_tree().create_timer(0.4).timeout
	StaticBatch.set_tree_enabled(game.island, false)
	await get_tree().create_timer(0.2).timeout
	var authored := await _sample(60)
	await _save_still("packaged-cove-authored")
	StaticBatch.set_tree_enabled(game.island, true)
	await get_tree().create_timer(0.2).timeout
	var merged := await _sample(60)
	await _save_still("packaged-cove-merged")
	var report := {
		"mode": "packaged-cove",
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"engine": Engine.get_version_info().string,
		"adapter": RenderingServer.get_video_adapter_name(),
		"window_width": DisplayServer.window_get_size().x,
		"window_height": DisplayServer.window_get_size().y,
		"hud_visible": game.hud.visible,
		"vsync_mode": DisplayServer.window_get_vsync_mode(),
		"vsync_disabled": DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED,
		"authored_draw_mean": authored.draw_mean,
		"authored_draw_max": authored.draw_max,
		"authored_ms_mean": authored.mean_ms,
		"merged_draw_mean": merged.draw_mean,
		"merged_draw_max": merged.draw_max,
		"merged_ms_mean": merged.mean_ms,
		"saved_draws": authored.draw_mean - merged.draw_mean,
		"saved_pct": 100.0 * (authored.draw_mean - merged.draw_mean) / authored.draw_mean,
		"memory_static_bytes": OS.get_static_memory_usage(),
		"memory_static_peak_bytes": memory_peak,
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
	}
	if out_dir.is_empty():
		out_dir = StoragePaths.log_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path := out_dir.path_join("cove_packaged.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "  "))
		file.close()
	print("PACKAGED_COVE: %s" % JSON.stringify(report))
	print("PACKAGED_COVE: report written to %s" % path)
	DisplayServer.window_set_vsync_mode(old_vsync)
	get_tree().quit(0)


func _sample(count: int) -> Dictionary:
	for i in 10:
		await get_tree().process_frame
	var draw_total := 0.0
	var draw_max := 0.0
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in count:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		var calls := float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		draw_total += calls
		draw_max = maxf(draw_max, calls)
		memory_peak = maxf(memory_peak, Performance.get_monitor(Performance.MEMORY_STATIC_MAX))
	times.sort()
	var mean_ms := 0.0
	for value in times:
		mean_ms += value
	mean_ms /= times.size()
	return {"draw_mean": draw_total / times.size(), "draw_max": draw_max, "mean_ms": mean_ms, "p95": times[mini(times.size() - 1, int((times.size() - 1) * 0.95))]}


func _save_still(name: String) -> void:
	if out_dir.is_empty():
		out_dir = StoragePaths.log_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := game.get_viewport().get_texture().get_image()
	if image != null:
		image.save_png(png)


func _pick(sorted: Array[float], fraction: float) -> float:
	var index := clampi(int(round(fraction * float(sorted.size() - 1))), 0, sorted.size() - 1)
	return sorted[index]


func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value: float in values:
		total += value
	return total / float(values.size())


func _max(values: Array[float]) -> float:
	var best := 0.0
	for value: float in values:
		best = maxf(best, value)
	return best
