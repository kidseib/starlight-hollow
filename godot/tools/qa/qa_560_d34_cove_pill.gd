# Piece 560 guard (D34): in Pebblecount Cove the Tidewreck Chest's 5.0 m
# "Bring a lost piece to the Tidewreck Chest" pill must not hide a shell that
# is already in its own 4.6 m reach. The third shell sits at (-4, 21), 5.0 m
# from the chest at (0, 18), so its 4.6 m reach lies almost wholly inside the
# chest pill's 5.0 m reach.
#   1. near the chest and inside the shell's reach, Leafwhisk out: the shell
#      pill "Uncover the shell" wins (crafted spot -0.99, 19.55 and -2.0, 20.2);
#   2. same spot, Leafwhisk stowed: the shell pill "swirl the buried shell
#      free" wins;
#   3. far side of the shell, chest out of reach: shell pill (unchanged);
#   4. chest in reach with no shell within 4.6 m: the chest pill still shows;
#   5. after the shell is placed through the quest's own handlers: the chest
#      pill is back at the first spot.
# Ranges are unchanged: item 4.6 m, quest 5.0 m.
#
#   qa.ps1 -Out build/qa/560/d34 -Scenario tools/qa/qa_560_d34_cove_pill.gd
# On 99cdeea checks 1 and 2 fail (the chest pill shows at those spots); after
# the 560 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const COVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\",\"grove:16\",\"grove:10\",\"grove:11\",\"grove:15\",\"meadow:0\",\"falls:15\",\"falls:3\",\"meadow:3\",\"meadow:15\",\"falls:18\",\"falls:9\",\"falls:5\",\"meadow:11\",\"words:0\",\"words:22\",\"words:6\",\"words:12\",\"peaks:2\",\"peaks:13\",\"peaks:3\",\"cove:1\",\"cove:14\",\"cove:10\",\"hollow:13\",\"hollow:4\",\"hollow:15\",\"cove:15\",\"cove:7\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\",\"falls-ledge-stone\",\"meadow-nest\",\"words-mask\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"words-ending-hat\",\"hollow-welcome-light\",\"hollow-bell-amber\",\"hollow-bell-violet\",\"hollow-bell-jade\",\"hollow-wishing-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":1,\"firstTry\":1,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\",\"grove:0\",\"grove:1\",\"grove:3\",\"grove:19\",\"grove:18\",\"grove:4\",\"grove:23\",\"grove:31\",\"grove:8\",\"grove:33\",\"meadow:30\",\"meadow:15\",\"meadow:27\",\"meadow:36\",\"words:20\",\"words:25\",\"meadow:6\",\"words:0\",\"words:1\",\"words:3\",\"words:23\",\"words:19\",\"words:24\",\"meadow:25\",\"meadow:23\",\"meadow:29\",\"meadow:35\"],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\",\"words-page-sun\",\"words-page-dog\",\"words-page-hat\",\"peaks-pad-sun\",\"peaks-pad-star\",\"peaks-pad-leaf\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\",\"words-story-pages\",\"peaks-step-pattern\"],\"return_lights\":[],\"revision\":960,\"shards\":[],\"solved\":[\"hollow-lantern-pattern\"],\"stars\":[\"falls\",\"words\",\"peaks\",\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"story-falls-arrive\",\"wick-honey\",\"story-falls-complete\",\"story-words-arrive\",\"star-planted\",\"story-words-complete\",\"story-peaks-arrive\",\"story-peaks-complete\",\"story-cove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"cove\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(COVE_SAVE)
	f.close()


func _stand(at: Vector3, whisk: bool) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = whisk
	explorer._apply_view()
	explorer._chase_started = false


## Stand at the spot and read the pill the HUD shows there.
func _pill(at: Vector3, whisk: bool, tag: String) -> String:
	_stand(at, whisk)
	await _frames(26)
	var text := str(game.hud.prompt_text)
	print("P560_D34 %s at=(%.2f, %.2f) whisk=%s pill='%s'" % [tag, at.x, at.z, str(whisk), text])
	return text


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
	var island = game.island
	_check(island.id == "cove", "D34: the fixture boots in the Cove")
	_check(is_instance_valid(island.quest) and island.quest.kind == "treasure", "D34: the Cove treasure quest is built")
	if not is_instance_valid(island.quest) or island.quest.kind != "treasure":
		_allow_early_exit()
		return
	var quest = island.quest
	_check(not quest.complete, "D34: the Cove quest is open at the start")
	_check(quest.item_nodes.has("cove-shell-three") and quest.item_nodes["cove-shell-three"].visible, "D34: shell three is waiting at (-4, 21)")

	# 1. Near the chest, inside shell three's 4.6 m reach, Leafwhisk out.
	var t1: String = await _pill(Vector3(-0.99, 0, 19.55), true, "near-chest-whisk")
	_check(t1.contains("Uncover the shell"), "D34: 3.3 m from shell three and 1.8 m from the chest, the shell pill wins ('%s')" % t1)
	var t2: String = await _pill(Vector3(-2.0, 0, 20.2), true, "mid-whisk")
	_check(t2.contains("Uncover the shell"), "D34: 2.2 m from shell three and 3.0 m from the chest, the shell pill wins ('%s')" % t2)

	# 2. Same spot, Leafwhisk stowed: the stowed wording of the shell pill.
	var t3: String = await _pill(Vector3(-0.99, 0, 19.55), false, "near-chest-stowed")
	_check(t3.contains("swirl the buried shell free"), "D34: with the Leafwhisk stowed the shell pill asks for the Leafwhisk ('%s')" % t3)
	_check(not t3.contains("Bring a lost piece"), "D34: with the Leafwhisk stowed the chest pill does not win ('%s')" % t3)

	# 3. Far side of the shell, chest out of reach: unchanged.
	var t4: String = await _pill(Vector3(-5.4, 0, 22.0), true, "far-side")
	_check(t4.contains("Uncover the shell"), "D34: from the far side of the shell the shell pill still shows ('%s')" % t4)

	# 4. Chest in reach, no shell within 4.6 m: the chest pill still shows.
	var t5: String = await _pill(Vector3(-1.0, 0, 16.0), true, "chest-only")
	_check(t5.contains("Bring a lost piece to the Tidewreck Chest"), "D34: with no shell in reach the chest pill still shows ('%s')" % t5)

	# 5. Place shell three through the quest's own handlers (take, then zap the
	# chest), then the chest pill is back at the first spot.
	quest._take_item("cove-shell-three", false)
	_check(quest.carrying == "cove-shell-three", "D34: the shell is in hand for the place step (carrying='%s')" % str(quest.carrying))
	quest._on_target_zapped()
	await _frames(6)
	_check(quest.placed.has("cove-shell-three"), "D34: shell three is placed at the chest")
	_check(not quest.item_nodes["cove-shell-three"].visible, "D34: the placed shell is no longer a visible item")
	var t6: String = await _pill(Vector3(-0.99, 0, 19.55), true, "after-place")
	_check(t6.contains("Bring a lost piece to the Tidewreck Chest"), "D34: after the shell is placed the chest pill is back at the first spot ('%s')" % t6)
	_check(not t6.contains("Uncover the shell"), "D34: no shell pill after the shell is placed ('%s')" % t6)
	_complete()
