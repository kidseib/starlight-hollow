# Piece 568 guard (O8): the Sun Arch place pill lies when the child's back is
# turned. The "Click  place the letter" pill came from distance only (5 m),
# but a named target needs the child within 60 degrees of the arch, the camera
# within 30 degrees and a clear line of sight (the 555/557 rules). So the pill
# offered a click that did nothing.
#   1. Facing the arch with S carried and the Leafwhisk stowed: pill
#      "Click  place the letter S in the Sun Arch", named target the arch;
#   2. Back turned at the same spot: the pill does NOT claim the click, it
#      names what to do first (turn to the arch), the named target is null;
#      a press places nothing;
#   3. Turned back to the arch: the click pill returns and one press places S.
#
#   qa.ps1 -Out build/qa/568/o8 -Scenario tools/qa/qa_568_o8_arch_pill.gd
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
	_check(game.island.id == "grove", "O8: the fixture boots in Letterleaf Grove")
	if quest == null or story == null:
		_allow_early_exit()
		return
	# Free S: stand in front of the egg, Q, aim, hold E.
	var s_node: Node3D = story.entries["grove-letter-s"].node
	_place_at(Vector3(s_node.global_position.x, 0.0, s_node.global_position.z + 4.2), 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(8)
	await _tap(KEY_Q)
	await _frames(4)
	await _zap_hold(1.0)
	_check(quest.carrying == "grove-letter-s", "O8: S freed, the child carries grove-letter-s (%s)" % quest.carrying)
	await _tap(KEY_Q)
	await _frames(4)
	_check(not explorer.using_whisk, "O8: the Leafwhisk is stowed again")
	if quest.carrying != "grove-letter-s":
		_complete()
		return
	var arch: Node3D = quest.target_node
	var arch_at := arch.global_position + Vector3(0, 0.0, 4.6)
	# 1. Facing the arch: the pill names the click and the click lands.
	_place_at(arch_at, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(arch.global_position + Vector3(0, 1.1, 0))
	await _frames(12)
	var pill_front: String = hud.prompt_text
	print("P568_O8 front pill='%s' named=%s" % [pill_front, str(explorer._named_prompt_target() == quest.target_zap)])
	_check(pill_front.begins_with("Click") and pill_front.contains("place the letter S in the Sun Arch"), "O8 front: facing the arch the pill names the click ('%s')" % pill_front)
	_check(explorer._named_prompt_target() == quest.target_zap, "O8 front: facing the arch the named target resolves")
	# 2. Back to the arch: the pill must not claim the click.
	_place_at(arch_at, PI, -0.10)
	await _frames(24)
	var pill_back: String = hud.prompt_text
	print("P568_O8 back pill='%s' named=%s prompt_target=%s" % [pill_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	_check(not pill_back.begins_with("Click") and not pill_back.contains("Click  place"), "O8 back: with the arch behind the child the pill does not claim the click ('%s')" % pill_back)
	_check(pill_back.contains("Turn") and pill_back.contains("Sun Arch") and pill_back.contains("letter S"), "O8 back: the pill asks to turn to the arch and names the letter ('%s')" % pill_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "O8 back: the named target does not resolve with the arch behind the child")
	await _zap_hold(0.5)
	_check(quest.carrying == "grove-letter-s" and not quest.placed.has("grove-letter-s"), "O8 back: a press with the arch behind places nothing (carrying '%s')" % quest.carrying)
	# 3. Turned back to the arch: the click pill returns and one press places S.
	_place_at(arch_at, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(arch.global_position + Vector3(0, 1.1, 0))
	await _frames(12)
	var pill_again: String = hud.prompt_text
	print("P568_O8 again pill='%s' named=%s" % [pill_again, str(explorer._named_prompt_target() == quest.target_zap)])
	_check(pill_again.begins_with("Click") and pill_again.contains("place the letter S in the Sun Arch"), "O8 again: turned back to the arch the pill names the click ('%s')" % pill_again)
	await _zap_hold(0.6)
	await _frames(6)
	print("P568_O8 placed placed=%s carrying='%s' pill='%s'" % [str(quest.placed.has("grove-letter-s")), quest.carrying, hud.prompt_text])
	_check(quest.placed.has("grove-letter-s") and quest.carrying.is_empty(), "O8 again: one press facing the arch places S")
	_complete()
