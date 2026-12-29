# Piece 671: the ending ownership gate (plan 670, G1-G13).
#
# Drives the real game through the Star Tree wake beat, `_begin_ending` and
# the seven-lantern story ending while other lines try to interrupt them.
# Every check proves one promise of the plan: while an ending owns the channel
# its own lines play once in order, nothing is replayed, every other line is
# dropped or waits in the ending's own ordered list, the key is quiet during
# the story ending, the portal is refused during the beat, and the 571 replay
# still works outside an ending.
#
# 13 scenarios, 53 PASS lines, 0 FAIL. Run twice headless (Dummy audio) and
# once windowed with the host's real audio device.
#
# Run:
#   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
#     --script docs/qa/671/scripts/probe_ending_gate.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const BOLT := ["call-site-73fe2768", "The Starbolt. Zap a sign, a friend or a crystal."]
const WHISK := ["call-site-648cb2db", "The Leafwhisk! Hold zap near leaves and they will swirl right up."]
const FESTIVAL := ["story-festival", "The lanterns of every island wake together."]
const FESTIVAL_THANKS := ["story-festival-thanks", "Thank you, explorer. Come back whenever you like. The lanterns will wait for you."]
const MOSS_TEXT := "I came. You kept a light on for me."
const ONE_TEXT := "I am free! The dark has let me go."
const TWO_TEXT := "I will sail home across the stars. Thank you!"

var ending_clip := ""
var invite_clip := ""
var after_clip := ""
var finale_clip := ""
var thanks_clip := ""
var caption_log: Array[String] = []


## No Play click at boot: the probe reloads its own clean meadow scene in play
## for the first scenario too, so the 53 PASS lines are exactly G1-G13 (the
## harness's boot Play check would add a 54th).
func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	await _reload_game()
	ending_clip = str(game.catalog.lines.ending[0])
	invite_clip = str(game.catalog.finale.lines.invite[0])
	finale_clip = str(game.catalog.lines.get("finale", game.catalog.lines.ending)[0])
	thanks_clip = str(game.catalog.lines.thanks[0])
	if is_instance_valid(game.star_finale):
		var pool: Array = game.star_finale.lines.script("key_after")
		if not pool.is_empty():
			after_clip = str(game.star_finale.lines.clip_id(String(pool[0][0])))
		# The wake beat is asked for directly in this probe, so the key's own
		# approach/confession must not speak over any scenario.
		game.star_finale.stage = 5
	print("PROBE671 boot audio_driver=%s island=%s ending=%s invite=%s after=%s finale=%s thanks=%s moss_clip=%s boat1_clip=%s boat2_clip=%s" % [
		AudioServer.get_driver_name(), game.island.id if is_instance_valid(game.island) else "-",
		ending_clip, invite_clip, after_clip, finale_clip, thanks_clip,
		"moss-ending" if game.catalog.clip("moss-ending") != null else "MISSING",
		"boat-ending-one" if game.catalog.clip("boat-ending-one") != null else "MISSING",
		"boat-ending-two" if game.catalog.clip("boat-ending-two") != null else "MISSING",
	])
	await _g1_wake_then_story_same_frame()
	await _g2_key_during_story_ending()
	await _g3_portal_during_beat()
	await _g4_pause_during_last_lantern_line()
	await _g5_line_behind_last_lantern_line()
	await _g6_chirp_during_moss_line()
	await _g7_direct_speak_and_cut_line_for()
	await _g8_story_cues_during_story_ending()
	await _g9_lines_queued_before_the_gate()
	await _g10_clip_playing_at_tree_beat_entry()
	await _g11_story_line_during_ending_card()
	await _g12_begin_ending_with_cut_line()
	await _g13_non_ending_replay_still_works()
	_complete()


# --- G1: wake beat then story ending on the same frame ----------------------

func _g1_wake_then_story_same_frame() -> void:
	print("PROBE671 ==== G1: wake beat and story ending asked on the same frame")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game.progress.story.erase("story-ending")
	game.story_ending_plays = 0
	game._wake_star_tree()
	game._begin_story_ending("probe_same_frame")
	var beat_hold := false
	var card_seen := false
	var title_seen := false
	var until := Time.get_ticks_msec() + 70000
	while Time.get_ticks_msec() < until:
		if game.ending_owner == "tree_beat" and (game.caption_hold_pending or game.caption_hold_owed):
			beat_hold = true
		if game.hud.ending_card_open():
			card_seen = true
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	await _frames(2)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_after := _played_index(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G1 played=%s" % str(_played_ids()))
	_check(n_end == 1, "G1 wake beat: the ending line plays once (%d)" % n_end)
	_check(n_inv == 1, "G1 wake beat: the invite plays once (%d)" % n_inv)
	_check(n_after == 1, "G1 wake beat: Honey's after line plays once (%d)" % n_after)
	_check(i_end >= 0 and i_inv > i_end and i_after > i_inv, "G1 wake beat: order ending, invite, after (idx %d, %d, %d)" % [i_end, i_inv, i_after])
	_check(not beat_hold, "G1 wake beat: the caption hold never arms while the beat owns the channel")
	_check(game.story_ending_plays == 1 and n_moss == 1 and n_one == 1 and n_two == 1, "G1 story ending: starts once with moss/one/two 1/1/1 (plays=%d, %d/%d/%d)" % [game.story_ending_plays, n_moss, n_one, n_two])
	_check(i_moss >= 0 and i_one > i_moss and i_two > i_one, "G1 story ending: order moss, boat one, boat two (idx %d, %d, %d)" % [i_moss, i_one, i_two])
	_check(i_moss > i_after and i_after >= 0, "G1 no story shot plays before Honey's after line (moss %d, after %d)" % [i_moss, i_after])
	_check(card_seen and title_seen, "G1 the closing card shows and the title returns (card %s, title %s)" % [str(card_seen), str(title_seen)])
	_check(_queues_empty(), "G1 the channel and queues are empty at the end")


# --- G2: key zapped during the story ending ---------------------------------

func _g2_key_during_story_ending() -> void:
	print("PROBE671 ==== G2: the key of starlight zapped during the story ending")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	var sf = game.star_finale
	sf.stage = 3
	game._set_ending_key_lock(false)
	sf._refresh_target()
	game.progress.story.erase("story-ending")
	game.story_ending_plays = 0
	game._begin_story_ending("probe_key")
	await _frames(1)
	var owner_story: bool = game.ending_owner == "story" and game.story_ending_active
	var locked_now: bool = sf.locked and sf.target.collision_layer == 0
	var prompt_text: String = sf.prompt(sf.key.global_position)
	sf.turn()
	var stage_after: int = sf.stage
	await _frames(1)
	var title_seen := await _wait_title(60000)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(after_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G2 played=%s stage_after=%d title=%s" % [str(_played_ids()), stage_after, str(title_seen)])
	_check(owner_story and locked_now and stage_after == 3 and prompt_text == "" and _play_count("event-key-turn") == 0,
		"G2 turn() on a locked key leaves stage 3, takes no prompt and plays no turn line (stage %d, prompt '%s', locked %s)" % [stage_after, prompt_text, str(locked_now)])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"G2 the story shots play once in order (moss/one/two %d/%d/%d, idx %d, %d, %d)" % [n_moss, n_one, n_two, i_moss, i_one, i_two])
	_check(n_end == 0 and n_inv == 0 and n_after == 0, "G2 the wake beat's three lines do not play during the story ending (ending %d, invite %d, after %d)" % [n_end, n_inv, n_after])
	_check(title_seen and game.island.id == "meadow" and sf.stage == 3 and sf.target.collision_layer == 2,
		"G2 after the title the key is live again in the meadow (zone %s, stage %d, layer %d)" % [game.island.id if is_instance_valid(game.island) else "-", sf.stage, sf.target.collision_layer])


# --- G3: portal touched during the tree beat --------------------------------

func _g3_portal_during_beat() -> void:
	print("PROBE671 ==== G3: the portal is touched during the tree beat")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._wake_star_tree()
	game._request_travel("grove")
	var refused := true
	var cut_empty := true
	var until := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < until and game.ending_owner == "tree_beat":
		if game.island.id != "meadow" or game.travel_queued:
			refused = false
		if not game.cut_line.is_empty():
			cut_empty = false
		await physics_frame
	if game.island.id != "meadow":
		refused = false
	if not game.cut_line.is_empty():
		cut_empty = false
	await _quiet(5.0)
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_after := _played_index(after_clip)
	var cancels := _cancel_count()
	# The portal emits every tick the child stands in it: ask again once the
	# beat has released the channel.
	game._request_travel("grove")
	var travelled := false
	var t_until := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < t_until:
		if game.island.id == "grove" and not game.travel_queued:
			travelled = true
			break
		await physics_frame
	print("PROBE671 G3 played=%s cancels=%d travelled=%s" % [str(_played_ids()), cancels, str(travelled)])
	_check(refused and game.ending_owner.is_empty(), "G3 the portal is refused while the beat owns the channel (stayed in the meadow, no travel queued)")
	_check(n_end == 1 and n_inv == 1 and n_after == 1 and i_end >= 0 and i_inv > i_end and i_after > i_inv,
		"G3 ending, invite and after play once in order (idx %d, %d, %d)" % [i_end, i_inv, i_after])
	_check(cut_empty and cancels == 0 and n_end == 1 and n_inv == 1 and n_after == 1,
		"G3 no clip is cut or cancelled during the beat (cut_line empty %s, cancels %d)" % [str(cut_empty), cancels])
	_check(travelled, "G3 after the beat the portal's next tick travels to the grove")


# --- G4: pause during the last lantern line with the ending active ----------

func _g4_pause_during_last_lantern_line() -> void:
	print("PROBE671 ==== G4: pause during the last lantern line with the story ending active")
	await _ready_for_hollow()
	NarrationLog.events.clear()
	game.story_ending_plays = 0
	var lantern = game.island.zone_lantern
	var lantern_clip: String = str(IslandRuntime.ZONE_LANTERNS["hollow"]["light"][0])
	lantern._pay()
	await _frames(1)
	game._pause()
	await _frames(2)
	var paused_ok: bool = game.island.id == "hollow" and game.voice.stream_paused and game.story_ending_active and game.ending_owner == "story"
	var broke_while_paused := false
	var t_pause := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_pause < 1500:
		if game.island.id != "hollow" or not game.voice.stream_paused:
			broke_while_paused = true
		await physics_frame
	game._enter()
	await _frames(2)
	var resumed_ok: bool = game.explorer.active and not game.voice.stream_paused
	var travel := await _watch_travel(15000)
	await _wait_title(60000)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G4 played=%s travel=%s paused_ok=%s resumed_ok=%s" % [str(_played_ids()), str(travel), str(paused_ok), str(resumed_ok)])
	_check(paused_ok and not broke_while_paused, "G4 pause holds the voice and the travel (no travel while paused, stream_paused stayed true)")
	_check(resumed_ok and not bool(travel.get("cut", true)) and _play_count(lantern_clip) == 1,
		"G4 after resume the lantern line plays whole to its end (pos %.2f/%.2f at travel, clip %s, played %d)" % [float(travel.get("pos", 0.0)), float(travel.get("len", 0.0)), str(travel.get("clip", "")), _play_count(lantern_clip)])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"G4 the story shots play once in order (moss/one/two %d/%d/%d)" % [n_moss, n_one, n_two])
	_check(bool(travel.get("travelled", false)) and game.island.id == "meadow" and game.hud.start_card.visible and not game.story_ending_active and not game.entered,
		"G4 the travel lands, the card shows and the title returns (zone %s)" % (game.island.id if is_instance_valid(game.island) else "-"))


# --- G5: a line recorded behind the last lantern line (T2 shape) ------------

func _g5_line_behind_last_lantern_line() -> void:
	print("PROBE671 ==== G5: a line recorded behind the last lantern line (windowed real audio proof)")
	await _ready_for_hollow()
	NarrationLog.events.clear()
	game.story_ending_plays = 0
	var lantern = game.island.zone_lantern
	var lantern_clip: String = str(IslandRuntime.ZONE_LANTERNS["hollow"]["light"][0])
	lantern._pay()
	await _frames(1)
	game._queue_or_record(BOLT.duplicate())
	var pending_after_queue: bool = game.ending_pending.is_empty() and game.line_queue.is_empty()
	var travel := await _watch_travel(15000)
	await _wait_title(60000)
	var n_bolt := _play_count("call-site-73fe2768")
	var n_lantern := _play_count(lantern_clip)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G5 played=%s travel=%s audio_driver=%s" % [str(_played_ids()), str(travel), AudioServer.get_driver_name()])
	_check(bool(travel.get("travelled", false)) and not bool(travel.get("cut", true)),
		"G5 the ending travel cuts no line (at travel was_playing=%s pos %.2f/%.2f)" % [str(travel.get("was_playing", false)), float(travel.get("pos", 0.0)), float(travel.get("len", 0.0))])
	_check(n_bolt == 0 and pending_after_queue and game.ending_pending.is_empty(),
		"G5 the line queued behind the lantern line is dropped by rule, not queued (bolt %d, ending_pending empty %s)" % [n_bolt, str(pending_after_queue)])
	_check(n_lantern == 1 and (not bool(travel.get("was_playing", false)) or float(travel.get("pos", 0.0)) >= float(travel.get("len", 0.0)) - 0.15),
		"G5 the lantern line plays whole once (played %d, pos %.2f/%.2f at travel)" % [n_lantern, float(travel.get("pos", 0.0)), float(travel.get("len", 0.0))])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one and game.hud.start_card.visible and not game.story_ending_active,
		"G5 the story shots play once in order, the card shows and the title returns (moss/one/two %d/%d/%d, zone %s)" % [n_moss, n_one, n_two, game.island.id if is_instance_valid(game.island) else "-"])


# --- G6: a chirp during moss-ending -----------------------------------------

func _g6_chirp_during_moss_line() -> void:
	print("PROBE671 ==== G6: a Honey chirp during moss-ending")
	await _start_story_meadow("probe_chirp")
	game._begin_story_ending("probe_chirp")
	var guard := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < guard and _clip_name() != "moss-ending":
		await physics_frame
	var chirp_text := "Look, a butterfly!"
	game._speak(null, chirp_text)
	await _frames(1)
	var chirp_played := false
	var chirp_caption := false
	var card_seen := false
	var title_seen := false
	var until := Time.get_ticks_msec() + 45000
	while Time.get_ticks_msec() < until:
		if _played_ids().has("chirp"):
			chirp_played = true
		if is_instance_valid(game.hud) and game.hud.caption.text == chirp_text:
			chirp_caption = true
		if game.hud.ending_card_open():
			card_seen = true
		if card_seen and game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	await _frames(2)
	var n_moss := _play_count("moss-ending")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G6 played=%s" % str(_played_ids()))
	_check(not chirp_played and not chirp_caption, "G6 the chirp is dropped, not played or captioned (played %s, caption %s)" % [str(chirp_played), str(chirp_caption)])
	_check(n_moss == 1 and n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one,
		"G6 the story shots play once in order (moss/one/two %d/%d/%d)" % [n_moss, n_one, n_two])
	_check(game.cut_line.is_empty() and _queues_empty() and game.ending_owner.is_empty() and title_seen,
		"G6 no cut is stored and the queues are empty at the end (cut empty %s, title %s)" % [str(game.cut_line.is_empty()), str(title_seen)])


# --- G7: direct _speak and _cut_line_for during the story shots -------------

func _g7_direct_speak_and_cut_line_for() -> void:
	print("PROBE671 ==== G7: a direct _speak and a _cut_line_for during the story shots")
	await _start_story_meadow("probe_direct")
	game._begin_story_ending("probe_direct")
	var guard := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < guard and _clip_name() != "moss-ending":
		await physics_frame
	game._speak(game.catalog.clip("call-site-73fe2768"), str(BOLT[1]))
	game._cut_line_for(["opening-lantern-lit", "The Starlight Lantern is awake! Its light can reach all the way home."])
	await _frames(1)
	var moss_unbroken: bool = game.voice.playing and _clip_name() == "moss-ending"
	var title_seen := await _wait_title(45000)
	var n_bolt := _play_count("call-site-73fe2768")
	var n_moss := _play_count("moss-ending")
	var n_lit := _play_count("opening-lantern-lit")
	var n_one := _play_count("boat-ending-one")
	var n_two := _play_count("boat-ending-two")
	var i_moss := _played_index("moss-ending")
	var i_one := _played_index("boat-ending-one")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G7 played=%s" % str(_played_ids()))
	_check(n_bolt == 0, "G7 the direct _speak line is dropped (%d)" % n_bolt)
	_check(moss_unbroken and n_moss == 1 and n_lit == 0,
		"G7 _cut_line_for is dropped and does not stop moss-ending (still playing %s, moss %d, lit line %d)" % [str(moss_unbroken), n_moss, n_lit])
	_check(n_one == 1 and n_two == 1 and i_moss >= 0 and i_one > i_moss and i_two > i_one and _queues_empty() and title_seen,
		"G7 the next shots play once in order, the queues are empty and the title returns (idx %d, %d, %d)" % [i_moss, i_one, i_two])


# --- G8: story cues during the story ending ---------------------------------

func _g8_story_cues_during_story_ending() -> void:
	print("PROBE671 ==== G8: story cues during the story ending (WAIT during moss, CUT during boat one)")
	await _start_story_meadow("probe_pending")
	game._begin_story_ending("probe_pending")
	var guard := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < guard and _clip_name() != "moss-ending":
		await physics_frame
	game._record([FESTIVAL[0], FESTIVAL[1], true])
	await _frames(1)
	var first_queued: bool = _play_count("story-festival") == 0 and game.ending_pending.size() == 1 and _clip_name() == "moss-ending"
	guard = Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < guard and _clip_name() != "boat-ending-one":
		await physics_frame
	game._record([FESTIVAL_THANKS[0], FESTIVAL_THANKS[1]])
	await _frames(1)
	var second_queued: bool = _play_count("story-festival-thanks") == 0 and game.ending_pending.size() == 2 and _clip_name() == "boat-ending-one"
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
	var n_fest := _play_count("story-festival")
	var n_thanks := _play_count("story-festival-thanks")
	var i_fest := _played_index("story-festival")
	var i_thanks := _played_index("story-festival-thanks")
	var i_two := _played_index("boat-ending-two")
	print("PROBE671 G8 played=%s first_queued=%s second_queued=%s both_before_card=%s" % [str(_played_ids()), str(first_queued), str(second_queued), str(both_before_card)])
	_check(first_queued, "G8 the story cue during moss-ending is queued and not played during the shot (queue 1, still moss-ending)")
	_check(second_queued, "G8 the second story cue during boat-ending-one is queued and not played during the shot (queue 2, still boat-ending-one)")
	_check(n_fest == 1 and n_thanks == 1 and i_two >= 0 and i_fest > i_two and i_thanks > i_two,
		"G8 both story cues play once each after boat-ending-two (festival %d idx %d, thanks %d idx %d, boat two idx %d)" % [n_fest, i_fest, n_thanks, i_thanks, i_two])
	_check(i_fest >= 0 and i_thanks > i_fest, "G8 arrival order is kept (festival %d before thanks %d)" % [i_fest, i_thanks])
	_check(card_seen and both_before_card and title_seen, "G8 the closing card opens after both story cues and the title returns (card %s, before %s, title %s)" % [str(card_seen), str(both_before_card), str(title_seen)])


# --- G9: lines already queued before the gate -------------------------------

func _g9_lines_queued_before_the_gate() -> void:
	print("PROBE671 ==== G9: a CUT line and a story line already queued before the wake beat")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._queue_line(BOLT.duplicate())
	game._queue_line(FESTIVAL.duplicate())
	game._wake_star_tree()
	await _frames(1)
	game._record([FESTIVAL_THANKS[0], FESTIVAL_THANKS[1]])
	var until := Time.get_ticks_msec() + 35000
	while Time.get_ticks_msec() < until and (not game.ending_owner.is_empty() or game.voice.playing):
		await physics_frame
	await _quiet(5.0)
	var n_bolt := _play_count("call-site-73fe2768")
	var n_fest := _play_count("story-festival")
	var n_thanks := _play_count("story-festival-thanks")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_after := _played_index(after_clip)
	var i_fest := _played_index("story-festival")
	var i_thanks := _played_index("story-festival-thanks")
	print("PROBE671 G9 played=%s" % str(_played_ids()))
	_check(n_bolt == 0, "G9 the non-story CUT line already queued is dropped (%d)" % n_bolt)
	_check(n_fest == 1 and i_fest > i_after and i_after >= 0,
		"G9 the story line already queued plays once after the ending's own lines (festival %d idx %d, after idx %d)" % [n_fest, i_fest, i_after])
	_check(n_thanks == 1 and i_thanks > i_fest and i_fest >= 0,
		"G9 the second story cue plays after it in original order (thanks %d idx %d > festival idx %d)" % [n_thanks, i_thanks, i_fest])
	_check(n_end == 1 and n_inv == 1 and n_after == 1 and i_end >= 0 and i_inv > i_end and i_after > i_inv,
		"G9 ending, invite and after play once in order (idx %d, %d, %d)" % [i_end, i_inv, i_after])


# --- G10: a clip playing at the tree-beat entry -----------------------------

func _g10_clip_playing_at_tree_beat_entry() -> void:
	print("PROBE671 ==== G10: a clip is playing when the wake beat takes the channel")
	await _back_to_play()
	await _reset_beat()
	NarrationLog.events.clear()
	game._record(BOLT.duplicate())
	await _frames(1)
	var bolt_playing: bool = game.voice.playing and _clip_name() == "call-site-73fe2768"
	game._wake_star_tree()
	var until := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < until and (not game.ending_owner.is_empty() or game.voice.playing):
		await physics_frame
	await _quiet(5.0)
	var n_bolt := _play_count("call-site-73fe2768")
	var i_bolt := _played_index("call-site-73fe2768")
	var n_end := _play_count(ending_clip)
	var n_inv := _play_count(invite_clip)
	var n_after := _play_count(after_clip)
	var i_end := _played_index(ending_clip)
	var i_inv := _played_index(invite_clip)
	var i_after := _played_index(after_clip)
	print("PROBE671 G10 played=%s" % str(_played_ids()))
	_check(bolt_playing and n_bolt == 1 and i_bolt < i_end and i_end >= 0,
		"G10 the clip playing at entry is heard once before the ending and never replayed (bolt %d idx %d, ending idx %d)" % [n_bolt, i_bolt, i_end])
	_check(n_end == 1 and n_inv == 1 and n_after == 1, "G10 ending, invite and after line play once each (1/1/1: %d/%d/%d)" % [n_end, n_inv, n_after])
	_check(game.cut_line.is_empty(), "G10 the cut line is empty at the end (%s)" % str(game.cut_line))
	_check(i_end >= 0 and i_inv > i_end and i_after > i_inv, "G10 order ending, invite, after (idx %d, %d, %d)" % [i_end, i_inv, i_after])


# --- G11: a story line recorded while the ending card is open ---------------

func _g11_story_line_during_ending_card() -> void:
	print("PROBE671 ==== G11: a story line recorded while the closing card is open")
	await _start_story_meadow("probe_card")
	game._begin_story_ending("probe_card")
	var guard := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < guard and not game.hud.ending_card_open():
		await physics_frame
	game._record([FESTIVAL[0], FESTIVAL[1], true])
	await _frames(1)
	var dropped_while_card: bool = game.ending_pending.is_empty() and _play_count("story-festival") == 0 and game.ending_queue_closed
	var until := Time.get_ticks_msec() + 20000
	var title_seen := false
	while Time.get_ticks_msec() < until:
		if game.hud.start_card.visible and not game.story_ending_active and not game.entered:
			title_seen = true
			break
		await physics_frame
	await _seconds(0.6)
	var n_fest := _play_count("story-festival")
	print("PROBE671 G11 played=%s dropped_while_card=%s" % [str(_played_ids()), str(dropped_while_card)])
	_check(dropped_while_card, "G11 the story line sent while the card is open is dropped by rule, not queued (pending empty, festival 0, queue closed)")
	_check(n_fest == 0 and not game.voice.playing, "G11 the line does not play under the title (festival %d, voice %s)" % [n_fest, str(game.voice.playing)])
	_check(title_seen and not game.entered and not game.explorer.active and game.hud.start_card.visible,
		"G11 after the card closes the title holds the child (title %s, entered %s, active %s)" % [str(title_seen), str(game.entered), str(game.explorer.active)])


# --- G12: _begin_ending with a CUT line injected ----------------------------

func _g12_begin_ending_with_cut_line() -> void:
	print("PROBE671 ==== G12: _begin_ending with a CUT line injected during story-tree-finale")
	await _back_to_play()
	await _reset_beat()
	game._cancel_narration("probe671")
	await _quiet(10.0)
	game.progress.ended = true
	NarrationLog.events.clear()
	game._begin_ending()
	await _frames(1)
	game._record(BOLT.duplicate())
	var until := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < until and (not game.ending_owner.is_empty() or game.voice.playing):
		await physics_frame
	await _quiet(5.0)
	var n_fin := _play_count(finale_clip)
	var n_thanks := _play_count(thanks_clip)
	var i_fin := _played_index(finale_clip)
	var i_thanks := _played_index(thanks_clip)
	var n_bolt := _play_count("call-site-73fe2768")
	print("PROBE671 G12 played=%s" % str(_played_ids()))
	_check(n_fin == 1, "G12 the finale line plays once (%d)" % n_fin)
	_check(n_thanks == 1 and i_thanks > i_fin and i_fin >= 0, "G12 the thanks line plays once after the finale (thanks %d idx %d, finale idx %d)" % [n_thanks, i_thanks, i_fin])
	_check(n_bolt == 0, "G12 the injected CUT line is dropped (%d)" % n_bolt)


# --- G13: the 571 replay still works outside an ending ----------------------

func _g13_non_ending_replay_still_works() -> void:
	print("PROBE671 ==== G13: a CUT line over a normal clip still cuts and replays (no ending)")
	await _back_to_play()
	await _reset_beat()
	game._cancel_narration("probe671")
	await _quiet(10.0)
	NarrationLog.events.clear()
	game._record(BOLT.duplicate())
	await _frames(1)
	var bolt_playing: bool = game.voice.playing and _clip_name() == "call-site-73fe2768"
	game._record(WHISK.duplicate())
	await _frames(1)
	var cut_stored: bool = not game.cut_line.is_empty()
	var until := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < until:
		if not game.voice.playing and game.cut_line.is_empty() and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame
	await _frames(4)
	var ids := _played_ids()
	var n_bolt := _play_count("call-site-73fe2768")
	var i_bolt_first := ids.find("call-site-73fe2768.ogg")
	var i_whisk := ids.find("call-site-648cb2db.ogg")
	var i_bolt_last := ids.rfind("call-site-73fe2768.ogg")
	print("PROBE671 G13 played=%s" % str(ids))
	_check(bolt_playing and cut_stored, "G13 the normal clip is cut by the later line (playing %s, cut stored %s)" % [str(bolt_playing), str(cut_stored)])
	_check(n_bolt == 2 and i_whisk > i_bolt_first and i_bolt_last > i_whisk,
		"G13 the cut clip is replayed once after the cutting line (bolt %d, idx %d, %d, %d)" % [n_bolt, i_bolt_first, i_whisk, i_bolt_last])


# --- helpers ----------------------------------------------------------------

func _clean_story_flags() -> void:
	for zone_id: String in IslandRuntime.ZONE_LANTERNS:
		game.progress.story.erase("lantern-" + zone_id)
		game.progress.story.erase("leave-" + zone_id)
	game.progress.story.erase("story-ending")


func _wait_ending_over() -> void:
	var until := Time.get_ticks_msec() + 45000
	while Time.get_ticks_msec() < until and (not game.ending_owner.is_empty() or game.story_ending_active):
		await physics_frame
	await _frames(2)


## A fresh meadow scene and HUD, in play, on the probe's save root. The closing
## card is built once per HUD (hud.gd show_ending_card), and a real child sees
## the story ending once per save; a scenario that runs the ending again starts
## from a clean boot like that child's next session.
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
	game._cancel_narration("probe671")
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
	game._cancel_narration("probe671")


func _back_to_play() -> void:
	await _reload_game()
	_clean_story_flags()
	game.progress.ended = false
	game._cancel_narration("probe671")
	await _quiet(10.0)


func _reset_beat() -> void:
	game._cancel_narration("probe671")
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
	print("PROBE671 %s starts the story ending in the meadow" % tag)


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
	game._cancel_narration("probe671")
	await _quiet(10.0)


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


## Watches the story ending's travel home from the Hollow and reports whether a
## line was still playing and how far it had got when the island changed.
func _watch_travel(max_seconds: float) -> Dictionary:
	var start := Time.get_ticks_msec()
	var until := start + int(max_seconds * 1000.0)
	var last_playing := false
	var last_clip := ""
	var last_pos := 0.0
	var last_len := 0.0
	var info := {"travelled": false, "cut": false, "was_playing": false, "clip": "", "pos": 0.0, "len": 0.0}
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id != "hollow":
			info.travelled = true
			info.was_playing = last_playing
			info.clip = last_clip
			info.pos = last_pos
			info.len = last_len
			info.cut = last_playing and last_pos < last_len - 0.15
			break
		last_playing = game.voice.playing
		last_clip = _clip_name()
		if game.voice.playing and game.voice.stream != null:
			last_pos = game.voice.get_playback_position()
			last_len = game.voice.stream.get_length()
		await physics_frame
	return info


func _queues_empty() -> bool:
	return game.line_queue.is_empty() and game.queued_recording.is_empty() and game.ending_pending.is_empty() and game.cut_line.is_empty() and game.ending_owner.is_empty()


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


func _cancel_count() -> int:
	var n := 0
	for ev in NarrationLog.events:
		if str(ev.get("status", "")) == "cancelled":
			n += 1
	return n


func _play_count(clip_id: String) -> int:
	var n := 0
	for id in _played_ids():
		if id == clip_id + ".ogg":
			n += 1
	return n


func _played_index(clip_id: String) -> int:
	return _played_ids().find(clip_id + ".ogg")
