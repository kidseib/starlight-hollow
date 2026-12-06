# Native evidence for Alpha 11.4's first character slice: Honey's nest tucked
# under the Star Tree. The page is reached by walking the ordinary Meadow path
# and using the real E-key ray, then checked through the exact voice/caption,
# the Codex Story page ledger, a rebuild and a disk reload.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_for_caption_clear()
	_check(game.island.id == "meadow", "The capture starts in the Meadow")
	_check(game.honey_nest != null and game.honey_nest.name == "HoneyNest", "Honey's nest is in the Star Tree")
	_check(game.honey_nest_target is ZapTarget and game.honey_nest_target.collision_layer == 2, "The nest is an ordinary zap target")
	var line: Array = game.HONEY_NEST_LINE
	var clip := game.catalog.clip(str(line[0])) as AudioStream
	_check(clip != null, "The nest line has a shipped recording")
	_check(str(line[1]) == "That's my nest. I built it out of warm things. Do not make it weird.", "The nest caption is exact")
	_check(not game.progress.story_pages.has("honey-nest"), "The story page starts unearned")

	# Walk the ordinary Meadow path from the spawn to the Star Tree, then frame
	# the nest before touching it. No save state is set for the discovery.
	var walked := await _walk_to(Vector3(3.2, 0, 9.3), 1.0, 18.0)
	_check(walked, "The player walks the Meadow path to Honey's nest")
	explorer.camera.make_current()
	_aim_at(game.honey_nest.global_position + Vector3(0, 0.1, 0))
	await _wait_for_caption_clear()
	await _frames(2)
	await _capture("honey-nest-before")
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == game.honey_nest_target, "The nest target is visible from the Star Tree path")

	var treasures_before := int(game.progress.treasure_totals().found)
	await _zap_at(game.honey_nest_target.global_position)
	var line_visible: bool = await _wait_for_exact_line(clip, str(line[1]))
	_check(line_visible, "The nest line plays on the voice channel with its exact caption")
	# Honey takes a beat to fly to her nest; keep the still inside the 4.3 s
	# line so the character, the warm change and the caption share one frame.
	await _frames(20)
	# Look just above the bowl so the interaction reticle stops covering the
	# page in the evidence; the capsule and ray were already proven above.
	_aim_at(game.honey_nest.global_position + Vector3(-0.55, 1.05, 0.15))
	await _frames(2)
	await _capture("honey-nest-line")
	_check(game.progress.story.has("honey-nest"), "The interaction records the character story flag")
	_check(game.progress.story_pages.has("honey-nest") and game.progress.story_pages.size() == 1, "The interaction earns one Codex Story page")
	_check(int(game.progress.treasure_totals().found) == treasures_before, "The story page does not pay a treasure")
	_check(game.honey_nest_halo.visible and game.honey_nest_page.visible and game.honey_nest_light.light_energy >= 1.0, "The earned page leaves the nest warm, lit and holding its page")
	await _wait_for_caption_clear()

	# The Codex owns the ledger count, not just the save dictionary.
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("honey-nest-codex")
	var story_label := game.hud.codex_content.get_child(2) as Label
	_check(story_label != null and story_label.text == "Story pages   1", "The Codex shows Story pages 1")
	game.hud._close_codex()

	# A rebuild must keep the warm state and must not pay the page twice.
	game._travel("grove")
	await _frames(8)
	_check(not game.honey_nest.is_visible_in_tree(), "The Meadow hub hides the nest on another island")
	game._travel("meadow")
	await _frames(10)
	_check(game.island.id == "meadow", "The rebuilt world returns to the Meadow")
	_check(game.progress.story_pages.size() == 1, "The rebuilt world keeps exactly one story page")
	_check(game.honey_nest != null and game.honey_nest_halo.visible, "The rebuilt nest stays warm")
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.story.has("honey-nest") and reload.story_pages.has("honey-nest"), "A disk save keeps Honey's nest page")
	var walked_back := await _walk_to(Vector3(3.2, 0, 9.3), 1.0, 18.0)
	_check(walked_back, "The player walks back to the rebuilt nest")
	explorer.camera.make_current()
	_aim_at(game.honey_nest.global_position + Vector3(-0.55, 1.05, 0.15))
	await _wait_for_caption_clear()
	await _frames(2)
	await _capture("honey-nest-rebuilt")

	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	var rebuilt_label := game.hud.codex_content.get_child(2) as Label
	_check(rebuilt_label != null and rebuilt_label.text == "Story pages   1", "The rebuilt Codex still shows one story page")
	game.hud._close_codex()
	await _measure_nest()

	# Close the loop with a new game process, not another in-memory rebuild.
	# The save file now owns the page and the next boot must read it back.
	await _shutdown()
	await _boot()
	await _skip_cinematic()
	await _wait_for_caption_clear()
	_check(game.progress.story_pages.has("honey-nest") and game.progress.story_pages.size() == 1, "A fresh boot reads back exactly one Story page")
	_check(game.honey_nest != null and game.honey_nest_halo.visible and game.honey_nest_page.visible, "A fresh boot rebuilds the warm nest and its page")
	var walked_from_boot := await _walk_to(Vector3(3.2, 0, 9.3), 1.0, 18.0)
	_check(walked_from_boot, "The player walks to the nest after a fresh boot")
	explorer.camera.make_current()
	_aim_at(game.honey_nest.global_position + Vector3(-0.55, 1.05, 0.15))
	await _wait_for_caption_clear()
	await _frames(2)
	await _capture("honey-nest-reload")

	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	var boot_label := game.hud.codex_content.get_child(2) as Label
	_check(boot_label != null and boot_label.text == "Story pages   1", "A fresh boot still shows one Story page")
	game.hud._close_codex()


func _measure_nest() -> void:
	var old_vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_aim_at(game.honey_nest.global_position + Vector3(0, 0.1, 0))
	await _frames(4)
	var hot := await _sample_perf(90)
	game.honey_nest.visible = false
	var cold := await _sample_perf(60)
	game.honey_nest.visible = true
	var delta: float = float(hot.draw_mean) - float(cold.draw_mean)
	print("PERF_honey-nest resolution=%dx%d draw_mean=%.1f draw_max=%.0f frame_mean_ms=%.2f frame_p95_ms=%.2f frames=%d baseline_draw=%.1f nest_draw_delta=%.1f" % [
		root.size.x, root.size.y, float(hot.draw_mean), float(hot.draw_max), float(hot.mean_ms),
		float(hot.p95), int(hot.frames), float(cold.draw_mean), delta])
	_check(delta <= 45.0, "The nest adds a bounded draw-call delta (%.1f)" % delta)
	_check(float(hot.p95) <= 16.6, "The nest view keeps p95 within the 60 fps budget (%.2f ms)" % float(hot.p95))
	DisplayServer.window_set_vsync_mode(old_vsync)


func _sample_perf(count: int) -> Dictionary:
	for i in 12:
		await process_frame
	var draw_total := 0.0
	var draw_max := 0.0
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in count:
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draw_total += float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		draw_max = maxf(draw_max, float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	times.sort()
	var mean_ms := 0.0
	for value in times:
		mean_ms += value
	mean_ms /= times.size()
	return {
		"draw_mean": draw_total / times.size(),
		"draw_max": draw_max,
		"mean_ms": mean_ms,
		"p95": times[mini(times.size() - 1, int((times.size() - 1) * 0.95))],
		"frames": times.size(),
	}


## Wait for the exact shipped clip and caption instead of racing the first
## frame after the zap. Honey's ambient quips share the same voice channel.
func _wait_for_exact_line(clip: AudioStream, text: String) -> bool:
	for i in 360:
		if clip != null and game.voice.stream == clip and game.voice.playing and game.hud.caption_card.visible and game.hud.caption.text == text:
			return true
		await process_frame
	return false
