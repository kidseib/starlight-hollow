extends "res://tools/qa/qa_base.gd"

## Accessibility stills for the 11.17 pass. Run windowed:
##   STARLIGHT_QA_GRABBER=0 Godot --path godot --resolution 1280x720 \
##     --script res://tools/qa/qa_accessibility_capture.gd -- <out-dir>

const LONG := "The Wishing Lights are waking one by one, and every little lantern has a story to tell before the moon comes home."


func _scenario() -> void:
	await _frames(8)
	# A fresh profile starts the cold-open cinematic a few frames after Play. If
	# the harness captures before it ends, every still is the dark veil.
	var waited := 0
	while waited < 180 and (not is_instance_valid(game.cinematic) or not game.cinematic.playing):
		await process_frame
		waited += 1
	print("CAPTURE_STATE after_play cinematic=", is_instance_valid(game.cinematic) and game.cinematic.playing, " waited_frames=", waited, " active=", explorer.active, " paused=", paused)
	await _skip_cinematic()
	for i in 600:
		await process_frame
		if explorer.active and game.get_node_or_null("Screen/HUD/FirstViewWarmupVeil") == null:
			break
	print("CAPTURE_STATE ready active=", explorer.active, " veil=", game.get_node_or_null("Screen/HUD/FirstViewWarmupVeil") != null, " paused=", paused)
	_ensure_playing()
	await _frames(30)
	var hud = game.hud
	hud.set_caption_size(3)
	hud.say(LONG, 9.0)
	await _frames(4)
	await _capture("01-caption-largest-meadow")
	_check(hud.caption.get_theme_font_size("font_size") >= 33, "The still used the largest caption size")

	hud.caption_time = 0.0
	# Keep the real frame static while the prompt badge is photographed; the
	# meadow otherwise rewrites the prompt from the nearest target each tick.
	game.set_process(false)
	hud.set_prompt("✦  Hold E to help")
	hud.queue_redraw()
	await _frames(4)
	_check(not hud.prompt_text.is_empty(), "The prompt badge has text in the still")
	await _capture("02-prompt-badge-bright-meadow")
	game.set_process(true)

	hud.set_prompt("")
	hud._show_keys()
	await _frames(4)
	await _capture("03-key-remap-panel")
	_check(hud.key_window.visible, "The key remap panel is visible in the still")
	_check(hud.key_window.size.y <= hud.size.y - 40.0, "The key remap panel fits vertically")
	hud._close_keys()

	_unlock_all()
	game.progress.wishes = 1
	game.island.unlock_hollow()
	await _frames(8)
	_cross_arch("hollow")
	await _frames(32)
	_check(game.island.id == "hollow", "Travelled to Hollow for the camera still")
	var at: Vector3 = game.island.landmark.position if is_instance_valid(game.island.landmark) else Vector3.ZERO
	explorer.position = at + Vector3(3.4, 0.2, 2.6)
	explorer.look_at(Vector3(at.x, explorer.global_position.y + 0.9, at.z), Vector3.UP)
	await _frames(12)
	hud.caption_time = 0.0
	hud.set_prompt("")
	game.set_process(false)
	await _frames(3)
	await _capture("04-camera-hollow-observatory")
	game.set_process(true)
