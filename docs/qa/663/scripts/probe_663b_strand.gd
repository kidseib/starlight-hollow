# Piece 663b: Max's ending-beat strand shapes (audit 663a, §2).
#
# Drives the real game (headless, Dummy audio) with NO forced stall:
#   E1.  Max's Probe E: a cut line (`call-site-73fe2768`) recorded while
#        `line-e236523d` plays. Expect ending, invite, Honey's after once each,
#        in order; bolt 0; queue empty at the end.
#   E2a. Max's E2a: a real clip (`call-site-73fe2768`) is playing when
#        `_wake_star_tree()` starts the ending line (it is cut into `cut_line`).
#        Expect the same chain: ending, invite, after once each, in order.
#   E2b. Max's E2b: a real line is already in `line_queue` ahead of Honey's
#        after line before `_wake_star_tree()`. Expect the same chain, bolt 0,
#        queue empty at the end.
#   E3.  Max's E3: a WAIT story cue (`story-festival`) recorded during the
#        ending line. Expect ending, invite, after, story-festival once each.
#   E4.  A cut line recorded while Honey's after line plays. Expect ending,
#        invite, after once each; bolt 0; queue empty.
#   E5.  Max's must-fix 2: a CUT-policy story cue (`story-festival`, no third
#        slot) recorded during the ending line must be queued, not dropped.
#   E6.  A cut line recorded while `chapter94-invite` plays.
#   E7.  A Honey chirp (`_speak(null, caption)`) during the ending line.
#
# Run:
#   Godot --path godot --audio-driver Dummy --qa-no-focus-pause --headless \
#     --script docs/qa/663/scripts/probe_663b_strand.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]
const STORY := "story-festival"
const STORY_CAPTION := "The lanterns of every island wake together."

var captions_seen: Array[String] = []
var after_clip := ""


func _scenario() -> void:
	await _wait_control()
	_skip_cinematic()
	await _frames(4)
	await _quiet(20.0)
	game._cancel_narration("probe663b")
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = false
	game._refresh_status()
	if not is_instance_valid(game.island) or game.island.id != "meadow":
		game._travel("meadow")
		await _frames(12)
	game._cancel_narration("probe663b")
	await _quiet(10.0)
	var after_text := str(game.star_finale.lines.script("key_after")[0][0]) if is_instance_valid(game.star_finale) else ""
	after_clip = str(game.star_finale.lines.clip_id(after_text)) if not after_text.is_empty() else ""
	print("PROBE663B boot island=%s ending=%s invite=%s thanks=%s finale=%s after=%s story=%s" % [
		game.island.id, str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]),
		str(game.catalog.lines.thanks[0]), str(game.catalog.lines.get("finale", game.catalog.lines.ending)[0]),
		after_clip, str(game.catalog.clip(STORY) != null)])
	await _scenario_e1()
	await _scenario_e2a()
	await _scenario_e2b()
	await _scenario_e3()
	await _scenario_e4()
	await _scenario_e5()
	await _scenario_e6()
	await _scenario_e7()
	_complete()


func _reset_beat() -> void:
	game._cancel_narration("probe663b")
	await _quiet(10.0)
	game.progress.ended = false
	if is_instance_valid(game.star_finale):
		game.star_finale.after_spoken = false
	NarrationLog.events.clear()
	captions_seen.clear()


func _wake() -> void:
	await _reset_beat()
	game._wake_star_tree()


func _counts(tag: String, ending_clip: String, follow_clip: String, bolt_expected := 0) -> void:
	_sample_caption()
	var n_end := _play_count(ending_clip)
	var n_fol := _play_count(follow_clip)
	var n_bolt := _play_count("call-site-73fe2768")
	var i_end := _played_index(ending_clip)
	var i_fol := _played_index(follow_clip)
	var n_after := _play_count(after_clip) if not after_clip.is_empty() else 0
	var i_after := _played_index(after_clip) if not after_clip.is_empty() else -1
	var state := _state_key()
	print("PROBE663B %s counts ending=%d invite=%d after=%d bolt=%d idx ending=%d invite=%d after=%d" % [
		tag, n_end, n_fol, n_after, n_bolt, i_end, i_fol, i_after])
	print("PROBE663B %s played=%s" % [tag, str(_played_ids())])
	print("PROBE663B %s end_state %s" % [tag, state])
	_check(n_end == 1, "%s: the ending line plays once (%d)" % [tag, n_end])
	_check(n_fol == 1, "%s: the invite plays once (%d)" % [tag, n_fol])
	_check(n_after == 1, "%s: Honey's after line plays once (%d)" % [tag, n_after])
	_check(i_end >= 0 and i_fol > i_end and i_after > i_fol, "%s: order ending, invite, after (idx %d, %d, %d)" % [tag, i_end, i_fol, i_after])
	_check(n_bolt == bolt_expected, "%s: the interrupting line plays %d time(s) (%d)" % [tag, bolt_expected, n_bolt])
	if bolt_expected > 0:
		# E2a puts a real clip on the channel before the wake: it is heard once,
		# cut by the ending line, and never replayed after the beat.
		_check(_played_index("call-site-73fe2768") < i_end, "%s: the pre-existing clip plays only before the ending line (%d < %d)" % [tag, _played_index("call-site-73fe2768"), i_end])
	_check(not game.voice.playing and game.queued_recording.is_empty() and game.line_queue.is_empty() and game.cut_line.is_empty(),
		"%s: the channel is quiet and the queues are empty at the end (%s)" % [tag, state])


func _check_story_after(tag: String, expect_played: bool) -> void:
	var n := _play_count(STORY)
	var i_s := _played_index(STORY)
	var i_a := _played_index(after_clip)
	print("PROBE663B %s story=%d idx=%d after_idx=%d" % [tag, n, i_s, i_a])
	if expect_played:
		_check(n == 1, "%s: %s plays once (%d)" % [tag, STORY, n])
		_check(i_s > i_a and i_a >= 0, "%s: %s plays after Honey's after line (%d > %d)" % [tag, STORY, i_s, i_a])
	else:
		_check(n == 0, "%s: %s does not play (%d)" % [tag, STORY, n])


# --- E1: Max's Probe E: cut line while the ending line plays ----------------

func _scenario_e1() -> void:
	print("PROBE663B ==== E1: cut line while the Star Tree ending line plays (no stall)")
	await _wake()
	_state("E1_playing")
	await _frames(1)
	game._record(BOLT.duplicate())
	_state("E1_zap")
	await _frames(1)
	await _watch(20.0, "E1")
	await _counts("E1", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))


# --- E2a: Max's E2a: a real clip is playing when the ending line starts -----

func _scenario_e2a() -> void:
	print("PROBE663B ==== E2a: a real clip plays when _wake_star_tree starts the ending line")
	await _reset_beat()
	game._record(BOLT.duplicate())
	await _frames(1)
	_state("E2a_bolt")
	game._wake_star_tree()
	_state("E2a_wake")
	await _watch(22.0, "E2a")
	# The bolt was on the channel before the wake, so it is heard once (cut by
	# the ending line) and must not be replayed: bolt_expected = 1, before ending.
	await _counts("E2a", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]), 1)


# --- E2b: Max's E2b: a real line is queued ahead of Honey's after line ------

func _scenario_e2b() -> void:
	print("PROBE663B ==== E2b: a real line is already queued ahead of Honey's after line")
	await _reset_beat()
	game._queue_line(BOLT.duplicate())
	_state("E2b_queued")
	game._wake_star_tree()
	_state("E2b_wake")
	await _watch(22.0, "E2b")
	await _counts("E2b", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))


# --- E3: Max's E3: a WAIT story cue during the ending line ------------------

func _scenario_e3() -> void:
	print("PROBE663B ==== E3: WAIT story cue (%s) recorded during the ending line" % STORY)
	await _wake()
	_state("E3_playing")
	await _frames(1)
	game._record([STORY, STORY_CAPTION, true])
	_state("E3_story")
	await _watch(26.0, "E3")
	await _counts("E3", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	_check_story_after("E3", true)


# --- E4: a cut line while Honey's after line plays --------------------------

func _scenario_e4() -> void:
	print("PROBE663B ==== E4: cut line while Honey's after line plays")
	await _wake()
	var guard := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < guard and _clip_name() != after_clip:
		await physics_frame
	_state("E4_after")
	game._record(BOLT.duplicate())
	_state("E4_zap")
	await _watch(22.0, "E4")
	await _counts("E4", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))


# --- E5: Max's must-fix 2: a CUT story cue during the ending line -----------

func _scenario_e5() -> void:
	print("PROBE663B ==== E5: CUT-policy story cue (%s) recorded during the ending line" % STORY)
	await _wake()
	_state("E5_playing")
	await _frames(1)
	game._record([STORY, STORY_CAPTION])
	_state("E5_story")
	await _watch(26.0, "E5")
	await _counts("E5", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	_check_story_after("E5", true)


# --- E6: a cut line while chapter94-invite plays ----------------------------

func _scenario_e6() -> void:
	print("PROBE663B ==== E6: cut line while chapter94-invite plays")
	await _wake()
	var guard := Time.get_ticks_msec() + 14000
	while Time.get_ticks_msec() < guard and _clip_name() != str(game.catalog.finale.lines.invite[0]):
		await physics_frame
	_state("E6_invite")
	game._record(BOLT.duplicate())
	_state("E6_zap")
	await _watch(20.0, "E6")
	await _counts("E6", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))


# --- E7: a Honey chirp during the ending line -------------------------------

func _scenario_e7() -> void:
	print("PROBE663B ==== E7: Honey chirp (_speak with no clip) during the ending line")
	await _wake()
	_state("E7_playing")
	await _frames(1)
	game._speak(null, "Look, a butterfly!")
	_state("E7_chirp")
	await _watch(20.0, "E7")
	await _counts("E7", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))


# --- helpers ----------------------------------------------------------------

func _quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() \
				and game.queued_recording.is_empty() and game.cut_line.is_empty() \
				and not game.caption_hold_pending and not game.caption_hold_owed:
			break
		await physics_frame
	await _frames(2)


func _line_ids(v: Variant) -> String:
	if not (v is Array) or (v as Array).is_empty():
		return "[]"
	var a: Array = v
	if a[0] is Array:
		var parts: Array[String] = []
		for item in a:
			if item is Array and not item.is_empty():
				parts.append(str(item[0]))
		return str(parts)
	return "[%s]" % str(a[0])


func _clip_name() -> String:
	if game.voice != null and game.voice.stream != null:
		return game.voice.stream.resource_path.get_file().get_basename()
	return ""


func _caption_now() -> String:
	if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption):
		return str(game.hud.caption.text)
	return ""


func _state_key() -> String:
	return "hold=%s voice=%s clip=%s queued=%s line=%s cut=%s cap='%s'" % [
		str(game.caption_hold_pending), str(game.voice.playing), _clip_name(),
		_line_ids(game.queued_recording), _line_ids(game.line_queue),
		_line_ids(game.cut_line), _caption_now().left(40)]


func _state(tag: String) -> void:
	print("PROBE663B %-12s %s" % [tag, _state_key()])


func _sample_caption() -> void:
	var text := _caption_now()
	if text != "" and (captions_seen.is_empty() or captions_seen[-1] != text):
		captions_seen.append(text)


func _watch(seconds: float, tag: String) -> void:
	var start := Time.get_ticks_msec()
	var until := start + int(seconds * 1000.0)
	var last := ""
	var saw_quiet := false
	while Time.get_ticks_msec() < until:
		_sample_caption()
		var key := _state_key()
		if key != last:
			last = key
			_state("%s_t%.2f" % [tag, float(Time.get_ticks_msec() - start) / 1000.0])
		var quiet: bool = not game.voice.playing and game.line_queue.is_empty() \
			and game.queued_recording.is_empty() and game.cut_line.is_empty() \
			and not game.caption_hold_pending and not game.caption_hold_owed
		if quiet:
			if not saw_quiet:
				saw_quiet = true
				until = mini(until, Time.get_ticks_msec() + 600)
		else:
			saw_quiet = false
		await physics_frame


func _played_ids() -> Array[String]:
	var out: Array[String] = []
	for ev in NarrationLog.events:
		if str(ev.get("status", "")) == "playing":
			out.append(str(ev.get("id", "")))
	return out


func _play_count(clip_id: String) -> int:
	var n := 0
	for id in _played_ids():
		if id == clip_id + ".ogg":
			n += 1
	return n


func _played_index(clip_id: String) -> int:
	return _played_ids().find(clip_id + ".ogg")
