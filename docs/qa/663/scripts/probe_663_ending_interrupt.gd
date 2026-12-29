# Piece 663: a line that interrupts the Star Tree ending beat.
#
# Drives the real game (headless, Dummy audio) with NO forced stall:
#   E1. Max's Probe E: record a real cut line (`call-site-73fe2768`) while
#       `line-e236523d` (the Star Tree ending line) plays, invite queued and
#       Honey's after line waiting behind it. Before the fix: invite dropped,
#       ending cut and replayed. After: ending once, invite once, after once.
#   E2. the same during `_begin_ending` (`story-tree-finale` -> thanks).
#   E3. the cut line arrives while `chapter94-invite` is playing.
#   E4. the cut line arrives while Honey's after line is playing.
#   E5. a direct `_speak` caller (station lesson path) during the ending line.
#   E6. a Honey chirp (`_speak(null, caption)`) during the ending line.
#   T1. the story ending's travel cancel, ending probe shape: last lantern lit
#       in Hollow with a quiet channel, then `_pay()`; is the lantern line cut
#       when `_run_story_ending` travels to Meadow?
#   T2. the same, with a real line queued behind the lantern line.
#
# Run:
#   Godot --path godot --audio-driver Dummy --qa-no-focus-pause --headless \
#     --script docs/qa/663/scripts/probe_663_ending_interrupt.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]

var captions_seen: Array[String] = []
var after_clip := ""


func _scenario() -> void:
	await _wait_control()
	_skip_cinematic()
	await _frames(4)
	await _quiet(20.0)
	game._cancel_narration("probe663")
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = false
	game._refresh_status()
	if not is_instance_valid(game.island) or game.island.id != "meadow":
		game._travel("meadow")
		await _frames(12)
	game._cancel_narration("probe663")
	await _quiet(10.0)
	var after_text := str(game.star_finale.lines.script("key_after")[0][0]) if is_instance_valid(game.star_finale) else ""
	after_clip = str(game.star_finale.lines.clip_id(after_text)) if not after_text.is_empty() else ""
	print("PROBE663 boot island=%s ending=%s invite=%s thanks=%s finale=%s after=%s" % [
		game.island.id, str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]),
		str(game.catalog.lines.thanks[0]), str(game.catalog.lines.get("finale", game.catalog.lines.ending)[0]), after_clip])
	await _scenario_e1()
	await _scenario_e2()
	await _scenario_e3()
	await _scenario_e4()
	await _scenario_e5()
	await _scenario_e6()
	await _scenario_t1()
	await _scenario_t2()
	_complete()


func _wake() -> void:
	game._cancel_narration("probe663")
	await _quiet(10.0)
	game.progress.ended = false
	if is_instance_valid(game.star_finale):
		game.star_finale.after_spoken = false
	NarrationLog.events.clear()
	captions_seen.clear()
	game._wake_star_tree()


func _counts(tag: String, ending_clip: String, follow_clip: String, bolt_expected := 0) -> void:
	_sample_caption()
	var n_end := _play_count(ending_clip)
	var n_fol := _play_count(follow_clip)
	var n_bolt := _play_count("call-site-73fe2768")
	var i_end := _played_index(ending_clip)
	var i_fol := _played_index(follow_clip)
	var i_bolt := _played_index("call-site-73fe2768")
	var n_after := _play_count(after_clip) if not after_clip.is_empty() else 0
	var i_after := _played_index(after_clip) if not after_clip.is_empty() else -1
	print("PROBE663 %s counts first=%d follow=%d after=%d bolt=%d idx first=%d follow=%d after=%d bolt=%d" % [
		tag, n_end, n_fol, n_after, n_bolt, i_end, i_fol, i_after, i_bolt])
	print("PROBE663 %s played=%s" % [tag, str(_played_ids())])
	print("PROBE663 %s captions=%s" % [tag, str(captions_seen)])
	_check(n_end == 1, "%s: the first line plays once (%d)" % [tag, n_end])
	_check(n_fol == 1, "%s: the following line plays once (%d)" % [tag, n_fol])
	_check(i_fol > i_end and i_fol >= 0, "%s: the following line plays after the first (first %d, follow %d)" % [tag, i_end, i_fol])
	_check(n_bolt == bolt_expected, "%s: the interrupting line plays %d time(s) (%d)" % [tag, bolt_expected, n_bolt])


# --- E1: Max's Probe E, cut line while the Star Tree ending line plays ------

func _scenario_e1() -> void:
	print("PROBE663 ==== E1: cut line while the Star Tree ending line plays (no stall)")
	await _wake()
	_state("E1_playing")
	await _frames(1)
	_sample_caption()
	game._record(BOLT.duplicate())
	_state("E1_zap")
	await _frames(1)
	_state("E1_zap_f1")
	await _watch(20.0, "E1", 1.5)
	await _counts("E1", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	if not after_clip.is_empty():
		_check(_play_count(after_clip) == 1 and _played_index(after_clip) > _played_index(str(game.catalog.finale.lines.invite[0])),
			"E1: Honey's after line plays once after the invite (%d)" % _play_count(after_clip))
	_check(captions_seen.has(str(game.catalog.lines.ending[1])) and captions_seen.has(str(game.catalog.finale.lines.invite[1])),
		"E1: the ending and invite captions were shown")


# --- E2: cut line while `_begin_ending` plays story-tree-finale ------------

func _scenario_e2() -> void:
	print("PROBE663 ==== E2: cut line during _begin_ending (story-tree-finale -> thanks)")
	game._cancel_narration("probe663")
	await _quiet(10.0)
	game.progress.ended = true
	NarrationLog.events.clear()
	captions_seen.clear()
	game._begin_ending()
	_state("E2_playing")
	await _frames(1)
	_sample_caption()
	game._record(BOLT.duplicate())
	_state("E2_zap")
	await _watch(14.0, "E2", 1.5)
	await _counts("E2", str(game.catalog.lines.get("finale", game.catalog.lines.ending)[0]), str(game.catalog.lines.thanks[0]))
	_check(captions_seen.has(str(game.catalog.lines.get("finale", game.catalog.lines.ending)[1])) and captions_seen.has(str(game.catalog.lines.thanks[1])),
		"E2: the finale and thanks captions were shown")


# --- E3: cut line while chapter94-invite plays ------------------------------

func _scenario_e3() -> void:
	print("PROBE663 ==== E3: cut line while chapter94-invite plays")
	await _wake()
	var guard := Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < guard and _clip_name() != str(game.catalog.finale.lines.invite[0]):
		await physics_frame
	_state("E3_invite")
	_sample_caption()
	game._record(BOLT.duplicate())
	_state("E3_zap")
	await _watch(16.0, "E3", 1.5)
	await _counts("E3", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	if not after_clip.is_empty():
		_check(_play_count(after_clip) == 1 and _played_index(after_clip) > _played_index(str(game.catalog.finale.lines.invite[0])),
			"E3: Honey's after line plays once after the invite (%d)" % _play_count(after_clip))


# --- E4: cut line while Honey's after line plays ----------------------------

func _scenario_e4() -> void:
	print("PROBE663 ==== E4: cut line while Honey's after line plays")
	await _wake()
	var guard := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < guard and _clip_name() != after_clip:
		await physics_frame
	_state("E4_after")
	_sample_caption()
	game._record(BOLT.duplicate())
	_state("E4_zap")
	await _watch(10.0, "E4", 1.0)
	_sample_caption()
	print("PROBE663 E4 counts ending=%d invite=%d after=%d bolt=%d" % [
		_play_count(str(game.catalog.lines.ending[0])), _play_count(str(game.catalog.finale.lines.invite[0])),
		_play_count(after_clip), _play_count("call-site-73fe2768")])
	_check(_play_count(str(game.catalog.lines.ending[0])) == 1 and _play_count(str(game.catalog.finale.lines.invite[0])) == 1
		and _play_count(after_clip) == 1 and _play_count("call-site-73fe2768") == 0,
		"E4: ending, invite and after line each play once; the cut line does not play")


# --- E5: a direct _speak caller (station path) during the ending line ------

func _scenario_e5() -> void:
	print("PROBE663 ==== E5: direct _speak (station path) during the ending line")
	await _wake()
	_state("E5_playing")
	await _frames(1)
	game._speak(game.catalog.clip("call-site-73fe2768"), str(BOLT[1]))
	_state("E5_direct")
	await _watch(18.0, "E5", 1.5)
	await _counts("E5", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	if not after_clip.is_empty():
		_check(_play_count(after_clip) == 1, "E5: Honey's after line plays once (%d)" % _play_count(after_clip))


# --- E6: a Honey chirp (null clip `_speak`) during the ending line ----------

func _scenario_e6() -> void:
	print("PROBE663 ==== E6: Honey chirp (_speak with no clip) during the ending line")
	await _wake()
	_state("E6_playing")
	await _frames(1)
	game._speak(null, "Look, a butterfly!")
	_state("E6_chirp")
	await _watch(18.0, "E6", 1.5)
	await _counts("E6", str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]))
	if not after_clip.is_empty():
		_check(_play_count(after_clip) == 1, "E6: Honey's after line plays once (%d)" % _play_count(after_clip))


# --- T1: story ending travel, quiet channel (ending-probe shape) ------------

func _ready_for_hollow() -> void:
	game._cancel_narration("probe663")
	game.story_ending_active = false
	game.entered = true
	game.hud.hide_menu()
	game.explorer.set_active(true)
	game.progress.story.erase("story-ending")
	for zone_id: String in ["meadow", "grove", "falls", "peaks", "words", "cove"]:
		game.progress.story["lantern-" + zone_id] = true
	game.progress.story.erase("lantern-hollow")
	game.progress.ended = false
	game._travel("hollow")
	await _frames(12)
	await _quiet(20.0)
	game._cancel_narration("probe663")
	await _quiet(10.0)


func _scenario_t1() -> void:
	print("PROBE663 ==== T1: story ending travels from Hollow to Meadow, quiet channel")
	await _ready_for_hollow()
	game.story_ending_plays = 0
	var lantern = game.island.zone_lantern
	var hollow_clip := ""
	if is_instance_valid(lantern) and lantern.zone == "hollow":
		hollow_clip = str(IslandRuntime.ZONE_LANTERNS["hollow"]["light"][0])
	print("PROBE663 T1 lantern=%s clip=%s pre_voice=%s pre_clip=%s" % [str(is_instance_valid(lantern)), hollow_clip, str(game.voice.playing), _clip_name()])
	NarrationLog.events.clear()
	lantern._pay()
	await _frames(1)
	_state("T1_paid")
	var cut := await _watch_travel("T1", 4.6)
	print("PROBE663 T1 result cut=%s" % str(cut))
	_check(not cut.cut, "T1: the travel to Meadow cuts no line (cut=%s clip=%s at=%.2fs pos=%.2f/%.2f)" % [str(cut.cut), str(cut.clip), float(cut.at), float(cut.get("pos", 0.0)), float(cut.get("len", 0.0))])
	await _finish_story_ending()


func _scenario_t2() -> void:
	print("PROBE663 ==== T2: story ending travels from Hollow to Meadow, a line queued behind the lantern line")
	await _ready_for_hollow()
	game.story_ending_plays = 0
	var lantern = game.island.zone_lantern
	NarrationLog.events.clear()
	lantern._pay()
	await _frames(1)
	_state("T2_paid")
	# A real line arriving while the lantern line plays (a prompt or a quip).
	game._queue_or_record(BOLT.duplicate())
	_state("T2_queued")
	var cut := await _watch_travel("T2", 6.2)
	print("PROBE663 T2 result cut=%s" % str(cut))
	await _finish_story_ending()


# Watches until the ending's travel changes the island, then one more second.
# Reports whether the voice was playing when the travel landed and which clip.
func _watch_travel(tag: String, seconds: float) -> Dictionary:
	var start := Time.get_ticks_msec()
	var until := start + int(seconds * 1000.0)
	var last := ""
	var last_playing := false
	var last_clip := ""
	var last_pos := 0.0
	var last_len := 0.0
	var cut := {"cut": false, "clip": "", "at": -1.0}
	while Time.get_ticks_msec() < until:
		_sample_caption()
		var key := _state_key()
		if key != last:
			last = key
			_state("%s_t%.2f" % [tag, float(Time.get_ticks_msec() - start) / 1000.0])
		if game.island.id != "meadow":
			last_playing = game.voice.playing
			last_clip = _clip_name()
			last_pos = game.voice.get_playback_position() if game.voice.playing else 0.0
			last_len = game.voice.stream.get_length() if (game.voice.playing and game.voice.stream != null) else 0.0
		elif cut.at < 0.0:
			# A line is cut only when the clip still had more than 150 ms to run;
			# a clip at its finish edge (the clip ended during a frame hitch, the
			# wait saw voice.playing false one frame later) played whole.
			var cut_now: bool = last_playing and last_pos < last_len - 0.15
			cut = {"cut": cut_now, "clip": last_clip, "at": float(Time.get_ticks_msec() - start) / 1000.0, "pos": last_pos, "len": last_len}
			print("PROBE663 %s travel at=%.2f was_playing=%s was_clip=%s was_pos=%.2f/%.2f cut=%s now_clip=%s queued=%s line=%s" % [
				tag, float(cut.at), str(last_playing), last_clip, last_pos, last_len, str(cut_now), _clip_name(),
				_line_ids(game.queued_recording), _line_ids(game.line_queue)])
		elif Time.get_ticks_msec() - start > int((cut.at + 1.0) * 1000.0):
			break
		await physics_frame
	print("PROBE663 %s played=%s" % [tag, str(_played_ids())])
	return cut


func _finish_story_ending() -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until and game.story_ending_active:
		await physics_frame
	await _frames(2)


# --- helpers (same as the 661 probe) ----------------------------------------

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
	return "hold=%s owed=%s card=%s ct=%.2f voice=%s clip=%s queued=%s line=%s cut=%s cap='%s'" % [
		str(game.caption_hold_pending), str(game.caption_hold_owed),
		str(game.hud.caption_card.visible), float(game.hud.caption_time),
		str(game.voice.playing), _clip_name(),
		_line_ids(game.queued_recording), _line_ids(game.line_queue),
		_line_ids(game.cut_line), _caption_now().left(40)]


func _state(tag: String) -> void:
	print("PROBE663 %-16s %s" % [tag, _state_key()])


func _sample_caption() -> void:
	var text := _caption_now()
	if text != "" and (captions_seen.is_empty() or captions_seen[-1] != text):
		captions_seen.append(text)


func _watch(seconds: float, tag: String, invite_window: float) -> void:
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
