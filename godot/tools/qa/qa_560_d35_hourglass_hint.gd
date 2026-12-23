# Piece 560 guard (D35): the Hollow hourglass hint must not land on a
# bell-stone card. The hourglass stand is in reach of the bell stones, so the
# one-shot proximity hint used to fire while the "Make the bells sing  n / 3"
# card was up (and right after a bell rang).
#   1. Bell-stone card up (welcome lit, 0 bells), standing at the hourglass
#      for 1.2 s: no hint;
#   2. amber bell rings (card 1 / 3), back at the hourglass right away: no
#      hint;
#   3. violet and jade ring (card moves to the wish), back at the hourglass
#      within the 2.5 s hold: no hint yet;
#   4. the first quiet time (hold run out, still near the hourglass): the hint
#      fires, once, with its caption;
#   5. the hint is not removed: with the welcome lantern unlit (no bell card)
#      the same stand fires the hint at once.
#
#   qa.ps1 -Out build/qa/560/d35 -Scenario tools/qa/qa_560_d35_hourglass_hint.gd
# On 99cdeea check 1 fails (the hint fires at the hourglass with the bell card
# up); after the 560 fix all checks hold.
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
	_check(island.id == "hollow", "D35: the fixture boots in Lantern Hollow")
	var wl = island.wishing_lights
	var hour = island.hour
	_check(is_instance_valid(wl) and is_instance_valid(hour), "D35: the Wishing Lights and the hourglass are built")
	if not is_instance_valid(wl) or not is_instance_valid(hour):
		_allow_early_exit()
		return
	_check(bool(progress.ended), "D35: the fixture is an ended save")
	_check(wl.objective().begins_with("Make the bells sing"), "D35: the bell-stone card is up at the start ('%s')" % wl.objective())
	var stand_pos: Vector3 = hour.stand.global_position

	# 1. Bell-stone card up, standing at the hourglass: no hint.
	_stand(stand_pos)
	await _seconds(1.2)
	print("P560_D35 a card='%s' hinted=%s caption='%s'" % [wl.objective(), str(hour.hinted_once), str(game.hud.caption.text)])
	_check(not hour.hinted_once, "D35: with the bell-stone card up the hourglass hint does not fire")
	_check(not str(game.hud.caption.text).contains("hourglass"), "D35: no hourglass caption while the bell card is up ('%s')" % str(game.hud.caption.text))
	await _seconds(1.4)
	_check(not hour.hinted_once, "D35: still no hint after 2.6 s at the hourglass with the bell card up")

	# 2. Amber bell rings (card 1 / 3), back at the hourglass right away.
	_stand(Vector3(3.7, 0, 18.2))
	await _seconds(0.4)
	_check(bool(progress.gates.get("hollow-bell-amber", false)), "D35: the amber bell rang (gate hollow-bell-amber)")
	_check(wl.objective().contains("1 / 3"), "D35: the card now counts 1 / 3 ('%s')" % wl.objective())
	_stand(stand_pos)
	await _seconds(1.2)
	print("P560_D35 b card='%s' hinted=%s caption='%s'" % [wl.objective(), str(hour.hinted_once), str(game.hud.caption.text)])
	_check(not hour.hinted_once, "D35: right after the first bell rang the hint is still held (card 1 / 3)")

	# 3. Violet and jade ring; the card moves on to the wish.
	_stand(Vector3(6.5, 0, 15.9))
	await _seconds(0.4)
	_check(bool(progress.gates.get("hollow-bell-violet", false)), "D35: the violet bell rang (gate hollow-bell-violet)")
	_stand(Vector3(3.7, 0, 13.3))
	await _seconds(0.35)
	_check(bool(progress.gates.get("hollow-bell-jade", false)), "D35: the jade bell rang (gate hollow-bell-jade)")
	_check(wl.objective().contains("wish"), "D35: the card moved on to the wish ('%s')" % wl.objective())

	# 4. Back at the hourglass within the 2.5 s hold: no hint yet.
	_stand(stand_pos)
	await _seconds(0.8)
	print("P560_D35 c card='%s' hinted=%s caption='%s'" % [wl.objective(), str(hour.hinted_once), str(game.hud.caption.text)])
	_check(not hour.hinted_once, "D35: within the couple of seconds after the last bell the hint waits")

	# 5. The first quiet time: the hint fires once and its caption comes up
	# (the wish line is still speaking, so the caption may arrive a moment
	# after the hint is emitted).
	var fired := false
	for i in 600:
		await _frames(1)
		if hour.hinted_once:
			fired = true
			break
	_check(fired, "D35: the hint fires the first quiet time the child is near the hourglass")
	var shown := false
	for i in 600:
		await _frames(1)
		if str(game.hud.caption.text).contains("hourglass"):
			shown = true
			break
	print("P560_D35 d hinted=%s caption='%s'" % [str(hour.hinted_once), str(game.hud.caption.text)])
	_check(shown, "D35: the hourglass caption is up after the quiet time ('%s')" % str(game.hud.caption.text))

	# 6. The hint is not removed: unlit welcome lantern (no bell card), the
	# same stand fires the hint at once.
	progress.gates.erase("hollow-welcome-light")
	wl._refresh()
	hour.hinted_once = false
	hour.hint_cooldown = 0.0
	_stand(stand_pos)
	await _seconds(0.6)
	print("P560_D35 e card='%s' hinted=%s caption='%s'" % [wl.objective(), str(hour.hinted_once), str(game.hud.caption.text)])
	_check(wl.objective().contains("welcome lantern"), "D35: with the welcome lantern unlit the card is not a bell card ('%s')" % wl.objective())
	_check(hour.hinted_once, "D35: with no bell card up the hourglass hint still fires")
	_check(str(game.hud.caption.text).contains("hourglass"), "D35: the hourglass caption is up when no bell card is in the way ('%s')" % str(game.hud.caption.text))
	_complete()
