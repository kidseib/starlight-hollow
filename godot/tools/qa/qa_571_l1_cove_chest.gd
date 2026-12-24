# Piece 571 guard (L1, treasure chest place): the Cove chest pill claimed
# "Click  place the shell at the Tidewreck Chest" from distance only. A click
# only lands when `explorer._named_target_ok` passes.
#   1. Carrying a shell, facing the chest and aiming at it: the pill is
#      `Click  place the shell at the Tidewreck Chest`, the named target is the
#      chest, the shell is in hand;
#   2. Back to the chest: the pill asks to turn first
#      (`↻  Turn to the Tidewreck Chest  •  then Click: place the shell`), the
#      named target is null, a held press places nothing;
#   3. Facing the chest again: the Click pill returns and one press places it.
#
#   qa.ps1 -Out build/qa/571/cove -Scenario tools/qa/qa_571_l1_cove_chest.gd
extends "res://tools/qa/qa_base.gd"

const COVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\",\"hollow:13\",\"hollow:4\",\"hollow:15\",\"cove:15\",\"cove:7\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"hollow-welcome-light\",\"hollow-bell-amber\",\"hollow-bell-violet\",\"hollow-bell-jade\",\"hollow-wishing-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":1,\"firstTry\":1,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\"],\"return_lights\":[],\"revision\":960,\"shards\":[],\"solved\":[\"hollow-lantern-pattern\"],\"stars\":[\"falls\",\"words\",\"peaks\",\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-peaks-complete\",\"story-cove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"cove\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(COVE_SAVE)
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

func _yaw_from(from: Vector3, to: Vector3) -> float:
	var dx: float = to.x - from.x
	var dz: float = to.z - from.z
	return atan2(-dx, -dz)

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
	var hud = game.hud
	_check(game.island.id == "cove", "L1 chest: the fixture boots in the Cove")
	_check(quest != null and quest.kind == "treasure" and not quest.complete, "L1 chest: the treasure quest is live")
	if quest == null or quest.kind != "treasure":
		_allow_early_exit()
		return
	var chest: Node3D = quest.target_node
	var spot := Vector3(-1.0, 0.0, 16.0)
	# Take shell three through the quest's own handler (the way 560 D34 does).
	quest._take_item("cove-shell-three", true)
	_check(quest.carrying == "cove-shell-three", "L1 chest: the shell is in hand (carrying '%s')" % quest.carrying)
	if quest.carrying != "cove-shell-three":
		_complete()
		return
	var yaw: float = _yaw_from(spot, chest.global_position)
	_place_at(spot, yaw, -0.10)
	await _frames(6)
	_aim_shot_at(chest.global_position + Vector3(0, 1.0, 0))
	await _frames(14)
	var pill_front: String = hud.prompt_text
	print("P571_L1 chest front pill='%s' named=%s pt=%s" % [pill_front, str(explorer._named_prompt_target() == quest.target_zap), str(explorer.prompt_target == quest.target_zap)])
	_check(pill_front.begins_with("Click") and pill_front.contains("place the shell at the Tidewreck Chest"), "L1 chest front: facing the chest the pill names the click ('%s')" % pill_front)
	_check(explorer._named_prompt_target() == quest.target_zap and explorer.prompt_target == quest.target_zap, "L1 chest front: facing the chest the named target resolves")
	_place_at(spot, yaw + PI, -0.10)
	await _frames(24)
	var pill_back: String = hud.prompt_text
	print("P571_L1 chest back pill='%s' named=%s pt=%s" % [pill_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(pill_back.begins_with("↻") and pill_back.contains("Turn to the Tidewreck Chest") and pill_back.contains("then Click: place the shell"), "L1 chest back: back to the chest the pill asks to turn first ('%s')" % pill_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 chest back: the named target does not resolve with the chest behind the child")
	await _zap_hold(0.5)
	_check(quest.carrying == "cove-shell-three" and not quest.placed.has("cove-shell-three"), "L1 chest back: a press with the chest behind places nothing (carrying '%s')" % quest.carrying)
	_place_at(spot, yaw, -0.10)
	await _frames(6)
	_aim_shot_at(chest.global_position + Vector3(0, 1.0, 0))
	await _frames(14)
	var pill_again: String = hud.prompt_text
	print("P571_L1 chest again pill='%s' named=%s" % [pill_again, str(explorer._named_prompt_target() == quest.target_zap)])
	_check(pill_again.begins_with("Click") and pill_again.contains("place the shell at the Tidewreck Chest"), "L1 chest again: turned back to the chest the pill names the click ('%s')" % pill_again)
	await _zap_hold(0.5)
	await _frames(8)
	print("P571_L1 chest placed placed=%s carrying='%s'" % [str(quest.placed.has("cove-shell-three")), quest.carrying])
	_check(quest.placed.has("cove-shell-three") and quest.carrying.is_empty(), "L1 chest again: one press facing the chest places the shell")
	_complete()
