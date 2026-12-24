# Piece 574 guard (A6): the wall-clock clear of `bell_hint_hold_until_msec` and
# the delta hold `bell_hint_hold` used two timebases, so a slow frame let the
# field clear while the hold still showed a small residual. Now `tick` clears
# both together on the wall-clock end.
#   1. An expired field with 0.40 s left on the delta hold: one tick(0.016)
#      clears the field AND the hold to 0.0 (old: field 0, hold 0.384);
#   2. A live field (1.5 s ahead): the same tick leaves the field and only
#      takes one delta off the hold (normal decrement unchanged).
#
#   qa.ps1 -Out build/qa/574/a6 -Scenario tools/qa/qa_574_a6_hold_timebase.gd
extends "res://tools/qa/qa_base.gd"

const HOLLOW_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":true,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"cove-beacon-lit\",\"hollow-welcome-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"hollow\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\",\"cove-shell-three\",\"cove-shell-one\",\"cove-shell-two\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\",\"cove-treasure-dive\"],\"return_lights\":[],\"revision\":961,\"shards\":[],\"solved\":[\"hollow-lantern-pattern\"],\"stars\":[\"falls\",\"words\",\"grove\",\"peaks\",\"cove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-peaks-complete\",\"story-cove-arrive\",\"story-cove-complete\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(HOLLOW_SAVE)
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
	var progress = game.progress
	var wl = game.island.wishing_lights
	_check(str(game.island.id) == "hollow" and is_instance_valid(wl), "A6: the fixture boots in Lantern Hollow with Wishing Lights up")
	if not is_instance_valid(wl):
		_allow_early_exit()
		return
	# 1. Wall-clock end already passed, delta hold has 0.40 s left.
	progress.bell_hint_hold_until_msec = Time.get_ticks_msec() - 5
	wl.bell_hint_hold = 0.40
	wl.tick(0.016, explorer)
	var hold_expired: float = wl.bell_hint_hold
	var field_expired: int = progress.bell_hint_hold_until_msec
	print("A6 expired field=%d hold=%.4f" % [field_expired, hold_expired])
	_check(field_expired == 0, "A6 expired: the wall-clock field is cleared to 0")
	_check(is_zero_approx(hold_expired), "A6 expired: the delta hold is cleared on the same tick as the wall-clock field (old: 0.384 left)")
	# 2. A live field: the delta hold only loses one delta.
	progress.bell_hint_hold_until_msec = Time.get_ticks_msec() + 1500
	wl.bell_hint_hold = 0.40
	wl.tick(0.016, explorer)
	var hold_live: float = wl.bell_hint_hold
	var field_live: int = progress.bell_hint_hold_until_msec
	print("A6 live field=%s hold=%.4f" % [str(field_live > 0), hold_live])
	_check(field_live > 0, "A6 live: a running hold keeps its wall-clock field")
	_check(absf(hold_live - 0.384) < 0.001, "A6 live: a running hold only loses one delta (%.4f)" % hold_live)
	# Leave the save clean for the next visitor of this fixture.
	progress.bell_hint_hold_until_msec = 0
	wl.bell_hint_hold = 0.0
	_complete()
