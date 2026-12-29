# Piece 661: the ending under a forced frame stall.
#
# Drives the real game (headless, Dummy audio) through three ending moments:
#   A. the Star Tree wake (`_wake_star_tree`: ending line -> invite -> Honey's
#      after line);
#   B. `_begin_ending` (`story-tree-finale` -> thanks);
#   C. the seven-lantern story ending (`_begin_story_ending`: Moss -> Paper
#      Boat one -> Paper Boat two -> closing card -> title);
#   D. a pause (`_pause`, then `_enter`) during the Star Tree wake's ending
#      line: the pause card holds the voice, resume plays on, no line is lost.
#
# In each one a busy wait of STALL_MS blocks the main thread during the first
# line, so that line's voice clip ends during the stall while its caption has
# most of its timer left (the 657/659 condition). The probe then reads the hold,
# the two queues and the caption, and watches what is played in order.
#
# If the hold parked a queued ending line, the probe does what a child's zap
# does: it records a real short line (`call-site-73fe2768`) on the next frame,
# and reports whether the parked line still plays.
#
# Run:
#   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
#     --script docs/qa/661/scripts/probe_661_ending_stall.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const STALL_MS := 5000
const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]

var captions_seen: Array[String] = []


func _scenario() -> void:
	await _wait_control()
	_skip_cinematic()
	await _frames(4)
	await _quiet(20.0)
	game._cancel_narration("probe661")
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = false
	game._refresh_status()
	if not is_instance_valid(game.island) or game.island.id != "meadow":
		game._travel("meadow")
		await _frames(12)
	game._cancel_narration("probe661")
	await _quiet(10.0)
	print("PROBE661 boot island=%s ending_clip=%s invite_clip=%s thanks_clip=%s finale_clip=%s star_finale=%s" % [
		game.island.id if is_instance_valid(game.island) else "-",
		str(game.catalog.lines.ending[0]), str(game.catalog.finale.lines.invite[0]),
		str(game.catalog.lines.thanks[0]),
		str(game.catalog.lines.get("finale", game.catalog.lines.ending)[0]),
		str(is_instance_valid(game.star_finale) and game.star_finale.stage >= 1),
	])
	await _scenario_invite()
	await _scenario_thanks()
	await _scenario_story()
	await _scenario_pause()
	_complete()


# --- A: the Star Tree wake: ending -> invite -> Honey's after line ----------

func _scenario_invite() -> void:
	print("PROBE661 ==== A: Star Tree wake (ending -> invite -> after line)")
	var ending_line: Array = game.catalog.lines.ending
	var invite_line: Array = game.catalog.finale.lines.invite
	var ending_text := str(ending_line[1])
	var invite_text := str(invite_line[1])
	var ending_clip := str(ending_line[0])
	var invite_clip := str(invite_line[0])
	var after_text := ""
	if is_instance_valid(game.star_finale) and not game.star_finale.lines.script("key_after").is_empty():
		after_text = str(game.star_finale.lines.script("key_after")[0][0])
	NarrationLog.events.clear()
	captions_seen.clear()
	game.progress.ended = false
	game._wake_star_tree()
	_state("A_wake")
	await _frames(1)
	_sample_caption()
	_stall("A")
	await _frames(1)
	_state("A_stall_f1")
	await _frames(1)
	_state("A_stall_f2")
	_sample_caption()
	var parked: bool = game.caption_hold_pending or game.caption_hold_owed
	print("PROBE661 A parked_by_hold=%s (hold=%s owed=%s queued=%s line=%s)" % [
		str(parked), str(game.caption_hold_pending), str(game.caption_hold_owed),
		_line_ids(game.queued_recording), _line_ids(game.line_queue)])
	if parked:
		print("PROBE661 A child_zap=call-site-73fe2768 (the parked line is exposed)")
		game._record(BOLT.duplicate())
		_state("A_zap")
	await _watch(12.0, "A", 1.5)
	_sample_caption()
	print("PROBE661 A captions=%s" % str(captions_seen))
	print("PROBE661 A played=%s" % str(_played_ids()))
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(str(game.star_finale.lines.clip_id(after_text))) if not after_text.is_empty() else 0
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_after := _played_index(str(game.star_finale.lines.clip_id(after_text))) if not after_text.is_empty() else -1
	print("PROBE661 A counts ending=%d invite=%d after=%d idx ending=%d invite=%d after=%d" % [
		n_end, n_inv, n_after, i_end, i_inv, i_after])
	_check(n_end == 1, "A: the ending line plays once (%d)" % n_end)
	_check(n_inv == 1, "A: the invite line plays once (%d)" % n_inv)
	_check(i_inv > i_end and i_inv >= 0, "A: the invite plays after the ending (ending %d, invite %d)" % [i_end, i_inv])
	if not after_text.is_empty():
		_check(n_after == 1 and i_after > i_inv, "A: Honey's after line plays once after the invite (count %d, idx %d)" % [n_after, i_after])
	_check(captions_seen.has(ending_text) and captions_seen.has(invite_text), "A: the ending and invite captions were shown")
	_check(not parked, "A: the hold does not park the ending's queued invite line")
	await _quiet(10.0)


# --- B: `_begin_ending`: story-tree-finale -> thanks ------------------------

func _scenario_thanks() -> void:
	print("PROBE661 ==== B: _begin_ending (story-tree-finale -> thanks)")
	game._cancel_narration("probe661")
	await _quiet(10.0)
	var finale_line: Array = game.catalog.lines.get("finale", game.catalog.lines.ending)
	var thanks_line: Array = game.catalog.lines.thanks
	var finale_text := str(finale_line[1])
	var thanks_text := str(thanks_line[1])
	var finale_clip := str(finale_line[0])
	var thanks_clip := str(thanks_line[0])
	game.progress.ended = true
	NarrationLog.events.clear()
	captions_seen.clear()
	game._begin_ending()
	_state("B_begin")
	await _frames(1)
	_sample_caption()
	_stall("B")
	await _frames(1)
	_state("B_stall_f1")
	await _frames(1)
	_state("B_stall_f2")
	_sample_caption()
	var parked: bool = game.caption_hold_pending or game.caption_hold_owed
	print("PROBE661 B parked_by_hold=%s (hold=%s owed=%s queued=%s line=%s)" % [
		str(parked), str(game.caption_hold_pending), str(game.caption_hold_owed),
		_line_ids(game.queued_recording), _line_ids(game.line_queue)])
	if parked:
		print("PROBE661 B child_zap=call-site-73fe2768 (the parked line is exposed)")
		game._record(BOLT.duplicate())
		_state("B_zap")
	await _watch(12.0, "B", 1.5)
	_sample_caption()
	print("PROBE661 B captions=%s" % str(captions_seen))
	print("PROBE661 B played=%s" % str(_played_ids()))
	var n_fin := _play_count(finale_clip)
	var n_thanks := _play_count(thanks_clip)
	var i_fin := _played_index(finale_clip)
	var i_thanks := _played_index(thanks_clip)
	print("PROBE661 B counts finale=%d thanks=%d idx finale=%d thanks=%d" % [n_fin, n_thanks, i_fin, i_thanks])
	_check(n_fin == 1, "B: the finale line plays once (%d)" % n_fin)
	_check(n_thanks == 1, "B: the thanks line plays once (%d)" % n_thanks)
	_check(i_thanks > i_fin and i_thanks >= 0, "B: the thanks plays after the finale (finale %d, thanks %d)" % [i_fin, i_thanks])
	_check(captions_seen.has(finale_text) and captions_seen.has(thanks_text), "B: the finale and thanks captions were shown")
	_check(not parked, "B: the hold does not park the ending's queued thanks line")
	await _quiet(10.0)


# --- C: the seven-lantern story ending, stalled on Moss's line -------------

func _scenario_story() -> void:
	print("PROBE661 ==== C: story ending (_begin_story_ending, stalled on moss-ending)")
	game._cancel_narration("probe661")
	await _quiet(10.0)
	game.progress.story.erase("story-ending")
	var moss_text := "I came. You kept a light on for me."
	var one_text := "I am free! The dark has let me go."
	var two_text := "I will sail home across the stars. Thank you!"
	NarrationLog.events.clear()
	captions_seen.clear()
	var saw_hold := false
	var stall_done := false
	var card_seen := false
	var title_seen := false
	game._begin_story_ending("probe661")
	var until := Time.get_ticks_msec() + 45000
	var last_key := ""
	while Time.get_ticks_msec() < until:
		_sample_caption()
		if game.caption_hold_pending or game.caption_hold_owed:
			saw_hold = true
		if is_instance_valid(game.hud) and game.hud.ending_card_open():
			card_seen = true
		if not stall_done and is_instance_valid(game.hud) and game.hud.caption.text == moss_text:
			await _frames(1)
			_stall("C")
			stall_done = true
			await _frames(1)
			_state("C_stall_f1")
			await _frames(1)
			_state("C_stall_f2")
		if stall_done and not game.story_ending_active and is_instance_valid(game.hud) and game.hud.start_card.visible:
			title_seen = true
			break
		var key := _state_key()
		if key != last_key and stall_done:
			last_key = key
			_state("C_t")
		await physics_frame
	_sample_caption()
	print("PROBE661 C saw_hold=%s stall_done=%s card=%s title=%s" % [str(saw_hold), str(stall_done), str(card_seen), str(title_seen)])
	print("PROBE661 C captions=%s" % str(captions_seen))
	print("PROBE661 C played=%s" % str(_played_ids()))
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE661 C counts moss=%d one=%d two=%d idx moss=%d one=%d two=%d" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(stall_done, "C: the stall landed inside Moss's line")
	_check(n_moss == 1 and n_one == 1 and n_two == 1, "C: each ending line plays once (moss %d, boat one %d, boat two %d)" % [n_moss, n_one, n_two])
	_check(i_moss >= 0 and i_one > i_moss and i_two > i_one, "C: the lines play in order (moss %d, one %d, two %d)" % [i_moss, i_one, i_two])
	_check(captions_seen.has(moss_text) and captions_seen.has(one_text) and captions_seen.has(two_text), "C: all three ending captions were shown")
	_check(not saw_hold, "C: the hold never armed during the story ending")
	_check(card_seen and title_seen, "C: the closing card shows and the title comes back (card %s, title %s)" % [str(card_seen), str(title_seen)])


# --- D: a pause during the ending line --------------------------------------

func _scenario_pause() -> void:
	print("PROBE661 ==== D: pause during the ending line")
	# Scenario C ended at the title card (`_return_to_title_from_ending` sets
	# `entered = false`). Put the game back in play so the resume path is the
	# ordinary pause resume (`_enter` clears `stream_paused` and returns).
	game.entered = true
	game.hud.hide_menu()
	game.explorer.set_active(true)
	game._cancel_narration("probe661")
	await _quiet(10.0)
	var ending_line: Array = game.catalog.lines.ending
	var invite_line: Array = game.catalog.finale.lines.invite
	var ending_text := str(ending_line[1])
	var invite_text := str(invite_line[1])
	var ending_clip := str(ending_line[0])
	var invite_clip := str(invite_line[0])
	NarrationLog.events.clear()
	captions_seen.clear()
	game.progress.ended = false
	game._wake_star_tree()
	await _frames(1)
	_sample_caption()
	game._pause()
	await _frames(2)
	_state("D_paused")
	var paused_ct: float = float(game.hud.caption_time)
	var paused_ok: bool = not game.explorer.active and game.voice.stream_paused and not game.caption_hold_pending and not game.caption_hold_owed
	var guide_under_pause := false
	var pause_t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - pause_t0 < 1500:
		if game.voice.playing:
			guide_under_pause = true
		await physics_frame
	_state("D_during_pause")
	var frozen: bool = absf(float(game.hud.caption_time) - paused_ct) < 0.01
	game._enter()
	await _frames(2)
	_state("D_resumed")
	await _watch(14.0, "D", 1.5)
	_sample_caption()
	print("PROBE661 D captions=%s" % str(captions_seen))
	print("PROBE661 D played=%s" % str(_played_ids()))
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	print("PROBE661 D counts ending=%d invite=%d idx ending=%d invite=%d" % [n_end, n_inv, i_end, i_inv])
	_check(paused_ok and frozen, "D: pause holds the voice and the caption still (active=%s paused=%s hold=%s owed=%s frozen=%s)" % [str(game.explorer.active), str(game.voice.stream_paused), str(game.caption_hold_pending), str(game.caption_hold_owed), str(frozen)])
	_check(not guide_under_pause, "D: nothing speaks under the pause card")
	_check(n_end == 1 and n_inv == 1, "D: the ending and invite still play once each (ending %d, invite %d)" % [n_end, n_inv])
	_check(i_end == 0 and i_inv == 1, "D: the invite still plays after the ending (ending %d, invite %d)" % [i_end, i_inv])
	_check(captions_seen.has(ending_text) and captions_seen.has(invite_text), "D: the ending and invite captions were shown")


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
	return "hold=%s owed=%s card=%s ct=%.2f voice=%s clip=%s queued=%s line=%s cap='%s'" % [
		str(game.caption_hold_pending), str(game.caption_hold_owed),
		str(game.hud.caption_card.visible), float(game.hud.caption_time),
		str(game.voice.playing), _clip_name(),
		_line_ids(game.queued_recording), _line_ids(game.line_queue),
		_caption_now().left(46)]


func _state(tag: String) -> void:
	print("PROBE661 %-16s %s" % [tag, _state_key()])


func _stall(tag: String) -> void:
	_state(tag + "_before_stall")
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < STALL_MS:
		pass
	print("PROBE661 %s_stalled ms=%d" % [tag, Time.get_ticks_msec() - t0])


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
				var quiet_at := Time.get_ticks_msec()
				# keep watching a little in case a late line lands
				until = mini(until, quiet_at + 600)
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
