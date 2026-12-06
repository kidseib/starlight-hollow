# Native evidence for Alpha 11.3's fifth Faces and Places slice: the authored
# Storysong Glade puppet stage and its dusk/night Curtain Call. The stage
# wonder uses the ordinary interaction ray from the arrival path; the mask is
# collected by walking the ordinary proximity path, then checked through the
# Codex, a real rebuild and a save reload.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	game._travel("words")
	await _frames(12)
	_check(game.island.id == "words", "The capture travels to Storysong Glade")
	var landmark: Node3D = game.island.landmark
	var stage := landmark.find_child("StorysongStage", true, false) as Node3D
	var stage_meshes := stage.find_children("*", "MeshInstance3D", true, false).size() if stage else 0
	var pennant := landmark.find_child("StagePennant", true, false) as Node3D
	_check(stage != null and pennant != null, "The Words landmark is the authored stage with its wind pennant")
	_check(stage_meshes == 11, "The authored stage is merged to 11 meshes (got %d)" % stage_meshes)
	var owned := true
	for body_name in ["StagePlinth", "StagePostL", "StagePostR", "StageBackdrop"]:
		var body := landmark.get_node_or_null(body_name) as StaticBody3D
		owned = owned and body != null and body.get_parent() == landmark
	_check(owned, "Every stage collision body belongs to the landmark")
	_check(landmark.has_node("StorysongStage") and game.island.landmark_target is ZapTarget, "The stage keeps its ray target")

	var wonder: Array = game.island.wonder_line
	_check(wonder.size() >= 2 and game.catalog.clip(str(wonder[0])) != null, "The stage wonder has a shipped recording")
	await _wait_for_caption_clear()
	# Walk the ordinary arrival path to the stage; no state is set for the
	# wonder, and the ray is the same E-key path a child uses.
	var walked := await _walk_to(Vector3(0, 0, 20.6), 1.2, 14.0)
	_check(walked, "The player walks the Storysong path to the stage")
	explorer.camera.make_current()
	_aim_at(game.island.landmark_target.global_position)
	await _frames(3)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == game.island.landmark_target, "The stage target is visible from the arrival path")
	await _zap_at(game.island.landmark_target.global_position)
	var wonder_clip := game.catalog.clip(str(wonder[0])) as AudioStream
	_check(wonder_clip != null and game.voice.stream == wonder_clip and game.voice.playing, "The stage wonder plays on the voice channel")
	_check(game.hud.caption_card.visible and game.hud.caption.text == str(wonder[1]), "The stage wonder is captioned")
	await _wait_for_caption_clear()
	game.island.hour.apply_hour("dusk", false)
	await _frames(5)
	explorer.camera.make_current()
	_aim_at(landmark.global_position + Vector3(0, 2.7, 0))
	await _frames(3)
	await _capture("storysong-stage-dusk")

	var spec := _secret("words", "words-mask")
	var line: Array = spec.get("found", [])
	var hours := HourRules.window(spec)
	_check(hours.size() == 2 and hours.has("dusk") and hours.has("night"), "The Curtain Call is authored for dusk and night")
	_check(line.size() >= 2 and game.catalog.clip(str(line[0])) != null, "The Curtain Call line has a shipped recording")
	var mask := game.island.secrets.get("words-mask") as Node3D
	_check(mask != null, "The Curtain Call exists before it is found")
	game.island.hour.apply_hour("green-noon", false)
	await _frames(6)
	_check(mask != null and not mask.visible, "The Curtain Call hides outside dusk and night")
	game.island.hour.apply_hour("dusk", false)
	await _frames(6)
	_check(mask != null and mask.visible, "The Curtain Call appears at dusk")

	var approach := Vector3(mask.global_position.x, 0.0, mask.global_position.z + 2.8)
	var reached := await _walk_to(approach, 0.8, 10.0)
	_check(reached, "The player walks from the stage to the Curtain Call")
	explorer.camera.make_current()
	_aim_at(mask.global_position + Vector3(0, 0.15, 0))
	await _frames(3)
	await _capture("storysong-curtain-call")

	var treasures_before := int(game.progress.treasure_totals().found)
	var found: bool = await _walk_into("words-mask", line)
	_check(found, "Walking into the Curtain Call records the discovery")
	var mask_clip := game.catalog.clip(str(line[0])) as AudioStream
	var line_visible := await _wait_for_exact_line(mask_clip, str(line[1]))
	_check(line_visible, "The Curtain Call exact line plays and is captioned")
	_check(not game.island.secrets.has("words-mask"), "The found Curtain Call leaves the world")
	await _capture_fast("storysong-curtain-call-found")
	await _frames(8)
	_check(not is_instance_valid(mask) or not mask.is_visible_in_tree(), "The found Curtain Call leaves the camera")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Curtain Call increments the treasure ledger")
	await _wait_for_caption_clear()

	# A second still at night proves the authored stage stays legible after the
	# beat; the collection above happened before this staging.
	game.island.hour.apply_hour("night", false)
	await _frames(6)
	await _frame_stage("storysong-stage-night")
	game.island.hour.apply_hour("dusk", false)
	await _frames(3)

	game._travel("meadow")
	await _frames(8)
	game._travel("words")
	await _frames(12)
	_check(game.island.id == "words", "The rebuilt world returns to Storysong Glade")
	_check(not game.island.secrets.has("words-mask"), "A rebuilt Storysong does not respawn the Curtain Call")
	var respawn := game.island.secrets.get("words-mask") as Node3D
	_check(respawn == null or not respawn.is_visible_in_tree(), "The found Curtain Call stays gone after the rebuild")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The rebuilt Storysong does not pay the treasure twice")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("storysong-curtain-call-ledger")
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	_check(ledger_label != null and ledger_label.text.ends_with("/ 23"), "The Codex counts all twenty-three authored secrets")
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("words-mask"), "A reload keeps the Curtain Call discovery")


func _frame_stage(name: String) -> void:
	game.island.honey_idle = 0.0
	await _quiet_hud()
	var at: Vector3 = game.island.landmark.global_position + Vector3(-7.2, 0, 8.0)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(game.island.landmark.global_position + Vector3(0, 2.5, 0))
	await _frames(4)
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture(name)
	game.hud.visible = hud_was
	game.hud.queue_redraw()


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
