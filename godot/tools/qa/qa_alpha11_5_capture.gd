extends "res://tools/qa/qa_base.gd"

## Alpha 11.5 native evidence. The child sees the Starbolt in first person,
## zaps a real Falls row, replays the solved station from its own sign, and the
## second round pays nothing. The capture also measures the held-tool cost by
## hiding only the blaster in the same camera and world.

var hot_draw := 0.0


func _scenario() -> void:
	await _skip_cinematic()
	_check(explorer.active, "The child is in control")
	_check(explorer.blaster.visible, "The Starbolt model is visible in ordinary play")
	_check(not explorer.using_whisk and not explorer.whisk.visible, "The Leafwhisk starts stowed")
	_check(explorer.muzzle != null and explorer.muzzle_glow != null, "The Starbolt has a muzzle and charge spark")
	_check(game.sound.clips.has("jump") and game.sound.clips.has("land"), "Jump and landing sounds are shipped")
	_check(game.sound.clips.has("tool") and game.sound.clips.has("zap_hit"), "Tool and hit sounds are shipped")
	_check(game.sound.clips.has("step-grass") and game.sound.clips.has("step-stone"), "Surface footsteps are shipped")

	# A clean first-person portrait from the meadow path, looking at the Star
	# Tree. The HUD is hidden so the held model can be judged without overlays.
	explorer.global_position = Vector3(0.0, game._ground_at(0.0, 15.5) + 0.08, 15.5)
	explorer.camera.make_current()
	_aim_at(Vector3(0, 4.5, 0))
	await _frames(8)
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture("alpha11.5-starbolt-ready")
	game.hud.visible = hud_was
	game.hud.queue_redraw()

	# The switch is the only path that changes which tool is held. It must not
	# leave the blaster stranded on screen behind the whisk.
	await _tap(KEY_Q)
	await _frames(4)
	_check(explorer.using_whisk and explorer.whisk.visible and not explorer.blaster.visible, "Switching to the whisk hides the Starbolt")
	await _tap(KEY_Q)
	await _frames(4)
	_check(not explorer.using_whisk and explorer.blaster.visible and not explorer.whisk.visible, "Switching back restores the Starbolt")

	# Real shot: press the ordinary zap key and grab the next rendered frame,
	# before the 0.18 s comet has gone.
	_aim_at(Vector3(0, 3.5, 0))
	await _frames(3)
	_key(KEY_E, true)
	await _frames(1)
	await _snap("alpha11.5-starbolt-zap")
	_key(KEY_E, false)
	await _frames(8)

	# Measure the held model in the same camera. Hiding only the blaster keeps
	# the island, HUD and particles identical in both samples.
	var hot := await _sample_perf(60)
	explorer.blaster.visible = false
	var cold := await _sample_perf(40)
	explorer.blaster.visible = true
	hot_draw = float(hot.draw_mean)
	var delta := float(hot.draw_mean) - float(cold.draw_mean)
	print("PERF_alpha11.5_starbolt resolution=%dx%d draw_mean=%.1f frame_mean_ms=%.2f frame_p95_ms=%.2f baseline_draw=%.1f starbolt_draw_delta=%.1f" % [
		root.size.x, root.size.y, hot_draw, float(hot.mean_ms), float(hot.p95), float(cold.draw_mean), delta])
	_check(delta <= 14.0, "The held Starbolt adds at most fourteen draw calls (%.1f)" % delta)
	_check(float(hot.p95) <= 16.6, "The first-person view keeps p95 inside the 60 fps budget (%.2f ms)" % float(hot.p95))

	# Travel to Falls and walk the normal path to a counting row.
	game._travel("falls")
	await _frames(14)
	_check(game.island.id == "falls", "The capture travels to Tallybrook Falls")
	var station := _lesson("falls-count")
	_check(station != null, "The Falls counting station exists")
	if station == null:
		return
	explorer.global_position = Vector3(-9.0, game.island._ground_at(-9.0, 24.0) + 0.08, 24.0)
	explorer.camera.make_current()
	var approach: Vector3 = station.to_global(Vector3(0, 0.35, 5.2))
	_check(await _walk_to(approach, 1.15, 26.0), "The player walks to the counting row")
	_aim_at(station.global_position + Vector3(0, 2.35, 0))
	await _frames(4)
	_check(station.visible, "The counting station is focused at its approach")
	_check(station.choices.size() >= 2 and station.answers.size() == 1, "The row has choices and one answer")
	var authored := PuzzleVariety.signature(station.base_choices)
	var current := PuzzleVariety.signature(station.choices)
	_note("falls-count remix authored=%s current=%s" % [authored, current])
	_check(station.targets.size() == station.choices.size(), "Every remixed picture has a target")
	var hud_row: bool = game.hud.visible
	game.hud.visible = false
	await _capture("alpha11.5-row-remixed")
	game.hud.visible = hud_row
	game.hud.queue_redraw()

	# Solve the real row with the ordinary ray, not the station's own method.
	var correct := -1
	for i in station.choices.size():
		if str(station.choices[i].key) == str(station.answers[0]):
			correct = i
			break
	_check(correct >= 0, "The row contains its spoken answer")
	if correct < 0:
		return
	_aim_at(station.targets[correct].global_position)
	await _frames(3)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == station.targets[correct], "The right picture is visible from the approach")
	await _zap_at(station.targets[correct].global_position)
	_check(station.solved and game.progress.solved.has("falls-count"), "The ordinary ray solves the counting row")
	var solved_count: int = game.progress.solved.size()
	var page_count: int = game.progress.pages.size()
	var star_count: int = game.progress.stars.size()
	_check(is_instance_valid(station.practice_ring) and station.practice_ring.visible, "The solved row wears its gold replay ring")
	_check(is_instance_valid(station.solve_player) and station.solve_player.stream != null, "The solved row ships its bell")
	game.hud.visible = false
	await _capture("alpha11.5-row-solved")
	game.hud.visible = hud_row
	game.hud.queue_redraw()

	# The station's own board is the replay button. It must re-arm the row,
	# not just speak the success line again.
	_aim_at(station.center_target.global_position)
	await _frames(3)
	await _zap_at(station.center_target.global_position)
	_check(station.practice and not station.solved, "Zapping the solved sign starts a replay round")
	_check(not station.practice_ring.visible, "Starting practice hides the gold replay ring")
	_check(station.beacon.visible, "Starting practice relights the station lantern")
	_check(station.practice_rounds == 1, "The replay is counted once")
	_check(station.progress == 0 and station.misses == 0, "The replay starts from a clean first beat")
	_check(station.choices.size() == station.base_choices.size(), "The replay keeps the authored row size")
	var replay_has_answer := false
	for choice: Dictionary in station.choices:
		if str(choice.key) == str(station.answers[0]):
			replay_has_answer = true
	_check(replay_has_answer, "The replay still asks its spoken answer")
	for target: ZapTarget in station.targets:
		_check(target.collision_layer == 2, "Every replay picture is zappable")
	game.hud.visible = false
	await _capture("alpha11.5-row-practice")
	game.hud.visible = hud_row
	game.hud.queue_redraw()

	var replay_correct := -1
	for i in station.choices.size():
		if str(station.choices[i].key) == str(station.answers[0]):
			replay_correct = i
			break
	await _zap_at(station.targets[replay_correct].global_position)
	_check(station.solved and not station.practice, "The replay round finishes back at the solved station")
	_check(station.practice_ring.visible, "The replay ring returns after a practice round")
	_check(game.progress.solved.size() == solved_count, "The replay adds no solved station")
	_check(game.progress.pages.size() == page_count, "The replay adds no Codex page")
	_check(game.progress.stars.size() == star_count, "The replay adds no star or berry")
	game.hud.visible = false
	await _capture("alpha11.5-row-practice-done")
	game.hud.visible = hud_row
	game.hud.queue_redraw()
	_note("row perf visible_draw=%.1f" % hot_draw)


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id:
			return item
	return null


## Capture the next rendered frame instead of waiting for the 0.5 s grabber
## fallback; the zap comet only lives for 0.18 s.
func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	var image := root.get_texture().get_image()
	if image.save_png(png) != OK:
		errors += 1
		push_error("Fast screenshot failed: " + png)


func _sample_perf(count: int) -> Dictionary:
	for i in 10:
		await process_frame
	var draw_total := 0.0
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in count:
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draw_total += float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	times.sort()
	var mean_ms := 0.0
	for value in times:
		mean_ms += value
	mean_ms /= times.size()
	return {
		"draw_mean": draw_total / times.size(),
		"mean_ms": mean_ms,
		"p95": times[mini(times.size() - 1, int((times.size() - 1) * 0.95))],
	}
