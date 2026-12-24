# Piece 571 guard (L1, Meadow plant spot and Starberry): the plant pill
# ("Click  plant the Star Seed") and the Starberry pill
# ("Click  take the Starberry") claimed Click from distance only. A click only
# lands when `explorer._named_target_ok` passes.
#   1. At the Star Tree, facing the Star Seed and aiming at it: the pill is
#      `Click  plant the Star Seed`, the named target is the seed; back to the
#      seed the pill is `↻  Turn to the Star Seed  •  then Click: plant the Star
#      Seed`, the named target is null, a press plants nothing; facing again one
#      press plants the seed;
#   2. At the Falls Starberry, facing it and aiming at it: the pill is
#      `Click  take the Starberry`, the named berry target resolves; back to the
#      berry the pill is `↻  Turn to the Starberry  •  then Click: take the
#      Starberry`, the named target is null, a press takes nothing; facing again
#      one press takes the Starberry.
#
#   qa.ps1 -Out build/qa/571/meadow -Scenario tools/qa/qa_571_l1_meadow_pills.gd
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

func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)

func _child_target(node: Node3D) -> ZapTarget:
	for child in node.get_children():
		if child is ZapTarget:
			return child
	return null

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
	_check(is_instance_valid(star) and star.visible and seed_target != null, "L1 plant: the Star Seed reward and its target show at the Star Tree")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = star.global_position
	var spot := Vector3(seed.x, 0.0, seed.z + 2.6)
	# 1a. Facing the seed, aimed at it.
	_place_at(spot, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(14)
	var plant_front: String = hud.prompt_text
	print("P571_L1 plant front pill='%s' named=%s" % [plant_front, str(explorer._named_prompt_target() == seed_target)])
	_check(plant_front.begins_with("Click") and plant_front.contains("plant the Star Seed"), "L1 plant front: facing the seed the pill names the click ('%s')" % plant_front)
	_check(explorer._named_prompt_target() == seed_target, "L1 plant front: facing the seed the named target resolves")
	# 1b. Back to the seed.
	_place_at(spot, PI, -0.10)
	await _frames(24)
	var plant_back: String = hud.prompt_text
	print("P571_L1 plant back pill='%s' named=%s pt=%s" % [plant_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(plant_back.begins_with("↻") and plant_back.contains("Turn to the Star Seed") and plant_back.contains("then Click: plant the Star Seed"), "L1 plant back: back to the seed the pill asks to turn first ('%s')" % plant_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 plant back: the named target does not resolve with the seed behind the child")
	await _zap_hold(0.5)
	_check(not bool(progress.story.get("star-planted", false)), "L1 plant back: a press with the back to the seed plants nothing")
	# 1c. Facing again: one press plants.
	_place_at(spot, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(14)
	var plant_again: String = hud.prompt_text
	print("P571_L1 plant again pill='%s' named=%s" % [plant_again, str(explorer._named_prompt_target() == seed_target)])
	_check(plant_again.begins_with("Click") and plant_again.contains("plant the Star Seed"), "L1 plant again: turned back to the seed the pill names the click ('%s')" % plant_again)
	await _zap_hold(0.5)
	await _frames(12)
	_check(bool(progress.story.get("star-planted", false)), "L1 plant again: one press facing the seed plants it")
	if not bool(progress.story.get("star-planted", false)):
		_complete()
		return
	# 2. Falls Starberry: unlock the Falls and travel there (the way 556 D32 does).
	progress.stars["grove"] = true
	progress.gates["falls-mill-sluice"] = true
	progress.quests["grove-lost-letters"] = true
	progress.quests["falls-wheel-repair"] = true
	for item in ["grove-letter-s", "grove-letter-u", "grove-letter-n", "falls-paddle-one", "falls-paddle-two", "falls-paddle-three"]:
		progress.quest_items[item] = true
	game.island.refresh_portals()
	game._travel("falls")
	await _seconds(1.6)
	await _frames(14)
	for i in 180:
		if game.island.id == "falls" and is_instance_valid(game.island.berry):
			break
		await physics_frame
	_ensure_playing()
	await _frames(8)
	var island = game.island
	_check(island.id == "falls" and is_instance_valid(island.berry), "L1 berry: the guard reached the Falls Starberry")
	if island.id != "falls" or not is_instance_valid(island.berry):
		_complete()
		return
	var berry: Node3D = island.berry
	var bspot := Vector3(berry.global_position.x + 3.0, 0.0, berry.global_position.z)
	_place_at(bspot, PI * 0.5, -0.10)
	await _frames(6)
	_aim_shot_at(berry.global_position + Vector3(0, 0.4, 0))
	await _frames(14)
	var berry_target: ZapTarget = _child_target(berry)
	var berry_front: String = hud.prompt_text
	print("P571_L1 berry front pill='%s' named=%s" % [berry_front, str(explorer._named_prompt_target() == berry_target)])
	_check(berry_front.begins_with("Click") and berry_front.contains("take the Starberry"), "L1 berry front: facing the berry the pill names the click ('%s')" % berry_front)
	_check(berry_target != null and explorer._named_prompt_target() == berry_target, "L1 berry front: facing the berry the named target resolves")
	_place_at(bspot, -PI * 0.5, -0.10)
	await _frames(24)
	var berry_back: String = hud.prompt_text
	print("P571_L1 berry back pill='%s' named=%s pt=%s" % [berry_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(berry_back.begins_with("↻") and berry_back.contains("Turn to the Starberry") and berry_back.contains("then Click: take the Starberry"), "L1 berry back: back to the berry the pill asks to turn first ('%s')" % berry_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 berry back: the named target does not resolve with the berry behind the child")
	await _zap_hold(0.5)
	_check(is_instance_valid(island.berry) and not progress.stars.has("falls"), "L1 berry back: a press with the back to the berry takes nothing")
	_place_at(bspot, PI * 0.5, -0.10)
	await _frames(6)
	_aim_shot_at(berry.global_position + Vector3(0, 0.4, 0))
	await _frames(14)
	var berry_again: String = hud.prompt_text
	print("P571_L1 berry again pill='%s' named=%s" % [berry_again, str(explorer._named_prompt_target() == berry_target)])
	_check(berry_again.begins_with("Click") and berry_again.contains("take the Starberry"), "L1 berry again: turned back to the berry the pill names the click ('%s')" % berry_again)
	await _zap_hold(0.5)
	await _frames(14)
	print("P571_L1 berry done berry=%s star=%s" % [str(is_instance_valid(island.berry)), str(progress.stars.has("falls"))])
	_check(not is_instance_valid(island.berry) and progress.stars.has("falls"), "L1 berry again: one press facing the berry takes it and earns the Falls star")
	_complete()
