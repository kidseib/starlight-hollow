extends SceneTree

## Piece 406: close the two story-speech gaps the 405 audit left open.
##
## Proves two things (headless, fresh save, real clips):
##   1. Inside the armed opening arc, `station.narrated` (shape station lesson
##      lines, a direct `_speak` caller) does not cut a playing story line.
##      The station line is dropped, not parked, and the story line plays
##      whole.
##   2. While the Leafwhisk hint clip (`call-site-648cb2db`) plays with a story
##      line parked behind it, a later non-story line (market quote here) does
##      not cut Leafwhisk and does not clear the parked story line: the later
##      line is dropped, Leafwhisk plays whole, and the parked story line plays
##      whole right after it. Checked in the armed arc and outside it.
##
## Not in run_suite.sh. Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_406_story_gaps.gd
## Prints SPEECH406 ev=start/end rows, MEASURE406 for each case, PASS/FAIL and
## a final "QA qa_406: N check(s), M failure(s)" line. Exit 0 only with 0
## failures. The game's own park/drop trace uses the SPEECH388 prefix.

const GAME := preload("res://world/meadow.tscn")
const TOL_MS := 180
const TRIGGER_AT_MS := 300
const LATE_TRIGGER_AT_MS := 800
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


class Speech406Watch:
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
			print("SPEECH406 ev=end at_ms=%d shown_ms=%d clip_len_ms=%d clip=%s voice_on=%s" % [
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
			print("SPEECH406 ev=start at_ms=%d clip=%s clip_len_ms=%d text=%s" % [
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
	game._cancel_narration("probe406 reset")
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
	var quiet := await _wait_silent(25000)
	var before_rows := rows.size()
	if not quiet:
		print("SPEECH406 case=%s reset_before=timeout playing=%s clip=%s q=%d pend=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
			game.line_queue.size(), _pending_clip(),
		])
		await _reset()
		before_rows = rows.size()
	game._record(line.duplicate())
	var row := await _wait_any_row(before_rows, str(line[0]), 2000)
	if row.is_empty():
		print("SPEECH406 case=%s line_did_not_start playing=%s clip=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
		])
	return row


func _wait_trigger(row: Dictionary, at_ms: int) -> void:
	while _now() < int(row.get("start_ms", 0)) + at_ms:
		await process_frame


## Shared Leafwhisk case: Leafwhisk plays, a story line parks behind it at
## +TRIGGER_AT_MS, then a non-story market line arrives at +LATE_TRIGGER_AT_MS
## while Leafwhisk still plays. Leafwhisk plays whole, the parked story stays
## and plays whole after it, and the market line is dropped.
func _leafwhisk_case(tag: String, market_line: Array, area: String) -> void:
	var market_clip := str(market_line[0])
	var index := rows.size()
	_begin_case()
	var whisk := await _start_line(tag, game.catalog.lines.whisk)
	if whisk.is_empty() or str(whisk.get("clip", "")) != WHISK_CLIP:
		_check(false, "%s: the Leafwhisk clip %s starts before the trigger" % [tag, WHISK_CLIP])
		await _reset()
		return
	await _wait_trigger(whisk, TRIGGER_AT_MS)
	var trigger1 := _now()
	game._record(WORDS_LINE.duplicate())
	await _frames(8)
	var pending1 := _pending_clip()
	var depth1 := _depth()
	var lq1 := int(game.line_queue.size())
	await _wait_trigger(whisk, LATE_TRIGGER_AT_MS)
	var trigger2 := _now()
	game.market.narrated.emit(market_line.duplicate())
	await _frames(8)
	var pending2 := _pending_clip()
	var depth2 := _depth()
	var lq2 := int(game.line_queue.size())
	var playing2 := str(game._voice_stream_id())
	await _wait_closed(whisk, int(whisk.get("clip_len_ms", 0)) + 2500)
	await _frames(4)
	var whisk_shown := int(whisk.get("shown_ms", -1))
	var whisk_len := int(whisk.get("clip_len_ms", 0))
	var whisk_whole: bool = whisk_shown >= whisk_len - TOL_MS
	var words_row := _first_row_after(index, str(WORDS_LINE[0]), trigger1)
	var words_gap := -1
	var words_shown := -1
	var words_len := 0
	var words_whole := false
	var after_full := false
	if not words_row.is_empty():
		words_len = int(words_row.get("clip_len_ms", 0))
		await _wait_closed(words_row, words_len + 2500)
		words_shown = int(words_row.get("shown_ms", -1))
		words_whole = words_shown >= words_len - TOL_MS
		words_gap = int(words_row.get("start_ms", 0)) - int(whisk.get("end_ms", 0))
		after_full = int(words_row.get("start_ms", 0)) >= int(whisk.get("start_ms", 0)) + whisk_len - TOL_MS
	var market_row := _first_row_after(index, market_clip, trigger2)
	print("MEASURE406 case=%s area=%s clip=%s clip_shown_ms=%d clip_len_ms=%d clip_whole=%s culprit=%s parked_before=%s depth_before=%d parked_after=%s depth_after=%d playing_after=%s line_queue_after=%d culprit_started=%s parked_story=%s parked_started=%s parked_gap_ms=%d parked_shown_ms=%d parked_len_ms=%d parked_whole=%s max_depth=%d max_line_queue=%d" % [
		tag, area, WHISK_CLIP, whisk_shown, whisk_len, str(whisk_whole), market_clip,
		pending1, depth1, pending2, depth2, playing2, lq2, str(not market_row.is_empty()),
		str(WORDS_LINE[0]), str(not words_row.is_empty()), words_gap,
		words_shown, words_len, str(words_whole), max_depth, max_line_queue,
	])
	_check(whisk_whole,
		"%s: a later non-story line %s does not cut the Leafwhisk clip %s (%s); it plays whole (%d/%d ms)" % [
			tag, market_clip, WHISK_CLIP, area, whisk_shown, whisk_len,
		])
	_check(pending1 == str(WORDS_LINE[0]) and depth1 == 1 and lq1 == 0,
		"%s: the story line %s parks behind the Leafwhisk clip (pending=%s, depth=%d, line_queue=%d)" % [
			tag, str(WORDS_LINE[0]), pending1, depth1, lq1,
		])
	_check(pending2 == str(WORDS_LINE[0]) and depth2 == 1 and lq2 == 0 \
			and playing2 == WHISK_CLIP and market_row.is_empty(),
		"%s: the later non-story line %s is dropped and does not clear the parked story line (pending=%s, depth=%d, line_queue=%d, channel=%s, culprit started=%s)" % [
			tag, market_clip, pending2, depth2, lq2, playing2, str(not market_row.is_empty()),
		])
	_check(not words_row.is_empty() and after_full and words_gap >= -20 and words_gap <= GAP_MAX_MS and words_whole,
		"%s: the parked story line %s starts after Leafwhisk ends (gap %d ms) and plays whole (%d/%d ms)" % [
			tag, str(WORDS_LINE[0]), words_gap, words_shown, words_len,
		])
	_check(max_depth <= 1 and max_line_queue == 0,
		"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
			tag, max_depth, max_line_queue,
		])
	await _reset()


func _run() -> void:
	start_ms = Time.get_ticks_msec()
	game = GAME.instantiate()
	game.save_base = "user://qa-406-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(6)
	var watch := Speech406Watch.new()
	watch.probe = self
	watch.name = "Speech406Watch"
	root.add_child(watch)

	# Enter through the real headless Play/Enter step. The fresh save is in the
	# armed opening arc, where station.narrated and the Leafwhisk rescue hint
	# both reach the voice channel.
	game._enter()
	await _frames(4)
	game._protect_handoff(600.0)
	_check(game._opening_arc() and game._opening_speech_protected() and game.play_started_ms > 0,
		"The fresh save enters the armed opening arc through the Play/Enter step")
	var market_line: Array = game.catalog.hub.market.items[0].quote
	var market_clip := str(market_line[0])
	_check(game._is_story_clip(str(STORY[0])) and game._is_story_clip(str(WORDS_LINE[0])) \
			and not game._is_story_clip(market_clip) \
			and str(game.catalog.lines.whisk[0]) == WHISK_CLIP \
			and not game._is_story_clip(WHISK_CLIP),
		"Story classification: %s and %s are story; the market line %s and the Leafwhisk clip %s are non-story" % [
			str(STORY[0]), str(WORDS_LINE[0]), market_clip, WHISK_CLIP,
		])
	await _reset()
	var quiet0 := await _wait_silent(25000)
	print("SPEECH406 setup quiet=%s at_ms=%d" % [str(quiet0), _now()])

	# ---------------------------------------------------------------- Case A
	# In the armed arc, a story line plays and station.narrated (a direct _speak
	# caller with the market clip) fires at +300 ms. The station line must be
	# dropped: the story line plays whole and the station line never starts.
	var a_tag := "arc_station_narrated_dropped"
	var a_index := rows.size()
	_begin_case()
	var a_story := await _start_line(a_tag, STORY)
	if a_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % a_tag)
		await _reset()
	else:
		await _wait_trigger(a_story, TRIGGER_AT_MS)
		var a_trigger := _now()
		var station_clip: AudioStream = game.catalog.clip(market_clip)
		game.station.narrated.emit(station_clip, str(market_line[1]))
		await _frames(8)
		var a_pending := _pending_clip()
		var a_depth := _depth()
		var a_lq := int(game.line_queue.size())
		var a_playing := str(game._voice_stream_id())
		await _wait_closed(a_story, int(a_story.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var a_shown := int(a_story.get("shown_ms", -1))
		var a_len := int(a_story.get("clip_len_ms", 0))
		var a_whole: bool = a_shown >= a_len - TOL_MS
		var a_station_row := _first_row_after(a_index, market_clip, a_trigger)
		print("MEASURE406 case=%s area=arc culprit=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s channel_after=%s culprit_started=%s pending=%s depth_at_trigger=%d line_queue=%d max_depth=%d max_line_queue=%d" % [
			a_tag, market_clip, str(STORY[0]), a_shown, a_len, str(a_whole), a_playing,
			str(not a_station_row.is_empty()), a_pending, a_depth, a_lq, max_depth, max_line_queue,
		])
		_check(a_whole and a_playing == str(STORY[0]),
			"%s: in the arc station.narrated %s does not cut the story line %s; the story plays whole (%d/%d ms) and keeps the channel (%s)" % [
				a_tag, market_clip, str(STORY[0]), a_shown, a_len, a_playing,
			])
		_check(a_station_row.is_empty(),
			"%s: the dropped station line %s never starts" % [a_tag, market_clip])
		_check(a_pending == "" and a_depth == 0 and a_lq == 0,
			"%s: the dropped station line is not parked or queued (pending=%s, depth=%d, line_queue=%d)" % [
				a_tag, a_pending, a_depth, a_lq,
			])
		await _reset()

	# ---------------------------------------------------------------- Case B
	# In the armed arc: Leafwhisk plays, a story line parks behind it, then a
	# non-story market line arrives while Leafwhisk still plays.
	await _leafwhisk_case("arc_leafwhisk_parked_story_survives_non_story", market_line, "armed arc")

	# Now end the opening arc with the same save flag the game uses.
	game.progress.story["star-lantern-lit"] = true
	await _frames(3)
	_check(not game._opening_arc() and not game._opening_speech_protected(),
		"With star-lantern-lit saved the opening arc is over and not speech-protected for the case below")
	await _reset()
	await _wait_silent(25000)

	# ---------------------------------------------------------------- Case C
	# Outside the arc: same Leafwhisk + parked story + later non-story line.
	await _leafwhisk_case("outside_leafwhisk_parked_story_survives_non_story", market_line, "outside the arc")

	print("QA qa_406: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
