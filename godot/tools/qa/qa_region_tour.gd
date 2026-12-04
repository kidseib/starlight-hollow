# Region tour: measures the packaged game's frame pacing in all seven regions,
# while the player actually walks, and again in each region's busiest view.
#
# Every pass samples wall-clock frame deltas (which include the vsync wait, the
# same clock a player sees) plus draw calls, primitives and video memory. Process
# memory is read from the OS at the end of each pass, because
# Performance.MEMORY_STATIC reports 0 in an exported player.
#
# Usage (real window, real GPU):
#   StarlightHollow.exe --resolution 1920x1080 \
#     --script res://tools/qa/qa_region_tour.gd -- <output-dir>
#
# It lives on the same harness as the playthroughs: isolated save root, injected
# input, and the auto-pause on focus loss is undone by _ensure_playing().
extends "res://tools/qa/qa_base.gd"

## star_order covers the five chapter islands; the meadow hub and the Hollow
## finale are not in it, so the tour lists all seven explicitly.
const REGIONS := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]

var sample_seconds := 6.0
var crowded_seconds := 5.0
var warmup_seconds := 2.0
var report := {}
var passes: Array[Dictionary] = []
var unreached: Array[String] = []


## The tour drives play from the game's own entry point rather than clicking the
## title button: the click is coordinate-based and the window is resized below,
## which makes it a flaky gate for a measurement run.
func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	if is_instance_valid(game) and game.has_method("_enter"):
		game._enter()
	await _frames(4)
	await _skip_cinematic()
	await _apply_requested_size()
	await _frames(6)
	_unlock_all()
	await _frames(4)
	_ensure_playing()
	report = {
		"engine": Engine.get_version_info().string,
		"renderer": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"vendor": RenderingServer.get_video_adapter_vendor(),
		"window_width": DisplayServer.window_get_size().x,
		"window_height": DisplayServer.window_get_size().y,
		"os": OS.get_name(),
		"sample_seconds": sample_seconds,
		"crowded_seconds": crowded_seconds,
		"regions": REGIONS,
		"passes": passes,
		"unreached": unreached,
	}
	_note("tour on %s (%s) at %dx%d" % [
		report.adapter, report.renderer, report.window_width, report.window_height])
	await _warm_up()

	for id: String in REGIONS:
		await _tour_region(id)
	await _tour_finale()

	report["finished_unix"] = Time.get_unix_time_from_system()
	var path := out_dir.path_join("region-tour-%dx%d.json" % [report.window_width, report.window_height])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "  "))
		file.close()
		print("QA qa_region_tour: report written to %s" % path)
	else:
		_check(false, "Wrote the region tour report")
	_check(unreached.is_empty(), "Every region and pass was reached (%d unreached)" % unreached.size())


# --- per region ------------------------------------------------------------


func _tour_region(id: String) -> void:
	await _travel_to(id)
	if game.island.id != id:
		unreached.append("region:%s" % id)
		_check(false, "Reached region %s" % id)
		return
	_check(true, "Reached region %s" % id)
	var name := String(game.island.definition.get("name", id))
	var center := AdventureContent.vec(game.island.definition.center)

	# Walking pass: start on a clear lane near the rim, walk it, sweeping the
	# view so terrain and props are streamed and culled the way they are in play.
	await _start_walk(center)
	var moved := await _sample("move", sample_seconds, warmup_seconds, true, center)
	_check(moved > 3.0, "%s: the walking pass covered ground (%.1f m)" % [name, moved])

	# Crowded pass: stand a few strides from the busiest landmark and orbit it.
	await _crowd_view(center)
	await _sample("crowded", crowded_seconds, 1.0, false, center)


func _tour_finale() -> void:
	await _travel_to("hollow")
	if game.island.id != "hollow":
		unreached.append("pass:finale")
		_check(false, "Reached the Hollow finale")
		return
	var center := AdventureContent.vec(game.island.definition.center)
	var lights: Node3D = game.island.wishing_lights
	if is_instance_valid(lights):
		center = lights.global_position
	await _teleport_near(center, 7.5)
	await _face(center)
	await _sample("finale", sample_seconds, 1.0, false, center)
	_check(true, "Finale pass measured at the Hollow")


func _travel_to(id: String) -> void:
	if game.island.id == id:
		return
	game._travel(id)
	await _frames(20)
	await _skip_cinematic()
	_ensure_playing()
	await _seconds(0.6)


# --- views -----------------------------------------------------------------


func _face(point: Vector3) -> void:
	await _turn_to(point, 0.08)
	await _pitch_to(point)


## One discarded pass: the first seconds of a run compile pipeline variants and
## ramp the GPU clock, and counting that as gameplay frame pacing would be a lie.
func _warm_up() -> void:
	var center := AdventureContent.vec(game.island.definition.center)
	await _start_walk(center)
	_key(KEY_W, true)
	await _seconds(3.0)
	_key(KEY_W, false)
	await _frames(4)


## Walks from a chosen ring point along a tangent, so the pass covers open ground
## around the island instead of grinding into the props at its centre. The lane is
## picked by ground hit and a clear forward ray, which makes repeat runs comparable.
func _start_walk(center: Vector3) -> void:
	var best := Vector3.INF
	var best_yaw := 0.0
	for i in 12:
		var angle := TAU * float(i) / 12.0
		var at := center + Vector3(cos(angle), 0.0, sin(angle)) * 18.0
		var ground := _ground_at(at.x, at.z)
		if not ground.is_finite():
			continue
		var yaw := angle + PI * 0.5
		var ahead := ground + Vector3(cos(yaw), 0.0, sin(yaw)) * 9.0
		if not _clear_view(ground + Vector3.UP * 1.7, ahead + Vector3.UP * 1.7):
			continue
		# A clear ray is not the same as walkable ground: the lane can still be a
		# hedge, a pond edge or a wall. Walk it briefly and keep it only if the
		# player actually moves, so a pass never measures a stuck avatar.
		explorer.position = ground + Vector3.UP * 0.16
		explorer.velocity = Vector3.ZERO
		explorer.rotation.y = yaw
		await _frames(2)
		var from := explorer.global_position
		_key(KEY_W, true)
		await _seconds(0.45)
		_key(KEY_W, false)
		await _frames(2)
		var travelled := Vector2(explorer.global_position.x - from.x, explorer.global_position.z - from.z).length()
		if travelled > 0.7:
			best = explorer.global_position + Vector3.UP * 0.16
			best_yaw = yaw
			break
	if not best.is_finite():
		best = center
	explorer.position = best + Vector3.UP * 0.16
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = best_yaw
	await _frames(3)
	# Keep the horizon in frame: a walking view that stares at the ground measures
	# an empty scene and inflates the frame rate.
	explorer.camera.rotation.x = -0.02


## The landmark is the busiest art in a region. Stand back from it, on the ground,
## looking at it, so the frame carries the full landmark plus its surroundings.
## The standing spot is chosen from eight fixed angles and kept only if the
## landmark is actually visible from it: a spot picked from wherever the walk
## ended can be inside a rock, which silently measures an empty frame.
func _crowd_view(center: Vector3) -> void:
	var focus := center
	if is_instance_valid(game.island.landmark):
		focus = game.island.landmark.global_position
	var outward := focus - center
	outward.y = 0.0
	var start := 0.0
	if outward.length() > 0.5:
		start = atan2(outward.z, outward.x)
	var chosen := Vector3.INF
	for i in 8:
		var angle := start + TAU * float(i) / 8.0
		var at := focus + Vector3(cos(angle), 0.0, sin(angle)) * 9.0
		var ground := _ground_at(at.x, at.z)
		if not ground.is_finite():
			continue
		var eye := ground + Vector3.UP * 1.7
		if not _clear_view(eye, focus + Vector3.UP * 1.4):
			continue
		chosen = ground
		break
	if not chosen.is_finite():
		_note("no clear crowded view of %s" % str(focus))
		return
	explorer.position = chosen + Vector3.UP * 0.16
	explorer.velocity = Vector3.ZERO
	await _frames(3)
	await _face(focus + Vector3.UP * 1.6)


func _clear_view(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to)
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	# The landmark itself is the target, so a hit near it means the view is open.
	return hit.is_empty() or (hit.position as Vector3).distance_to(to) < 2.5


func _teleport_near(focus: Vector3, distance: float) -> void:
	var away := (explorer.global_position - focus)
	away.y = 0.0
	if away.length() < 0.5:
		away = Vector3(0.0, 0.0, 1.0)
	away = away.normalized() * distance
	var at := focus + away
	var ground := _ground_at(at.x, at.z)
	if not ground.is_finite():
		return
	explorer.position = ground + Vector3.UP * 0.16
	explorer.velocity = Vector3.ZERO
	await _frames(3)


func _ground_at(x: float, z: float) -> Vector3:
	var from := Vector3(x, 80.0, z)
	var ray := PhysicsRayQueryParameters3D.create(from, Vector3(x, -20.0, z))
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return Vector3.INF
	return hit.position as Vector3


# --- sampling --------------------------------------------------------------


## Runs one measurement pass and returns the horizontal distance covered. The
## probe never pauses or hides the game, so the numbers are what a player sees.
func _sample(pass_name: String, seconds: float, warmup: float, move: bool, center: Vector3) -> float:
	_ensure_playing()
	await _frames(2)
	var frames: Array[float] = []
	var draws: Array[float] = []
	var prims: Array[float] = []
	var moved := 0.0
	var previous := explorer.global_position
	var start := Time.get_ticks_usec()
	var last := start
	var turn_timer := 0.0
	var stalled := 0.0
	var dodge := KEY_A
	if move:
		_key(KEY_W, true)
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var elapsed := float(now - start) / 1000000.0
		var here := explorer.global_position
		moved += Vector2(here.x - previous.x, here.z - previous.z).length()
		previous = here
		if elapsed > warmup:
			frames.append(delta)
			draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		if move:
			# Keep the walk on the island and sweep the view so the camera does
			# not stare at one culled patch for the whole pass.
			turn_timer += delta
			if turn_timer > 0.5:
				turn_timer = 0.0
				_mouse_move(26.0, 0.0)
			if absf(explorer.camera.rotation.x) > 0.18:
				explorer.camera.rotation.x = -0.02
			if here.y < -6.0 or Vector2(here.x - center.x, here.z - center.z).length() > 44.0:
				await _face(center + Vector3.UP * 1.5)
			# A prop can stop forward input; sidestep it the way a player would
			# rather than measuring six seconds of standing still.
			stalled += delta
			if stalled > 0.9:
				if moved < 0.35 * (elapsed - warmup) and elapsed > warmup + 1.5:
					_key(KEY_W, false)
					_key(dodge, true)
					await _frames(10)
					_key(dodge, false)
					dodge = KEY_D if dodge == KEY_A else KEY_A
					_key(KEY_W, true)
				stalled = 0.0
		if elapsed > warmup + seconds:
			break
	if move:
		_key(KEY_W, false)
	await _frames(2)

	var entry := {
		"region": game.island.id,
		"pass": pass_name,
		"frames": frames.size(),
		"seconds": seconds,
		"moved_m": moved,
	}
	if frames.is_empty():
		unreached.append("pass:%s:%s" % [game.island.id, pass_name])
		print("QA qa_region_tour: %s %s produced no frames" % [game.island.id, pass_name])
		return moved
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var low := 1.0e9
	for value: float in frames:
		total += value
		low = minf(low, value)
	var mean := total / float(frames.size())
	entry.merge({
		"fps_mean": 1.0 / mean,
		"fps_min": 1.0 / sorted[sorted.size() - 1],
		"frame_ms_mean": mean * 1000.0,
		"frame_ms_p50": _pick(sorted, 0.50) * 1000.0,
		"frame_ms_p95": _pick(sorted, 0.95) * 1000.0,
		"frame_ms_p99": _pick(sorted, 0.99) * 1000.0,
		"frame_ms_best": low * 1000.0,
		"frame_ms_max": sorted[sorted.size() - 1] * 1000.0,
		"fps_p1": 1.0 / sorted[int(round(0.99 * float(sorted.size() - 1)))],
		"hitches_over_100ms": _over(sorted, 0.100),
		"hitches_over_250ms": _over(sorted, 0.250),
		"draw_calls_mean": _mean(draws),
		"draw_calls_max": _largest(draws),
		"primitives_mean": _mean(prims),
		"primitives_max": _largest(prims),
		"memory_static_bytes": Performance.get_monitor(Performance.MEMORY_STATIC),
		"engine_static_bytes": OS.get_static_memory_usage(),
		"process_rss_bytes": _process_rss_bytes(),
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
	})
	passes.append(entry)
	print("QA qa_region_tour: %s %s fps %.1f (p1 %.1f) | ms p95 %.1f p99 %.1f max %.1f (hitches %d) | draws %.0f/%.0f | vram %.0f MB | rss %.0f MB" % [
		entry.region, pass_name, entry.fps_mean, entry.fps_p1,
		entry.frame_ms_p95, entry.frame_ms_p99, entry.frame_ms_max,
		entry.hitches_over_100ms,
		entry.draw_calls_mean, entry.draw_calls_max,
		float(entry.video_memory_bytes) / 1048576.0,
		float(entry.process_rss_bytes) / 1048576.0])
	return moved


## This Godot build ignores --resolution under the console runner, so the tour
## takes the size itself and reports the window it actually got. A real 720p run
## matters: the 3D view is the window, so a wrong size invalidates the numbers.
func _apply_requested_size() -> void:
	var want := Vector2i.ZERO
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var parts := arg.get_slice("=", 1).split("x")
			if parts.size() == 2:
				want = Vector2i(int(parts[0]), int(parts[1]))
	if want == Vector2i.ZERO or DisplayServer.get_name() == "headless":
		return
	# A maximized window ignores window_set_size, and the first request after
	# boot is sometimes swallowed, so leave maximized mode and verify the size.
	var window := root
	window.mode = Window.MODE_WINDOWED
	await _frames(3)
	for attempt in 6:
		DisplayServer.window_set_size(want)
		await _frames(3)
		if DisplayServer.window_get_size() == want:
			break
		window.mode = Window.MODE_WINDOWED
		window.size = want
		await _frames(3)
		if DisplayServer.window_get_size() == want:
			break
	var got := DisplayServer.window_get_size()
	_note("requested %dx%d, window reports %dx%d" % [want.x, want.y, got.x, got.y])
	_check(got == want, "Window runs at the requested %dx%d" % [want.x, want.y])


## The renderer's own accounting is 0 in an exported player, so ask the OS. The
## call runs after sampling, never inside it.
func _process_rss_bytes() -> int:
	var pid := OS.get_process_id()
	var output: Array = []
	if OS.get_name() == "Windows":
		OS.execute("powershell", ["-NoProfile", "-Command", "(Get-Process -Id %d).WorkingSet64" % pid], output, true)
		for line: String in output:
			if line.strip_edges().is_valid_int():
				return int(line.strip_edges())
	elif OS.get_name() == "Linux":
		var file := FileAccess.open("/proc/%d/status" % pid, FileAccess.READ)
		if file != null:
			while not file.eof_reached():
				var line := file.get_line()
				if line.begins_with("VmRSS:"):
					var parts := line.split(" ", false)
					if parts.size() >= 2:
						return int(parts[1]) * 1024
	return 0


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


func _over(sorted: Array[float], threshold: float) -> int:
	var count := 0
	for value: float in sorted:
		if value >= threshold:
			count += 1
	return count


func _largest(values: Array[float]) -> float:
	var best := 0.0
	for value: float in values:
		best = maxf(best, value)
	return best
