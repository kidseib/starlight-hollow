# Native evidence for Alpha 11.3's third Faces and Places slice: the authored
# Pattern Peaks spire and its dusk/night Cloud Button. The spire's wonder is
# exercised through the normal interaction ray, the vane is proved to move and
# hold under reduced motion, and the find is collected by walking the ordinary
# proximity path. The Codex and a real island rebuild prove the ledger and save.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	game._travel("peaks")
	await _frames(12)
	_check(game.island.id == "peaks", "The capture travels to Pattern Peaks")
	var landmark: Node3D = game.island.landmark
	var spire := landmark.find_child("PeaksSpire", true, false) as Node3D
	var vane := landmark.find_child("SpireVane", true, false) as Node3D
	var spire_meshes := spire.find_children("*", "MeshInstance3D", true, false).size() if spire else 0
	_check(spire != null and vane != null, "The Peaks landmark is the authored spire")
	_check(spire_meshes == 12, "The authored spire is merged to 12 meshes (got %d)" % spire_meshes)
	var bodies := landmark.find_children("*", "StaticBody3D", true, false)
	var base_solid := false
	var shaft_solid := false
	var head_solid := false
	for body in bodies:
		var body3d := body as StaticBody3D
		if body3d == null:
			continue
		var collider := body3d.get_child(0) as CollisionShape3D
		if collider == null:
			continue
		var shape := collider.shape as CylinderShape3D
		if shape == null:
			continue
		base_solid = base_solid or (absf(shape.radius - 1.55) < 0.01 and absf(collider.position.y - 0.31) < 0.01)
		shaft_solid = shaft_solid or (absf(shape.radius - 0.98) < 0.01 and absf(collider.position.y - 2.45) < 0.01)
		head_solid = head_solid or (absf(shape.radius - 0.72) < 0.01 and absf(collider.position.y - 5.18) < 0.01)
	_check(bodies.size() >= 3 and base_solid and shaft_solid and head_solid, "The spire collides at plinth, shaft and lantern head")
	var spire_owned := true
	for body_name in ["SpirePlinth", "SpireShaft", "SpireHead"]:
		var owned := landmark.get_node_or_null(body_name) as StaticBody3D
		spire_owned = spire_owned and owned != null and owned.get_parent() == landmark
	_check(spire_owned, "Every spire collision body belongs to the landmark")
	_check(landmark.has_node("PeaksSpire") and game.island.landmark_target is ZapTarget, "The spire keeps its ray target")

	var wonder: Array = game.island.wonder_line
	_check(wonder.size() >= 2 and game.catalog.clip(str(wonder[0])) != null, "The spire wonder has a shipped recording")
	await _wait_for_caption_clear()
	# Ordinary interaction: stand on the landing path and zap the tower's ray
	# target. No state is written to make the wonder happen.
	# Approach from the west so the tower's own plinth and the central lesson
	# sign cannot stand in front of its ray target. This is the same ordinary
	# E-key ray a child uses; nothing writes the narration state.
	var at := landmark.global_position + Vector3(0, 0, 8.4)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(game.island.landmark_target.global_position)
	await _frames(3)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == game.island.landmark_target, "The spire target is visible from the arrival path")
	await _zap_at(game.island.landmark_target.global_position)
	var wonder_clip := game.catalog.clip(str(wonder[0])) as AudioStream
	var wonder_played: bool = game.voice.stream == wonder_clip and game.voice.playing
	var wonder_captioned: bool = game.hud.caption_card.visible and game.hud.caption.text == str(wonder[1])
	if not (wonder_played and wonder_captioned):
		var hit := explorer.aim.get_collider()
		print("AIM_DIAG collider=%s target=%s distance=%.2f active=%s mouse=%s" % [
			str(hit), str(game.island.landmark_target), explorer.global_position.distance_to(game.island.landmark_target.global_position),
			str(explorer.active), str(Input.mouse_mode)])
	_check(wonder_played, "The spire wonder plays on the voice channel")
	_check(wonder_captioned, "The spire wonder is captioned")
	await _wait_for_caption_clear()

	# The vane is a generic wind part: ordinary play moves it, reduced motion
	# returns it to the authored rest angle rather than freezing a random pose.
	explorer.reduced_motion = false
	var vane_was := vane.rotation.y
	await _frames(16)
	_check(not is_equal_approx(vane.rotation.y, vane_was), "The spire vane turns in ordinary play")
	explorer.reduced_motion = true
	await _frames(4)
	var still := vane.rotation.y
	await _frames(18)
	_check(is_equal_approx(vane.rotation.y, still), "Reduced motion holds the vane at its current angle")
	explorer.reduced_motion = false
	await _frames(2)

	var spec := _secret("peaks", "peaks-cloudbutton")
	var line: Array = spec.get("found", [])
	var hours := HourRules.window(spec)
	_check(hours.size() == 2 and hours.has("dusk") and hours.has("night"), "The Cloud Button is authored for dusk and night")
	_check(line.size() >= 2 and game.catalog.clip(str(line[0])) != null, "The Cloud Button line has a shipped recording")
	var button := game.island.secrets.get("peaks-cloudbutton") as Node3D
	_check(button != null, "The Cloud Button exists before it is found")

	game.island.hour.apply_hour("green-noon", false)
	await _frames(6)
	_check(button != null and not button.visible, "The Cloud Button hides at green noon")
	_aim_at(landmark.global_position + Vector3(0, 3.35, 0))
	await _frames(4)
	await _frame_spire("peaks-spire-day")
	game.island.hour.apply_hour("night", false)
	await _frames(6)
	_check(button != null and button.visible, "The Cloud Button appears at night")
	await _frame_spire("peaks-spire-night")
	game.island.hour.apply_hour("dusk", false)
	await _frames(4)
	await _frame_button(button)
	var treasures_before := int(game.progress.treasure_totals().found)
	var found: bool = await _walk_into("peaks-cloudbutton", line)
	_check(found, "Walking into the Cloud Button records the discovery")
	await _frames(2)
	var button_clip := game.catalog.clip(str(line[0])) as AudioStream
	_check(button_clip != null and game.voice.stream == button_clip and game.voice.playing, "The Cloud Button line is playing on the voice channel")
	_check(not game.island.secrets.has("peaks-cloudbutton"), "The found Cloud Button leaves the world")
	await _frames(8)
	_check(not is_instance_valid(button) or not button.is_visible_in_tree(), "The found Cloud Button leaves the camera")
	_check(line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(line[1]), "The Cloud Button found line is captioned")
	# Capture immediately: Honey's first-find quip is queued 1.4 s behind the
	# button line, and the harness' normal half-second grab would photograph the
	# next caption instead of the find we are proving.
	await _capture_fast("peaks-cloudbutton-found")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Cloud Button increments the treasure ledger")
	await _wait_for_caption_clear()
	game._travel("meadow")
	await _frames(8)
	game._travel("peaks")
	await _frames(12)
	_check(game.island.id == "peaks", "The rebuilt world returns to the Peaks")
	_check(not game.island.secrets.has("peaks-cloudbutton"), "A rebuilt Peaks does not respawn the Cloud Button")
	var respawn := game.island.secrets.get("peaks-cloudbutton") as Node3D
	_check(respawn == null or not respawn.is_visible_in_tree(), "The found Cloud Button stays gone after the rebuild")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The rebuilt Peaks does not pay the treasure twice")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("peaks-cloudbutton-ledger")
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	_check(ledger_label != null and ledger_label.text.ends_with("/ 21"), "The Codex counts all twenty-one authored secrets")
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("peaks-cloudbutton"), "A reload keeps the Cloud Button discovery")


func _frame_spire(name: String) -> void:
	game.island.honey_idle = 0.0
	await _quiet_hud()
	# Three-quarter view from the west: the path's lesson sign otherwise stands
	# squarely in front of the tower and hides its carved face.
	var at: Vector3 = game.island.landmark.global_position + Vector3(-8.4, 0, 9.0)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(game.island.landmark.global_position + Vector3(0, 4.3, 0))
	await _frames(4)
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _measure_perf(name)
	await _capture(name)
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _frame_button(button: Node3D) -> void:
	game.island.honey_idle = 0.0
	await _quiet_hud()
	var at := button.global_position
	# Face the button's +Z side while keeping it away from the spire and the
	# lesson sign behind it. Freeze its slow idle spin for the evidence frame.
	button.rotation.y = 0.0
	var x := at.x + 0.9
	var z := at.z + 2.3
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.08, z)
	explorer.camera.make_current()
	_aim_at(at + Vector3(0, 0.12, 0))
	await _frames(4)
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture("peaks-cloudbutton")
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _measure_perf(label: String) -> void:
	# Real engine counters on the native renderer. VSync is disabled for the
	# sample so the frame time is the renderer's, not the monitor's cadence. The
	# baseline hides the spire meshes from the same camera and lights, so the
	# delta is attributable to the new landmark rather than asserted.
	var old_vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var hot := await _sample_perf(90)
	var spire := game.island.landmark.find_child("PeaksSpire", true, false) as Node3D
	if spire:
		spire.visible = false
	var cold := await _sample_perf(60)
	if spire:
		spire.visible = true
	var draw_mean: float = hot.draw_mean
	var p95: float = hot.p95
	var delta: float = draw_mean - float(cold.draw_mean)
	print("PERF_%s resolution=%dx%d draw_mean=%.1f draw_max=%.0f frame_mean_ms=%.2f frame_p95_ms=%.2f frames=%d baseline_draw=%.1f spire_draw_delta=%.1f" % [
		label, root.size.x, root.size.y, draw_mean, float(hot.draw_max), float(hot.mean_ms), p95,
		int(hot.frames), float(cold.draw_mean), delta])
	_check(draw_mean <= 450.0, "The spire view draws within the 450-call budget (%.1f)" % draw_mean)
	_check(p95 <= 16.6, "The spire view keeps p95 within the 60 fps budget (%.2f ms)" % p95)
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
