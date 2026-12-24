# Piece 568 guard (O5): travel away and back inside 2.5 s of a Hollow bell
# rebuilds the Hollow and resets bell_hint_hold, so the hourglass hint fires
# over the bell card. 560 (D35) put the hold on the Wishing Lights instance;
# the rebuilt instance starts at 0.
#   1. Three bells ring in Lantern Hollow: bell_hint_hold is set (2.5 s);
#   2. The Hollow is rebuilt within the hold (a new Wishing Lights built the
#      way island_runtime builds it, on the same save): the remaining hold is
#      still there (old: 0.0). A real travel round trip is about 5 s in
#      headless and longer in the veiled game, so the rebuild call is used
#      directly: it is the same `build(checkpoint, _ground_at)` the new
#      Hollow runs;
#   3. Standing at the hourglass within the remaining hold: the hint does not
#      fire yet; when the hold runs out the hint fires, once, with its caption.
#
#   qa.ps1 -Out build/qa/568/o5 -Scenario tools/qa/qa_568_o5_bell_hold.gd
extends "res://tools/qa/qa_base.gd"

const HOLLOW_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":true,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"cove-beacon-lit\",\"hollow-welcome-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"hollow\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\",\"cove-shell-three\",\"cove-shell-one\",\"cove-shell-two\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\",\"cove-treasure-dive\"],\"return_lights\":[],\"revision\":961,\"shards\":[],\"solved\":[\"hollow-lantern-pattern\"],\"stars\":[\"falls\",\"words\",\"grove\",\"peaks\",\"cove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-peaks-complete\",\"story-cove-arrive\",\"story-cove-complete\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(HOLLOW_SAVE)
	f.close()

func _stand(at: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false

## 568: one real travel (the synchronous `_travel`, the same call the veiled
## request ends in) to show the cost that makes the trip window unreachable.
func _travel(id: String) -> bool:
	game._travel(id)
	await _frames(2)
	return is_instance_valid(game.island) and str(game.island.id) == id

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
	_check(str(game.island.id) == "hollow", "O5: the fixture boots in Lantern Hollow")
	var wl = game.island.wishing_lights
	var hour = game.island.hour
	_check(is_instance_valid(wl) and is_instance_valid(hour), "O5: the Wishing Lights and the hourglass are built")
	if not is_instance_valid(wl) or not is_instance_valid(hour):
		_complete()
		return
	_check(bool(progress.ended) and wl.objective().begins_with("Make the bells sing"), "O5: the fixture is ended with the bell-stone card up ('%s')" % wl.objective())
	# Ring amber, violet and jade, as 560 D35 does.
	_stand(Vector3(3.7, 0, 18.2))
	await _seconds(0.4)
	_stand(Vector3(6.5, 0, 15.9))
	await _seconds(0.4)
	_stand(Vector3(3.7, 0, 13.3))
	await _seconds(0.35)
	var ring_ms := Time.get_ticks_msec()
	var ring_hold: float = wl.bell_hint_hold
	print("P568_O5 ring holes=%s jade=%s hold=%.2f objective='%s'" % [str(progress.gates.has("hollow-bell-amber")) and str(progress.gates.has("hollow-bell-violet")), str(progress.gates.has("hollow-bell-jade")), ring_hold, wl.objective()])
	_check(bool(progress.gates.get("hollow-bell-jade", false)) and ring_hold > 2.0, "O5: the third bell rang and set the 2.5 s hold (hold %.2f, card '%s')" % [ring_hold, wl.objective()])
	_check(not hour.hinted_once, "O5: no hourglass hint has fired before the trip")
	# The Hollow rebuilt inside the hold: a new Wishing Lights on the same save,
	# built the way island_runtime builds it (`wishing_lights.build(checkpoint,
	# _ground_at)`). This is the instance a quick away-and-back would get.
	var elapsed := float(Time.get_ticks_msec() - ring_ms) / 1000.0
	var wl2 = load("res://world/adventure/wishing_lights.gd").new()
	wl2.build(progress, game.island._ground_at)
	var left := maxf(0.0, 2.5 - elapsed)
	print("P568_O5 rebuilt elapsed=%.2f hold=%.2f left=%.2f hour_hint_hold=%.2f card='%s'" % [elapsed, wl2.bell_hint_hold, left, wl2.hour_hint_hold(), wl2.objective()])
	_check(wl2 != wl and is_instance_valid(wl2), "O5: a rebuilt Wishing Lights instance is built on the same save")
	_check(wl2.bell_hint_hold > maxf(0.05, left - 0.35), "O5: the hold survived the rebuild (hold %.2f, expected about %.2f after %.2f s)" % [wl2.bell_hint_hold, left, elapsed])
	_check(wl2.hour_hint_hold() > maxf(0.05, left - 0.35), "O5: the rebuilt instance still holds the hourglass hint (%.2f)" % wl2.hour_hint_hold())
	_check(wl2.objective().contains("wish"), "O5: the card is still the wish card ('%s')" % wl2.objective())
	wl2.free()
	# Stand at the hourglass in the live Hollow while the hold still has time.
	var hour2 = hour
	var stand_pos: Vector3 = hour2.stand.global_position
	_stand(stand_pos)
	await _frames(2)
	var remain_now: float = hour2.hint_hold
	print("P568_O5 stand hint_hold=%.2f wl_hold=%.2f hinted=%s" % [remain_now, wl.bell_hint_hold, str(hour2.hinted_once)])
	if remain_now > 0.6:
		await _seconds(0.4)
		print("P568_O5 held hinted=%s hint_hold=%.2f caption='%s'" % [str(hour2.hinted_once), hour2.hint_hold, str(game.hud.caption.text)])
		_check(not hour2.hinted_once, "O5: standing at the hourglass within the remaining hold the hint does not fire yet")
	# The hold runs out: the hint fires, once, and its caption comes up.
	var fired := false
	for i in 600:
		await _frames(1)
		if hour2.hinted_once:
			fired = true
			break
	_check(fired, "O5: the hint fires the first quiet time after the hold runs out")
	var shown := false
	for i in 600:
		await _frames(1)
		if str(game.hud.caption.text).contains("hourglass"):
			shown = true
			break
	print("P568_O5 fired hinted=%s caption='%s'" % [str(hour2.hinted_once), str(game.hud.caption.text)])
	_check(shown, "O5: the hourglass caption is up after the hold ('%s')" % str(game.hud.caption.text))
	_complete()
