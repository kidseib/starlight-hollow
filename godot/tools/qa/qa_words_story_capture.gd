extends "res://tools/qa/qa_base.gd"

## Native evidence for Alpha 11.4's third character beat: Page Puff's story
## choice in Letterleaf Grove. The child walks from the Words arrival to the
## stand, picks one picture ending with the ordinary ray, hears Page Puff's
## exact line, and sees the other card close for good. The capture then proves
## the chosen shelf, page and lamp survive a rebuild, a disk reload and a fresh
## boot, and that reduced motion holds the mobile still.

func _scenario() -> void:
	await _skip_cinematic()
	game._travel("words")
	await _frames(12)
	_check(game.island.id == "words", "The capture travels to Letterleaf Grove")
	var story := game.island.page_story as PagePuffStory
	var page_puff := game.island.page_puff_friend as Node3D
	_check(story != null and story.name == "PagePuffStory", "Page Puff's story stand exists in the Grove")
	_check(page_puff != null, "Page Puff is present beside her stand")
	_check(story != null and story.chosen_id == "", "The story choice starts unmade")
	_check(story != null and story.cards.size() == 2 and story.targets.size() == 2, "The stand offers two picture endings")
	var starry_line: Array = PagePuffStory.LINES[PagePuffStory.STARRY]
	var mossy_line: Array = PagePuffStory.LINES[PagePuffStory.MOSSY]
	var starry_clip := game.catalog.clip(str(starry_line[0])) as AudioStream
	var mossy_clip := game.catalog.clip(str(mossy_line[0])) as AudioStream
	_check(starry_line.size() == 2 and starry_clip != null, "The daring ending has a shipped recording")
	_check(mossy_line.size() == 2 and mossy_clip != null, "The sleepy ending has a shipped recording")
	_check(str(starry_line[1]) == "A daring ending! The kite gets the moon. Obviously.", "The daring caption is exact")
	_check(not game.progress.story_pages.has(PagePuffStory.STARRY), "The daring ending starts unread")
	_check(story != null and not story.page.visible and not story.page_frame.visible, "The ending page and frame start hidden")

	# Walk from the real Words arrival. The stand sits off the central stage
	# path beside Page Puff, so this is a normal traversal, not a teleport.
	var spawn: Array = game.island.definition.get("spawn", [0.0, 0.0, 0.0])
	explorer.global_position = Vector3(float(spawn[0]), game.island._ground_at(float(spawn[0]), float(spawn[2])) + 0.08, float(spawn[2]))
	explorer.camera.make_current()
	var landing := Vector3(18.0, 0.0, 29.0)
	_check(await _walk_to(landing, 1.4, 22.0), "The player can walk from the Words arrival toward Page Puff")
	var story_front: Vector3 = story.global_position + story.global_transform.basis.z * 2.5
	_check(await _walk_to(story_front, 1.25, 22.0), "The player can walk from the path to the story stand")
	_aim_at(story.cards[PagePuffStory.STARRY].get_node("StoryCardTargetStarry").global_position)
	await _frames(4)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == story.targets[PagePuffStory.STARRY], "The daring card is visible from the ordinary approach")
	# Record the two-card decision before it is made, then the chosen shelf.
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	_aim_at(story.global_position + Vector3(0, 1.25, 0))
	await _frames(3)
	await _capture("words-story-choice")
	game.hud.visible = hud_was
	game.hud.queue_redraw()

	# A picture is the choice. Both cards are ordinary layer-2 targets before
	# the decision; after it, the unchosen card is inert.
	var starry_target := story.targets[PagePuffStory.STARRY] as ZapTarget
	var mossy_target := story.targets[PagePuffStory.MOSSY] as ZapTarget
	_check(explorer.collision_mask & starry_target.collision_layer == 0, "The story cards are not walking obstacles")
	_check(starry_target.collision_layer == 2 and mossy_target.collision_layer == 2, "Both endings are ordinary layer-2 targets before the choice")
	await _zap_at(starry_target.global_position)
	_check(story.chosen_id == PagePuffStory.STARRY, "Zapping the daring card remembers the daring ending")
	_check(game.progress.story_pages.has(PagePuffStory.STARRY) and not game.progress.story_pages.has(PagePuffStory.MOSSY), "The choice earns exactly one ending page")
	_check(game.progress.story.has(PagePuffStory.STARRY), "The choice records its character story flag")
	_check(story.starry_tableau.visible and not story.mossy_tableau.visible and story.page.visible and story.page_frame.visible and story.page_starry.visible and not story.page_mossy.visible and story.lamp.light_energy > 0.0, "The daring ending changes the shelf, page, frame, page art and lamp")
	_check(story.sign.text == PagePuffStory.TITLES[PagePuffStory.STARRY], "The stand names the chosen ending")
	_check(not story.cards[PagePuffStory.STARRY].visible and not story.cards[PagePuffStory.MOSSY].visible, "Both choice cards leave after the decision")
	_check(not story.header.visible, "The choice header clears after the decision")
	_check(starry_target.collision_layer == 0 and mossy_target.collision_layer == 0, "The unchosen card is inert after the decision")
	_check(story.replay_target.collision_layer == 2, "The chosen ending has a retell target")
	_check(game.voice.stream == starry_clip and game.voice.playing, "Page Puff's daring line plays on the voice channel")
	_check(game.hud.caption_card.visible and game.hud.caption.text == str(starry_line[1]), "Page Puff's daring caption is exact")
	var chosen_pages: int = game.progress.story_pages.size()

	# The other ending cannot rewrite the remembered choice, even when a stale
	# card is invoked directly; that is the choice contract, not an input path.
	mossy_target.zap()
	await _frames(2)
	_check(story.chosen_id == PagePuffStory.STARRY and game.progress.story_pages.size() == chosen_pages, "The unpicked ending cannot rewrite the remembered choice")
	await _wait_for_caption_clear()
	var chosen_spot: Vector3 = story.global_position + story.global_transform.basis.z * 2.9
	explorer.global_position = Vector3(chosen_spot.x, game.island._ground_at(chosen_spot.x, chosen_spot.z) + 0.08, chosen_spot.z)
	explorer.camera.make_current()
	_aim_at(story.global_position + Vector3(0, 0.9, 0))
	await _frames(4)
	var chosen_hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture("words-story-chosen")
	game.hud.visible = chosen_hud_was
	game.hud.queue_redraw()

	# A replay is still spoken, but the ledger never pays twice.
	await _zap_at(story.replay_target.global_position)
	_check(game.progress.story_pages.size() == chosen_pages, "Retelling the ending never pays a second page")
	_check(game.voice.stream == starry_clip and game.hud.caption.text == str(starry_line[1]), "Retelling plays the same exact line and caption")
	await _wait_for_caption_clear()

	# Reduced motion holds the mobile and the page while keeping the earned light.
	explorer.reduced_motion = true
	var mobile_before: float = story.mobile.rotation.z
	var kite_before: float = story.kite.position.y
	await _frames(14)
	_check(is_equal_approx(story.mobile.rotation.z, mobile_before) and is_equal_approx(story.kite.position.y, kite_before), "Reduced motion holds the daring mobile and kite still")
	_check(story.page.visible and story.lamp.light_energy > 0.0, "Reduced motion keeps the earned page and lamp")
	explorer.reduced_motion = false

	# A real rebuild must restore the chosen tableau and leave the unchosen card
	# gone, not merely re-read a save field.
	game._travel("meadow")
	await _frames(8)
	game._travel("words")
	await _frames(12)
	_check(game.island.id == "words", "The rebuilt world returns to the Grove")
	var rebuilt := game.island.page_story as PagePuffStory
	_check(rebuilt != null and rebuilt.chosen_id == PagePuffStory.STARRY, "A rebuilt Grove restores the daring ending")
	_check(rebuilt != null and rebuilt.starry_tableau.visible and rebuilt.page.visible and rebuilt.page_frame.visible and rebuilt.page_starry.visible and rebuilt.lamp.light_energy > 0.0, "A rebuilt Grove restores the shelf, page, frame, page art and lamp")
	_check(rebuilt != null and rebuilt.targets[PagePuffStory.MOSSY].collision_layer == 0, "A rebuilt Grove keeps the unchosen card inert")
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.story_pages.has(PagePuffStory.STARRY) and not reload.story_pages.has(PagePuffStory.MOSSY), "A disk reload keeps the chosen ending")

	# Fresh boot is the separate load path from the in-session rebuild.
	await _shutdown()
	await _boot()
	await _skip_cinematic()
	game._travel("words")
	await _frames(12)
	var boot_story := game.island.page_story as PagePuffStory
	_check(boot_story != null and boot_story.chosen_id == PagePuffStory.STARRY, "A fresh boot restores the daring ending")
	_check(boot_story != null and boot_story.starry_tableau.visible and boot_story.page.visible and boot_story.page_frame.visible and boot_story.page_starry.visible and boot_story.lamp.light_energy > 0.0, "A fresh boot restores the shelf, page, frame, page art and lamp")
	_check(boot_story != null and boot_story.targets[PagePuffStory.MOSSY].collision_layer == 0, "A fresh boot keeps the unchosen card inert")
	_check(game.progress.story_pages.size() == chosen_pages, "A fresh boot does not duplicate the ending page")
	await _check_separate_process()
	await _measure_story(boot_story)


## A separate Godot process loads the same save. This is stronger than the
## in-process `_shutdown/_boot` above: it proves the page is on disk, not only
## in the rebuilt Game node's checkpoint. The parent keeps the save until the
## child exits, then cleans it up in `_run`.
func _check_separate_process() -> void:
	var project := ProjectSettings.globalize_path("res://")
	OS.set_environment("STARLIGHT_QA_SAVE_BASE", base)
	OS.set_environment("STARLIGHT_QA_KEEP_SAVE", "1")
	var output: Array = []
	var code := OS.execute(OS.get_executable_path(), [
		"--headless", "--path", project, "--audio-driver", "Dummy",
		"--script", "res://tools/qa/qa_words_story_boot.gd",
	], output, true, false)
	OS.set_environment("STARLIGHT_QA_SAVE_BASE", "")
	OS.set_environment("STARLIGHT_QA_KEEP_SAVE", "")
	var text := ""
	for line: Variant in output:
		var rendered := str(line).strip_edges()
		if not rendered.is_empty():
			print("OS_BOOT: ", rendered)
			text += rendered + "\n"
	_check(code == 0, "A separate OS process boots the remembered ending (exit %d)" % code)
	_check(text.contains("QA qa_words_story_boot: 12 check(s), 0 failure(s)"), "A separate OS process reports all twelve ending checks green")


## Measure the stand in its earned state: hiding only the whole prop keeps Page
## Puff, Honey and the Word stage in both samples, so the delta is the beat.
func _measure_story(story: PagePuffStory) -> void:
	var old_vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var at: Vector3 = story.global_position + story.global_transform.basis.z * 3.6
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(story.global_position + Vector3(0, 1.1, 0))
	await _frames(4)
	var hot := await _sample_perf(90)
	story.visible = false
	var cold := await _sample_perf(60)
	story.visible = true
	var delta: float = float(hot.draw_mean) - float(cold.draw_mean)
	print("PERF_words-page-story resolution=%dx%d draw_mean=%.1f draw_max=%.0f frame_mean_ms=%.2f frame_p95_ms=%.2f frames=%d baseline_draw=%.1f story_draw_delta=%.1f" % [
		root.size.x, root.size.y, float(hot.draw_mean), float(hot.draw_max), float(hot.mean_ms),
		float(hot.p95), int(hot.frames), float(cold.draw_mean), delta])
	_check(delta <= 45.0, "Page Puff's stand adds a bounded draw-call delta (%.1f)" % delta)
	_check(float(hot.p95) <= 16.6, "The story view keeps p95 within the 60 fps budget (%.2f ms)" % float(hot.p95))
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
