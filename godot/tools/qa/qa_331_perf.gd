extends "res://tools/qa/qa_base.gd"

## Piece 331: frame cost of the first-five-minutes reward beats on the real
## window. Same probe before and after the feel pass:
##   - idle frame sample (1.2 s) at 1920x1080 Low, vsync off
##   - three pickups taken 0.38 s apart (orb pop, flash, sparkles, chime, HUD
##     star flight and streak), sampled for 3.4 s
##   - a real aim-and-hold relight of the Meadow zone lantern (lantern flash,
##     portal opening), sampled through the hold and 1.2 s after it catches
## It prints mean fps, mean/worst ms, frames over the 45 fps budget (22.2 ms),
## p95/p99, and a per-frame over-budget list with the event window it falls in.
## Run windowed:
##   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
##     -Scenario tools/qa/qa_331_perf.gd -Out build/qa/331/before

const BUDGET_MS := 1000.0 / 45.0
const PICKUP_WINDOW := 3.4
const PICKUP_STEP := 0.38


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


func _stats(tag: String, frames: Array, event_frames: Array = []) -> Dictionary:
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
	print("QA331_PERF %s frames=%d fps_mean=%.1f ms_mean=%.2f ms_p95=%.2f ms_p99=%.2f ms_max=%.2f over22=%d under75=%d max_at=%d event_frames=[%s]" % [
		tag, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0, p95 * 1000.0,
		p99 * 1000.0, worst * 1000.0, over, under75, max_idx, ", ".join(worst_events),
	])
	return {"fps": 1.0 / maxf(mean, 0.00001), "ms_mean": mean * 1000.0,
		"ms_max": worst * 1000.0, "over": over, "frames": frames.size()}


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
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	var cold := "--qa-cold" in args
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("QA331_PERF quality=%s window=%dx%d viewport=%dx%d" % [
		game.hud.quality, root.size.x, root.size.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y,
	])
	print("QA331_CACHE cold=%s imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		str(cold), imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])

	# Idle baseline at the first pickup.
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

	# Three pickups in a row, at 0.38 s spacing.
	var frames: Array[float] = []
	var take_at: Array[int] = []
	last = Time.get_ticks_usec()
	start = last
	var next_take := 0
	while float(Time.get_ticks_usec() - start) / 1000000.0 < PICKUP_WINDOW:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var elapsed := float(now - start) / 1000000.0
		frames.append(delta)
		if next_take < 3 and elapsed >= float(next_take) * PICKUP_STEP:
			take_at.append(frames.size() - 1)
			fun._take_pickup(next_take)
			next_take += 1
	var took := int(fun.get("taken_count")) if fun.get("taken_count") != null else -1
	var sound_plays := int(fun.get("sound_plays")) if fun.get("sound_plays") != null else -1
	var streak := int(fun.get("streak")) if fun.get("streak") != null else -1
	print("QA331_TAKES requested=3 took_field=%d sound_plays=%d streak=%d audio_playing=%s" % [
		took, sound_plays, streak, str(fun.audio.playing) if is_instance_valid(fun.audio) else "none",
	])
	_stats("pickups", frames, take_at)

	# Real aim-and-hold relight of the Meadow zone lantern.
	await _seconds(0.8)
	var lantern = game.island.zone_lantern
	_check(is_instance_valid(lantern), "Meadow zone lantern exists")
	if not is_instance_valid(lantern):
		return
	var at: Vector3 = lantern.global_position
	var lstand := at + Vector3(0.0, 0.0, 2.6)
	lstand.y = game.island._ground_at(lstand.x, lstand.z) + 0.08
	explorer.global_position = lstand
	explorer.velocity = Vector3.ZERO
	await _frames(10)
	# 589: since 491 the third-person shot follows the chase camera centre ray;
	# aim the shot the way the game aims it, not the old head ray.
	_aim_shot_at(at + Vector3(0.0, 1.72, 0.0))
	await _frames(12)
	var on_target: bool = is_instance_valid(explorer.aim) and explorer.aim.is_colliding() and explorer.aim.get_collider() == lantern.target
	print("QA331_RELIGHT aim_collider=%s on_target=%s lit_before=%s" % [
		str(explorer.aim.get_collider()) if is_instance_valid(explorer.aim) and explorer.aim.is_colliding() else "none",
		str(on_target), str(lantern.is_lantern_lit()),
	])
	_check(on_target, "The aim ray lands on the zone lantern target")
	if not on_target:
		return
	var relight: Array[float] = []
	var relight_event: Array[int] = []
	# 641b: hold the zap through a real key press (E), not Input.action_press.
	# Since 637 (5bed0a1) explorer.zap_held() reads the per-device flags the
	# key, pad, mouse and touch events set (explorer.gd:807-811), so an action
	# state with no event never holds; qa_637_pad_touch_hold proves the same
	# hold with pad, touch and key at 30/0. Checks unchanged.
	_key(KEY_E, true)
	last = Time.get_ticks_usec()
	start = last
	var lit_frame := -1
	var sampling_after := -1
	while relight.size() < 360:
		await process_frame
		var now := Time.get_ticks_usec()
		relight.append(float(now - last) / 1000000.0)
		last = now
		if lit_frame < 0 and lantern.is_lantern_lit():
			lit_frame = relight.size() - 1
			relight_event.append(lit_frame)
			_key(KEY_E, false)
			sampling_after = Time.get_ticks_usec()
		if lit_frame >= 0 and float(now - sampling_after) / 1000000.0 >= 1.2:
			break
	if lit_frame < 0:
		_key(KEY_E, false)
	var portal_pulses := int(game.island.get("portal_pulses_done")) if game.island.get("portal_pulses_done") != null else -1
	print("QA331_RELIGHT_DONE lit=%s lit_frame=%d hold=%.2f portal_pulses=%d camera_hold=%s" % [
		str(lantern.is_lantern_lit()), lit_frame, float(lantern.get("hold")),
		portal_pulses, str(explorer.get("beat_look_time")),
	])
	_check(lantern.is_lantern_lit(), "The lantern catches on a real hold (%d frames)" % lit_frame)
	_stats("relight", relight, relight_event)
