# Native evidence for Alpha 11.3's fourth Faces and Places slice: the authored
# Pebblecount Cove lighthouse and its low-tide Tide Mail. The lighthouse wonder
# is exercised through the normal interaction ray from the arrival path, the
# find is collected by walking the ordinary proximity path, and the Codex,
# rebuild and reload prove the ledger and save.
extends "res://tools/qa/qa_base.gd"

const StaticBatch := preload("res://world/static_geometry_batch.gd")


func _scenario() -> void:
	await _skip_cinematic()
	game._travel("cove")
	await _frames(12)
	_check(game.island.id == "cove", "The capture travels to Pebblecount Cove")
	var landmark: Node3D = game.island.landmark
	var lighthouse := landmark.find_child("CoveLighthouse", true, false) as Node3D
	var lighthouse_meshes := lighthouse.find_children("*", "MeshInstance3D", true, false).size() if lighthouse else 0
	_check(lighthouse != null, "The Cove landmark is the authored lighthouse")
	_check(lighthouse_meshes == 7, "The authored lighthouse is merged to 7 meshes (got %d)" % lighthouse_meshes)
	var owned := true
	for body_name in ["LighthouseBase", "LighthouseShaft", "LighthouseGallery"]:
		var body := landmark.get_node_or_null(body_name) as StaticBody3D
		owned = owned and body != null and body.get_parent() == landmark
	_check(owned, "Every lighthouse collision body belongs to the landmark")
	_check(landmark.has_node("CoveLighthouse") and game.island.landmark_target is ZapTarget, "The lighthouse keeps its ray target")
	_check(game.island.landmark_target.position.z > 1.5, "The ray target sits forward of the solid shaft")

	var wonder: Array = game.island.wonder_line
	_check(wonder.size() >= 2 and game.catalog.clip(str(wonder[0])) != null, "The lighthouse wonder has a shipped recording")
	await _wait_for_caption_clear()
	# Ordinary interaction: walk in from the Cove arrival path, then zap the
	# lighthouse through the same E-key ray a child uses.
	var walked := await _walk_to(Vector3(0, 0, 22.5), 1.2, 14.0)
	_check(walked, "The player walks the Cove path to the lighthouse")
	explorer.camera.make_current()
	_aim_at(game.island.landmark_target.global_position)
	await _frames(3)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == game.island.landmark_target, "The lighthouse target is visible from the arrival path")
	await _zap_at(game.island.landmark_target.global_position)
	var wonder_clip := game.catalog.clip(str(wonder[0])) as AudioStream
	_check(wonder_clip != null and game.voice.stream == wonder_clip and game.voice.playing, "The lighthouse wonder plays on the voice channel")
	_check(game.hud.caption_card.visible and game.hud.caption.text == str(wonder[1]), "The lighthouse wonder is captioned")
	await _wait_for_caption_clear()

	var spec := _secret("cove", "cove-bottle")
	var line: Array = spec.get("found", [])
	var hours := HourRules.window(spec)
	_check(hours.size() == 1 and hours.has("low-tide"), "The Tide Mail is authored for low tide")
	_check(line.size() >= 2 and game.catalog.clip(str(line[0])) != null, "The Tide Mail line has a shipped recording")
	var bottle := game.island.secrets.get("cove-bottle") as Node3D
	_check(bottle != null, "The Tide Mail exists before it is found")

	game.island.hour.apply_hour("green-noon", false)
	await _frames(6)
	_check(bottle != null and not bottle.visible, "The Tide Mail hides outside low tide")
	game.island.hour.apply_hour("low-tide", false)
	await _frames(6)
	_check(bottle != null and bottle.visible, "The Tide Mail appears at low tide")
	# The collection happens before any beauty-frame camera staging. Continue
	# the same walk from the lighthouse path to the bottle; the still is taken
	# from the approach the player actually reached.
	var approach := Vector3(bottle.global_position.x, 0.0, bottle.global_position.z + 2.9)
	var reached := await _walk_to(approach, 0.8, 12.0)
	_check(reached, "The player walks from the lighthouse path to the Tide Mail")
	explorer.camera.make_current()
	_aim_at(bottle.global_position + Vector3(0, 0.18, 0))
	await _frames(3)
	await _capture("cove-tide-mail")

	var treasures_before := int(game.progress.treasure_totals().found)
	var found: bool = await _walk_into("cove-bottle", line)
	_check(found, "Walking into the Tide Mail records the discovery")
	var bottle_clip := game.catalog.clip(str(line[0])) as AudioStream
	var line_visible := await _wait_for_exact_line(bottle_clip, str(line[1]))
	_check(line_visible, "The Tide Mail exact line plays and is captioned")
	_check(not game.island.secrets.has("cove-bottle"), "The found Tide Mail leaves the world")
	await _capture_fast("cove-tide-mail-found")
	await _frames(8)
	_check(not is_instance_valid(bottle) or not bottle.is_visible_in_tree(), "The found Tide Mail leaves the camera")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Tide Mail increments the treasure ledger")
	await _wait_for_caption_clear()

	# After the beat is collected, stage only the camera for the lighthouse
	# stills and the attributable frame sample. This does not alter the route
	# evidence above.
	game.island.hour.apply_hour("low-tide", false)
	await _frames(6)
	await _frame_lighthouse("cove-lighthouse-lowtide")
	game.island.hour.apply_hour("night", false)
	await _frames(6)
	await _frame_lighthouse("cove-lighthouse-night")
	game.island.hour.apply_hour("low-tide", false)
	await _frames(4)

	game._travel("meadow")
	await _frames(8)
	game._travel("cove")
	await _frames(12)
	_check(game.island.id == "cove", "The rebuilt world returns to the Cove")
	_check(not game.island.secrets.has("cove-bottle"), "A rebuilt Cove does not respawn the Tide Mail")
	var respawn := game.island.secrets.get("cove-bottle") as Node3D
	_check(respawn == null or not respawn.is_visible_in_tree(), "The found Tide Mail stays gone after the rebuild")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The rebuilt Cove does not pay the treasure twice")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("cove-tide-mail-ledger")
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	var ledger: Dictionary = game.progress.treasure_totals()
	var expected_ledger := "Treasures   %d / %d" % [int(ledger.found), int(ledger.total)]
	_check(ledger_label != null and ledger_label.text == expected_ledger, "The Codex counts all %d authored secrets" % int(ledger.total))
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("cove-bottle"), "A reload keeps the Tide Mail discovery")


func _frame_lighthouse(name: String) -> void:
	game.island.honey_idle = 0.0
	await _quiet_hud()
	var at: Vector3 = game.island.landmark.global_position + Vector3(-8.6, 0, 9.2)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(game.island.landmark.global_position + Vector3(0, 4.0, 0))
	await _frames(4)
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture(name)
	if name.ends_with("lowtide"):
		await _measure_perf(name)
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _measure_perf(label: String) -> void:
	# Attributable frame cost: the same camera and lights with the authored
	# lighthouse mesh hidden. VSync is off so the sample is the renderer's.
	var old_vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# The wide beauty frame sees every Cove stall; use a close three-quarter
	# view for the attributable renderer sample so the lighthouse, not the
	# whole market, is the subject.
	var close: Vector3 = game.island.landmark.global_position + Vector3(-5.0, 0, 5.4)
	explorer.global_position = Vector3(close.x, game.island._ground_at(close.x, close.z) + 0.08, close.z)
	explorer.camera.make_current()
	_aim_at(game.island.landmark.global_position + Vector3(0, 3.5, 0))
	await _frames(4)
	var hot := await _sample_perf(90)
	var lighthouse := game.island.landmark.find_child("CoveLighthouse", true, false) as Node3D
	if lighthouse:
		lighthouse.visible = false
	var cold := await _sample_perf(60)
	if lighthouse:
		lighthouse.visible = true
	var draw_mean: float = hot.draw_mean
	var p95: float = hot.p95
	var delta: float = draw_mean - float(cold.draw_mean)
	print("PERF_%s resolution=%dx%d draw_mean=%.1f draw_max=%.0f frame_mean_ms=%.2f frame_p95_ms=%.2f frames=%d baseline_draw=%.1f lighthouse_draw_delta=%.1f" % [
		label, root.size.x, root.size.y, draw_mean, float(hot.draw_max), float(hot.mean_ms), p95,
		int(hot.frames), float(cold.draw_mean), delta])
	# Cove's existing market is already far above the 11.7 scene budget at this
	# angle (baseline 688 calls); that is a separate workstream, not this
	# landmark's share. Gate the attributable delta and the frame time, while
	# printing the absolute count so the gap stays visible.
	_check(delta <= 20.0, "The authored lighthouse adds a bounded draw-call delta (%.1f)" % delta)
	_check(p95 <= 16.6, "The lighthouse view keeps p95 within the 60 fps budget (%.2f ms)" % p95)
	if draw_mean > 450.0:
		print("PERF_BUDGET cove-lighthouse draw_mean=%.1f baseline=%.1f delta=%.1f over_450=true" % [draw_mean, float(cold.draw_mean), delta])
	# W-13: prove the batching win in this same world and at the same camera.
	# The authored tree is still present under the merged nodes, so it can be
	# restored for one sample and then re-batched without a rebuild.
	StaticBatch.set_tree_enabled(game.island, false)
	await _frames(4)
	var authored := await _sample_perf(60)
	StaticBatch.set_tree_enabled(game.island, true)
	await _frames(4)
	var merged := await _sample_perf(60)
	var saved: float = authored.draw_mean - merged.draw_mean
	print("PERF_BATCH resolution=%dx%d authored=%.1f merged=%.1f saved=%.1f pct=%.1f authored_ms=%.2f merged_ms=%.2f" % [
		root.size.x, root.size.y, authored.draw_mean, merged.draw_mean, saved,
		100.0 * saved / authored.draw_mean, authored.mean_ms, merged.mean_ms])
	_check(merged.draw_mean < authored.draw_mean, "Batching lowers the Cove draw calls in one world (%.1f -> %.1f)" % [authored.draw_mean, merged.draw_mean])
	_check(merged.draw_mean <= 450.0, "The batched Cove meets the 450-call budget (%.1f)" % merged.draw_mean)
	_check(saved >= 200.0, "Batching saves at least 200 Cove draw calls (%.1f)" % saved)
	# Visible-equivalence stills: freeze moving actors and particles, then toggle
	# every batch off and on at the same camera. Static stage art, lesson wood,
	# signs, curios, the lighthouse, shore and water remain in both photographs.
	var honey_was: bool = game.island.honey.visible if is_instance_valid(game.island.honey) else false
	var island_was: bool = game.island.enabled
	if is_instance_valid(game.island.honey):
		game.island.honey.visible = false
		game.island.honey.set_process(false)
	if is_instance_valid(game.island.beachcomber):
		game.island.beachcomber.set_process(false)
	for lesson in game.island.lessons:
		lesson.set_process(false)
	var particles_was: Array[Node3D] = []
	for group in ["CPUParticles3D", "GPUParticles3D"]:
		for node in game.island.find_children("*", group, true, false):
			var particle := node as Node3D
			if particle and particle.visible:
				particles_was.append(particle)
				particle.visible = false
	game.island.enabled = false
	StaticBatch.set_tree_enabled(game.island, false)
	await _frames(4)
	await _capture("cove-batch-authored")
	StaticBatch.set_tree_enabled(game.island, true)
	await _frames(4)
	await _capture("cove-batch-merged")
	for particle in particles_was:
		particle.visible = true
	if is_instance_valid(game.island.honey):
		game.island.honey.visible = honey_was
		game.island.honey.set_process(true)
	if is_instance_valid(game.island.beachcomber):
		game.island.beachcomber.set_process(true)
	for lesson in game.island.lessons:
		lesson.set_process(true)
	game.island.enabled = island_was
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
		var calls := float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		draw_total += calls
		draw_max = maxf(draw_max, calls)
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
## frame after discovery. Honey's first-find quip can sit ahead in the queue.
func _wait_for_exact_line(clip: AudioStream, text: String) -> bool:
	for i in 360:
		if clip != null and game.voice.stream == clip and game.voice.playing and game.hud.caption_card.visible and game.hud.caption.text == text:
			return true
		await process_frame
	return false


func _capture_fast(name: String) -> void:
	_ensure_playing()
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1


func _quiet_hud() -> void:
	game.voice.stop()
	game.line_queue.clear()
	game.hud.caption_time = 0.0
	game.hud.caption_card.visible = false
	game.hud.prompt_text = ""
	game.hud.queue_redraw()
	await _frames(2)


func _secret(zone: String, id: String) -> Dictionary:
	for candidate: Dictionary in game.catalog.zones[zone].secrets:
		if candidate.id == id:
			return candidate
	return {}
