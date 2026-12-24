# Piece 574 guard (A2): a "gone" named target (not valid, not in the tree, or on
# layer 0 so the aim ray cannot see it) still showed `Click  ...` with a null
# target, so the click would have done nothing. Now the pill is withheld and the
# named target stays null, in the Meadow branches and in IslandQuest._click_pill.
#   1. At the Meadow plant spot, facing it: `Click  plant the Star Seed`, named;
#   2. The seed target's collision layer goes to 0 (gone): no pill, no named
#      target, a press plants nothing (old: still `Click  plant the Star Seed`);
#   3. Layer back to 2: the Click pill and the named target are back;
#   4. IslandQuest._click_pill on a layer-0 target returns no pill and no target
#      (old: `Click  place the shell at the chest` with the target set).
#
#   qa.ps1 -Out build/qa/574/a2 -Scenario tools/qa/qa_574_a2_gone_target.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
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

func _child_target(node: Node3D) -> ZapTarget:
	for child in node.get_children():
		if child is ZapTarget:
			return child
	return null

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
	var hud = game.hud
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = _child_target(star) if is_instance_valid(star) else null
	_check(is_instance_valid(star) and star.visible and seed_target != null, "A2: the Star Seed reward and its target show at the Star Tree")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = star.global_position
	var spot := Vector3(seed.x, 0.0, seed.z + 2.6)
	_place_at(spot, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(14)
	var live_pill: String = hud.prompt_text
	print("A2 live pill='%s' named=%s pt=%s" % [live_pill, str(explorer._named_prompt_target() == seed_target), str(explorer.prompt_target == seed_target)])
	_check(live_pill.begins_with("Click") and live_pill.contains("plant the Star Seed") and explorer.prompt_target == seed_target, "A2 live: facing the seed the pill names the click and the named target ('%s')" % live_pill)
	# 2. The target is gone: layer 0, as a hidden or dead target is.
	seed_target.collision_layer = 0
	# The HUD holds a prompt that clears for the press window (545); wait past it.
	await _seconds(0.8)
	await _frames(8)
	var gone_pill: String = hud.prompt_text
	print("A2 gone pill='%s' block='%s' named=%s pt=%s" % [gone_pill, explorer.named_click_block(seed_target, seed, 3.6), str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(explorer.named_click_block(seed_target, seed, 3.6) == "gone", "A2 gone: the block names the cause 'gone'")
	_check(gone_pill.find("Click") < 0 and gone_pill.find("plant the Star Seed") < 0, "A2 gone: a gone target shows no Click pill (old: 'Click  plant the Star Seed') ('%s')" % gone_pill)
	_check(explorer.prompt_target == null and explorer._named_prompt_target() == null, "A2 gone: no named target survives (old: the gone target was named)")
	await _zap_hold(0.5)
	_check(not bool(progress.story.get("star-planted", false)), "A2 gone: a press plants nothing")
	# 3. The target is back.
	seed_target.collision_layer = 2
	await _frames(14)
	var back_pill: String = hud.prompt_text
	print("A2 back pill='%s' named=%s" % [back_pill, str(explorer._named_prompt_target() == seed_target)])
	_check(back_pill.begins_with("Click") and back_pill.contains("plant the Star Seed") and explorer.prompt_target == seed_target, "A2 back: the Click pill and the named target are back ('%s')" % back_pill)
	# 4. IslandQuest._click_pill with a gone target.
	var t := ZapTarget.new(Vector3(0.4, 0.4, 0.4))
	t.collision_layer = 0
	game.add_child(t)
	t.global_position = Vector3(spot.x, game.island._ground_at(spot.x, spot.z) + 1.0, spot.z)
	await _frames(2)
	var q = load("res://world/adventure/island_quest.gd").new()
	q.explorer = explorer
	var quest_pill: String = str(q._click_pill(t, t.global_position, 4.0, "the chest", "place the shell at the chest", "place the shell"))
	print("A2 quest_pill='%s' block='%s' q.pt=%s" % [quest_pill, explorer.named_click_block(t, t.global_position, 4.0), str(q.prompt_target == t)])
	_check(explorer.named_click_block(t, t.global_position, 4.0) == "gone", "A2 quest: the fresh target measures as 'gone'")
	_check(quest_pill == "", "A2 quest: _click_pill on a gone target returns no pill (old: 'Click  place the shell at the chest') ('%s')" % quest_pill)
	_check(q.prompt_target == null, "A2 quest: _click_pill on a gone target does not name the target (old: named it)")
	q.free()
	t.queue_free()
	await _frames(2)
	_complete()
