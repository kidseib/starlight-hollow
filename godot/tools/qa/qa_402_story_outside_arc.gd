extends SceneTree

## Piece 402: story-vs-story speech probe outside the opening arc (headless,
## fresh save).
##
## Proves that anywhere in play, not only in the armed opening arc, a later
## story line never cuts a story line that is playing. A new story line that
## arrives while a story line plays parks in the one pending slot
## (queued_recording), a newer pending story line replaces an older pending one,
## the playing story line plays whole, and the parked story line plays whole
## right after it ends. Queue depth stays 1 (line_queue 0 plus the one pending
## slot), and the line_queue never grows.
##
## 404 update: outside the arc a non-story line is now dropped behind a
## playing story line (not cut, not parked), and a story line that calls
## `_record` while the non-story Leafwhisk hint clip plays now parks behind it
## (the Leafwhisk clip plays whole, then the story line plays whole). See
## qa_404_story_protection.gd for the new out-of-arc and Leafwhisk proof.
##
## Not in run_suite.sh. Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_402_story_outside_arc.gd
## Prints SPEECH402 ev=start/end rows, MEASURE402 for each case, PASS/FAIL and
## a final "QA qa_402: N check(s), M failure(s)" line. Exit 0 only with 0
## failures. The game's own park/drop trace uses the SPEECH388 prefix.

const GAME := preload("res://world/meadow.tscn")
const TOL_MS := 180
const TRIGGER_AT_MS := 300
const GAP_MAX_MS := 700
const STORY := ["story-open-four", "Light it and the path opens. That is all."]
const WORDS_LINE := ["opening-lantern-words", "The Words glade is full of songs. The dark lantern is waiting past the animals."]
const WICK_TAKE_LINE := ["opening-lantern-wick-take", "The star wick! It was hiding in the storybook's warm pages. The sky lantern needs it."]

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
var max_pending := 0


class Speech402Watch:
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
		if not game.queued_recording.is_empty() and max_pending < 1:
			max_pending = 1
	if not open_row.is_empty():
		var row_clip := str(open_row.get("clip", ""))
		if cap != last_cap or not voice_on or clip != row_clip:
			open_row["shown_ms"] = now - open_row_start_ms
			open_row["end_ms"] = now
			print("SPEECH402 ev=end at_ms=%d shown_ms=%d clip_len_ms=%d clip=%s voice_on=%s" % [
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
			print("SPEECH402 ev=start at_ms=%d clip=%s clip_len_ms=%d text=%s" % [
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
	game._cancel_narration("probe402 reset")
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


func _wait_any_row(from_index: int, clips: Array, timeout_ms: int) -> Dictionary:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		for i in range(from_index, rows.size()):
			if str(rows[i].get("clip", "")) in clips:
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


## Start one line on a quiet channel from a fresh _record call and return its
## watcher row.
func _start_line(tag: String, line: Array) -> Dictionary:
	var quiet := await _wait_silent(20000)
	var before_rows := rows.size()
	if not quiet:
		print("SPEECH402 case=%s reset_before=timeout playing=%s clip=%s q=%d pend=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
			game.line_queue.size(), _pending_clip(),
		])
		await _reset()
		before_rows = rows.size()
	game._record(line.duplicate())
	var row := await _wait_any_row(before_rows, [str(line[0])], 2000)
	if row.is_empty():
		print("SPEECH402 case=%s line_did_not_start playing=%s clip=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
		])
	return row


func _wait_trigger(row: Dictionary) -> void:
	while _now() < int(row.get("start_ms", 0)) + TRIGGER_AT_MS:
		await process_frame


## Wait for the playing line to close, then for an optional later line to start
## and close, and return all the measured numbers.
func _collect(tag: String, playing_clip: String, story_row: Dictionary, row_index: int, trigger_ms: int, late_clips: Array) -> Dictionary:
	var story_len := int(story_row.get("clip_len_ms", 0))
	await _wait_closed(story_row, story_len + 2500)
	await _frames(4)
	var story_shown := int(story_row.get("shown_ms", -1))
	var story_whole: bool = story_shown >= story_len - TOL_MS
	var late_row: Dictionary = {}
	for late_clip: String in late_clips:
		late_row = _first_row_after(row_index, late_clip, trigger_ms)
		if not late_row.is_empty():
			break
	var late_started := not late_row.is_empty()
	var late_clip := str(late_row.get("clip", ""))
	var late_shown := -1
	var late_len := 0
	var late_whole := false
	var late_gap := -1
	if late_started:
		# A later line can start exactly at the story end or right after it; it
		# normally ends after the story, so wait for its own end row.
		late_len = int(late_row.get("clip_len_ms", 0))
		await _wait_closed(late_row, late_len + 2500)
		late_shown = int(late_row.get("shown_ms", -1))
		late_whole = late_shown >= late_len - TOL_MS
		late_gap = int(late_row.get("start_ms", 0)) - int(story_row.get("end_ms", 0))
	print("MEASURE402 case=%s playing=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s late_clip=%s late_started=%s late_gap_ms=%d late_shown_ms=%d late_len_ms=%d late_whole=%s max_depth=%d max_line_queue=%d" % [
		tag, playing_clip, str(story_row.get("clip", "")), story_shown, story_len, str(story_whole),
		late_clip if late_started else "-", str(late_started), late_gap, late_shown, late_len,
		str(late_whole), max_depth, max_line_queue,
	])
	return {
		"story_shown": story_shown, "story_len": story_len, "story_whole": story_whole,
		"late_started": late_started, "late_shown": late_shown, "late_len": late_len,
		"late_whole": late_whole, "late_gap": late_gap,
		"late_clip": late_clip if late_started else str(late_clips[0]) if not late_clips.is_empty() else "",
	}


func _begin_case() -> void:
	max_depth = 0
	max_line_queue = 0
	max_pending = 0
	track_queue = true


func _run() -> void:
	start_ms = Time.get_ticks_msec()
	game = GAME.instantiate()
	game.save_base = "user://qa-402-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(6)
	var watch := Speech402Watch.new()
	watch.probe = self
	watch.name = "Speech402Watch"
	root.add_child(watch)

	# Enter through the real headless Play/Enter step, then light the sky
	# lantern flag so the opening arc is over (same save flags the game uses).
	game._enter()
	await _frames(4)
	# Hold Honey's idle quips for the probe: outside the arc they are not muted
	# and a quip that fires mid-case is a non-story line that cuts a story line
	# by the unchanged out-of-arc rule. Same hold the game uses during handoff.
	game._protect_handoff(600.0)
	_check(game._opening_arc() and game.play_started_ms > 0,
		"The fresh save enters the armed opening arc through the Play/Enter step")
	game.progress.story["star-lantern-lit"] = true
	await _frames(3)
	_check(not game._opening_arc(),
		"With star-lantern-lit saved the opening arc is over for every case below")
	_check(game._is_story_clip("story-open-four") and game._is_story_clip("opening-lantern-words") \
		and game._is_story_clip("opening-lantern-wick-take") and game._is_story_clip("story-grove-arrive") \
		and not game._is_story_clip("hour-dawn") and not game._is_story_clip("opening-spark-hint") \
		and not game._is_story_clip(str(game.catalog.lines.whisk[0])),
		"Story classification is unchanged: story-*, opening story lines and zone lantern lines are story; hints, Leafwhisk and non-story families are not")
	await _reset()
	var quiet0 := await _wait_silent(20000)
	print("SPEECH402 setup quiet=%s at_ms=%d" % [str(quiet0), _now()])

	# ---------------------------------------------------------------- Case A
	# A direct _record story line arrives while story-open-four plays outside
	# the arc. It must park behind the story line, which plays whole, then play
	# whole itself.
	var a_tag := "outside_direct_story_record"
	var a_index := rows.size()
	_begin_case()
	var a_story := await _start_line(a_tag, STORY)
	if a_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % a_tag)
		await _reset()
	else:
		await _wait_trigger(a_story)
		var a_trigger := _now()
		game._record(WORDS_LINE.duplicate())
		await _frames(8)
		var a_depth := _depth()
		var a_pending := _pending_clip()
		var a_lq := int(game.line_queue.size())
		var a := await _collect(a_tag, str(STORY[0]), a_story, a_index, a_trigger, [str(WORDS_LINE[0])])
		_check(bool(a.story_whole) and int(a.story_shown) >= int(a.story_len) - TOL_MS,
			"%s: outside the arc the playing story line %s plays whole (%d/%d ms), not cut by a later story line" % [
				a_tag, str(STORY[0]), int(a.story_shown), int(a.story_len),
			])
		_check(a_pending == str(WORDS_LINE[0]) and a_depth == 1 and a_lq == 0,
			"%s: the new story line parks in the one pending slot (pending=%s, depth=%d, line_queue=%d)" % [
				a_tag, a_pending, a_depth, a_lq,
			])
		_check(bool(a.late_started) and int(a.late_gap) >= -20 and int(a.late_gap) <= GAP_MAX_MS and bool(a.late_whole),
			"%s: the parked story line %s starts after the story ends (gap %d ms) and plays whole (%d/%d ms)" % [
				a_tag, str(WORDS_LINE[0]), int(a.late_gap), int(a.late_shown), int(a.late_len),
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				a_tag, max_depth, max_line_queue,
			])
		await _reset()

	# ---------------------------------------------------------------- Case B
	# While story-open-four plays outside the arc, a direct story line parks,
	# then a newer story line arrives and replaces it in the single pending
	# slot. The older pending line never starts, the story plays whole, the
	# newer line plays after it, and queue depth stays 1 throughout.
	var b_tag := "outside_pending_replaced"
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
		await _frames(10)
		var b_pending1 := _pending_clip()
		var b_depth1 := _depth()
		game._record(WICK_TAKE_LINE.duplicate())
		await _frames(8)
		var b_pending2 := _pending_clip()
		var b_depth2 := _depth()
		var b_lq := int(game.line_queue.size())
		var b := await _collect(b_tag, str(STORY[0]), b_story, b_index, b_trigger, [str(WICK_TAKE_LINE[0]), str(WORDS_LINE[0])])
		var b_older_started := not _first_row_after(b_index, str(WORDS_LINE[0]), b_trigger).is_empty()
		var b_wick_row := _first_row_after(b_index, str(WICK_TAKE_LINE[0]), b_trigger)
		var b_older_never := not b_older_started
		_check(b_pending1 == str(WORDS_LINE[0]) and b_depth1 == 1,
			"%s: the first later story line %s parks (pending=%s, depth=%d)" % [
				b_tag, str(WORDS_LINE[0]), b_pending1, b_depth1,
			])
		_check(b_pending2 == str(WICK_TAKE_LINE[0]) and b_depth2 == 1 and b_lq == 0,
			"%s: the newer story line %s replaces it in the one pending slot (pending=%s, depth=%d, line_queue=%d)" % [
				b_tag, str(WICK_TAKE_LINE[0]), b_pending2, b_depth2, b_lq,
			])
		_check(bool(b.story_whole),
			"%s: the playing story line %s plays whole (%d/%d ms)" % [
				b_tag, str(STORY[0]), int(b.story_shown), int(b.story_len),
			])
		_check(b_older_never,
			"%s: the replaced pending story line %s never starts" % [b_tag, str(WORDS_LINE[0])])
		var b_wick_gap := -1
		var b_wick_shown := -1
		var b_wick_len := 0
		var b_wick_whole := false
		if not b_wick_row.is_empty():
			b_wick_len = int(b_wick_row.get("clip_len_ms", 0))
			await _wait_closed(b_wick_row, b_wick_len + 2500)
			b_wick_shown = int(b_wick_row.get("shown_ms", -1))
			b_wick_whole = b_wick_shown >= b_wick_len - TOL_MS
			b_wick_gap = int(b_wick_row.get("start_ms", 0)) - int(b_story.get("end_ms", 0))
		print("MEASURE402 case=%s newer=%s newer_started=%s newer_gap_ms=%d newer_shown_ms=%d newer_len_ms=%d newer_whole=%s older_started=%s" % [
			b_tag, str(WICK_TAKE_LINE[0]), str(not b_wick_row.is_empty()), b_wick_gap, b_wick_shown,
			b_wick_len, str(b_wick_whole), str(b_older_started),
		])
		_check(not b_wick_row.is_empty() and b_wick_gap >= -20 and b_wick_gap <= GAP_MAX_MS and b_wick_whole,
			"%s: the newer parked story line %s starts after the story ends (gap %d ms) and plays whole (%d/%d ms)" % [
				b_tag, str(WICK_TAKE_LINE[0]), b_wick_gap, b_wick_shown, b_wick_len,
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				b_tag, max_depth, max_line_queue,
			])
		await _reset()

	# ---------------------------------------------------------------- Case C
	# A forced story line (the shape of reward lines) outside the arc must also
	# park, not cut the playing story line.
	var c_tag := "outside_forced_story_record"
	var c_index := rows.size()
	_begin_case()
	var c_story := await _start_line(c_tag, STORY)
	if c_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % c_tag)
		await _reset()
	else:
		await _wait_trigger(c_story)
		var c_trigger := _now()
		game._record(SpeechPolicy.forced(WORDS_LINE.duplicate()))
		await _frames(8)
		var c_depth := _depth()
		var c_pending := _pending_clip()
		var c_lq := int(game.line_queue.size())
		var c := await _collect(c_tag, str(STORY[0]), c_story, c_index, c_trigger, [str(WORDS_LINE[0])])
		_check(bool(c.story_whole),
			"%s: the playing story line %s plays whole (%d/%d ms), not cut by a forced story line" % [
				c_tag, str(STORY[0]), int(c.story_shown), int(c.story_len),
			])
		_check(c_pending == str(WORDS_LINE[0]) and c_depth == 1 and c_lq == 0,
			"%s: the forced story line parks in the one pending slot (pending=%s, depth=%d, line_queue=%d)" % [
				c_tag, c_pending, c_depth, c_lq,
			])
		_check(bool(c.late_started) and int(c.late_gap) >= -20 and int(c.late_gap) <= GAP_MAX_MS and bool(c.late_whole),
			"%s: the parked forced story line %s starts after the story ends (gap %d ms) and plays whole (%d/%d ms)" % [
				c_tag, str(WORDS_LINE[0]), int(c.late_gap), int(c.late_shown), int(c.late_len),
			])
		_check(max_depth <= 1 and max_line_queue == 0,
			"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
				c_tag, max_depth, max_line_queue,
			])
		await _reset()

	# ---------------------------------------------------------------- Case D
	# 404: outside the arc a non-story line (market quote) no longer cuts a
	# playing story line and is not parked: it is dropped and the story line
	# plays whole.
	var market_line: Array = game.catalog.hub.market.items[0].quote
	var d_tag := "outside_non_story_dropped"
	var d_index := rows.size()
	_begin_case()
	var d_story := await _start_line(d_tag, STORY)
	if d_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % d_tag)
		await _reset()
	else:
		await _wait_trigger(d_story)
		var d_trigger := _now()
		game._record(market_line.duplicate())
		await _frames(8)
		var d_depth := _depth()
		var d_late_row := _first_row_after(d_index, str(market_line[0]), d_trigger)
		var d_gap := (int(d_late_row.get("start_ms", 0)) - d_trigger) if not d_late_row.is_empty() else -1
		await _wait_closed(d_story, int(d_story.get("clip_len_ms", 0)) + 2500)
		var d_shown := int(d_story.get("shown_ms", -1))
		var d_len := int(d_story.get("clip_len_ms", 0))
		var d_whole: bool = d_shown >= d_len - TOL_MS
		print("MEASURE402 case=%s playing=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s late_clip=%s late_started=%s late_gap_ms=%d pending=%s depth_at_trigger=%d" % [
			d_tag, str(STORY[0]), str(STORY[0]), d_shown, d_len, str(d_whole),
			str(market_line[0]), str(not d_late_row.is_empty()), d_gap, _pending_clip(), d_depth,
		])
		_check(d_whole and d_late_row.is_empty(),
			"%s: outside the arc a non-story line %s does not cut the story line (story whole %d/%d ms, new line started=%s)" % [
				d_tag, str(market_line[0]), d_shown, d_len, str(not d_late_row.is_empty()),
			])
		_check(_pending_clip() == "" and d_depth == 0,
			"%s: the non-story line is not parked (pending=%s, depth=%d)" % [
				d_tag, _pending_clip(), d_depth,
			])
		await _reset()

	# ---------------------------------------------------------------- Case E
	# 404: the Leafwhisk hint clip (call-site-648cb2db) is a non-story clip. A
	# story line that calls _record while it plays now waits behind it: the
	# Leafwhisk clip plays whole, the story line parks in the one pending slot,
	# then starts after the clip ends and plays whole.
	var whisk_line: Array = game.catalog.lines.whisk
	var e_tag := "leafwhisk_story_parks_behind_clip"
	var e_index := rows.size()
	_begin_case()
	var e_whisk := await _start_line(e_tag, whisk_line)
	if e_whisk.is_empty():
		_check(false, "%s: the Leafwhisk line starts before the trigger" % e_tag)
		await _reset()
	else:
		await _wait_trigger(e_whisk)
		var e_trigger := _now()
		game._record(WORDS_LINE.duplicate())
		await _frames(8)
		var e_depth := _depth()
		var e_pending := _pending_clip()
		var e_lq := int(game.line_queue.size())
		await _wait_closed(e_whisk, int(e_whisk.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var e_whisk_shown := int(e_whisk.get("shown_ms", -1))
		var e_whisk_len := int(e_whisk.get("clip_len_ms", 0))
		var e_whisk_whole: bool = e_whisk_shown >= e_whisk_len - TOL_MS
		var e_words_row := _first_row_after(e_index, str(WORDS_LINE[0]), e_trigger)
		var e_words_gap := -1
		var e_words_shown := -1
		var e_words_len := 0
		var e_words_whole := false
		var e_after_full := false
		if not e_words_row.is_empty():
			e_words_len = int(e_words_row.get("clip_len_ms", 0))
			await _wait_closed(e_words_row, e_words_len + 2500)
			e_words_shown = int(e_words_row.get("shown_ms", -1))
			e_words_whole = e_words_shown >= e_words_len - TOL_MS
			e_words_gap = int(e_words_row.get("start_ms", 0)) - int(e_whisk.get("end_ms", 0))
			e_after_full = int(e_words_row.get("start_ms", 0)) >= int(e_whisk.get("start_ms", 0)) + e_whisk_len - TOL_MS
		print("MEASURE402 case=%s playing=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s late_clip=%s late_started=%s late_gap_ms=%d pending=%s depth_at_trigger=%d line_queue=%d max_depth=%d max_line_queue=%d" % [
			e_tag, str(whisk_line[0]), str(WORDS_LINE[0]), e_words_shown, e_words_len, str(e_words_whole),
			str(WORDS_LINE[0]), str(not e_words_row.is_empty()), e_words_gap, e_pending, e_depth, e_lq,
			max_depth, max_line_queue,
		])
		_check(e_whisk_whole,
			"%s: a story line calling _record does not cut the Leafwhisk clip %s; the clip plays whole (%d/%d ms)" % [
				e_tag, str(whisk_line[0]), e_whisk_shown, e_whisk_len,
			])
		_check(e_pending == str(WORDS_LINE[0]) and e_depth == 1 and e_lq == 0 \
				and not e_words_row.is_empty() and e_after_full and e_words_gap >= -20 and e_words_gap <= GAP_MAX_MS and e_words_whole \
				and max_depth <= 1 and max_line_queue == 0,
			"%s: the story line %s parks behind the Leafwhisk clip (pending=%s, depth=%d) and plays whole (%d/%d ms) %d ms after it ends" % [
				e_tag, str(WORDS_LINE[0]), e_pending, e_depth, e_words_shown, e_words_len, e_words_gap,
			])

	print("QA qa_402: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
