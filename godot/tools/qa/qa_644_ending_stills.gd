# Piece 644 stills of the story ending, for the exported EXE (mode=main-pack):
# the lit Star Tree on the ending night, Moss's line on the caption, the closing
# card and the restored title. Same path as qa_643_ending (real Meadow lantern,
# five per-zone flags, real Hollow lantern), windowed D3D12 1200x690.
#
# 645: the card is checked with real on-screen rects, not node text: the panel,
# every Label and the Button must lie fully inside the viewport rect, and the
# probe fails when any of them is partly or wholly outside. Runs at 1200x690
# (EXE) and 1280x720 (editor build or EXE).
#
# The grabs here read the viewport directly: qa_base._capture() calls
# _ensure_playing() (dismisses the restored title) and waits 0.5 s (pushes the
# star shot past Moss's line), so the card and title stills need their own grab.
#
#   <engine> --main-pack <StarlightHollow.exe> --windowed --resolution 1200x690 \
#     --script qa_644_ending_stills.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const MOSS_LINE := "I came. You kept a light on for me."


func _scenario() -> void:
	await _wait_control()
	var hud = game.hud
	var save = game.progress
	await _wait_quiet(24.0)
	var meadow_lantern = game.island.zone_lantern
	_check(is_instance_valid(meadow_lantern) and not meadow_lantern.is_lantern_lit(), "the real Meadow lantern starts dark")
	print("END644_STILL window=%s renderer=%s data_root=%s" % [str(DisplayServer.window_get_size()), str(RenderingServer.get_current_rendering_method()), base])
	meadow_lantern._pay()
	await _frames(4)
	game._cancel_narration("probe")
	for zone_id in ["grove", "falls", "peaks", "words", "cove"]:
		save.story["lantern-" + zone_id] = true
	save.write()
	game._travel("hollow")
	await _frames(6)
	await _wait_quiet(18.0)
	await _seconds(1.0)
	var hollow_lantern = game.island.zone_lantern
	_check(is_instance_valid(hollow_lantern) and not hollow_lantern.is_lantern_lit(), "the real Hollow lantern is dark")
	hollow_lantern._pay()
	var star_shot := false
	var moss_shot := false
	var card_shot := false
	var title_shot := false
	var deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < deadline:
		if not star_shot and game.story_star_lit and is_instance_valid(game.island) and game.island.id == "meadow":
			star_shot = true
			await _seconds(0.15)
			await _grab("644-ending-star")
		if not moss_shot and game.hud.caption.text == MOSS_LINE:
			moss_shot = true
			await _seconds(0.25)
			await _grab("644-ending-moss")
		if not card_shot and game.hud.ending_card_open():
			card_shot = true
			await _seconds(2.2)
			var card: PanelContainer = game.hud.ending_card
			var vp: Rect2 = root.get_visible_rect()
			print("END645_CARD viewport=%s window=%s panel=%s" % [str(vp), str(DisplayServer.window_get_size()), str(card.get_global_rect())])
			var all_inside: bool = _check_rect(card, vp, "card panel")
			var labels := 0
			var buttons := 0
			for n in card.find_children("*", "Control", true, false):
				var c := n as Control
				print("END644_STILL card child %s rect=%s visible=%s mod=%s" % [c.get_class(), str(c.get_global_rect()), str(c.is_visible_in_tree()), str(c.modulate)])
				if c is Label:
					labels += 1
					all_inside = _check_rect(c, vp, "card label '%s'" % (c as Label).text) and all_inside
				elif c is Button:
					buttons += 1
					all_inside = _check_rect(c, vp, "card button '%s'" % (c as Button).text) and all_inside
			_check(labels == 3 and buttons == 1, "the card has 3 labels and 1 button (labels=%d buttons=%d)" % [labels, buttons])
			_check(all_inside, "the closing card panel, every label and the button lie fully inside the viewport %s" % str(vp))
			await _grab("644-ending-card")
		if card_shot and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_shot = true
			await _seconds(0.8)
			await _grab("644-ending-title")
			break
		await physics_frame
	_check(star_shot and moss_shot and card_shot and title_shot, "all four ending stills were taken (star=%s moss=%s card=%s title=%s)" % [str(star_shot), str(moss_shot), str(card_shot), str(title_shot)])
	_check(game.story_ending_plays == 1 and save.story_ending_done(), "the ending played once and the save records it (plays=%d)" % game.story_ending_plays)
	_complete()


## 645: a control is on screen only when it is visible and its whole rect lies
## inside the viewport. Prints the rect and fails the probe when it does not.
func _check_rect(c: Control, vp: Rect2, what: String) -> bool:
	var r: Rect2 = c.get_global_rect()
	var ok: bool = c.is_visible_in_tree() and r.position.x >= vp.position.x and r.position.y >= vp.position.y and r.end.x <= vp.end.x and r.end.y <= vp.end.y
	print("END645_CARD %s rect=%s visible=%s inside=%s viewport=%s" % [what, str(r), str(c.is_visible_in_tree()), str(ok), str(vp)])
	_check(ok, "on screen fully inside the viewport: %s rect=%s" % [what, str(r)])
	return ok


func _grab(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Still failed: " + png)
		errors += 1
	print("END644_STILL shot=%s bytes=%d window=%s" % [name, FileAccess.get_file_as_bytes(png).size() if FileAccess.file_exists(png) else -1, str(DisplayServer.window_get_size())])


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame
