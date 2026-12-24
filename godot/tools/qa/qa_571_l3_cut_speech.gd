# Piece 571 guard (L3): 568 O3 kept only a playing voice clip that the Starberry
# line cut, and replayed it. Two other cuts still dropped speech: a Honey chirp
# caption cut by a later forced line, and a paused clip (pause menu) cut by a
# later forced line. Now the channel keeps whatever it holds when a line takes
# it, and replays or resumes it when that line ends.
#   1. A clip is playing; the pause pauses it part-way; the Starberry pickup
#      takes the channel; the berry clip ends -> the paused clip is RESUMED
#      where it stopped (source "resumed" in the narration log, its caption
#      back, playback position not back at 0). Old: never resumed;
#   2. A Honey chirp caption is on the channel (no clip); a forced voice line
#      takes the channel; when it ends -> the chirp caption plays again.
#      Old: the chirp caption is lost.
#
#   qa.ps1 -Out build/qa/571/l3 -Scenario tools/qa/qa_571_l3_cut_speech.gd
extends "res://tools/qa/qa_base.gd"

const BOTH_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"cove-beacon-lit\",\"hollow-welcome-light\",\"hollow-bell-amber\",\"hollow-bell-violet\",\"hollow-bell-jade\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\",\"cove-shell-three\",\"cove-shell-one\",\"cove-shell-two\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\",\"cove-treasure-dive\"],\"return_lights\":[],\"revision\":960,\"shards\":[],\"solved\":[],\"stars\":[\"falls\",\"words\",\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-cove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"peaks\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(BOTH_SAVE)
	f.close()

func _stand(at: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var progress = game.progress
	var island = game.island
	_check(str(island.id) == "peaks", "L3: the fixture boots in Pattern Peaks")
	_check(is_instance_valid(island.berry), "L3: the Peaks Starberry is waiting")
	if not is_instance_valid(island.berry):
		_complete()
		return
	var intro: Array = island.definition.get("story", {}).get("intro", [])
	var outro: Array = island.definition.get("story", {}).get("outro", [])
	var clip_id: String = str(intro[0]) if intro.size() >= 2 else "story-peaks-arrive"
	var caption: String = str(intro[1]) if intro.size() >= 2 else ""
	var berry_id: String = str(outro[0]) if outro.size() >= 2 else "story-peaks-complete"
	var clip: AudioStream = game.catalog.clip(clip_id)
	var berry_clip: AudioStream = game.catalog.clip(berry_id)
	_check(clip != null and berry_clip != null, "L3: the clips exist (%s, %s)" % [clip_id, berry_id])
	if clip == null or berry_clip == null:
		_complete()
		return
	var clip_file: String = clip.resource_path.get_file()
	var berry_file: String = berry_clip.resource_path.get_file()
	# 1. Paused clip cut by the Starberry line.
	game._speak(clip, caption)
	await _seconds(0.7)
	_check(game.voice.playing and game._voice_stream_id() == clip_id, "L3 paused: a clip is playing before the pause ('%s')" % game._voice_stream_id())
	var mark := NarrationLog.events.size()
	game.voice.stream_paused = true
	await _frames(3)
	var paused_at: float = game.voice.get_playback_position()
	print("L3 paused_at=%.2f playing=%s" % [paused_at, str(game.voice.playing)])
	_check(paused_at > 0.15, "L3 paused: the clip was paused part-way (%.2f s)" % paused_at)
	_stand(Vector3(2.4, 0.0, 6.2))
	await _frames(12)
	print("L3 pickup vid=%s paused=%s caption='%s'" % [game._voice_stream_id(), str(game.voice.stream_paused), str(game.hud.caption.text)])
	_check(progress.stars.has("peaks") and game._voice_stream_id() == berry_id, "L3 paused: the Starberry line takes the channel at pickup ('%s')" % game._voice_stream_id())
	game.voice.stream_paused = false
	var resumed := {}
	for i in 1800:
		var events: Array = NarrationLog.events
		for j in range(mark, events.size()):
			var e: Dictionary = events[j]
			if str(e.status) == "playing" and str(e.id) == clip_file and str(e.source) == "resumed":
				resumed = e
				break
		if not resumed.is_empty():
			break
		await _frames(1)
	await _frames(2)
	print("L3 resumed=%s vid=%s playing=%s pos=%.2f caption='%s' reason='%s'" % [str(not resumed.is_empty()), game._voice_stream_id(), str(game.voice.playing), game.voice.get_playback_position(), str(game.hud.caption.text), str(resumed.get("reason", ""))])
	_check(not resumed.is_empty(), "L3 paused: the paused clip is resumed after the line that cut it (old: never resumed)")
	_check(game._voice_stream_id() == clip_id and str(game.hud.caption.text) == caption, "L3 paused: the resumed clip has its caption back ('%s')" % str(game.hud.caption.text))
	_check(str(resumed.get("reason", "")) == caption.left(56), "L3 paused: the resumed event carries the clip's caption")
	_check(game.voice.get_playback_position() >= paused_at - 0.3, "L3 paused: the clip resumes from where it stopped (%.2f s now, paused at %.2f s), not from the start" % [game.voice.get_playback_position(), paused_at])
	# 2. Honey chirp caption cut by a forced voice line.
	game._cancel_narration("qa571")
	await _frames(8)
	_check(not game.voice.playing, "L3 chirp: the channel is quiet before the chirp test")
	var chirp := "Honey says something that a later line cuts"
	var mark2 := NarrationLog.events.size()
	game._speak(null, chirp)
	await _frames(3)
	_check(str(game.hud.caption.text) == chirp and not game.voice.playing, "L3 chirp: the Honey chirp caption is on the channel ('%s')" % str(game.hud.caption.text))
	var forced_caption := "A forced voice line takes the channel."
	game._speak(berry_clip, forced_caption, true)
	await _frames(3)
	_check(game.voice.playing and game._voice_stream_id() == berry_id and str(game.hud.caption.text) == forced_caption, "L3 chirp: the forced line takes the channel ('%s')" % str(game.hud.caption.text))
	var forced_seen := -1
	var chirp_again := {}
	for i in 1800:
		var events2: Array = NarrationLog.events
		if forced_seen < 0:
			for j in range(mark2, events2.size()):
				var e2: Dictionary = events2[j]
				if str(e2.status) == "playing" and str(e2.id) == berry_file and str(e2.source) == "voice":
					forced_seen = j
					break
		elif forced_seen >= 0:
			for j in range(forced_seen + 1, events2.size()):
				var e3: Dictionary = events2[j]
				if str(e3.status) == "playing":
					chirp_again = e3
					break
		if not chirp_again.is_empty():
			break
		await _frames(1)
	print("L3 chirp_again id='%s' source='%s' reason='%s'" % [str(chirp_again.get("id", "")), str(chirp_again.get("source", "")), str(chirp_again.get("reason", ""))])
	_check(str(chirp_again.get("id", "")) == "chirp" and str(chirp_again.get("source", "")) == "captioned" and str(chirp_again.get("reason", "")) == chirp.left(56), "L3 chirp: the cut chirp caption plays again after the line that cut it, with its words (old: lost)")
	_complete()
