# Piece 571 guard (L1, Leafwhisk letter free): the Grove rescue pill with the
# Leafwhisk out claimed "Click  zap the letter S free" from distance only, like
# the Sun Arch pill did before 568. A click only lands when
# `explorer._named_target_ok` passes.
#   1. Leafwhisk out, facing the sleeping S (aimed at it): the pill is
#      `Click  zap the letter S free` and the named target resolves to the S;
#   2. Leafwhisk out, back to the S: the pill asks to turn first
#      (`↻  Turn to the letter S  •  then Click: zap the letter S free`), the
#      named target is null, a held press frees nothing;
#   3. Facing the S again: the Click pill returns and a held press frees S.
#
#   qa.ps1 -Out build/qa/571/grove -Scenario tools/qa/qa_571_l1_grove_pills.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\"],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"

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
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._apply_view()
	explorer._chase_started = false

func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)

func _item_zap(node: Node3D) -> ZapTarget:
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
	var quest: IslandQuest = game.island.quest
	var story: GroveStory = game.island.grove_story
	var hud = game.hud
	_check(game.island.id == "grove", "L1 grove: the fixture boots in Letterleaf Grove")
	if quest == null or story == null:
		_allow_early_exit()
		return
	var s_node: Node3D = story.entries["grove-letter-s"].node
	var s_target: ZapTarget = _item_zap(s_node)
	_check(s_target != null, "L1 grove: the sleeping S has its click target")
	if s_target == null:
		_allow_early_exit()
		return
	var spot := Vector3(s_node.global_position.x, 0.0, s_node.global_position.z + 4.2)
	# Leafwhisk out.
	_place_at(spot, 0.0, -0.15)
	await _frames(6)
	await _tap(KEY_Q)
	await _frames(4)
	_check(explorer.using_whisk, "L1 grove: the Leafwhisk is out")
	_aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(14)
	var pill_front: String = hud.prompt_text
	print("P571_L1 free front pill='%s' named=%s pt=%s" % [pill_front, str(explorer._named_prompt_target() == s_target), str(explorer.prompt_target == s_target)])
	_check(pill_front.begins_with("Click") and pill_front.contains("zap the letter S free"), "L1 free front: facing the S with the Leafwhisk out the pill names the click ('%s')" % pill_front)
	_check(explorer._named_prompt_target() == s_target and explorer.prompt_target == s_target, "L1 free front: facing the S the named target resolves to it")
	# Back to the S, still aimed forward away from it.
	_place_at(spot, PI, -0.15)
	await _frames(24)
	var pill_back: String = hud.prompt_text
	print("P571_L1 free back pill='%s' named=%s pt=%s" % [pill_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(pill_back.begins_with("↻") and pill_back.contains("Turn to the letter S") and pill_back.contains("then Click: zap the letter S free"), "L1 free back: back to the S the pill asks to turn first ('%s')" % pill_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 free back: the named target does not resolve with the S behind the child")
	await _zap_hold(1.0)
	_check(quest.carrying.is_empty() and not quest.placed.has("grove-letter-s"), "L1 free back: a held press with the S behind frees nothing (carrying '%s')" % quest.carrying)
	# Turn back and aim: one held press frees S.
	_place_at(spot, 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(14)
	var pill_again: String = hud.prompt_text
	print("P571_L1 free again pill='%s' named=%s" % [pill_again, str(explorer._named_prompt_target() == s_target)])
	_check(pill_again.begins_with("Click") and pill_again.contains("zap the letter S free"), "L1 free again: turned back to the S the pill names the click ('%s')" % pill_again)
	await _zap_hold(1.0)
	print("P571_L1 free done carrying='%s'" % quest.carrying)
	_check(quest.carrying == "grove-letter-s", "L1 free again: a held press facing the S frees it (carrying '%s')" % quest.carrying)
	_complete()
