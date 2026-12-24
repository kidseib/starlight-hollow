# Piece 574 guard (A3): after 571 (L3) a non-forced chirp that replaced a chirp
# still on the channel replayed the older chirp after the newer one
# (first -> second -> first). Chosen rule: a chirp that replaces a chirp does not
# bring the older one back; the newest quip is what the child hears. A voice line
# that cuts a chirp still keeps the chirp (571 L3, unchanged).
#   1. First chirp on the channel; second chirp replaces it;
#   2. After the second chirp's hold runs out the channel stays quiet: the first
#      chirp is not replayed (old: it was);
#   3. A forced voice line cutting a chirp still replays the chirp, with a chirp
#      event after the voice line's own event (unchanged; 576 B1 fixed the scan
#      so that this check can fail).
#
#   qa.ps1 -Out build/qa/574/a3 -Scenario tools/qa/qa_574_a3_chirp_replaces_chirp.gd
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
	_check(str(island.id) == "peaks", "A3: the fixture boots in Pattern Peaks")
	var intro: Array = island.definition.get("story", {}).get("intro", [])
	var clip_id: String = str(intro[0]) if intro.size() >= 2 else "story-peaks-arrive"
	var clip: AudioStream = game.catalog.clip(clip_id)
	_check(clip != null, "A3: the voice clip exists (%s)" % clip_id)
	if clip == null:
		_complete()
		return
	# 1. Chirp replaces chirp.
	game._cancel_narration("qa574")
	await _frames(10)
	print("A3 quiet playing=%s chirp_left=%d caption='%s'" % [str(game.voice.playing), game._chirp_until_msec - Time.get_ticks_msec(), str(game.hud.caption.text)])
	_check(not game.voice.playing and game._chirp_until_msec == 0, "A3: the channel is quiet before the chirp test")
	var first := "Honey says the first thing"
	var second := "Honey says the second thing instead"
	var mark := NarrationLog.events.size()
	game._speak(null, first)
	await _frames(3)
	_check(str(game.hud.caption.text) == first and not game.voice.playing, "A3: the first chirp caption is on the channel ('%s')" % str(game.hud.caption.text))
	game._speak(null, second)
	await _frames(3)
	print("A3 after_second caption='%s' playing=%s until_left=%d" % [str(game.hud.caption.text), str(game.voice.playing), game._chirp_until_msec - Time.get_ticks_msec()])
	_check(str(game.hud.caption.text) == second and not game.voice.playing, "A3: the second chirp replaces the first ('%s')" % str(game.hud.caption.text))
	# 2. Wait past the second chirp's hold (max 2.2 s, or 0.058 s a letter).
	var second_hold_ms := int(round(maxf(2.2, 0.058 * float(second.length())) * 1000.0))
	var started := Time.get_ticks_msec()
	var second_seen := false
	var first_after_mark := 0
	var first_replayed_after_second := false
	while Time.get_ticks_msec() - started < second_hold_ms + 1800:
		var events: Array = NarrationLog.events
		second_seen = false
		first_after_mark = 0
		first_replayed_after_second = false
		var second_index := -1
		for j in range(mark, events.size()):
			var e: Dictionary = events[j]
			if str(e.status) != "playing" or str(e.id) != "chirp":
				continue
			if str(e.reason) == second.left(56):
				second_seen = true
				if second_index < 0:
					second_index = j
			if str(e.reason) == first.left(56):
				first_after_mark += 1
				if second_index >= 0 and j > second_index:
					first_replayed_after_second = true
		await _frames(1)
	print("A3 result second_seen=%s first_after_mark=%d replayed=%s caption='%s' quiet=%s" % [str(second_seen), first_after_mark, str(first_replayed_after_second), str(game.hud.caption.text), str(not game.voice.playing)])
	_check(second_seen, "A3: the newer chirp played its hold")
	_check(first_after_mark == 1, "A3: the older chirp is heard once only, not replayed after the newer one (heard %d times; old: 2)" % first_after_mark)
	_check(not first_replayed_after_second, "A3: the older chirp does not come back after the newer chirp (old: first, second, first)")
	_check(str(game.hud.caption.text) != first, "A3: the older chirp's caption is not back on the channel ('%s')" % str(game.hud.caption.text))
	# 3. A voice line cutting a chirp still replays the chirp (571 L3, unchanged).
	# 576 (B1): the replay must be a chirp event that comes after the voice line's
	# own `playing` event. The old scan started before `_speak(null, third)` and
	# accepted that chirp's own event, so it passed even with no replay.
	game._cancel_narration("qa574")
	await _frames(10)
	var third := "Honey says something a voice line cuts"
	var mark2 := NarrationLog.events.size()
	game._speak(null, third)
	await _frames(3)
	_check(str(game.hud.caption.text) == third and not game.voice.playing, "A3: the third chirp caption is on the channel before the voice line ('%s')" % str(game.hud.caption.text))
	game._speak(clip, "A voice line takes the channel from the chirp.", true)
	await _frames(3)
	var clip_file: String = clip.resource_path.get_file()
	var voice_at := -1
	var third_again := false
	var forced_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - forced_started < 9000:
		var events2: Array = NarrationLog.events
		voice_at = -1
		third_again = false
		for j in range(mark2, events2.size()):
			var e2: Dictionary = events2[j]
			if str(e2.status) != "playing":
				continue
			if str(e2.id) == clip_file and str(e2.source) == "voice":
				voice_at = j
			elif voice_at >= 0 and j > voice_at and str(e2.id) == "chirp" and str(e2.source) == "captioned" and str(e2.reason) == third.left(56):
				third_again = true
		if third_again:
			break
		await _frames(1)
	print("A3 chirp_after_voice=%s voice_at=%d caption='%s'" % [str(third_again), voice_at, str(game.hud.caption.text)])
	_check(voice_at >= 0, "A3: the voice line took the channel after the chirp (571 L3 setup)")
	_check(third_again, "A3: a chirp cut by a voice line still plays again after it (571 L3 kept; a chirp event after the voice line's own event)")
	_check(str(game.hud.caption.text) == third, "A3: the replayed chirp caption is back on the channel ('%s')" % str(game.hud.caption.text))
	_complete()
