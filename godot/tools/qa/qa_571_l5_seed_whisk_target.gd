# Piece 571 guard (L5): the Grove Star Seed pill (568 O9) set its named target
# only with the Leafwhisk stowed, so with the whisk out the click had no named
# target behind it. The named target is now set in both cases.
#   1. Glade open, Star Seed showing, Leafwhisk stowed, facing the seed within
#      reach: pill `Click  take the Star Seed`, named target and prompt target
#      are the seed's own target;
#   2. Leafwhisk out (Q): pill `Q  Stow the Leafwhisk  •  then Click: take the
#      Star Seed`, and the named target and prompt target are still the seed's
#      own target (old: prompt target null, no named target);
#   3. Leafwhisk stowed again (Q): the Click pill and the named target are back.
#
#   qa.ps1 -Out build/qa/571/l5 -Scenario tools/qa/qa_571_l5_seed_whisk_target.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\"],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var d: Dictionary = JSON.parse_string(GROVE_SAVE)
	d["zone"] = "grove"
	d["quests"] = ["grove-lost-letters"]
	d["quest_items"] = ["grove-letter-s", "grove-letter-u", "grove-letter-n"]
	var st: Array = d.get("story", [])
	for k in ["rescue-grove-letter-s", "rescue-grove-letter-u", "rescue-grove-letter-n"]:
		if not st.has(k):
			st.append(k)
	d["story"] = st
	var stars = d.get("stars", [])
	if stars is Array:
		(stars as Array).erase("grove")
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func _place_at(at: Vector3, yaw: float, pitch: float) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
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
	var story: GroveStory = game.island.grove_story
	var hud = game.hud
	_check(game.island.id == "grove" and story != null and story.is_waiting_for_star(), "L5: the fixture boots in the Grove with the glade seed waiting")
	if story == null or not story.is_waiting_for_star() or not is_instance_valid(story.star):
		_allow_early_exit()
		return
	var sp: Vector3 = story.star.global_position
	_place_at(Vector3(sp.x, 0.0, sp.z + 2.4), 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(sp + Vector3(0, 0.1, 0))
	await _frames(12)
	var pill_stowed: String = hud.prompt_text
	print("L5 stowed pill='%s' named_seed=%s pt_seed=%s" % [pill_stowed, str(explorer._named_prompt_target() == story.star_target), str(explorer.prompt_target == story.star_target)])
	_check(pill_stowed.begins_with("Click") and pill_stowed.contains("take the Star Seed"), "L5 stowed: the pill names the click ('%s')" % pill_stowed)
	_check(explorer._named_prompt_target() == story.star_target and explorer.prompt_target == story.star_target, "L5 stowed: the named target and prompt target are the seed's own target")
	# Leafwhisk out.
	await _tap(KEY_Q)
	await _frames(8)
	var pill_whisk: String = hud.prompt_text
	print("L5 whisk pill='%s' using_whisk=%s named_seed=%s pt_seed=%s pt_null=%s" % [pill_whisk, str(explorer.using_whisk), str(explorer._named_prompt_target() == story.star_target), str(explorer.prompt_target == story.star_target), str(explorer.prompt_target == null)])
	_check(explorer.using_whisk, "L5 whisk: the Leafwhisk is out")
	_check(pill_whisk.contains("Stow the Leafwhisk") and pill_whisk.contains("take the Star Seed"), "L5 whisk: the pill still says stow first ('%s')" % pill_whisk)
	_check(explorer.prompt_target == story.star_target, "L5 whisk: with the Leafwhisk out the prompt target is still the seed's own target (old: null)")
	_check(explorer._named_prompt_target() == story.star_target, "L5 whisk: with the Leafwhisk out the named target still resolves to the seed")
	# Leafwhisk stowed again.
	await _tap(KEY_Q)
	await _frames(8)
	var pill_again: String = hud.prompt_text
	print("L5 again pill='%s' named_seed=%s" % [pill_again, str(explorer._named_prompt_target() == story.star_target)])
	_check(not explorer.using_whisk and pill_again.begins_with("Click") and pill_again.contains("take the Star Seed"), "L5 again: stowed again the Click pill is back ('%s')" % pill_again)
	_check(explorer.prompt_target == story.star_target and explorer._named_prompt_target() == story.star_target, "L5 again: the named target is the seed's own target")
	_complete()
