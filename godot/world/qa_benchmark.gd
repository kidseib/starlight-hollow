class_name QaBenchmark
extends Node

## Hardware runtime probe for packaged builds. An exported player is launched as
##   StarlightHollow.exe --qa-benchmark --qa-benchmark-seconds=20 --data-root=<temp>
## It leaves the title screen, renders the opening view on the real GPU, then
## writes frame pacing, draw calls, primitives and memory to a JSON report and
## quits. It writes no progress: the caller points it at a throwaway data root.
##
## This is the only honest way to measure a Windows build's frame pacing; headless
## tests and software rendering cannot answer it.

var game: Node
var target_seconds := 20.0
var warmup_seconds := 4.0
var elapsed := 0.0
var sampling := false
var frames: Array[float] = []
var draws: Array[float] = []
var primitives: Array[float] = []
var started_msec := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-benchmark-seconds="):
			target_seconds = clampf(float(arg.get_slice("=", 1)), 5.0, 300.0)
	started_msec = Time.get_ticks_msec()
	await get_tree().create_timer(0.8).timeout
	if is_instance_valid(game) and game.has_method("_enter"):
		game._enter()
	await get_tree().create_timer(0.4).timeout
	sampling = true


func _process(delta: float) -> void:
	if not sampling:
		return
	elapsed += delta
	if elapsed < warmup_seconds:
		return
	frames.append(delta)
	draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	primitives.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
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
		"frames": frames.size(),
		"fps_mean": 1.0 / mean,
		"frame_ms_mean": mean * 1000.0,
		"frame_ms_median": _pick(sorted, 0.50) * 1000.0,
		"frame_ms_p95": _pick(sorted, 0.95) * 1000.0,
		"frame_ms_max": sorted[sorted.size() - 1] * 1000.0,
		"frame_ms_min": sorted[0] * 1000.0,
		"draw_calls_mean": _mean(draws),
		"draw_calls_max": _max(draws),
		"primitives_mean": _mean(primitives),
		"memory_static_bytes": OS.get_static_memory_usage(),
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"data_root": StoragePaths.root(),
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
