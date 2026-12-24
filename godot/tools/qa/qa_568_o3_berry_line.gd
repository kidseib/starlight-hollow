# Piece 568 guard (O3): the forced Starberry line cuts the clip that is
# playing and the cut line is never replayed. 560 (D36) made the berry line
# take the channel and the caption at pickup; the cut line is lost.
#   1. A clip is playing on the channel; the child steps onto the Peaks
#      Starberry: the berry caption is up at once (the D36 rule stays);
#   2. When the berry clip ends, the cut clip plays again from its start with
#      its caption back (old: the cut clip is gone and the next parked line
#      plays instead).
#
#   qa.ps1 -Out build/qa/568/o3 -Scenario tools/qa/qa_568_o3_berry_line.gd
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
	_check(str(island.id) == "peaks", "O3: the fixture boots in Pattern Peaks")
	_check(is_instance_valid(island.berry), "O3: the Peaks Starberry is waiting")
	if not is_instance_valid(island.berry):
		_complete()
		return
	var intro: Array = island.definition.get("story", {}).get("intro", [])
	var outro: Array = island.definition.get("story", {}).get("outro", [])
	var clip_id: String = str(intro[0]) if intro.size() >= 2 else "story-peaks-arrive"
	var caption: String = str(intro[1]) if intro.size() >= 2 else ""
	var berry_clip: String = str(outro[0]) if outro.size() >= 2 else "story-peaks-complete"
	var stream: AudioStream = game.catalog.clip(clip_id)
	_check(stream != null, "O3: the clip that will be interrupted exists (%s)" % clip_id)
	if stream == null:
		_complete()
		return
	# Put the clip on the channel (the way a story arrival or a sign line does).
	game._speak(stream, caption)
	await _frames(6)
	print("P568_O3 before playing=%s vid=%s caption='%s'" % [str(game.voice.playing), game._voice_stream_id(), str(game.hud.caption.text)])
	_check(game.voice.playing and game._voice_stream_id() == clip_id and str(game.hud.caption.text) == caption, "O3: a clip is playing before the pickup ('%s')" % str(game.hud.caption.text))
	# Step onto the Starberry.
	var pickup_ms := Time.get_ticks_msec()
	_stand(Vector3(2.4, 0.0, 6.2))
	await _frames(12)
	print("P568_O3 pickup caption='%s' vid=%s star=%s" % [str(game.hud.caption.text), game._voice_stream_id(), str(progress.stars.has("peaks"))])
	_check(str(game.hud.caption.text).begins_with("The peaks are steady again"), "O3: the berry line is the caption at pickup ('%s')" % str(game.hud.caption.text))
	_check(progress.stars.has("peaks") and game.voice.playing and game._voice_stream_id() == berry_clip, "O3: the berry clip is on the channel at pickup (%s)" % game._voice_stream_id())
	# 571 (L2): wait for the berry clip to end and the cut clip to play again by
	# reading the narration log, so the wait works in a windowed run (the replay
	# stays on the channel for seconds) and in a headless run (the replay and the
	# next queued line can both finish inside the same tick, so a `while
	# voice.playing` loop missed the replay; the assertions are the same).
	# NarrationLog writes the clip's file name (with its extension), not the id.
	var berry_file: String = (game.catalog.clip(berry_clip) as AudioStream).resource_path.get_file()
	var clip_file: String = stream.resource_path.get_file()
	var berry_seen := -1
	var first_after := {}
	var waited := 0
	while waited < 1800:
		var events: Array = NarrationLog.events
		if berry_seen < 0:
			for i in range(events.size() - 1, -1, -1):
				var e: Dictionary = events[i]
				if str(e.status) == "playing" and str(e.id) == berry_file and str(e.source) == "voice" and int(e.time) >= pickup_ms:
					berry_seen = i
					break
		elif berry_seen >= 0:
			for i in range(berry_seen + 1, events.size()):
				var e2: Dictionary = events[i]
				if str(e2.status) == "playing" and str(e2.source) == "voice":
					first_after = e2
					break
		if not first_after.is_empty():
			break
		await _frames(1)
		waited += 1
	await _frames(4)
	var replay_id := str(first_after.get("id", ""))
	var replay_had := str(first_after.get("reason", ""))
	print("P568_O3 after waited=%d berry_seen=%d playing=%s vid=%s caption='%s' first_after='%s' reason='%s'" % [waited, berry_seen, str(game.voice.playing), game._voice_stream_id(), str(game.hud.caption.text), replay_id, replay_had])
	_check(replay_id == clip_file, "O3: the cut clip plays again first after the berry clip, from its start (first voice line after the berry clip: '%s')" % replay_id)
	_check(replay_had == caption.left(56), "O3: the replayed clip has its caption back ('%s')" % replay_had)
	_complete()
