extends "res://tools/qa/qa_base.gd"

## Piece 321: same captions and same timings through the typed speech policy.
##
## One zone, the Meadow (the booted island), and four of its lines that exercise
## the three policies:
##   CUT   - `catalog.lines.arches`, two slots
##   WAIT  - `SpeechPolicy.waiting(catalog.lines.explore)` while the first speaks
##   FORCE - `SpeechPolicy.forced(catalog.lines.copy)` while the queued line speaks
##   CUT   - `catalog.lines.praise` while the forced line speaks
##
## Each step prints the policy, the clip, the caption text, the caption hold
## (`hud.caption_time`), the clip length, whether the card shows, whether the
## voice plays and the queue length. Run it before and after the 321 change and
## diff the two logs: the same captions and the same timings must appear.
##
## Run it normally, and with `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` and
## `STARLIGHT_QA_NO_VOICE=1`, before and after.

var t0 := 0
const NAMES := ["CUT", "WAIT", "FORCE"]


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	game.hud.captions_enabled = true
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	game._cancel_narration("qa321_speech")
	game.hud.caption.text = ""
	game.hud.caption_time = 0.0
	game.hud.caption_card.hide()
	for i in 400:
		if not game.hud.caption_card.visible:
			break
		await _frames(1)
	await _frames(4)
	if OS.get_environment("STARLIGHT_QA_POLICY_EDGE") == "1":
		_edge_probe()
		return
	var no_voice := OS.get_environment("STARLIGHT_QA_NO_VOICE") == "1"
	var text_only := OS.get_environment("STARLIGHT_QA_CAPTION_TEXT_ONLY") == "1"
	var cut_line: Array = game.catalog.lines.arches
	var wait_line: Array = SpeechPolicy.waiting(game.catalog.lines.explore)
	var force_line: Array = SpeechPolicy.forced(game.catalog.lines.copy)
	var last_line: Array = game.catalog.lines.praise
	print("SPEECH321 env no_voice=%s text_only=%s zone=%s" % [str(no_voice), str(text_only), game.island.id])
	game._cancel_narration("qa321_speech")
	game.hud.caption.text = ""
	game.hud.caption_time = 0.0
	game.hud.caption_card.hide()
	await _frames(3)
	t0 = Time.get_ticks_msec()
	_record_step("1", cut_line)
	await _frames(6)
	_state("1", cut_line)
	if no_voice:
		# With NO_VOICE the voice never plays, so a WAIT line does not queue:
		# it speaks at once. The caption, its hold and the clip length must be
		# the same before and after.
		_record_step("2", wait_line)
		await _frames(6)
		_state("2", wait_line)
		_record_step("3", force_line)
		await _frames(6)
		_state("3", force_line)
		_record_step("4", last_line)
		await _frames(6)
		_state("4", last_line)
		return
	# WAIT while the first line speaks: it queues and the first caption stays.
	_record_step("2", wait_line)
	await _frames(6)
	_queued_state("2", wait_line, cut_line)
	# Let the first line finish; the queued line takes the channel in its turn.
	for i in 1200:
		if not game.voice.playing:
			break
		await physics_frame
	for i in 180:
		if game.voice.playing:
			break
		await physics_frame
	await _frames(8)
	_state("3", wait_line)
	# FORCE while the queued line speaks: it cuts in.
	_record_step("4", force_line)
	await _frames(6)
	_state("4", force_line)
	# CUT while the forced line speaks: it cuts in too.
	_record_step("5", last_line)
	await _frames(6)
	_state("5", last_line)


func _record_step(step: String, line: Array) -> void:
	var policy: int = SpeechPolicy.of(line)
	game._record(line)
	print("SPEECH321_RECORD step=%s policy=%s clip=%s slots=%d at_ms=%d" % [
		step, NAMES[policy], str(line[0]), line.size(), Time.get_ticks_msec() - t0,
	])


func _state(step: String, line: Array) -> void:
	var policy: int = SpeechPolicy.of(line)
	var clip_id := str(line[0])
	var full_caption := str(line[1])
	var text_only := OS.get_environment("STARLIGHT_QA_CAPTION_TEXT_ONLY") == "1"
	var want_caption := full_caption.left(8) if text_only else full_caption
	var stream: AudioStream = game.catalog.clip(clip_id)
	var length := stream.get_length() if stream != null else -1.0
	var want_hold := maxf(2.0, length + 0.35)
	print("SPEECH321_STATE step=%s policy=%s clip=%s caption='%s' caption_time=%.3f want_hold=%.3f clip_len=%.3f card=%s voice_playing=%s queue=%d at_ms=%d" % [
		step, NAMES[policy], clip_id, str(game.hud.caption.text), float(game.hud.caption_time),
		want_hold, length, str(game.hud.caption_card.visible), str(game.voice.playing),
		game.line_queue.size(), Time.get_ticks_msec() - t0,
	])
	_check(str(game.hud.caption.text) == want_caption, "Step %s shows the caption text it should" % step)
	_check(float(game.hud.caption_time) > 0.0 and float(game.hud.caption_time) <= want_hold + 0.02 and float(game.hud.caption_time) > want_hold - 0.45, "Step %s holds the caption for %.2f s (%.2f left when read)" % [step, want_hold, float(game.hud.caption_time)])
	_check(game.hud.caption_card.visible, "Step %s draws the caption card" % step)


func _queued_state(step: String, queued_line: Array, speaking_line: Array) -> void:
	var policy: int = SpeechPolicy.of(queued_line)
	var stream: AudioStream = game.catalog.clip(str(speaking_line[0]))
	var length := stream.get_length() if stream != null else -1.0
	var want_hold := maxf(2.0, length + 0.35)
	print("SPEECH321_QUEUE step=%s policy=%s clip=%s queue=%d caption='%s' caption_time=%.3f playing_clip=%s at_ms=%d" % [
		step, NAMES[policy], str(queued_line[0]), game.line_queue.size(),
		str(game.hud.caption.text), float(game.hud.caption_time),
		game.voice.stream.resource_path.get_file() if game.voice.stream != null else "",
		Time.get_ticks_msec() - t0,
	])
	var text_only := OS.get_environment("STARLIGHT_QA_CAPTION_TEXT_ONLY") == "1"
	var want_speaking := str(speaking_line[1]).left(8) if text_only else str(speaking_line[1])
	_check(game.line_queue.size() == 1, "Step %s queues the waiting line (%d on the queue)" % [step, game.line_queue.size()])
	_check(str(game.hud.caption.text) == want_speaking, "Step %s keeps the first caption on screen" % step)
	_check(absf(float(game.hud.caption_time) - want_hold) < 0.45 and float(game.hud.caption_time) > 0.0, "Step %s keeps the first caption's hold (%.2f left, want %.2f)" % [step, float(game.hud.caption_time), want_hold])
	_check(game.voice.playing, "Step %s lets the first line keep the voice" % step)


## The typed policy itself: one named case per policy, a wrong value reported
## as a load error and still run as CUT.
func _edge_probe() -> void:
	var plain := SpeechPolicy.parse(["clip", "Caption"])
	_check(plain != null and plain.policy == SpeechPolicy.Mode.CUT and plain.clip == "clip" and plain.caption == "Caption", "A plain line parses to CUT with its clip and caption")
	_check(SpeechPolicy.parse(["only"]) == null, "A one-slot array parses to null (the old early return)")
	_check(SpeechPolicy.parse(SpeechPolicy.waiting(["clip", "Caption"])).policy == SpeechPolicy.Mode.WAIT, "A WAIT line parses to the named case WAIT")
	_check(SpeechPolicy.parse(SpeechPolicy.forced(["clip", "Caption"])).policy == SpeechPolicy.Mode.FORCE, "A FORCE line parses to the named case FORCE")
	_check(SpeechPolicy.parse(["clip", "Caption", false]).policy == SpeechPolicy.Mode.CUT, "A false third slot parses to CUT as before")
	_check(SpeechPolicy.parse(["clip", "Caption", true, "must"]).policy == SpeechPolicy.Mode.WAIT, "A fourth slot is ignored as before")
	var before := SpeechPolicy.unknown_count
	var bad := SpeechPolicy.parse(["clip", "Caption", "wait"])
	var logged := SpeechPolicy.unknown_count - before
	print("SPEECH321_EDGE bad_policy=%s logged=%d clip=%s caption=%s" % [NAMES[bad.policy], logged, bad.clip, bad.caption])
	_check(bad.policy == SpeechPolicy.Mode.CUT and logged == 1, "A wrong policy is reported once as a load error and still runs as CUT (logged %d)" % logged)
