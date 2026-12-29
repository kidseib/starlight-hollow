# Piece 674: the ending-interrupt overlap probe.
#
# Runs every overlap case from the 674 must-fix list on the real game, with
# NO forced stall, and prints which lines played and how many times:
#   O1  no stall: the tree wake beat alone, then the story ending alone (meadow)
#   O2a a real clip playing when the wake beat takes the channel
#   O2b a real clip playing when the story ending starts (it plays whole first)
#   O3  a line queued ahead of Honey's after line (CUT bolt + story cue before
#       the wake; a second story cue during the ending line keeps arrival order)
#   O4a the wake beat and the story ending asked on the same frame
#   O4b a key turn in flight when the story ending starts (turn_at countdown;
#       the tree wakes when the turn line ends)
#   O4c a 9 s pause during the key's turn line (longer than the turn_at cap; the tree does not wake and no line
#       starts under the pause card)
#   O5  a key zapped after the ending's travel to Meadow (the real relit start
#       from Hollow: turn() and the zapped signal at the key once the child is
#       home, then the key is live again after the title)
#   O6  a pause during the ending line (nothing advances under the pause card)
#   O7  a CUT story cue during the beat and during the story ending (queued,
#       played once after the ending's own lines, arrival order kept)
#   O8  a pause in the gap between story shots (no ending line starts or speaks
#       under the pause card)
#
# Every check: no ending line dropped, none played twice or replayed, each line
# once in order, the queues empty when the ending settles, nothing spoken after
# the title.
#
# Run:
#   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
#     --script docs/qa/674/scripts/probe_ending_overlap.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]
const FESTIVAL := ["story-festival", "The lanterns of every island wake together."]
const FESTIVAL_THANKS := ["story-festival-thanks", "Thank you, explorer. Come back whenever you like. The lanterns will wait for you."]

var ending_clip := ""
var invite_clip := ""
var after_clip := ""
var moss_text := ""
var one_text := ""
var two_text := ""


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	await _reload_game()
	ending_clip = str(game.catalog.lines.ending[0])
	invite_clip = str(game.catalog.finale.lines.invite[0])
	if is_instance_valid(game.star_finale):
		var pool: Array = game.star_finale.lines.script("key_after")
		if not pool.is_empty():
			after_clip = str(game.star_finale.lines.clip_id(String(pool[0][0])))
	moss_text = str(game.STORY_ENDING_LINES[0][1])
	one_text = str(game.STORY_ENDING_LINES[1][1])
	two_text = str(game.STORY_ENDING_LINES[2][1])
	print("PROBE674 boot audio_driver=%s ending=%s invite=%s after=%s moss=%s boat1=%s boat2=%s" % [
		AudioServer.get_driver_name(), ending_clip, invite_clip, after_clip,
		"moss-ending", "boat-ending-one", "boat-ending-two"])
	await _o1_no_stall()
	await _o2a_clip_at_beat_entry()
	await _o2b_clip_at_story_start()
	await _o3_queued_ahead_of_after()
	await _o4a_wake_then_story_same_frame()
	await _o4b_turn_in_flight_then_story()
	await _o4c_pause_during_turn_line()
	await _o5_key_zapped_after_travel()
	await _o6_pause_during_ending_line()
	await _o7_cut_story_cues()
	await _o8_pause_in_story_gap()
	_complete()


# --- O1: no stall -----------------------------------------------------------

func _o1_no_stall() -> void:
	print("PROBE674 ==== O1a: no stall - the tree wake beat alone")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._wake_star_tree()
	await _wait_beat_done(25000)
	await _quiet(4.0)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	print("PROBE674 O1a played=%s" % str(_played_ids()))
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_end >= 0 and i_inv > i_end and i_aft > i_inv,
		"O1a wake beat: ending, invite, after once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(_queues_empty(), "O1a wake beat: queues empty after it settles (%s)" % _queue_state())

	print("PROBE674 ==== O1b: no stall - the story ending alone in the meadow")
	await _start_story_meadow("probe674_nostall")
	game._begin_story_ending("probe674_nostall")
	var title_seen := await _wait_title(60000)
	await _frames(2)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O1b played=%s title=%s" % [str(_played_ids()), str(title_seen)])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"O1b story ending: moss, boat one, boat two once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(game.story_ending_plays == 1 and title_seen and _queues_empty(),
		"O1b story ending: starts once, card and title return, queues empty (plays %d, title %s, %s)" % [game.story_ending_plays, str(title_seen), _queue_state()])


# --- O2a: a real clip playing at the wake beat entry ------------------------

func _o2a_clip_at_beat_entry() -> void:
	print("PROBE674 ==== O2a: a real clip playing when the wake beat takes the channel")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._record(BOLT.duplicate())
	await _frames(1)
	var bolt_playing: bool = game.voice.playing and _clip_name() == "call-site-73fe2768"
	game._wake_star_tree()
	await _wait_beat_done(25000)
	await _quiet(4.0)
	var n_bolt := _play_count("call-site-73fe2768")
	var i_bolt := _played_index("call-site-73fe2768")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	print("PROBE674 O2a played=%s bolt_playing=%s cut_empty=%s" % [str(_played_ids()), str(bolt_playing), str(game.cut_line.is_empty())])
	_check(bolt_playing and n_bolt == 1 and i_bolt >= 0 and i_bolt < i_end,
		"O2a the clip playing at entry is heard once before the ending and never replayed (bolt %d idx %d, ending idx %d)" % [n_bolt, i_bolt, i_end])
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_inv > i_end and i_aft > i_inv,
		"O2a ending, invite, after once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(game.cut_line.is_empty() and _queues_empty(),
		"O2a no cut kept and queues empty (%s, %s)" % [str(game.cut_line), _queue_state()])


# --- O2b: a real clip playing at the story ending start ---------------------

func _o2b_clip_at_story_start() -> void:
	print("PROBE674 ==== O2b: a real clip playing when the story ending starts")
	await _start_story_meadow("probe674_storyclip")
	game._record(BOLT.duplicate())
	await _frames(1)
	var bolt_playing: bool = game.voice.playing and _clip_name() == "call-site-73fe2768"
	game._begin_story_ending("probe674_storyclip")
	var clip_whole := false
	var guard := Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < guard:
		if not game.voice.playing and game.ending_owner == "story":
			var st: AudioStream = game.voice.stream
			if st != null and game.voice.get_playback_position() >= 0.0 and _played_ids().has("call-site-73fe2768.ogg"):
				clip_whole = true
				break
		await physics_frame
	var title_seen := await _wait_title(60000)
	await _frames(2)
	var n_bolt := _play_count("call-site-73fe2768")
	var i_bolt := _played_index("call-site-73fe2768")
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O2b played=%s bolt_playing=%s title=%s" % [str(_played_ids()), str(bolt_playing), str(title_seen)])
	_check(bolt_playing and clip_whole and n_bolt == 1 and i_bolt >= 0 and i_bolt < i_moss,
		"O2b the clip playing at the story start plays whole once before moss (bolt %d idx %d, whole %s, moss idx %d)" % [n_bolt, i_bolt, str(clip_whole), i_moss])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_one > i_moss and i_two > i_one,
		"O2b moss, boat one, boat two once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(title_seen and _queues_empty(), "O2b card and title return, queues empty (title %s, %s)" % [str(title_seen), _queue_state()])


# --- O3: a line queued ahead of Honey's after line --------------------------

func _o3_queued_ahead_of_after() -> void:
	print("PROBE674 ==== O3: a line queued ahead of Honey's after line")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._queue_line(BOLT.duplicate())
	game._queue_line(FESTIVAL.duplicate())
	game._wake_star_tree()
	await _frames(1)
	game._record(FESTIVAL_THANKS.duplicate())
	await _wait_beat_done(25000)
	await _quiet(4.0)
	var n_bolt := _play_count("call-site-73fe2768")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var n_fest := _play_count("story-festival")
	var n_thanks := _play_count("story-festival-thanks")
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	var i_fest := _played_index("story-festival")
	var i_thanks := _played_index("story-festival-thanks")
	print("PROBE674 O3 played=%s" % str(_played_ids()))
	_check(n_bolt == 0, "O3 the CUT non-story line already queued is dropped (%d)" % n_bolt)
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_end >= 0 and i_inv > i_end and i_aft > i_inv,
		"O3 ending, invite, after once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(n_fest == 1 and n_thanks == 1 and i_fest > i_aft and i_thanks > i_fest,
		"O3 both story cues play once each after the ending's lines, arrival order kept (festival %d idx %d, thanks %d idx %d, after idx %d)" % [n_fest, i_fest, n_thanks, i_thanks, i_aft])
	_check(_queues_empty(), "O3 queues empty (%s)" % _queue_state())


# --- O4a: the wake beat and the story ending on the same frame --------------

func _o4a_wake_then_story_same_frame() -> void:
	print("PROBE674 ==== O4a: the wake beat and the story ending asked on the same frame")
	await _start_story_meadow("probe674_sameframe")
	game._wake_star_tree()
	game._begin_story_ending("probe674_sameframe")
	var card_seen := false
	var title_seen := false
	var until := Time.get_ticks_msec() + 70000
	while Time.get_ticks_msec() < until:
		if game.hud.ending_card_open():
			card_seen = true
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	await _frames(2)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O4a played=%s title=%s" % [str(_played_ids()), str(title_seen)])
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_end >= 0 and i_inv > i_end and i_aft > i_inv,
		"O4a wake beat lines once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss > i_aft and i_one > i_moss and i_two > i_one,
		"O4a story shots once each in order after Honey's after line (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(game.story_ending_plays == 1 and title_seen and _queues_empty(),
		"O4a starts once, card and title return, queues empty (plays %d, title %s, %s)" % [game.story_ending_plays, str(title_seen), _queue_state()])


# --- O4b: a key turn in flight when the story ending starts -----------------

func _o4b_turn_in_flight_then_story() -> void:
	print("PROBE674 ==== O4b: a key turn in flight when the story ending starts")
	await _back_to_play()
	await _reset_beat()
	_clean_story_flags()
	game.story_ending_plays = 0
	var sf = game.star_finale
	sf.stage = 3
	sf.locked = false
	sf._refresh_target()
	game._set_ending_key_lock(false)
	await _frames(1)
	NarrationLog.events.clear()
	sf.turn()
	await _frames(1)
	var turn_playing: bool = sf.stage == 4 and _play_count("event-key-turn") == 1
	game._begin_story_ending("probe674_inflight")
	var card_seen := false
	var title_seen := false
	var until := Time.get_ticks_msec() + 70000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.hud) and game.hud.ending_card_open():
			card_seen = true
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	var title_at := Time.get_ticks_msec()
	await _seconds(4.0)
	var after_title: Array[String] = []
	for ev in NarrationLog.events:
		if str(ev.get("status", "")) == "playing" and int(ev.get("time", 0)) > title_at:
			after_title.append(str(ev.get("id", "")))
	var n_turn := _play_count("event-key-turn")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_turn := _played_index("event-key-turn")
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O4b played=%s title=%s after_title=%s key_stage=%d locked=%s" % [
		str(_played_ids()), str(title_seen), str(after_title), sf.stage, str(sf.locked)])
	_check(turn_playing and n_turn == 1 and n_end == 1 and n_inv == 1 and n_aft == 1 and i_turn >= 0 and i_end > i_turn and i_inv > i_end and i_aft > i_inv,
		"O4b the wake beat is not lost: the turn line, then ending, invite, after once each in order (turn %d, ending %d, invite %d, after %d, idx %d/%d/%d/%d)" % [n_turn, n_end, n_inv, n_aft, i_turn, i_end, i_inv, i_aft])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss > i_aft and i_one > i_moss and i_two > i_one,
		"O4b the story shots once each in order after the wake beat (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(title_seen and after_title.is_empty() and sf.stage == 5 and not sf.locked and _queues_empty(),
		"O4b the ending settled in play, nothing speaks after the title, the key is spent and the queues are empty (title %s, after title %s, stage %d, locked %s, %s)" % [str(title_seen), str(after_title), sf.stage, str(sf.locked), _queue_state()])


# --- O4c: a pause during the key's turn line, before the tree wakes ---------

func _o4c_pause_during_turn_line() -> void:
	print("PROBE674 ==== O4c: a pause during the key's turn line, before the tree wakes")
	await _back_to_play()
	await _reset_beat()
	_clean_story_flags()
	game.story_ending_plays = 0
	var sf = game.star_finale
	sf.stage = 3
	sf.locked = false
	if not is_instance_valid(sf.player):
		sf.player = game.explorer
	sf._refresh_target()
	game._set_ending_key_lock(false)
	await _frames(1)
	NarrationLog.events.clear()
	sf.turn()
	await _frames(2)
	game._pause()
	await _frames(2)
	var paused_ok: bool = not game.explorer.active and sf.stage == 4
	var spoke_under_pause := false
	var woke_under_pause := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 9200:
		if sf.stage != 4 or game.progress.ended:
			woke_under_pause = true
		if _play_count(ending_clip) > 0 or _played_ids().size() != 1:
			spoke_under_pause = true
		await physics_frame
	game._enter()
	await _frames(2)
	await _wait_beat_done(25000)
	await _quiet(4.0)
	var n_turn := _play_count("event-key-turn")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var i_turn := _played_index("event-key-turn")
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	print("PROBE674 O4c played=%s paused_ok=%s woke_under_pause=%s spoke_under_pause=%s" % [
		str(_played_ids()), str(paused_ok), str(woke_under_pause), str(spoke_under_pause)])
	_check(paused_ok and not woke_under_pause and not spoke_under_pause,
		"O4c the tree does not wake and no line starts under the pause card (paused %s, woke %s, spoke %s)" % [str(paused_ok), str(woke_under_pause), str(spoke_under_pause)])
	_check(n_turn == 1 and n_end == 1 and n_inv == 1 and n_aft == 1 and i_turn >= 0 and i_end > i_turn and i_inv > i_end and i_aft > i_inv,
		"O4c after resume the turn line, ending, invite, after play once each in order (%d/%d/%d/%d, idx %d/%d/%d/%d)" % [n_turn, n_end, n_inv, n_aft, i_turn, i_end, i_inv, i_aft])
	_check(_queues_empty(), "O4c queues empty (%s)" % _queue_state())


# --- O5: a key zapped after the ending's travel -----------------------------

func _o5_key_zapped_after_travel() -> void:
	print("PROBE674 ==== O5: a key zapped after the ending's travel to Meadow")
	await _ready_for_hollow()
	_clean_story_flags()
	for zone_id: String in ["meadow", "grove", "falls", "peaks", "words", "cove"]:
		game.progress.story["lantern-" + zone_id] = true
	game.story_ending_plays = 0
	var sf_armed = game.star_finale
	sf_armed.stage = 3
	sf_armed.locked = false
	sf_armed._refresh_target()
	NarrationLog.events.clear()
	var lantern = game.island.zone_lantern
	lantern._pay()
	var travelled := false
	var until := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "meadow":
			travelled = true
			break
		await physics_frame
	var sf = game.star_finale
	var lock_at_meadow := false
	var prompt_at_meadow := ""
	var layer_at_meadow := -1
	if travelled and is_instance_valid(sf):
		await _frames(1)
		lock_at_meadow = sf.locked and sf.target.collision_layer == 0
		prompt_at_meadow = sf.prompt(sf.key.global_position)
		layer_at_meadow = sf.target.collision_layer
		var guard := Time.get_ticks_msec() + 8000
		while Time.get_ticks_msec() < guard and _clip_name() != "moss-ending":
			await physics_frame
		# The real zap path: the target signal and the turn() method it calls.
		sf.target.zapped.emit()
		sf.turn()
	var title_seen := await _wait_title(60000)
	await _frames(2)
	var n_turn := _play_count("event-key-turn")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O5 played=%s travelled=%s locked=%s prompt='%s' layer=%d key_after_title=%s" % [
		str(_played_ids()), str(travelled), str(lock_at_meadow), prompt_at_meadow, layer_at_meadow,
		str(sf.stage == 3 and sf.target.collision_layer == 2 and not sf.locked)])
	_check(travelled and lock_at_meadow and prompt_at_meadow == "" and layer_at_meadow == 0,
		"O5 after the travel the key is locked: no prompt, no target collider, locked %s, layer %d" % [str(lock_at_meadow), layer_at_meadow])
	_check(n_turn == 0 and n_end == 0 and n_inv == 0 and n_aft == 0,
		"O5 the zap after the travel does not wake the tree or play the beat (turn %d, ending %d, invite %d, after %d)" % [n_turn, n_end, n_inv, n_aft])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"O5 the story shots once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(title_seen and sf.stage == 3 and sf.target.collision_layer == 2 and not sf.locked and _queues_empty(),
		"O5 after the title the key is live again in the meadow and the queues are empty (title %s, stage %d, layer %d, locked %s, %s)" % [str(title_seen), sf.stage, sf.target.collision_layer, str(sf.locked), _queue_state()])


# --- O6: a pause during the ending line -------------------------------------

func _o6_pause_during_ending_line() -> void:
	print("PROBE674 ==== O6: a pause during the ending line")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._wake_star_tree()
	await _frames(1)
	game._pause()
	await _frames(2)
	var paused_ok: bool = not game.explorer.active and game.voice.stream_paused and not game.voice.playing
	var ct_at_pause: float = float(game.hud.caption_time)
	var spoke_under_pause := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 4000:
		if game.voice.playing or _played_ids().size() != 1:
			spoke_under_pause = true
		await physics_frame
	var ct_frozen: bool = absf(float(game.hud.caption_time) - ct_at_pause) < 0.01
	game._enter()
	await _frames(2)
	await _wait_beat_done(25000)
	await _quiet(4.0)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	print("PROBE674 O6 played=%s paused_ok=%s spoke_under_pause=%s ct_frozen=%s" % [
		str(_played_ids()), str(paused_ok), str(spoke_under_pause), str(ct_frozen)])
	_check(paused_ok and not spoke_under_pause and ct_frozen,
		"O6 nothing advances or speaks under the pause card (paused %s, spoke %s, caption frozen %s)" % [str(paused_ok), str(spoke_under_pause), str(ct_frozen)])
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_end >= 0 and i_inv > i_end and i_aft > i_inv,
		"O6 after resume ending, invite, after play once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(_queues_empty(), "O6 queues empty (%s)" % _queue_state())


# --- O7: a CUT story cue during the beat and during the story ending --------

func _o7_cut_story_cues() -> void:
	print("PROBE674 ==== O7: a CUT story cue during the ending line and during boat-ending-one")
	await _start_story_meadow("probe674_cutstory")
	game._wake_star_tree()
	game._begin_story_ending("probe674_cutstory")
	await _frames(1)
	var ending_now: bool = game.ending_owner == "tree_beat" and _clip_name() == ending_clip
	game._record(FESTIVAL.duplicate())
	await _frames(1)
	var first_queued: bool = _play_count("story-festival") == 0 and _pending_has("story-festival")
	var guard := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < guard and _clip_name() != "boat-ending-one":
		await physics_frame
	game._record(FESTIVAL_THANKS.duplicate())
	await _frames(1)
	var second_queued: bool = _play_count("story-festival-thanks") == 0 and _pending_has("story-festival-thanks")
	var card_seen := false
	var both_before_card := true
	var title_seen := false
	var until := Time.get_ticks_msec() + 45000
	while Time.get_ticks_msec() < until:
		if game.hud.ending_card_open() and not card_seen:
			card_seen = true
			if _play_count("story-festival") != 1 or _play_count("story-festival-thanks") != 1:
				both_before_card = false
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	await _frames(2)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_aft := _play_count(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var n_fest := _play_count("story-festival")
	var n_thanks := _play_count("story-festival-thanks")
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_aft := _played_index(after_clip)
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	var i_fest := _played_index("story-festival")
	var i_thanks := _played_index("story-festival-thanks")
	print("PROBE674 O7 played=%s first_queued=%s second_queued=%s both_before_card=%s" % [
		str(_played_ids()), str(first_queued), str(second_queued), str(both_before_card)])
	_check(ending_now and first_queued and second_queued,
		"O7 both CUT story cues are queued at once, not dropped and not spoken early (during ending %s, festival queued %s, thanks queued %s)" % [str(ending_now), str(first_queued), str(second_queued)])
	_check(n_end == 1 and n_inv == 1 and n_aft == 1 and i_end >= 0 and i_inv > i_end and i_aft > i_inv,
		"O7 wake beat lines once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_end, n_inv, n_aft, i_end, i_inv, i_aft])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss > i_aft and i_one > i_moss and i_two > i_one,
		"O7 story shots once each in order after the beat (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(n_fest == 1 and n_thanks == 1 and i_fest > i_aft and i_fest < i_moss and i_thanks > i_two and i_thanks > i_fest,
		"O7 the beat-time CUT story cue plays once after Honey's after line and before Moss, the story-time one once after boat-ending-two, arrival order kept (festival %d idx %d, thanks %d idx %d, after idx %d, moss idx %d, boat two idx %d)" % [n_fest, i_fest, n_thanks, i_thanks, i_aft, i_moss, i_two])
	_check(card_seen and both_before_card and title_seen and game.story_ending_plays == 1 and _queues_empty(),
		"O7 the card opens after both cues, the title returns, queues empty (card %s, before %s, title %s, plays %d, %s)" % [str(card_seen), str(both_before_card), str(title_seen), game.story_ending_plays, _queue_state()])


# --- O8: a pause in the gap between story shots -----------------------------

func _o8_pause_in_story_gap() -> void:
	print("PROBE674 ==== O8: a pause in the gap between story shots")
	await _start_story_meadow("probe674_gappause")
	game._begin_story_ending("probe674_gappause")
	await _frames(4)
	var owner_story: bool = game.ending_owner == "story" and game.story_ending_active
	var idle_before_pause: bool = not game.voice.playing
	game._pause()
	await _frames(2)
	var paused_ok: bool = not game.explorer.active
	var played_before := _played_ids().size()
	var spoke_under_pause := false
	var clip_under_pause := ""
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3500:
		if game.voice.playing or _played_ids().size() != played_before:
			spoke_under_pause = true
			clip_under_pause = _clip_name()
			break
		await physics_frame
	var under_pause_ids := _played_ids()
	game._enter()
	await _frames(2)
	var title_seen := await _wait_title(60000)
	await _frames(2)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE674 O8 played=%s under_pause=%s clip_under_pause=%s title=%s" % [
		str(under_pause_ids), str(spoke_under_pause), clip_under_pause, str(title_seen)])
	_check(owner_story and idle_before_pause and paused_ok,
		"O8 the story ending is in its idle gap and the pause card opens (owner story %s, idle %s, paused %s)" % [str(owner_story), str(idle_before_pause), str(paused_ok)])
	_check(not spoke_under_pause,
		"O8 no ending line starts or speaks under the pause card (spoke %s, clip '%s', played under pause %s)" % [str(spoke_under_pause), clip_under_pause, str(under_pause_ids)])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"O8 after resume moss, boat one, boat two play once each in order (%d/%d/%d, idx %d/%d/%d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(title_seen and _queues_empty(), "O8 card and title return, queues empty (title %s, %s)" % [str(title_seen), _queue_state()])


# --- helpers ----------------------------------------------------------------


func _reload_game() -> void:
	if is_instance_valid(game):
		game.explorer.set_active(false)
		if is_instance_valid(game.voice) and game.voice.playing:
			game.voice.stop()
		game.queue_free()
		await _frames(6)
	game = load("res://world/meadow.tscn").instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(10)
	await _skip_cinematic()
	await _frames(4)
	await _quiet(20.0)
	game._cancel_narration("probe674")
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = false
	game._refresh_status()
	if is_instance_valid(game.star_finale):
		game.star_finale.stage = 5
	game.entered = true
	game.hud.hide_menu()
	game.explorer.set_active(true)
	game.voice.stream_paused = false
	await _frames(2)
	await _quiet(10.0)
	game._cancel_narration("probe674")


func _back_to_play() -> void:
	await _reload_game()
	_clean_story_flags()
	game.progress.ended = false
	game._cancel_narration("probe674")
	await _quiet(10.0)


func _reset_beat() -> void:
	game._cancel_narration("probe674")
	await _quiet(10.0)
	game.progress.ended = false
	if is_instance_valid(game.star_finale):
		game.star_finale.after_spoken = false
		game.star_finale.locked = false
	NarrationLog.events.clear()


func _start_story_meadow(tag: String) -> void:
	await _back_to_play()
	await _reset_beat()
	_clean_story_flags()
	game.story_ending_plays = 0
	NarrationLog.events.clear()
	print("PROBE674 %s starts the story ending in the meadow" % tag)


func _ready_for_hollow() -> void:
	await _reload_game()
	_clean_story_flags()
	for zone_id: String in ["meadow", "grove", "falls", "peaks", "words", "cove"]:
		game.progress.story["lantern-" + zone_id] = true
	game.progress.ended = false
	game.story_ending_plays = 0
	game._travel("hollow")
	await _frames(12)
	await _quiet(20.0)
	game._cancel_narration("probe674")
	await _quiet(10.0)


func _clean_story_flags() -> void:
	for zone_id: String in IslandRuntime.ZONE_LANTERNS:
		game.progress.story.erase("lantern-" + zone_id)
		game.progress.story.erase("leave-" + zone_id)
	game.progress.story.erase("story-ending")


func _wait_beat_done(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until and (not game.ending_owner.is_empty() or game.voice.playing \
			or (is_instance_valid(game.star_finale) and game.star_finale.stage == 4)):
		await physics_frame
	await _frames(2)


func _wait_title(seconds: float) -> bool:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	var card_seen := false
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.hud) and game.hud.ending_card_open():
			card_seen = true
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			await _frames(2)
			return true
		await physics_frame
	return false


func _pending_has(clip_id: String) -> bool:
	for item in game.ending_pending:
		if item is Array and not item.is_empty() and str(item[0]) == clip_id:
			return true
	return false


func _queues_empty() -> bool:
	return game.line_queue.is_empty() and game.queued_recording.is_empty() and game.ending_pending.is_empty() and game.cut_line.is_empty() and game.ending_owner.is_empty()


func _queue_state() -> String:
	return "line=%s queued=%s pending=%s cut=%s owner='%s'" % [
		_line_ids(game.line_queue), _line_ids(game.queued_recording), _line_ids(game.ending_pending),
		_line_ids(game.cut_line), str(game.ending_owner)]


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


func _quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() \
				and game.queued_recording.is_empty() and game.cut_line.is_empty() \
				and not game.caption_hold_pending and not game.caption_hold_owed \
				and game.ending_owner.is_empty() and game.ending_pending.is_empty():
			break
		await physics_frame
	await _frames(2)


func _clip_name() -> String:
	if game.voice != null and game.voice.stream != null:
		return game.voice.stream.resource_path.get_file().get_basename()
	return ""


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
