extends SceneTree

## Piece 404: story line protection outside the opening arc and the Leafwhisk
## case (headless, fresh save).
##
## Proves three things that 402 left open:
##   1. Once the opening arc is over (`star-lantern-lit`, not
##      `_opening_speech_protected()`), a non-story line (market quote here)
##      never cuts a playing story line. It is dropped with the same
##      `non_story_cuts_story` rule the armed arc uses, and the story line
##      plays whole.
##   2. A non-story line never clears a parked story line: while a story line
##      plays, a later story line parks (`queued_recording`), then a non-story
##      line arrives. The non-story line is dropped, the parked story line
##      stays in the slot, and plays whole right after the story line ends.
##   3. A story line that calls `_record` while the non-story Leafwhisk hint
##      clip (`call-site-648cb2db`) plays waits behind it: Leafwhisk plays
##      whole, the story line parks, then starts after Leafwhisk and plays
##      whole. Checked in the armed opening arc (rescue hint path) and outside
##      it (the Q tool-switch path calls `_record(catalog.lines.whisk)`).
##
## Not in run_suite.sh. Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_404_story_protection.gd
## Prints SPEECH404 ev=start/end rows, MEASURE404 for each case, PASS/FAIL and
## a final "QA qa_404: N check(s), M failure(s)" line. Exit 0 only with 0
## failures. The game's own park/drop trace uses the SPEECH388 prefix.

const GAME := preload("res://world/meadow.tscn")
const TOL_MS := 180
const TRIGGER_AT_MS := 300
const GAP_MAX_MS := 700
const STORY := ["story-open-four", "Light it and the path opens. That is all."]
const WORDS_LINE := ["opening-lantern-words", "The Words glade is full of songs. The dark lantern is waiting past the animals."]
const WHISK_CLIP := "call-site-648cb2db"

var game
var rows: Array = []
var errors := 0
var checks := 0
var start_ms := 0
var last_cap := ""
var last_clip := ""
var voice_was_on := false
var open_row: Dictionary = {}
var open_row_start_ms := 0
var track_queue := false
var max_depth := 0
var max_line_queue := 0


class Speech404Watch:
	extends Node
	var probe

	func _process(_delta: float) -> void:
		if probe != null:
			probe.poll()


func _initialize() -> void:
	call_deferred("_run")


func _now() -> int:
	return Time.get_ticks_msec() - start_ms


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _clip_len_ms(clip: String) -> int:
	if clip.is_empty() or not is_instance_valid(game) or not is_instance_valid(game.catalog):
		return 0
	var stream: AudioStream = game.catalog.clip(clip)
	return int(round(stream.get_length() * 1000.0)) if stream != null else 0


func _pending_clip() -> String:
	if game.queued_recording is Array and not game.queued_recording.is_empty():
		return str(game.queued_recording[0])
	return ""


func _depth() -> int:
	return int(game.line_queue.size()) + (1 if not game.queued_recording.is_empty() else 0)


## The HUD keeps caption.text after its timer hides the card, so a row ends
## when the caption text changes, the voice stream changes, or the voice stops.
func poll() -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.hud):
		return
	var hud = game.hud
	var cap := str(hud.caption.text) if is_instance_valid(hud.caption) else ""
	var clip: String = str(game._voice_stream_id()) if game.has_method("_voice_stream_id") else ""
	var voice_on: bool = bool(game.voice != null and game.voice.playing)
	var now := _now()
	if track_queue:
		var depth := _depth()
		if depth > max_depth:
			max_depth = depth
		if int(game.line_queue.size()) > max_line_queue:
			max_line_queue = int(game.line_queue.size())
	if not open_row.is_empty():
		var row_clip := str(open_row.get("clip", ""))
		if cap != last_cap or not voice_on or clip != row_clip:
			open_row["shown_ms"] = now - open_row_start_ms
			open_row["end_ms"] = now
			print("SPEECH404 ev=end at_ms=%d shown_ms=%d clip_len_ms=%d clip=%s voice_on=%s" % [
				now, int(open_row.shown_ms), int(open_row.clip_len_ms), row_clip, str(voice_on),
			])
			open_row = {}
	if open_row.is_empty() and voice_on and cap != "" and not clip.is_empty():
		if cap != last_cap or not voice_was_on or clip != last_clip:
			open_row = {
				"clip": clip, "cap": cap, "start_ms": now, "end_ms": -1,
				"shown_ms": -1, "clip_len_ms": _clip_len_ms(clip),
			}
			open_row_start_ms = now
			rows.append(open_row)
			print("SPEECH404 ev=start at_ms=%d clip=%s clip_len_ms=%d text=%s" % [
				now, clip, int(open_row.clip_len_ms), cap,
			])
	last_cap = cap
	last_clip = clip
	voice_was_on = voice_on


func _quiet_now() -> bool:
	return not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty()


func _wait_silent(timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if _quiet_now():
			await _frames(3)
			if _quiet_now():
				return true
		await process_frame
	return false


func _reset() -> void:
	track_queue = false
	game._cancel_narration("probe404 reset")
	await _frames(3)


func _find_rows(from_index: int, clip: String) -> Array:
	var out: Array = []
	for i in range(from_index, rows.size()):
		if str(rows[i].get("clip", "")) == clip:
			out.append(rows[i])
	return out


func _first_row_after(from_index: int, clip: String, after_ms: int) -> Dictionary:
	for r: Dictionary in _find_rows(from_index, clip):
		if int(r.get("start_ms", 0)) >= after_ms:
			return r
	return {}


func _wait_any_row(from_index: int, clip: String, timeout_ms: int) -> Dictionary:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		for i in range(from_index, rows.size()):
			if str(rows[i].get("clip", "")) == clip:
				return rows[i]
		await process_frame
	return {}


func _wait_closed(row: Dictionary, timeout_ms: int) -> void:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline and int(row.get("shown_ms", -1)) < 0:
		await process_frame


func _check(ok: bool, label: String) -> void:
	checks += 1
	if ok:
		print("PASS: " + label)
	else:
		errors += 1
		print("FAIL: " + label)


func _begin_case() -> void:
	max_depth = 0
	max_line_queue = 0
	track_queue = true


## Start one line on a quiet channel from a fresh _record call and return its
## watcher row.
func _start_line(tag: String, line: Array) -> Dictionary:
	var quiet := await _wait_silent(20000)
	var before_rows := rows.size()
	if not quiet:
		print("SPEECH404 case=%s reset_before=timeout playing=%s clip=%s q=%d pend=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
			game.line_queue.size(), _pending_clip(),
		])
		await _reset()
		before_rows = rows.size()
	game._record(line.duplicate())
	var row := await _wait_any_row(before_rows, str(line[0]), 2000)
	if row.is_empty():
		print("SPEECH404 case=%s line_did_not_start playing=%s clip=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
		])
	return row


func _wait_trigger(row: Dictionary) -> void:
	while _now() < int(row.get("start_ms", 0)) + TRIGGER_AT_MS:
		await process_frame


## Run one "later line arrives while a clip plays" case: start the playing
## clip, call _record on the later line at +300 ms, capture the pending slot and
## depth after 8 frames, then wait for both rows and return the numbers.
func _wait_later_case(tag: String, start_line: Array, trigger_fn: Callable) -> Dictionary:
	var index := rows.size()
	_begin_case()
	var row := await _start_line(tag, start_line.duplicate())
	if row.is_empty():
		return {"missing": true}
	await _wait_trigger(row)
	var trigger_ms := _now()
	trigger_fn.call()
	await _frames(8)
	var pending := _pending_clip()
	var depth := _depth()
	var lq := int(game.line_queue.size())
	await _wait_closed(row, int(row.get("clip_len_ms", 0)) + 2500)
	await _frames(4)
	var shown := int(row.get("shown_ms", -1))
	var length := int(row.get("clip_len_ms", 0))
	return {
		"missing": false, "index": index, "row": row, "trigger_ms": trigger_ms,
		"pending": pending, "depth": depth, "lq": lq,
		"playing_shown": shown, "playing_len": length,
		"playing_whole": shown >= length - TOL_MS,
	}



func _run() -> void:
	start_ms = Time.get_ticks_msec()
	game = GAME.instantiate()
	game.save_base = "user://qa-404-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(6)
	var watch := Speech404Watch.new()
	watch.probe = self
	watch.name = "Speech404Watch"
	root.add_child(watch)

	# Enter through the real headless Play/Enter step. The fresh save is in the
	# armed opening arc: the Leafwhisk rescue hint calls _record(catalog.lines.whisk)
	# here, so the arc is where the first Leafwhisk case runs.
	game._enter()
	await _frames(4)
	game._protect_handoff(600.0)
	_check(game._opening_arc() and game._opening_speech_protected(),
		"The fresh save enters the armed opening arc through the Play/Enter step")
	await _reset()
	var quiet0 := await _wait_silent(20000)
	print("SPEECH404 setup quiet=%s at_ms=%d" % [str(quiet0), _now()])

	# ---------------------------------------------------------------- Case 0
	# In the armed opening arc: the Leafwhisk hint clip plays (rescue hint path),
	# and a story line calls _record at +300 ms. Leafwhisk must play whole, the
	# story line parks behind it, then plays whole right after it.
	var w0_clip := str(game.catalog.lines.whisk[0])
	var w0_tag := "arc_leafwhisk_story_waits"
	var w0 := await _wait_later_case(w0_tag, game.catalog.lines.whisk,
		func() -> void: game._record(WORDS_LINE.duplicate()))
	if bool(w0.get("missing", true)) or str(w0.get("row", {}).get("clip", "")) != w0_clip:
		_check(false, "%s: the Leafwhisk clip starts before the trigger" % w0_tag)
		await _reset()
	else:
		var w0_words_row := _first_row_after(int(w0.index), str(WORDS_LINE[0]), int(w0.trigger_ms))
		var w0_gap := -1
		var w0_words_shown := -1
		var w0_words_len := 0
		var w0_words_whole := false
		if not w0_words_row.is_empty():
			w0_words_len = int(w0_words_row.get("clip_len_ms", 0))
			await _wait_closed(w0_words_row, w0_words_len + 2500)
			w0_words_shown = int(w0_words_row.get("shown_ms", -1))
			w0_words_whole = w0_words_shown >= w0_words_len - TOL_MS
			w0_gap = int(w0_words_row.get("start_ms", 0)) - int(w0.row.get("end_ms", 0))
		var w0_after_full: bool = not w0_words_row.is_empty() \
			and int(w0_words_row.get("start_ms", 0)) >= int(w0.row.get("start_ms", 0)) + int(w0.playing_len) - TOL_MS
		print("MEASURE404 case=%s clip=%s clip_shown_ms=%d clip_len_ms=%d clip_whole=%s story=%s pending=%s depth=%d line_queue=%d story_started=%s story_gap_ms=%d story_shown_ms=%d story_len_ms=%d story_whole=%s max_depth=%d max_line_queue=%d" % [
			w0_tag, w0_clip, int(w0.playing_shown), int(w0.playing_len), str(w0.playing_whole),
			str(WORDS_LINE[0]), str(w0.pending), int(w0.depth), int(w0.lq),
			str(not w0_words_row.is_empty()), w0_gap, w0_words_shown, w0_words_len, str(w0_words_whole),
			max_depth, max_line_queue,
		])
		_check(bool(w0.playing_whole),
			"%s: in the arc the story line does not cut the Leafwhisk clip %s; it plays whole (%d/%d ms)" % [
				w0_tag, w0_clip, int(w0.playing_shown), int(w0.playing_len),
			])
		_check(str(w0.pending) == str(WORDS_LINE[0]) and int(w0.depth) == 1 and int(w0.lq) == 0,
			"%s: the story line parks behind the Leafwhisk clip in the one pending slot (pending=%s, depth=%d, line_queue=%d)" % [
				w0_tag, str(w0.pending), int(w0.depth), int(w0.lq),
			])
		_check(w0_after_full and w0_gap >= -20 and w0_gap <= GAP_MAX_MS and w0_words_whole,
			"%s: the story line %s starts after the Leafwhisk clip ends (gap %d ms) and plays whole (%d/%d ms)" % [
				w0_tag, str(WORDS_LINE[0]), w0_gap, w0_words_shown, w0_words_len,
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				w0_tag, max_depth, max_line_queue,
			])
		await _reset()

	# Now end the opening arc with the same save flag the game uses.
	game.progress.story["star-lantern-lit"] = true
	await _frames(3)
	_check(not game._opening_arc() and not game._opening_speech_protected(),
		"With star-lantern-lit saved the opening arc is over and not speech-protected for every case below")
	_check(game._is_story_clip("story-open-four") and game._is_story_clip("opening-lantern-words") \
		and not game._is_story_clip(str(game.catalog.lines.whisk[0])) \
		and str(game.catalog.lines.whisk[0]) == WHISK_CLIP \
		and not game._is_story_clip(str(game.catalog.hub.market.items[0].quote[0])) \
		and game._opening_arc() == false,
		"Story classification is unchanged: story-* and opening story lines are story; the Leafwhisk clip %s and the market line are non-story" % WHISK_CLIP)
	await _reset()
	await _wait_silent(20000)

	# ---------------------------------------------------------------- Case A
	# Outside the arc a non-story line (market quote through the market's own
	# narrated signal) arrives while story-open-four plays. It must be dropped,
	# not cut the story line and not park.
	var market_line: Array = game.catalog.hub.market.items[0].quote
	var market_clip := str(market_line[0])
	var a_tag := "outside_market_dropped"
	var a_index := rows.size()
	_begin_case()
	var a_story := await _start_line(a_tag, STORY)
	if a_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % a_tag)
		await _reset()
	else:
		await _wait_trigger(a_story)
		var a_trigger := _now()
		game.market.narrated.emit(market_line.duplicate())
		await _frames(8)
		var a_pending := _pending_clip()
		var a_depth := _depth()
		var a_lq := int(game.line_queue.size())
		await _wait_closed(a_story, int(a_story.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var a_shown := int(a_story.get("shown_ms", -1))
		var a_len := int(a_story.get("clip_len_ms", 0))
		var a_whole: bool = a_shown >= a_len - TOL_MS
		var a_market_row := _first_row_after(a_index, market_clip, a_trigger)
		print("MEASURE404 case=%s culprit=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s culprit_started=%s pending=%s depth_at_trigger=%d line_queue=%d max_depth=%d max_line_queue=%d" % [
			a_tag, market_clip, str(STORY[0]), a_shown, a_len, str(a_whole),
			str(not a_market_row.is_empty()), a_pending, a_depth, a_lq, max_depth, max_line_queue,
		])
		_check(a_whole and a_market_row.is_empty(),
			"%s: outside the arc the non-story line %s does not cut the story line %s; the story plays whole (%d/%d ms)" % [
				a_tag, market_clip, str(STORY[0]), a_shown, a_len,
			])
		_check(a_pending == "" and a_depth == 0 and a_lq == 0,
			"%s: the dropped non-story line is not parked or queued (pending=%s, depth=%d, line_queue=%d)" % [
				a_tag, a_pending, a_depth, a_lq,
			])
		await _reset()

	# ---------------------------------------------------------------- Case B
	# Outside the arc a story line parks behind the playing story line; then a
	# non-story line arrives. It must be dropped (not cut the story, not clear
	# the parked line). The parked story line then plays whole right after the
	# playing story line ends.
	var b_tag := "outside_parked_story_survives_non_story"
	var b_index := rows.size()
	_begin_case()
	var b_story := await _start_line(b_tag, STORY)
	if b_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % b_tag)
		await _reset()
	else:
		await _wait_trigger(b_story)
		var b_trigger := _now()
		game._record(WORDS_LINE.duplicate())
		await _frames(8)
		var b_pending1 := _pending_clip()
		var b_depth1 := _depth()
		var b_trigger2 := _now()
		game._record(market_line.duplicate())
		await _frames(8)
		var b_pending2 := _pending_clip()
		var b_depth2 := _depth()
		var b_lq := int(game.line_queue.size())
		await _wait_closed(b_story, int(b_story.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var b_shown := int(b_story.get("shown_ms", -1))
		var b_len := int(b_story.get("clip_len_ms", 0))
		var b_whole: bool = b_shown >= b_len - TOL_MS
		var b_market_row := _first_row_after(b_index, market_clip, b_trigger2)
		var b_words_row := _first_row_after(b_index, str(WORDS_LINE[0]), b_trigger)
		var b_words_gap := -1
		var b_words_shown := -1
		var b_words_len := 0
		var b_words_whole := false
		if not b_words_row.is_empty():
			b_words_len = int(b_words_row.get("clip_len_ms", 0))
			await _wait_closed(b_words_row, b_words_len + 2500)
			b_words_shown = int(b_words_row.get("shown_ms", -1))
			b_words_whole = b_words_shown >= b_words_len - TOL_MS
			b_words_gap = int(b_words_row.get("start_ms", 0)) - int(b_story.get("end_ms", 0))
		print("MEASURE404 case=%s culprit=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s parked_before=%s depth_before=%d parked_after=%s depth_after=%d culprit_started=%s parked_story=%s parked_started=%s parked_gap_ms=%d parked_shown_ms=%d parked_len_ms=%d parked_whole=%s max_depth=%d max_line_queue=%d" % [
			b_tag, market_clip, str(STORY[0]), b_shown, b_len, str(b_whole),
			b_pending1, b_depth1, b_pending2, b_depth2, str(not b_market_row.is_empty()),
			str(WORDS_LINE[0]), str(not b_words_row.is_empty()), b_words_gap,
			b_words_shown, b_words_len, str(b_words_whole), max_depth, max_line_queue,
		])
		_check(b_pending1 == str(WORDS_LINE[0]) and b_depth1 == 1,
			"%s: the later story line %s parks behind the playing story line (pending=%s, depth=%d)" % [
				b_tag, str(WORDS_LINE[0]), b_pending1, b_depth1,
			])
		_check(b_pending2 == str(WORDS_LINE[0]) and b_depth2 == 1 and b_lq == 0,
			"%s: the non-story line does not clear the parked story line (pending=%s, depth=%d, line_queue=%d)" % [
				b_tag, b_pending2, b_depth2, b_lq,
			])
		_check(b_whole,
			"%s: the playing story line %s plays whole (%d/%d ms), not cut by a later non-story line" % [
				b_tag, str(STORY[0]), b_shown, b_len,
			])
		_check(b_market_row.is_empty(),
			"%s: the non-story line %s does not start" % [b_tag, market_clip])
		_check(not b_words_row.is_empty() and b_words_gap >= -20 and b_words_gap <= GAP_MAX_MS and b_words_whole,
			"%s: the parked story line %s plays whole (%d/%d ms) %d ms after the story line ends" % [
				b_tag, str(WORDS_LINE[0]), b_words_shown, b_words_len, b_words_gap,
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				b_tag, max_depth, max_line_queue,
			])
		await _reset()

	# ---------------------------------------------------------------- Case C
	# Outside the arc: the Leafwhisk clip plays (the Q tool switch calls
	# _record(catalog.lines.whisk) here), and a story line calls _record at
	# +300 ms. Leafwhisk must play whole, the story line parks behind it, then
	# plays whole right after it.
	var c_tag := "outside_leafwhisk_story_waits"
	var c_index := rows.size()
	_begin_case()
	var c_whisk := await _start_line(c_tag, game.catalog.lines.whisk.duplicate())
	if c_whisk.is_empty():
		_check(false, "%s: the Leafwhisk line starts before the trigger" % c_tag)
		await _reset()
	else:
		await _wait_trigger(c_whisk)
		var c_trigger := _now()
		game._record(WORDS_LINE.duplicate())
		await _frames(8)
		var c_pending := _pending_clip()
		var c_depth := _depth()
		var c_lq := int(game.line_queue.size())
		await _wait_closed(c_whisk, int(c_whisk.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var c_shown := int(c_whisk.get("shown_ms", -1))
		var c_len := int(c_whisk.get("clip_len_ms", 0))
		var c_whole: bool = c_shown >= c_len - TOL_MS
		var c_words_row := _first_row_after(c_index, str(WORDS_LINE[0]), c_trigger)
		var c_words_gap := -1
		var c_words_shown := -1
		var c_words_len := 0
		var c_words_whole := false
		var c_after_full := false
		if not c_words_row.is_empty():
			c_words_len = int(c_words_row.get("clip_len_ms", 0))
			await _wait_closed(c_words_row, c_words_len + 2500)
			c_words_shown = int(c_words_row.get("shown_ms", -1))
			c_words_whole = c_words_shown >= c_words_len - TOL_MS
			c_words_gap = int(c_words_row.get("start_ms", 0)) - int(c_whisk.get("end_ms", 0))
			c_after_full = int(c_words_row.get("start_ms", 0)) >= int(c_whisk.get("start_ms", 0)) + c_len - TOL_MS
		print("MEASURE404 case=%s clip=%s clip_shown_ms=%d clip_len_ms=%d clip_whole=%s story=%s pending=%s depth=%d line_queue=%d story_started=%s story_gap_ms=%d story_shown_ms=%d story_len_ms=%d story_whole=%s max_depth=%d max_line_queue=%d" % [
			c_tag, WHISK_CLIP, c_shown, c_len, str(c_whole), str(WORDS_LINE[0]),
			c_pending, c_depth, c_lq, str(not c_words_row.is_empty()), c_words_gap,
			c_words_shown, c_words_len, str(c_words_whole), max_depth, max_line_queue,
		])
		_check(c_whole,
			"%s: outside the arc the story line does not cut the Leafwhisk clip %s; it plays whole (%d/%d ms)" % [
				c_tag, WHISK_CLIP, c_shown, c_len,
			])
		_check(c_pending == str(WORDS_LINE[0]) and c_depth == 1 and c_lq == 0,
			"%s: the story line parks behind the Leafwhisk clip in the one pending slot (pending=%s, depth=%d, line_queue=%d)" % [
				c_tag, c_pending, c_depth, c_lq,
			])
		_check(not c_words_row.is_empty() and c_after_full and c_words_gap >= -20 and c_words_gap <= GAP_MAX_MS and c_words_whole,
			"%s: the story line %s starts after the Leafwhisk clip ends (gap %d ms) and plays whole (%d/%d ms)" % [
				c_tag, str(WORDS_LINE[0]), c_words_gap, c_words_shown, c_words_len,
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				c_tag, max_depth, max_line_queue,
			])
		await _reset()

	print("QA qa_404: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
