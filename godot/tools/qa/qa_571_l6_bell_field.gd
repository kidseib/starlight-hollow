# Piece 571 guard (L6): the runtime-only wall-clock field
# `bell_hint_hold_until_msec` (568 O5) stayed on the save object after the hold
# had expired. It is now cleared when it expires (on the live Hollow's tick and
# on a rebuild), and it is still never written to a save file.
#   1. A fresh Hollow save starts with 0;
#   2. Three bells ring: a wall-clock end is set on the save object (2.5 s);
#   3. The hold runs out: the field is cleared to 0 (old: the stale end stays);
#   4. A rebuilt Wishing Lights on a save whose end is already past clears the
#      field at once (old: stays);
#   5. write() puts no hold field into the save file.
#
#   qa.ps1 -Out build/qa/571/l6 -Scenario tools/qa/qa_571_l6_bell_field.gd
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
	_check(str(game.island.id) == "hollow", "L6: the fixture boots in Lantern Hollow")
	var wl = game.island.wishing_lights
	_check(is_instance_valid(wl) and bool(progress.ended) and wl.objective().begins_with("Make the bells sing"), "L6: the fixture is ended with the bell-stone card up ('%s')" % wl.objective())
	if not is_instance_valid(wl):
		_complete()
		return
	_check(progress.bell_hint_hold_until_msec == 0, "L6 start: a fresh Hollow save carries no hold end (%d)" % progress.bell_hint_hold_until_msec)
	# Ring amber, violet and jade, as 560 D35 / 568 O5 do.
	_stand(Vector3(3.7, 0, 18.2))
	await _seconds(0.4)
	_stand(Vector3(6.5, 0, 15.9))
	await _seconds(0.4)
	_stand(Vector3(3.7, 0, 13.3))
	await _seconds(0.35)
	var until: int = progress.bell_hint_hold_until_msec
	var ring_now := Time.get_ticks_msec()
	print("L6 ring until-now=%d hold=%.2f jade=%s" % [until - ring_now, wl.bell_hint_hold, str(progress.gates.get("hollow-bell-jade", false))])
	_check(bool(progress.gates.get("hollow-bell-jade", false)) and until > ring_now, "L6 ring: the third bell sets a wall-clock hold end on the save object (%d ms ahead)" % (until - ring_now))
	# Let the hold run out while the live Hollow ticks every frame.
	var cleared_at := -1
	for i in 600:
		await _frames(1)
		if progress.bell_hint_hold_until_msec == 0:
			cleared_at = Time.get_ticks_msec()
			break
	print("L6 expiry field=%d hold=%.2f cleared_after_end_ms=%d" % [progress.bell_hint_hold_until_msec, wl.bell_hint_hold, cleared_at - until if cleared_at > 0 else -1])
	_check(progress.bell_hint_hold_until_msec == 0, "L6 expiry: when the hold expires the save field is cleared to 0 (old: the stale end stays on the save object)")
	_check(wl.bell_hint_hold <= 0.0, "L6 expiry: the instance hold has run out too (%.2f)" % wl.bell_hint_hold)
	# A rebuild clears an already-expired end.
	progress.bell_hint_hold_until_msec = Time.get_ticks_msec() - 25
	var wl2 = load("res://world/adventure/wishing_lights.gd").new()
	wl2.build(progress, game.island._ground_at)
	print("L6 build-expired field=%d hold=%.2f" % [progress.bell_hint_hold_until_msec, wl2.bell_hint_hold])
	_check(progress.bell_hint_hold_until_msec == 0, "L6 build: a rebuilt Hollow clears an already-expired hold end off the save object (old: stays)")
	_check(wl2.bell_hint_hold <= 0.0, "L6 build: an expired hold restores nothing (%.2f)" % wl2.bell_hint_hold)
	wl2.free()
	# Never written to a save file.
	progress.bell_hint_hold_until_msec = Time.get_ticks_msec() + 2500
	progress.write()
	var raw := FileAccess.get_file_as_string("%s-%d.json" % [base, progress.checkpoint % 2])
	print("L6 file bytes=%d has_bell_hint=%s" % [raw.length(), str(raw.find("bell_hint") >= 0)])
	_check(raw.length() > 0 and raw.find("bell_hint") < 0 and raw.find("until_msec") < 0, "L6 file: the runtime hold end is never written to a save file")
	progress.bell_hint_hold_until_msec = 0
	_complete()
