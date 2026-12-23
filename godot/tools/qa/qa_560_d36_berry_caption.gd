# Piece 560 guard (D36): a Starberry pickup always wins the caption at the
# moment of pickup. In 559 the hub's Mossy Puff greeting spoke its fact in
# Peaks and Cove (the cached Meadow compared the child's other-island xz with
# the hub Puff's home, 4.6, 9.4) and a story line that arrived while a clip
# played parked behind it, so the Puff fact held the caption over the berry.
#   1. Peaks: standing within the hub Puff's greet radius (2.4, 9.4) the hub
#      Puff does not greet and no Mossy Puff caption comes up;
#   2. Peaks: with the Puff fact clip playing, stepping to the Starberry
#      gives the land's berry line as the caption at once (not the fact);
#   3. Cove (after travel): the same two checks at the Cove berry.
#
#   qa.ps1 -Out build/qa/560/d36 -Scenario tools/qa/qa_560_d36_berry_caption.gd
# On 99cdeea the hub Puff greets in Peaks and the Puff fact holds the caption
# over the berry line; after the 560 fix all checks hold.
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


## Stand near the hub Puff's home xz in the live land (not on its berry) and
## wait for a greet that must not come; then speak the fact clip and step onto
## the berry.
func _check_land(tag: String, hub_spot: Vector3, berry_stand: Vector3, want_prefix: String, want_story: String) -> void:
	var progress = game.progress
	var island = game.island
	_stand(hub_spot)
	await _seconds(1.5)
	print("P560_D36 %s greet_cd=%.1f caption='%s'" % [tag, game.mossy_greet_cd, str(game.hud.caption.text)])
	_check(game.mossy_greet_cd == 0.0 and not str(game.hud.caption.text).contains("Mossy Puff"), "D36 %s: the hub Puff does not greet in this land (greet_cd=%.1f caption='%s')" % [tag, game.mossy_greet_cd, str(game.hud.caption.text)])
	# A fact clip is playing when the child steps onto the Starberry.
	game._speak(game.MOSSY_FACT, game.MOSSY_CAPTION)
	await _frames(3)
	print("P560_D36 %s fact-up caption='%s' voice=%s" % [tag, str(game.hud.caption.text), str(game.voice.playing)])
	_check(str(game.hud.caption.text).contains("Mossy Puff"), "D36 %s: the fact caption is up before the pickup" % tag)
	_stand(berry_stand)
	await _frames(10)
	print("P560_D36 %s pickup caption='%s' star=%s story=%s" % [tag, str(game.hud.caption.text), str(progress.stars.has(island.id)), str(progress.story.has(want_story))])
	_check(progress.stars.has(island.id), "D36 %s: the Starberry is taken" % tag)
	_check(bool(progress.story.get(want_story, false)), "D36 %s: %s is recorded" % [tag, want_story])
	_check(str(game.hud.caption.text).begins_with(want_prefix), "D36 %s: the berry line is the caption at pickup ('%s')" % [tag, str(game.hud.caption.text)])
	_check(not str(game.hud.caption.text).contains("Mossy Puff"), "D36 %s: the Puff fact does not hold the caption at pickup ('%s')" % [tag, str(game.hud.caption.text)])


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_check(str(game.island.id) == "peaks", "D36: the fixture boots in Pattern Peaks")
	_check(bool(game.mossy_at_home) and is_instance_valid(game.mossy_creature), "D36: the hub Mossy Puff is at home (the greet would be armed)")
	_check(is_instance_valid(game.island.berry), "D36: the Peaks Starberry is waiting")
	if not is_instance_valid(game.island.berry) or not bool(game.mossy_at_home):
		_allow_early_exit()
		return
	# Peaks berry at (2.4, 6); hub Puff home xz (4.6, 9.4).
	await _check_land("peaks", Vector3(2.4, 0, 9.4), Vector3(2.4, 0, 6.2), "The peaks are steady again", "story-peaks-complete")

	# Travel to the Cove the way the portal does.
	game._request_travel("cove")
	var arrived := false
	for i in 1200:
		await _frames(1)
		if is_instance_valid(game.island) and str(game.island.id) == "cove" and not bool(game.travel_queued):
			arrived = true
			break
	_check(arrived, "D36: the probe travelled to Pebblecount Cove")
	if not arrived:
		_complete()
		return
	await _seconds(1.0)
	_check(is_instance_valid(game.island.berry), "D36: the Cove Starberry is waiting after travel")
	if not is_instance_valid(game.island.berry):
		_complete()
		return
	# Cove berry at (6, 8.2); hub Puff home xz (4.6, 9.4).
	await _check_land("cove", Vector3(2.6, 0, 9.4), Vector3(6.0, 0, 8.3), "The cove is counting again", "story-cove-complete")
	_complete()
