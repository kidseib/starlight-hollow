# Piece 576 guard (B3): when chirp B replaced chirp A that had itself cut a voice
# clip, `_capture_cut` cleared the cut record and the voice clip was dropped.
# Chosen rule: a chirp that replaces a chirp keeps the voice clip the older chirp
# cut; the player lost that clip and the newer quip does not replace it. The
# newest chirp's hold end replays the clip, and the older chirp's hold timer must
# not end the newer chirp or replay the clip early.
#   1. A voice clip plays; chirp A cuts it; chirp B replaces A (short A, long B);
#   2. While A's hold timer would have fired, B is still the caption and no clip
#      plays (the stale timer is ignored);
#   3. After B's hold ends the cut clip plays again from its start with its
#      caption, and the old chirp A is not replayed (574 A3 rule kept).
#
#   qa.ps1 -Out build/qa/576/b3 -Scenario tools/qa/qa_576_b3_chirp_cuts_clip_chain.gd
extends "res://tools/qa/qa_base.gd"

const BOTH_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"cove-beacon-lit\",\"hollow-welcome-light\",\"hollow-bell-amber\",\"hollow-bell-violet\",\"hollow-bell-jade\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\",\"cove-shell-three\",\"cove-shell-one\",\"cove-shell-two\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\",\"cove-treasure-dive\"],\"return_lights\":[],\"revision\":960,\"shards\":[],\"solved\":[],\"stars\":[\"falls\",\"words\",\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-cove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"peaks\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(BOTH_SAVE)
	f.close()

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var island = game.island
	_check(str(island.id) == "peaks", "B3: the fixture boots in Pattern Peaks")
	var intro: Array = island.definition.get("story", {}).get("intro", [])
	var clip_id: String = str(intro[0]) if intro.size() >= 2 else "story-peaks-arrive"
	var caption: String = str(intro[1]) if intro.size() >= 2 else ""
	var clip: AudioStream = game.catalog.clip(clip_id)
	_check(clip != null, "B3: the voice clip exists (%s)" % clip_id)
	if clip == null:
		_complete()
		return
	var clip_file: String = clip.resource_path.get_file()
	game._cancel_narration("qa576")
	await _frames(10)
	_check(not game.voice.playing and game._chirp_until_msec == 0, "B3: the channel is quiet before the test")
	var chirp_a := "Honey says A"
	var chirp_b := "Honey says B and keeps talking for a good long while so its hold outlasts the short first chirp by far"
	var hold_b := maxf(2.2, 0.058 * float(chirp_b.length()))
	var mark := NarrationLog.events.size()
	# 1. A voice clip plays, chirp A cuts it, chirp B replaces A.
	game._speak(clip, caption)
	await _frames(4)
	_check(game.voice.playing and game._voice_stream_id() == clip_id, "B3: the voice clip is playing before chirp A ('%s')" % game._voice_stream_id())
	var clip_seen_at := Time.get_ticks_msec()
	# A forced chirp (find reward) is the chirp that takes the channel from a clip.
	game._speak(null, chirp_a, true)
	await _frames(3)
	_check(str(game.hud.caption.text) == chirp_a and not game.voice.playing, "B3: chirp A cuts the voice clip ('%s')" % str(game.hud.caption.text))
	game._speak(null, chirp_b)
	await _frames(3)
	print("B3 after_b caption='%s' cut_line=%s cut_clip='%s' playing=%s" % [str(game.hud.caption.text), str(game.cut_line), str(game.cut_clip), str(game.voice.playing)])
	_check(str(game.hud.caption.text) == chirp_b and not game.voice.playing, "B3: chirp B replaces chirp A ('%s')" % str(game.hud.caption.text))
	_check(str(game.cut_clip) == "chirp" and game.cut_line.size() >= 1 and str(game.cut_line[0]) == clip_id, "B3: the clip chirp A cut is still kept while B is on the channel (old: dropped)")
	# 2. A's hold (2.2 s from A, before B's longer hold ends): B stays and the cut
	# clip must not replay yet.
	var b_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - b_started < 2600:
		await _frames(1)
	var mid_caption: String = str(game.hud.caption.text)
	var voice_events := 0
	for j in range(mark, NarrationLog.events.size()):
		var e: Dictionary = NarrationLog.events[j]
		if str(e.status) == "playing" and str(e.source) == "voice" and str(e.id) == clip_file:
			voice_events += 1
	var fired_early := voice_events > 1
	print("B3 mid caption='%s' playing=%s fired_early=%s hold_left=%d" % [mid_caption, str(game.voice.playing), str(fired_early), game._chirp_until_msec - Time.get_ticks_msec()])
	_check(mid_caption == chirp_b and not game.voice.playing, "B3: the old chirp's hold timer does not end the newer chirp ('%s')" % mid_caption)
	_check(not fired_early, "B3: the cut clip does not replay early on the old chirp's timer")
	# 3. After B's hold ends the cut clip plays again, and chirp A does not.
	var replay := {}
	var a_after_b := false
	var waited := 0
	var wait_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - wait_started < int(hold_b * 1000.0) + 2500:
		var events: Array = NarrationLog.events
		var b_index := -1
		for j in range(mark, events.size()):
			var e2: Dictionary = events[j]
			if str(e2.status) == "playing" and str(e2.id) == "chirp" and str(e2.reason) == chirp_b.left(56):
				b_index = j
		for j in range(mark, events.size()):
			var e3: Dictionary = events[j]
			if str(e3.status) != "playing":
				continue
			if b_index >= 0 and j > b_index and str(e3.id) == "chirp" and str(e3.reason) == chirp_a.left(56):
				a_after_b = true
			if b_index >= 0 and j > b_index and str(e3.id) == clip_file and str(e3.source) == "voice":
				replay = e3
		if not replay.is_empty():
			break
		await _frames(1)
		waited += 1
	await _frames(4)
	print("B3 result replay='%s' reason='%s' a_after_b=%s caption='%s' waited=%d" % [str(replay.get("id", "")), str(replay.get("reason", "")), str(a_after_b), str(game.hud.caption.text), waited])
	_check(not replay.is_empty() and str(replay.get("id", "")) == clip_file, "B3: the voice clip cut by chirp A plays again after chirp B ends (old: dropped)")
	_check(str(replay.get("reason", "")) == caption.left(56), "B3: the replayed clip has its caption back ('%s')" % str(replay.get("reason", "")))
	_check(game.voice.playing and game._voice_stream_id() == clip_id and str(game.hud.caption.text) == caption, "B3: the replayed clip is on the channel from its start with its caption ('%s')" % str(game.hud.caption.text))
	_check(not a_after_b, "B3: the older chirp A is not replayed after chirp B (574 A3 rule kept)")
	_complete()
