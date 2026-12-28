# Piece 574 guard (A5): with the Leafwhisk out, the Grove Star Seed's named target
# (set since 571 L5) took part in the explorer's aim redirect and pulled the aim
# away from another clickable under the reticle, though the whisk cannot take the
# seed (the pill says to stow first). Now the redirect only takes a named target
# the whisk can act on (has the "whisk" meta); with the whisk stowed nothing
# changes.
#   1. A dummy clickable sits on the camera ray between the camera and the child
#      (before the seed); whisk stowed: the raw aim ray does not hit the dummy
#      (647c: the shot ray starts at her head) and the named seed wins the aim;
#   2. Whisk out (Q): the pill says stow first, the raw aim ray still does not
#      hit the dummy and the aim stays empty (neither the seed nor the dummy);
#   3. Whisk stowed again: the seed wins the aim again.
#   647c: the three raw-ray / aim wording checks below were reworded, with the
#   user's approval, from "hits the dummy / aim stays on the dummy" to the new
#   intent above. The dummy, its place and the fixture are unchanged.
#
#   qa.ps1 -Out build/qa/574/a5 -Scenario tools/qa/qa_574_a5_seed_aim_redirect.gd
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
	explorer.using_whisk = false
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
	_check(game.island.id == "grove" and story != null and story.is_waiting_for_star(), "A5: the fixture boots in the Grove with the glade seed waiting")
	if story == null or not story.is_waiting_for_star() or not is_instance_valid(story.star) or not is_instance_valid(story.star_target):
		_allow_early_exit()
		return
	var sp: Vector3 = story.star.global_position
	_place_at(Vector3(sp.x, 0.0, sp.z + 2.4), 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(sp + Vector3(0, 0.1, 0))
	await _frames(12)
	# A dummy clickable on the camera ray before the seed.
	var cam: Camera3D = explorer.camera
	var dummy := ZapTarget.new(Vector3(0.5, 0.5, 0.5))
	game.add_child(dummy)
	dummy.global_position = cam.global_position.lerp(sp + Vector3(0, 0.1, 0), 0.35)
	await _frames(10)
	var ray_hit = explorer.aim.get_collider()
	var pill_stowed: String = hud.prompt_text
	print("A5 stowed pill='%s' ray=%s current=%s seed=%s" % [pill_stowed, str(ray_hit == dummy), str(explorer.current_target == story.star_target), str(explorer.current_target == dummy)])
	_check(ray_hit != dummy, "A5 stowed: the raw aim ray does not hit the dummy clickable between the camera and the child (647c)")
	_check(pill_stowed.begins_with("Click") and pill_stowed.contains("take the Star Seed"), "A5 stowed: the pill names the seed click ('%s')" % pill_stowed)
	_check(explorer.current_target == story.star_target, "A5 stowed: with the whisk stowed the named seed wins the aim, as before")
	# Leafwhisk out.
	await _tap(KEY_Q)
	await _frames(12)
	ray_hit = explorer.aim.get_collider()
	var pill_whisk: String = hud.prompt_text
	print("A5 whisk pill='%s' ray=%s current_seed=%s current_dummy=%s pt_seed=%s" % [pill_whisk, str(ray_hit == dummy), str(explorer.current_target == story.star_target), str(explorer.current_target == dummy), str(explorer.prompt_target == story.star_target)])
	_check(explorer.using_whisk and pill_whisk.contains("Stow the Leafwhisk") and pill_whisk.contains("take the Star Seed"), "A5 whisk: the Leafwhisk is out and the pill says stow first ('%s')" % pill_whisk)
	_check(ray_hit != dummy, "A5 whisk: the raw aim ray still does not hit the dummy clickable between the camera and the child (647c)")
	_check(explorer.current_target != story.star_target, "A5 whisk: with the Leafwhisk out the seed does not pull the aim off the dummy (old: the seed won)")
	_check(explorer.current_target == null, "A5 whisk: the aim is empty, neither the seed nor the dummy behind her back (%s)" % ("empty" if explorer.current_target == null else ("dummy" if explorer.current_target == dummy else "other")))
	_check(explorer.prompt_target == story.star_target and explorer._named_prompt_target() == story.star_target, "A5 whisk: the seed is still the pill's named target (571 L5 kept)")
	# Leafwhisk stowed again.
	await _tap(KEY_Q)
	await _frames(12)
	ray_hit = explorer.aim.get_collider()
	print("A5 again ray=%s current_seed=%s" % [str(ray_hit == dummy), str(explorer.current_target == story.star_target)])
	_check(not explorer.using_whisk and explorer.current_target == story.star_target, "A5 again: stowed again the named seed wins the aim (redirect unchanged)")
	dummy.queue_free()
	await _frames(2)
	_complete()
