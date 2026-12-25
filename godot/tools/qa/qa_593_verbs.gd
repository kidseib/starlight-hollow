# Piece 593 guard (item 6, one verb per action in the Grove pills and captions):
#   The 578 walk saw the letter S pill say "Q Leafwhisk • then Click: free the
#   letter S" while the R caption said "Pick the Leafwhisk, then zap the letter S
#   free." This guard stands at S, U and N with the real HUD and real keys, reads
#   the pill and the caption, and requires the same verb for the same action:
#     - S pill and caption both name Q and Click, never Pick or zap;
#     - U pill and caption both say "Step on";
#     - N pill and caption both say "Hop onto".
#   qa.ps1 -Out build/qa/593/verbs -Scenario tools/qa/qa_593_verbs.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\"],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand_front(node: Vector3, gap: float) -> void:
	var at := Vector3(node.x, 0.0, node.z + gap)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.12, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()
	await _frames(4)
	_aim_shot_at(node + Vector3(0, 0.55, 0))
	await _frames(8)


func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _listen_caption() -> String:
	# Clear whatever the last action said so the R chirp is the caption read.
	game._cancel_narration("qa593")
	game.hud.caption_time = 0.0
	game.hud.caption.text = ""
	await _frames(8)
	await _tap(KEY_R)
	await _frames(4)
	return str(game.hud.caption.text)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	game.hud.captions_enabled = true
	await _frames(8)
	var story: GroveStory = game.island.grove_story
	var quest: IslandQuest = game.island.quest
	_check(game.island.id == "grove" and story != null and quest != null, "593 verbs: the Grove fixture loads")
	var s_node: Node3D = story.entries["grove-letter-s"].node
	var u_node: Node3D = story.entries["grove-letter-u"].node
	var n_node: Node3D = story.entries["grove-letter-n"].node

	# --- S: pill and caption must both say Q / Click, never Pick / zap. -------
	await _stand_front(s_node.global_position, 4.2)
	var s_pill: String = str(game.hud.prompt_text)
	var s_cap: String = await _listen_caption()
	print("P593 VERBS id=s pill='%s' caption='%s'" % [s_pill, s_cap])
	_check(s_pill.contains("Q") and s_pill.contains("Click") and s_pill.contains("letter S"), "593 verbs: S pill names Q and Click ('%s')" % s_pill)
	_check(s_cap.contains("Q") and s_cap.to_lower().contains("click") and s_cap.contains("letter S"), "593 verbs: S caption uses the pill's Q and Click ('%s')" % s_cap)
	_check(not s_cap.contains("Pick") and not s_cap.to_lower().contains("zap"), "593 verbs: S caption drops the old Pick / zap verbs ('%s')" % s_cap)
	await _capture("593_verbs")

	# Rescue and place S, so U's own pill and hint are live.
	await _tap(KEY_Q)
	await _frames(3)
	_aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(6)
	await _zap_hold(1.0)
	_check(quest.carrying == "grove-letter-s", "593 verbs: S is rescued for the U check ('%s')" % quest.carrying)
	var arch_node: Node3D = quest.target_node
	explorer.global_position = arch_node.global_position + Vector3(0, 0.4, 4.6)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	_aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(8)
	await _tap(KEY_Q)
	await _frames(3)
	await _zap_hold(0.5)
	_check(quest.placed.has("grove-letter-s"), "593 verbs: S is placed for the U check")

	# --- U: pill and caption both say Step on. --------------------------------
	await _stand_front(u_node.global_position, 4.2)
	var u_pill: String = str(game.hud.prompt_text)
	var u_cap: String = await _listen_caption()
	print("P593 VERBS id=u pill='%s' caption='%s'" % [u_pill, u_cap])
	_check(u_pill.contains("Step on") and u_pill.contains("letter U"), "593 verbs: U pill says Step on ('%s')" % u_pill)
	_check(u_cap.contains("Step on") and not u_cap.to_lower().contains("zap"), "593 verbs: U caption says Step on ('%s')" % u_cap)

	# Rescue U from its lever and place it, for the N check.
	var u_trigger: Node3D = story.entries["grove-letter-u"].treadle
	explorer.global_position = u_trigger.global_position + Vector3.UP * 0.12
	explorer.velocity = Vector3.ZERO
	await _frames(30)
	_check(quest.carrying == "grove-letter-u", "593 verbs: U is rescued for the N check ('%s')" % quest.carrying)
	explorer.global_position = arch_node.global_position + Vector3(0, 0.4, 4.6)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	_aim_shot_at(arch_node.global_position + Vector3(0, 1.1, 0))
	await _frames(6)
	await _zap_hold(0.5)
	_check(quest.placed.has("grove-letter-u"), "593 verbs: U is placed for the N check")

	# --- N: pill and caption both say Hop onto. -------------------------------
	await _stand_front(n_node.global_position, 4.2)
	var n_pill: String = str(game.hud.prompt_text)
	var n_cap: String = await _listen_caption()
	print("P593 VERBS id=n pill='%s' caption='%s'" % [n_pill, n_cap])
	_check(n_pill.contains("Hop onto") and n_pill.contains("letter N"), "593 verbs: N pill says Hop onto ('%s')" % n_pill)
	_check(n_cap.contains("Hop onto") and not n_cap.to_lower().contains("zap"), "593 verbs: N caption says Hop onto ('%s')" % n_cap)
	_complete()
