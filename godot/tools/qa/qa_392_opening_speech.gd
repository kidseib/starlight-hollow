extends SceneTree

## Piece 392: opening-arc speech protection probe (headless, fresh save).
##
## Proves that in the opening arc a story line that has started playing is never
## cut by any non-story line. The nine lines the 389 audit named are each fired
## through their real game source while a real opening-arc story line plays:
##   hour-* (hourglass time change), the Leafwhisk hint (call-site-648cb2db),
##   a lesson line, a quest line, a market line, a workshop line, a garden line,
##   a sun-clock line, and the zone lantern owner line with a full pending slot.
## Also checks the 388 cases (the six registered cue patterns, hour-hint,
## wick-take parked, the pending slot replaced by a newer story line and logged,
## the zone intro parked behind a story line), and that outside the opening arc
## a non-story market line is dropped behind a story line (404) while a hint
## still queues behind it.
##
## Not in run_suite.sh. Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_392_opening_speech.gd
## Prints SPEECH392 ev=start/end rows, MEASURE392 for each case, PASS/FAIL and
## a final "QA qa_392: N check(s), M failure(s)" line. Exit 0 only with 0
## failures. The game's own drop/park trace uses the SPEECH388 prefix.

const GAME := preload("res://world/meadow.tscn")
const TOL_MS := 180
const TRIGGER_AT_MS := 300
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


class Speech392Watch:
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
	if not open_row.is_empty():
		var row_clip := str(open_row.get("clip", ""))
		if cap != last_cap or not voice_on or clip != row_clip:
			open_row["shown_ms"] = now - open_row_start_ms
			open_row["end_ms"] = now
			print("SPEECH392 ev=end at_ms=%d shown_ms=%d clip_len_ms=%d clip=%s voice_on=%s" % [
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
			print("SPEECH392 ev=start at_ms=%d clip=%s clip_len_ms=%d text=%s" % [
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
	game._cancel_narration("probe392 reset")
	await _frames(3)


func _find_rows(from_index: int, clip: String) -> Array:
	var out: Array = []
	for i in range(from_index, rows.size()):
		if str(rows[i].get("clip", "")) == clip:
			out.append(rows[i])
	return out


func _wait_row(from_index: int, clip: String, timeout_ms: int) -> Dictionary:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		var found := _find_rows(from_index, clip)
		if not found.is_empty():
			return found[0]
		await process_frame
	return {}


func _wait_closed(row: Dictionary, timeout_ms: int) -> void:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline and int(row.get("shown_ms", -1)) < 0:
		await process_frame


func _wait_after(from_index: int, clip: String, after_ms: int, timeout_ms: int) -> Dictionary:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		for r: Dictionary in _find_rows(from_index, clip):
			if int(r.get("start_ms", 0)) >= after_ms:
				return r
		await process_frame
	return {}


func _check(ok: bool, label: String) -> void:
	checks += 1
	if ok:
		print("PASS: " + label)
	else:
		errors += 1
		print("FAIL: " + label)


## True when the clip is one of the six patterns the 388 cue list named. Used
## only to prove the nine 392 cases are names outside that old list.
func _is_388_cue_name(clip: String) -> bool:
	return clip == "hour-hint" or clip == "opening-lantern-wick-near" \
		or clip == "opening-lantern-grove" or clip.begins_with("event-") \
		or clip.begins_with("secret-") or clip.begins_with("honey-")


## Start one real opening-arc story line (the same _record call _begin_play uses
## for story-open-four) and return the watcher row that opened for it.
func _start_story(tag: String) -> Dictionary:
	var quiet := await _wait_silent(20000)
	var before_rows := rows.size()
	var before_ms := _now()
	if not quiet:
		print("SPEECH392 case=%s reset_before=timeout playing=%s clip=%s q=%d pend=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
			game.line_queue.size(), str(game.queued_recording),
		])
		await _reset()
		before_rows = rows.size()
		before_ms = _now()
	game._record(STORY.duplicate())
	var row := await _wait_row(before_rows, str(STORY[0]), 2000)
	if row.is_empty():
		print("SPEECH392 case=%s story_did_not_start playing=%s clip=%s" % [
			tag, str(game.voice.playing), str(game._voice_stream_id()),
		])
	return row


func _wait_story_trigger_ms(row: Dictionary) -> void:
	while _now() < int(row.get("start_ms", 0)) + TRIGGER_AT_MS:
		await process_frame


## Measure one case: story row whole or cut by the culprit, culprit start gap.
## Returns {story_row, shown_ms, len_ms, whole, culprit_row, gap_ms, dropped}.
func _measure(tag: String, culprit_clip: String, story_row: Dictionary, row_index: int, trigger_ms: int, pre_note: String = "") -> Dictionary:
	var story_len := int(story_row.get("clip_len_ms", 0))
	await _wait_closed(story_row, story_len + 2500)
	# Give a cut line a moment to open its own row if it started on the cut frame.
	await _frames(4)
	var shown := int(story_row.get("shown_ms", -1))
	var whole: bool = shown >= story_len - TOL_MS
	var culprit_rows := _find_rows(row_index, culprit_clip)
	var culprit_row: Dictionary = culprit_rows[0] if not culprit_rows.is_empty() else {}
	var started: bool = not culprit_row.is_empty()
	var gap := (int(culprit_row.get("start_ms", 0)) - trigger_ms) if started else -1
	var depth: int = game.line_queue.size() + (1 if not game.queued_recording.is_empty() else 0)
	print("MEASURE392 case=%s culprit=%s old_388_cue=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s culprit_started=%s gap_ms=%d dropped=%s queue_depth=%d pending=%s %s" % [
		tag, culprit_clip, str(_is_388_cue_name(culprit_clip)), str(STORY[0]),
		shown, story_len, str(whole), str(started), gap, str(not started), depth,
		str(game.queued_recording[0][0]) if not game.queued_recording.is_empty() else "-", pre_note,
	])
	return {
		"story_row": story_row, "shown_ms": shown, "len_ms": story_len,
		"whole": whole, "culprit_row": culprit_row, "gap_ms": gap, "started": started,
	}


func _run() -> void:
	start_ms = Time.get_ticks_msec()
	game = GAME.instantiate()
	game.save_base = "user://qa-392-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(6)
	var watch := Speech392Watch.new()
	watch.probe = self
	watch.name = "Speech392Watch"
	root.add_child(watch)

	# Enter through the real headless Play/Enter step so the opening arc and its
	# Play-armed 392 speech protection are live, as in a child's session.
	game._enter()
	await _frames(4)
	var c = game.catalog
	var entered_arc: bool = game._opening_arc() and game.play_started_ms > 0
	_check(entered_arc, "The fresh save enters the opening arc through the Play/Enter step")
	_check(game._is_story_clip("story-open-four") and not game._is_story_clip("hour-dawn") \
		and not game._is_story_clip("call-site-648cb2db") and not game._is_story_clip("market-price-b886636c") \
		and not game._is_story_clip("opening-spark-hint") and game._is_story_clip("moss-light-grove") \
		and game._is_story_clip("opening-lantern-words"),
		"Story classification: story-*, opening story and zone lantern lines are story; hints and non-story families are not")

	# Travel to Letterleaf Grove (still inside the opening arc) so the quest line
	# and the Grove zone intro and lantern owner line have their real sources.
	game._travel("grove")
	await _frames(8)
	_check(game.island.id == "grove" and game._opening_arc() and is_instance_valid(game.island.quest) \
		and not game.island.lessons.is_empty(),
		"The probe stands in Letterleaf Grove inside the opening arc with a quest, lessons and an hourglass")
	# The Grove arrival hint (opening-lantern-grove) may be speaking; let it end.
	var quiet0 := await _wait_silent(20000)
	print("SPEECH392 setup quiet=%s at_ms=%d" % [str(quiet0), _now()])

	var cur_key := str(game.island.hour.hour_key)
	var other_key := ""
	for key: String in c.hours.keys():
		if key != cur_key:
			other_key = key
			break
	var hour_line: Array = c.hours[other_key].get("line", [])
	var whisk_line: Array = c.lines.whisk
	var lesson_line: Array = c.lines.copy
	var quest_line: Array = game.island.quest.definition.get("hint", c.lines.retry)
	var market_line: Array = c.hub.market.items[0].quote
	var workshop_line: Array = c.hub.ornaments[0].hang
	var garden_line: Array = c.garden.empty
	var sun_line: Array = c.sun_clock.hint
	var grove_light: Array = IslandRuntime.ZONE_LANTERNS["grove"]["light"]
	var grove_intro: Array = game.island.definition.get("story", {}).get("intro", [])
	print("SPEECH392 sources hour=%s whisk=%s lesson=%s quest=%s market=%s workshop=%s garden=%s sun=%s owner=%s intro=%s" % [
		str(hour_line[0]), str(whisk_line[0]), str(lesson_line[0]), str(quest_line[0]),
		str(market_line[0]), str(workshop_line[0]), str(garden_line[0]), str(sun_line[0]),
		str(grove_light[0]), str(grove_intro[0]),
	])

	# ---------------------------------------------------------------- (a) the
	# nine lines the 389 audit named, each against its own playing story line.
	var cases: Array = [
		{"tag": "hour_change", "clip": str(hour_line[0]),
			"fire": func() -> void: game.island.hour.apply_hour(other_key, true)},
		{"tag": "leafwhisk_hint", "clip": str(whisk_line[0]),
			"fire": func() -> void: game.opening.rescue_hint.emit()},
		{"tag": "lesson_line", "clip": str(lesson_line[0]),
			"fire": func() -> void: game.island.lessons[0].narrated.emit(lesson_line)},
		{"tag": "quest_line", "clip": str(quest_line[0]),
			"fire": func() -> void: game.island.quest.narrated.emit(quest_line)},
		{"tag": "market_line", "clip": str(market_line[0]),
			"fire": func() -> void: game.market.narrated.emit(market_line)},
		{"tag": "workshop_line", "clip": str(workshop_line[0]),
			"fire": func() -> void: game.workshop.narrated.emit(workshop_line)},
		{"tag": "garden_line", "clip": str(garden_line[0]),
			"fire": func() -> void: game.garden.narrated.emit(garden_line)},
		{"tag": "sun_clock_line", "clip": str(sun_line[0]),
			"fire": func() -> void: game.sun_clock.narrated.emit(sun_line)},
	]
	for item: Dictionary in cases:
		var tag := str(item.tag)
		var clip := str(item.clip)
		var row_index := rows.size()
		var story_row := await _start_story(tag)
		if story_row.is_empty():
			_check(false, "%s: the story line starts before the trigger" % tag)
			await _reset()
			continue
		await _wait_story_trigger_ms(story_row)
		var trigger_ms := _now()
		var fire: Callable = item.fire
		fire.call()
		var m := await _measure(tag, clip, story_row, row_index, trigger_ms)
		_check(bool(m.whole) and not bool(m.started) and not _is_388_cue_name(clip),
			"%s (%s) does not cut the playing story line: story whole %d/%d ms, culprit started=%s (%d ms after trigger)" % [
				tag, clip, int(m.shown_ms), int(m.len_ms), str(m.started), int(m.gap_ms),
			])

	# Zone lantern owner line with the one pending slot already full. The zone
	# intro (story-grove-arrive) parks in the slot; the owner line then arrives
	# while the story line plays and must be dropped, not cut the story.
	var case_tag := "zone_lantern_owner_full_slot"
	var owner_clip := str(grove_light[0])
	var owner_index := rows.size()
	var owner_story := await _start_story(case_tag)
	if owner_story.is_empty():
		_check(false, "%s: the story line starts before the trigger" % case_tag)
		await _reset()
	else:
		await _wait_story_trigger_ms(owner_story)
		game.island.narrated.emit(grove_intro)
		await _frames(10)
		var parked_clip := str(game.queued_recording[0]) if not game.queued_recording.is_empty() else ""
		var parked_ok: bool = parked_clip == str(grove_intro[0])
		var trigger_ms := _now()
		game.island.narrated.emit(grove_light)
		var om := await _measure(case_tag, owner_clip, owner_story, owner_index, trigger_ms, "parked=%s" % parked_clip)
		_check(parked_ok, "The zone intro %s parks in the one pending slot behind the story line (pending=%s)" % [
			str(grove_intro[0]), parked_clip,
		])
		_check(bool(om.whole) and not bool(om.started),
			"The zone lantern owner line %s with a full pending slot does not cut the story line: story whole %d/%d ms, owner started=%s (%d ms after trigger)" % [
				owner_clip, int(om.shown_ms), int(om.len_ms), str(om.started), int(om.gap_ms),
			])
		# A parked story intro still plays as soon as the story line ends.
		var intro_row := await _wait_after(owner_index, str(grove_intro[0]), trigger_ms, 3000)
		var intro_gap := (int(intro_row.get("start_ms", 0)) - int(owner_story.get("end_ms", 0))) if not intro_row.is_empty() else -1
		print("MEASURE392 case=zone_intro_parked intro=%s started=%s gap_after_story_end_ms=%d" % [
			str(grove_intro[0]), str(not intro_row.is_empty()), intro_gap,
		])
		_check(not intro_row.is_empty() and intro_gap >= -20 and intro_gap <= 500,
			"The parked zone intro %s starts right after the story line ends (gap %d ms)" % [str(grove_intro[0]), intro_gap])
		await _reset()

	# ---------------------------------------------------------------- (b) 388
	# registered cues and hour-hint meeting one playing story line: all dropped.
	var cue_tags: Array = [
		["hour_hint", "hour-hint", func() -> void: game.island.hour_hinted.emit(c.hour_hint)],
		["event_line", "event-whisper-2", func() -> void: game.island.narrated.emit(["event-whisper-2", "We counted the stars last night. One of them was in a pocket."])],
		["secret_line", "secret-arch-6b3d7e21", func() -> void: game._record(SpeechPolicy.forced(["secret-arch-6b3d7e21", "A paper star caught in the arch! Somebody wished on it."]))],
		["honey_line", "honey-mouth", func() -> void: game.island.narrated.emit(["honey-mouth", "Honey says hello!"])],
		["grove_hint", "opening-lantern-grove", func() -> void: game._queue_or_record(["opening-lantern-grove", "The Grove storybook is just ahead. Its warm pages are keeping something safe."])],
		["wick_near_hint", "opening-lantern-wick-near", func() -> void: game._queue_or_record(["opening-lantern-wick-near", "The storybook is keeping something warm. Look for the little gold curl."])],
	]
	var cues_index := rows.size()
	var cues_story := await _start_story("registered_cues")
	if cues_story.is_empty():
		_check(false, "registered_cues: the story line starts before the triggers")
		await _reset()
	else:
		await _wait_story_trigger_ms(cues_story)
		var cue_triggers: Array = []
		for entry: Array in cue_tags:
			var trigger_ms := _now()
			var fn: Callable = entry[2]
			fn.call()
			cue_triggers.append({"tag": str(entry[0]), "clip": str(entry[1]), "trigger_ms": trigger_ms})
			await _frames(12)
		await _wait_closed(cues_story, int(cues_story.get("clip_len_ms", 0)) + 2500)
		await _frames(4)
		var cues_shown := int(cues_story.get("shown_ms", -1))
		var cues_len := int(cues_story.get("clip_len_ms", 0))
		var cues_whole: bool = cues_shown >= cues_len - TOL_MS
		var outsiders: Array = []
		for t: Dictionary in cue_triggers:
			var clip := str(t.clip)
			var found := _find_rows(cues_index, clip)
			var started: bool = false
			for r: Dictionary in found:
				if int(r.get("start_ms", 0)) >= int(t.trigger_ms):
					started = true
			if started:
				outsiders.append(clip)
			print("MEASURE392 case=registered_%s culprit=%s old_388_cue=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s culprit_started=%s gap_ms=%d dropped=%s" % [
				str(t.tag), clip, str(_is_388_cue_name(clip)), str(STORY[0]),
				cues_shown, cues_len, str(cues_whole), str(started),
				-1 if not started else int(_first_start_ms(cues_index, clip, int(t.trigger_ms)) - int(t.trigger_ms)),
				str(not started),
			])
		_check(cues_whole and outsiders.is_empty(),
			"388 registered cues and hour-hint are dropped behind the story line: story whole %d/%d ms, started=%s" % [
				cues_shown, cues_len, ",".join(outsiders),
			])
		await _reset()

	# Pending slot rule: a newer story line replaces the older pending one, the
	# older is dropped (logged by the game), and the newer plays after the story.
	var pend_index := rows.size()
	var pend_story := await _start_story("pending_slot")
	if pend_story.is_empty():
		_check(false, "pending_slot: the story line starts before the triggers")
		await _reset()
	else:
		await _wait_story_trigger_ms(pend_story)
		var t1 := _now()
		game._queue_or_record(WORDS_LINE.duplicate())
		await _frames(12)
		var first_pending := str(game.queued_recording[0]) if not game.queued_recording.is_empty() else ""
		game._queue_or_record(WICK_TAKE_LINE.duplicate())
		await _frames(6)
		var second_pending := str(game.queued_recording[0]) if not game.queued_recording.is_empty() else ""
		await _wait_closed(pend_story, int(pend_story.get("clip_len_ms", 0)) + 2500)
		var pend_shown := int(pend_story.get("shown_ms", -1))
		var pend_len := int(pend_story.get("clip_len_ms", 0))
		var pend_whole: bool = pend_shown >= pend_len - TOL_MS
		var take_row := await _wait_row(pend_index, str(WICK_TAKE_LINE[0]), 2000)
		var take_gap := (int(take_row.get("start_ms", 0)) - int(pend_story.get("end_ms", 0))) if not take_row.is_empty() else -1
		var words_rows: Array = []
		for r: Dictionary in _find_rows(pend_index, str(WORDS_LINE[0])):
			if int(r.get("start_ms", 0)) >= t1:
				words_rows.append(r)
		print("MEASURE392 case=pending_slot first=%s second=%s story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s older_started=%s newer_started=%s gap_after_story_end_ms=%d" % [
			first_pending, second_pending, str(STORY[0]), pend_shown, pend_len, str(pend_whole),
			str(not words_rows.is_empty()), str(not take_row.is_empty()), take_gap,
		])
		_check(first_pending == str(WORDS_LINE[0]) and second_pending == str(WICK_TAKE_LINE[0]),
			"One pending story slot: the newer story line %s replaces %s" % [str(WICK_TAKE_LINE[0]), first_pending])
		_check(pend_whole and words_rows.is_empty() and not take_row.is_empty() and take_gap >= -20 and take_gap <= 600,
			"The story line plays whole (%d/%d ms), the older pending line never starts, and %s starts %d ms after the story ends" % [
				pend_shown, pend_len, str(WICK_TAKE_LINE[0]), take_gap,
			])
		await _reset()

	# ---------------------------------------------------------------- (c)
	# Outside the opening arc the old policy is unchanged. Light the sky lantern
	# flag so the arc is over (same save flags the game uses).
	game.progress.story["star-lantern-lit"] = true
	await _frames(3)
	_check(not game._opening_arc(), "With star-lantern-lit saved the opening arc is over")
	var out_index := rows.size()
	var out_story := await _start_story("outside_market")
	if out_story.is_empty():
		_check(false, "outside_market: the story line starts before the trigger")
	else:
		await _wait_story_trigger_ms(out_story)
		var out_trigger := _now()
		game.market.narrated.emit(market_line)
		var om2 := await _measure("outside_market_cuts_story", str(market_line[0]), out_story, out_index, out_trigger)
		_check(not bool(om2.started) and bool(om2.whole),
			"Outside the arc a market line is dropped behind the story line (story shown %d/%d ms, culprit started=%s, gap %d ms)" % [
				int(om2.shown_ms), int(om2.len_ms), str(om2.started), int(om2.gap_ms),
			])
		await _reset()

	var out2_index := rows.size()
	var out2_story := await _start_story("outside_queue")
	if out2_story.is_empty():
		_check(false, "outside_queue: the story line starts before the trigger")
	else:
		await _wait_story_trigger_ms(out2_story)
		var q_trigger := _now()
		game.island.hour_hinted.emit(c.hour_hint)
		await _frames(6)
		var queued_now: bool = game.line_queue.has(c.hour_hint)
		var still_story: bool = game._voice_stream_id() == str(STORY[0])
		await _wait_closed(out2_story, int(out2_story.get("clip_len_ms", 0)) + 2500)
		var o2_shown := int(out2_story.get("shown_ms", -1))
		var o2_len := int(out2_story.get("clip_len_ms", 0))
		var o2_whole: bool = o2_shown >= o2_len - TOL_MS
		var hint_row := await _wait_row(out2_index, "hour-hint", 2000)
		var hint_gap := (int(hint_row.get("start_ms", 0)) - int(out2_story.get("end_ms", 0))) if not hint_row.is_empty() else -1
		print("MEASURE392 case=outside_queue culprit=hour-hint old_388_cue=true story=%s story_shown_ms=%d story_len_ms=%d story_whole=%s queued_at_trigger=%s playing_story_after_trigger=%s culprit_started=%s gap_after_story_end_ms=%d" % [
			str(STORY[0]), o2_shown, o2_len, str(o2_whole), str(queued_now), str(still_story),
			str(not hint_row.is_empty()), hint_gap,
		])
		_check(queued_now and still_story,
			"Outside the arc hour-hint still waits in line_queue behind the story line instead of being dropped")
		_check(o2_whole and not hint_row.is_empty() and hint_gap >= -20 and hint_gap <= 600,
			"Outside the arc the story line plays whole (%d/%d ms) and hour-hint starts %d ms after it ends" % [
				o2_shown, o2_len, hint_gap,
			])

	print("QA qa_392: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)


func _first_start_ms(from_index: int, clip: String, after_ms: int) -> int:
	for r: Dictionary in _find_rows(from_index, clip):
		if int(r.get("start_ms", 0)) >= after_ms:
			return int(r.get("start_ms", -1))
	return -1
