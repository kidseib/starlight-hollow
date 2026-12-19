extends "res://tools/qa/qa_base.gd"

## Piece 434: a story line that arrives while any non-story clip plays waits
## behind it in the one pending slot instead of cutting it.
##
## 408 generalised the parked-story guard to any clip, but a story line that
## arrived while a non-Leafwhisk clip played with no story line parked behind
## it still cut that clip. This probe proves the fixed rule in two cases
## (headless, fresh save, real clips):
##   A. Armed opening arc: `opening-spark-hint` (non-story, 3,504 ms) plays,
##      then `opening-lantern-words` (story) arrives through `_record` at
##      +300 ms. The hint plays whole, the story line parks (depth 1,
##      `line_queue` 0), and plays whole after the hint ends.
##   B. Outside the arc (`star-lantern-lit` set): the same rule with the hint
##      clip started by `_record` and `moss-light-meadow` (story) arriving.
##      Seeded state, stated plainly: the spark hint is an opening-arc cue in
##      normal play; outside the arc the probe starts it with `_record`.
##
## Suite entry `speech_gaps` in run_suite.sh (piece 434), guarded by qa_base.
## Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_434_speech_gaps.gd
## Prints SPEECH434 ev=start/end rows, MEASURE434 for each case, PASS/FAIL and
## the qa_base summary line; _complete() stamps the true end. Exit 0 only with
## 0 failures. The game's own park/drop trace uses the SPEECH388 prefix.

const TOL_MS := 180
const TRIGGER_AT_MS := 300
const GAP_MAX_MS := 700
const HINT_CLIP := "opening-spark-hint"
const WORDS_LINE := ["opening-lantern-words", "The Words glade is full of songs. The dark lantern is waiting past the animals."]
const MOSS_LINE := ["moss-light-meadow", "One lantern back. The Grove way is open now."]

var rows: Array = []
var start_ms := 0
var last_cap := ""
var last_clip := ""
var voice_was_on := false
var open_row: Dictionary = {}
var open_row_start_ms := 0
var track_queue := false
var max_depth := 0
var max_line_queue := 0


class Speech434Watch:
	extends Node
	var probe

	func _process(_delta: float) -> void:
		if probe != null:
			probe.poll()


func _now() -> int:
	return Time.get_ticks_msec() - start_ms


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
			print("SPEECH434 ev=end at_ms=%d shown_ms=%d clip_len_ms=%d clip=%s voice_on=%s" % [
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
			print("SPEECH434 ev=start at_ms=%d clip=%s clip_len_ms=%d text=%s" % [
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
	game._cancel_narration("probe434 reset")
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


func _begin_case() -> void:
	max_depth = 0
	max_line_queue = 0
	track_queue = true


## Start one line on a quiet channel from a fresh _record call and return its
## watcher row.
func _start_line(tag: String, line: Array) -> Dictionary:
	var quiet := await _wait_silent(30000)
	var before_rows := rows.size()
	if not quiet:
		print("SPEECH434 case=%s reset_before=timeout playing=%s clip=%s q=%d pend=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
			game.line_queue.size(), _pending_clip(),
		])
		await _reset()
		before_rows = rows.size()
	game._record(line.duplicate())
	var row := await _wait_any_row(before_rows, str(line[0]), 2000)
	if row.is_empty():
		print("SPEECH434 case=%s line_did_not_start playing=%s clip=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
		])
	return row


func _wait_trigger(row: Dictionary, at_ms: int) -> void:
	while _now() < int(row.get("start_ms", 0)) + at_ms:
		await process_frame


## One case: the non-story clip plays; a story line arrives through `_record`
## at +300 ms. The clip must play whole, the story line parks in the one slot,
## and plays whole after the clip ends.
func _park_case(tag: String, hint_line: Array, story_line: Array, area: String) -> void:
	var hint_clip := str(hint_line[0])
	var story_clip := str(story_line[0])
	var index := rows.size()
	_begin_case()
	var hint := await _start_line(tag, hint_line)
	if hint.is_empty() or str(hint.get("clip", "")) != hint_clip:
		_check(false, "%s: the non-story clip %s starts before the trigger" % [tag, hint_clip])
		await _reset()
		return
	await _wait_trigger(hint, TRIGGER_AT_MS)
	var trigger := _now()
	game._record(story_line.duplicate())
	await _frames(8)
	var pending1 := _pending_clip()
	var depth1 := _depth()
	var lq1 := int(game.line_queue.size())
	var playing1 := str(game._voice_stream_id())
	await _wait_closed(hint, int(hint.get("clip_len_ms", 0)) + 2500)
	await _frames(4)
	var hint_shown := int(hint.get("shown_ms", -1))
	var hint_len := int(hint.get("clip_len_ms", 0))
	var hint_whole: bool = hint_shown >= hint_len - TOL_MS
	var story_row := _first_row_after(index, story_clip, trigger)
	var story_gap := -1
	var story_shown := -1
	var story_len := 0
	var story_whole := false
	var after_full := false
	if not story_row.is_empty():
		story_len = int(story_row.get("clip_len_ms", 0))
		await _wait_closed(story_row, story_len + 2500)
		story_shown = int(story_row.get("shown_ms", -1))
		story_whole = story_shown >= story_len - TOL_MS
		story_gap = int(story_row.get("start_ms", 0)) - int(hint.get("end_ms", 0))
		after_full = int(story_row.get("start_ms", 0)) >= int(hint.get("start_ms", 0)) + hint_len - TOL_MS
	print("MEASURE434 case=%s area=%s clip=%s clip_shown_ms=%d clip_len_ms=%d clip_whole=%s channel_at_trigger=%s story=%s parked=%s depth=%d line_queue=%d story_started=%s story_gap_ms=%d story_shown_ms=%d story_len_ms=%d story_whole=%s max_depth=%d max_line_queue=%d" % [
		tag, area, hint_clip, hint_shown, hint_len, str(hint_whole), playing1,
		story_clip, pending1, depth1, lq1, str(not story_row.is_empty()), story_gap,
		story_shown, story_len, str(story_whole), max_depth, max_line_queue,
	])
	_check(hint_whole and playing1 == hint_clip,
		"%s: the story line %s does not cut the non-Leafwhisk clip %s in the %s; the clip plays whole (%d/%d ms) and keeps the channel (%s)" % [
			tag, story_clip, hint_clip, area, hint_shown, hint_len, playing1,
		])
	_check(pending1 == story_clip and depth1 == 1 and lq1 == 0,
		"%s: the story line %s is parked behind the clip (pending=%s, depth=%d, line_queue=%d)" % [
			tag, story_clip, pending1, depth1, lq1,
		])
	_check(not story_row.is_empty() and after_full and story_gap >= -20 and story_gap <= GAP_MAX_MS and story_whole,
		"%s: the parked story line %s starts after the clip ends (gap %d ms) and plays whole (%d/%d ms)" % [
			tag, story_clip, story_gap, story_shown, story_len,
		])
	_check(max_depth <= 1 and max_line_queue == 0,
		"%s: queue depth stays 1 and line_queue stays empty (max depth %d, max line_queue %d)" % [
			tag, max_depth, max_line_queue,
		])
	await _reset()


func _scenario() -> void:
	start_ms = Time.get_ticks_msec()
	var watch := Speech434Watch.new()
	watch.probe = self
	watch.name = "Speech434Watch"
	root.add_child(watch)
	game._protect_handoff(600.0)
	_check(game._opening_arc() and game._opening_speech_protected() and game.play_started_ms > 0,
		"The fresh save enters the armed opening arc through the Play/Enter step")
	var hint_line: Array = game.catalog.zones["meadow"].opening.spark.get("hint", [])
	_check(not hint_line.is_empty() and str(hint_line[0]) == HINT_CLIP \
			and not game._is_story_clip(str(hint_line[0])) \
			and game._is_story_clip(str(WORDS_LINE[0])) \
			and game._is_story_clip(str(MOSS_LINE[0])),
		"Classification: the spark hint %s is non-story; %s and %s are story" % [
			str(hint_line[0]), str(WORDS_LINE[0]), str(MOSS_LINE[0]),
		])
	await _reset()
	var quiet0 := await _wait_silent(30000)
	print("SPEECH434 setup quiet=%s at_ms=%d" % [str(quiet0), _now()])

	# ---------------------------------------------------------------- Case A
	# Armed opening arc, the natural producer: the spark hint plays and a story
	# line arrives through _record while it plays and nothing is parked.
	await _park_case("arc_story_parks_behind_non_whisk_clip", hint_line, WORDS_LINE, "armed arc")

	# Now end the opening arc with the same save flag the game uses.
	game.progress.story["star-lantern-lit"] = true
	await _frames(3)
	_check(not game._opening_arc() and not game._opening_speech_protected(),
		"With star-lantern-lit saved the opening arc is over for the case below")
	await _reset()
	await _wait_silent(30000)

	# ---------------------------------------------------------------- Case B
	# Outside the arc: the same rule. The hint clip is started with _record
	# (seeded state: the spark hint is an opening-arc cue in normal play).
	await _park_case("outside_story_parks_behind_non_whisk_clip", hint_line, MOSS_LINE, "outside the arc")

	# All checks ran; stamp completion for qa_base.
	_complete()
