# Piece 568 guard (O4): mossy_greet_cd does not tick down while the Meadow is
# cached in another land. The greet cooldown is 11 s; the early return in
# _mossy_tick froze it away from the hub, so a greet mid-cooldown could wait
# out its remaining seconds after the return to the Meadow.
#   1. At home in the Meadow the Puff greets (cooldown 11 s);
#   2. Travel to Words for 6 s and back: the cooldown has run down in real
#      time (old: still ~10.5 s, frozen; new: about 11 - 7.8 = ~3 s);
#   3. Standing at the Puff the greet comes back within a few seconds (old:
#      no greet, the cooldown still had ~9 s to run).
#
#   qa.ps1 -Out build/qa/568/o4 -Scenario tools/qa/qa_568_o4_greet_cd.gd
extends "res://tools/qa/qa_base.gd"

const BOTH_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"cove-beacon-lit\",\"hollow-welcome-light\",\"hollow-bell-amber\",\"hollow-bell-violet\",\"hollow-bell-jade\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\",\"cove-shell-three\",\"cove-shell-one\",\"cove-shell-two\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\",\"cove-treasure-dive\"],\"return_lights\":[],\"revision\":960,\"shards\":[],\"solved\":[],\"stars\":[\"falls\",\"words\",\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-cove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"peaks\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var d: Dictionary = JSON.parse_string(BOTH_SAVE)
	d["zone"] = "meadow"
	var st: Array = d.get("story", [])
	# 560 D36 fixture: opening arc off in the Meadow (the Puff fact is spoken).
	if not st.has("star-lantern-lit"):
		st.append("star-lantern-lit")
	d["story"] = st
	var stars = d.get("stars", [])
	if stars is Array:
		(stars as Array).erase("grove")
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func _stand(at: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false

func _travel(id: String) -> bool:
	game._request_travel(id)
	for i in 2400:
		await _frames(1)
		if is_instance_valid(game.island) and str(game.island.id) == id and not bool(game.travel_queued):
			return true
	return false

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_check(str(game.island.id) == "meadow", "O4: the fixture boots in Sunbeam Meadow")
	_check(bool(game.mossy_at_home) and is_instance_valid(game.mossy_creature), "O4: the hub Mossy Puff is at home")
	_check(not game._opening_arc(), "O4: the fixture has the opening arc off (the Puff fact is spoken)")
	if not bool(game.mossy_at_home) or not is_instance_valid(game.mossy_creature):
		_complete()
		return
	var puff: Vector3 = game.mossy_creature.position
	_stand(Vector3(puff.x, 0.0, puff.z + 1.6))
	await _seconds(0.6)
	print("P568_O4 first greet_cd=%.2f caption='%s'" % [game.mossy_greet_cd, str(game.hud.caption.text)])
	_check(game.mossy_greet_cd > 9.0 and str(game.hud.caption.text).contains("Mossy Puff"), "O4: at home the Puff greets and speaks the fact (cooldown %.1f, caption '%s')" % [game.mossy_greet_cd, str(game.hud.caption.text)])
	var ok := await _travel("words")
	_check(ok, "O4: the child travelled to Storysong Glade")
	if not ok:
		_complete()
		return
	await _seconds(6.0)
	ok = await _travel("meadow")
	_check(ok, "O4: the child travelled back to the Meadow")
	await _frames(4)
	print("P568_O4 return greet_cd=%.2f caption='%s'" % [game.mossy_greet_cd, str(game.hud.caption.text)])
	_check(game.mossy_greet_cd < 6.0, "O4: the greet cooldown ran down while the Meadow was cached elsewhere (cooldown %.1f)" % game.mossy_greet_cd)
	# Back at the Puff: the greet comes back.
	var puff2: Vector3 = game.mossy_creature.position
	_stand(Vector3(puff2.x, 0.0, puff2.z + 1.6))
	var greeted := false
	var caption_said := false
	for i in 300:
		await _frames(1)
		if game.mossy_greet_cd > 10.5:
			greeted = true
		if str(game.hud.caption.text).contains("Mossy Puff"):
			caption_said = true
		if greeted and caption_said:
			break
	print("P568_O4 again greeted=%s caption_said=%s greet_cd=%.2f caption='%s'" % [str(greeted), str(caption_said), game.mossy_greet_cd, str(game.hud.caption.text)])
	_check(greeted and caption_said, "O4: back at the Puff the greet fires again within a few seconds (cooldown %.1f, caption '%s')" % [game.mossy_greet_cd, str(game.hud.caption.text)])
	_complete()
