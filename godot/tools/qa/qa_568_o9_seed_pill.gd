# Piece 568 guard (O9): the Grove Star Seed in the glade has no prompt pill.
# The card ("Find the Star Seed beyond the Sun Arch") and the arrow point at
# it and one click takes it, but the pill band is empty at the seed. 552's
# record listed a "Click + star" pill; the seed never had one in code, so the
# pill is added here (naming the seed like the plant spot and the Starberry).
#   1. Glade open, Star Seed showing: facing the seed within reach the pill
#      reads "Click  take the Star Seed" and the named target is the seed's
#      own zap target (old: the pill band is empty);
#   2. With the Leafwhisk out: "Q  Stow the Leafwhisk  •  then Click: take the
#      Star Seed";
#   3. Stowed, one press takes the Star Seed (story star-shard) and the pill
#      goes.
#
#   qa.ps1 -Out build/qa/568/o9 -Scenario tools/qa/qa_568_o9_seed_pill.gd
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

func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)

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
	var story: GroveStory = game.island.grove_story
	var hud = game.hud
	_check(game.island.id == "grove", "O9: the fixture boots in Letterleaf Grove")
	_check(story != null and story.is_waiting_for_star(), "O9: the Sun Arch is open and the glade waits for the Star Seed")
	if story == null or not story.is_waiting_for_star():
		_complete()
		return
	var seed_node: Node3D = story.star
	_check(is_instance_valid(seed_node) and seed_node.visible and is_instance_valid(story.star_target), "O9: the Star Seed and its zap target show in the glade")
	if not is_instance_valid(seed_node):
		_complete()
		return
	var sp: Vector3 = seed_node.global_position
	_place_at(Vector3(sp.x, 0.0, sp.z + 2.4), 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(sp + Vector3(0, 0.1, 0))
	await _frames(12)
	var pill: String = hud.prompt_text
	print("P568_O9 seed pill='%s' named_seed=%s target_seed=%s" % [pill, str(explorer._named_prompt_target() == story.star_target), str(explorer.current_target == story.star_target)])
	_check(pill.begins_with("Click") and pill.contains("take the Star Seed"), "O9: at the seed the pill names the click ('%s')" % pill)
	_check(explorer._named_prompt_target() == story.star_target, "O9: at the seed the named target is the seed's own target")
	# With the Leafwhisk out the pill says to stow it first.
	await _tap(KEY_Q)
	await _frames(8)
	var pill_w: String = hud.prompt_text
	print("P568_O9 whisk pill='%s' using_whisk=%s" % [pill_w, str(explorer.using_whisk)])
	_check(pill_w.contains("Stow the Leafwhisk") and pill_w.contains("take the Star Seed"), "O9 whisk: with the Leafwhisk out the pill says stow first ('%s')" % pill_w)
	await _tap(KEY_Q)
	await _frames(8)
	_aim_shot_at(sp + Vector3(0, 0.1, 0))
	await _frames(10)
	await _zap_hold(0.5)
	await _frames(8)
	print("P568_O9 taken shard=%s waiting=%s pill='%s'" % [str(progress.story.get("star-shard", false)), str(story.is_waiting_for_star()), hud.prompt_text])
	_check(bool(progress.story.get("star-shard", false)) and not story.is_waiting_for_star(), "O9: one press takes the Star Seed (story star-shard)")
	_check(hud.prompt_text.find("take the Star Seed") < 0, "O9: after the take the seed pill is gone ('%s')" % hud.prompt_text)
	_complete()
