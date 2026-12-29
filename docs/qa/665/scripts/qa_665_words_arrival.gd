extends "res://tools/qa/qa_base.gd"

# Piece 665: Words arrival stills with the forced 4000 ms arrival stall (662):
# the hint held on the caption card, and the guide on the card after the tail.
# State: fresh save, real game; the three opening sunbeams and the opening
# lantern ask are set on the save so `_travel("words")` runs the opening arc's
# Words arrival. Run with STARLIGHT_QA_ARRIVAL_STALL_MS=4000 and
# STARLIGHT_QA_STORY_TRACE=1 under --main-pack <StarlightHollow.exe>.
#
#   <engine> --main-pack <StarlightHollow.exe> --windowed --rendering-driver d3d12 \
#     --resolution 1200x690 --position 0,0 --audio-driver Dummy \
#     --qa-no-focus-pause --script <this file> -- <out-dir>

const HINT_PART := "The Words glade is full of songs"
const GUIDE_PART := "Find the three missing pages"


func _grab(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Still failed: " + png)
	print("ARRIVAL665_STILL shot=%s bytes=%d" % [name, FileAccess.get_file_as_bytes(png).size() if FileAccess.file_exists(png) else -1])


func _state() -> String:
	var cap := str(game.hud.caption.text) if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption) else ""
	return "caption='%s' card=%s ct=%.2f voice_playing=%s voice_clip=%s queue=%d hold=%s" % [
		cap, str(game.hud.caption_card.visible) if is_instance_valid(game.hud) else "?",
		game.hud.caption_time if is_instance_valid(game.hud) else -1.0,
		str(game.voice.playing), game._voice_stream_id(), game.line_queue.size(), str(game.caption_hold_pending)]


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	await _seconds(3.0)
	await _wait_quiet(18.0)
	var save = game.progress
	save.story["opening-lantern-ask"] = true
	save.story["first-guide-intro"] = true
	save.story["story-open-told"] = true
	for beam in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		save.discoveries[beam] = true
	save.write()
	game._cancel_narration("probe665")
	await _seconds(0.4)
	await _wait_quiet(10.0)
	print("ARRIVAL665 before zone=%s opening_ready=%s arc=%s" % [str(game.island.id), str(save.opening_ready()), str(game._opening_arc())])
	# The real travel to Words, with the 662 stall hook in `_build_island`.
	game._travel("words")
	await _frames(1)
	var at_hold := _state()
	print("ARRIVAL665 at_hold %s" % at_hold)
	var cap0 := str(game.hud.caption.text)
	_check(cap0.contains(HINT_PART), "the Words hint caption is on the card at the hold (caption='%s')" % cap0)
	_check(game.caption_hold_pending, "the caption hold is armed after the stalled arrival")
	_check(game.line_queue.size() >= 1, "the guide line waits in line_queue behind the held hint (queue=%d)" % game.line_queue.size())
	_check(not game.voice.playing, "the arrival clip has ended on the stalled frame (voice_playing=false)")
	await _grab("words-hint-held")
	# Wait for the hold release at the caption's tail: the guide plays once.
	var guide_t := -1.0
	var guide_samples: Array[String] = []
	var t0 := Time.get_ticks_msec()
	var deadline := t0 + 9000
	var prev_clip := ""
	while Time.get_ticks_msec() < deadline:
		var clip: String = game._voice_stream_id()
		if clip != prev_clip:
			prev_clip = clip
			guide_samples.append("%.2f:%s" % [float(Time.get_ticks_msec() - t0) / 1000.0, clip])
		if game.voice.playing and clip.contains("chapter93-story-guide") and guide_t < 0.0:
			guide_t = float(Time.get_ticks_msec() - t0) / 1000.0
			break
		await physics_frame
	await _frames(3)
	var at_guide := _state()
	print("ARRIVAL665 at_guide t=%.2f %s clips=%s" % [guide_t, at_guide, str(guide_samples)])
	var cap1 := str(game.hud.caption.text)
	_check(guide_t >= 0.0, "the guide starts after the hint (t=%.2f)" % guide_t)
	_check(cap1.contains(GUIDE_PART), "the guide caption is on the card at the tail (caption='%s')" % cap1)
	_check(game.voice.playing and game._voice_stream_id().contains("chapter93-story-guide"), "the guide clip is playing (clip=%s)" % game._voice_stream_id())
	_check(not game.caption_hold_pending and game.line_queue.is_empty(), "the hold released and the queue is empty (hold=%s queue=%d)" % [str(game.caption_hold_pending), game.line_queue.size()])
	await _grab("words-guide")
	# Let the guide finish; no second guide and no return to the hint.
	await _wait_quiet(8.0)
	await _seconds(0.4)
	var after := _state()
	print("ARRIVAL665 after %s" % after)
	var cap2 := str(game.hud.caption.text)
	_check(not cap2.contains(HINT_PART), "the hint does not come back after the guide (caption='%s')" % cap2)
	_check(not game.voice.playing and game.line_queue.is_empty(), "quiet after the guide (voice_playing=%s queue=%d)" % [str(game.voice.playing), game.line_queue.size()])
	var guide_count := 0
	for s in guide_samples:
		if s.contains("chapter93-story-guide"):
			guide_count += 1
	_check(guide_count == 1, "the guide played once (starts=%d samples=%s)" % [guide_count, str(guide_samples)])
	var missing: Array[String] = []
	for n in ["words-hint-held.png", "words-guide.png"]:
		if not FileAccess.file_exists(out_dir.path_join(n)):
			missing.append(n)
	print("ARRIVAL665 out=%s missing=%s" % [out_dir, str(missing)])
	_check(missing.is_empty(), "both stills were written (missing=%s)" % str(missing))
	_complete()
