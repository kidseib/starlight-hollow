# Piece 545 guard A: a click is tolerant, so one early or late press does not
# lose a pickup. Shared window `Explorer.ZAP_TOLERANCE` (seconds).
#
# In the Storysong Glade (same fixture as qa_526_clarity):
#   1 sun page: press while the reticle is off the page, then aim at the page
#     just inside the window -> the press still counts (kept press).
#   2 sun page: a normal click places it on the Story Stage.
#   3 dog page: aim at the page, turn off it, press just after it leaves the
#     reticle -> the press still counts (reach memory).
#   4 dog page: a normal click places it on the Story Stage.
#   5 hat page: the prompt holds for the window after the child steps out of
#     reach, then clears.
#   6 hat page: a press that is older than the window when the reticle lands on
#     the page does nothing.
#   7 hat page: two presses in the window take it once (one page zap, no
#     second zap afterwards).
#
#   powershell -File godot/tools/qa/windows/qa.ps1 -Out build/qa/545/tolerance \
#     -Scenario tools/qa/qa_545_press_tolerance.gd
extends "res://tools/qa/qa_base.gd"

const FALLS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"
## The shared window the guard is written against (seconds).
const WINDOW := 0.30
## How far inside the window the early press is tested.
const EDGE_MARGIN := 0.06
## How far outside the window the old press is tested.
const OUTSIDE_MARGIN := 0.12

var zaps := {"words-page-sun": [0], "words-page-dog": [0], "words-page-hat": [0]}

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(FALLS_SAVE)
	f.close()


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _stand(at: Vector3, look: Vector3) -> void:
	var y: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, y + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(look)
	await _frames(10)


## A look that puts no clickable target under the reticle: down at the ground
## about a metre in front of the child's feet.
func _look_off(p: Vector3) -> Vector3:
	return Vector3(p.x, p.y - 1.6, p.z)


func _page_pos(id: String) -> Vector3:
	return (game.island.quest.item_nodes[id] as Node3D).global_position


func _item_zap(id: String) -> ZapTarget:
	for child in game.island.quest.item_nodes[id].get_children():
		if child is ZapTarget:
			return child
	return null


func _stand_at_page(id: String, gap: float, aim_at_page := true) -> void:
	var p := _page_pos(id)
	await _stand(Vector3(p.x, 0, p.z + gap), p + Vector3(0, 0.35, 0) if aim_at_page else _look_off(p))


func _scenario() -> void:
	await _skip_cinematic()
	_ensure_playing()
	var consts: Dictionary = (explorer.get_script() as Script).get_script_constant_map()
	var found := float(consts.get("ZAP_TOLERANCE", 0.0))
	print("P545 window_const=%.3f expected=%.2f" % [found, WINDOW])
	_check(absf(found - WINDOW) < 0.0001, "P545 Explorer.ZAP_TOLERANCE is the shared %.2f s window (got %.3f)" % [WINDOW, found])
	var ok: bool = await _travel_to("words")
	_check(ok, "P545 travels into Storysong Glade")
	await _seconds(0.5)
	_ensure_playing()
	var quest: IslandQuest = game.island.quest
	var hud = game.hud
	_check(quest != null and quest.kind == "story" and not quest.complete, "P545 the Glade story quest is live")
	_check(quest.carrying.is_empty() and quest.placed.is_empty(), "P545 empty hands at the start")
	var stage_node: Node3D = quest.target_node
	for id: String in zaps.keys():
		var z := _item_zap(id)
		_check(z != null, "P545 %s has its click target" % id)
		if z != null:
			z.zapped.connect(func() -> void: zaps[id][0] += 1)

	# 1. The early press, just inside the window.
	await _stand_at_page("words-page-sun", 2.6, false)
	# Let any reach memory from the last aim run out, so only this press is tested.
	await _seconds(WINDOW + 0.15)
	_check(explorer.current_target == null, "P545 sun page: the reticle starts off the page")
	_check(hud.prompt_text.contains("pick up the sun page"), "P545 sun page: the prompt shows from 2.6 m ('%s')" % hud.prompt_text)
	await _tap(KEY_E)
	await _seconds(WINDOW - EDGE_MARGIN)
	_aim_at(_page_pos("words-page-sun") + Vector3(0, 0.35, 0))
	await _frames(12)
	_check(quest.carrying == "words-page-sun", "P545 sun page: a press %.2f s before the reticle lands still takes it (carrying '%s')" % [WINDOW - EDGE_MARGIN, quest.carrying])
	_check(zaps["words-page-sun"][0] == 1, "P545 sun page: the page zaps once (%d)" % zaps["words-page-sun"][0])

	# 2. Place it on the Story Stage with one normal click.
	if quest.carrying == "words-page-sun":
		await _stand(Vector3(stage_node.global_position.x, 0, stage_node.global_position.z + 4.2), stage_node.global_position + Vector3(0, 1.1, 0))
		_check(hud.prompt_text.contains("place the sun page"), "P545 Stage: the prompt names the page ('%s')" % hud.prompt_text)
		await _tap(KEY_E)
		await _frames(12)
	_check(quest.placed.has("words-page-sun") and quest.carrying.is_empty(), "P545 Stage: one click places the sun page")

	# 3. The late press, just after the reticle leaves the page (reach memory).
	await _stand_at_page("words-page-dog", 2.6, true)
	_check(explorer.current_target != null and explorer.current_target.get_parent() == quest.item_nodes["words-page-dog"], "P545 dog page: the reticle is on the page")
	_aim_at(_look_off(_page_pos("words-page-dog")))
	await _frames(2)
	_check(explorer.current_target == null, "P545 dog page: the reticle has left the page")
	await _tap(KEY_E)
	await _frames(12)
	_check(quest.carrying == "words-page-dog", "P545 dog page: a press just after the reticle leaves still takes it (carrying '%s')" % quest.carrying)
	_check(zaps["words-page-dog"][0] == 1, "P545 dog page: the page zaps once (%d)" % zaps["words-page-dog"][0])

	# 4. Place the dog page with one normal click.
	if quest.carrying == "words-page-dog":
		await _stand(Vector3(stage_node.global_position.x, 0, stage_node.global_position.z + 4.2), stage_node.global_position + Vector3(0, 1.1, 0))
		await _tap(KEY_E)
		await _frames(12)
	_check(quest.placed.has("words-page-dog") and quest.carrying.is_empty(), "P545 Stage: one click places the dog page")

	# 5. The prompt holds for the window after the child steps out of reach.
	await _stand_at_page("words-page-hat", 2.6, true)
	var near_prompt: String = hud.prompt_text
	_check(near_prompt.contains("pick up the hat page"), "P545 hat page: the prompt shows at 2.6 m ('%s')" % near_prompt)
	# Step straight out of the 4.6 m reach and read the prompt two frames later.
	var hp := _page_pos("words-page-hat")
	explorer.global_position = Vector3(hp.x, game.island._ground_at(hp.x, hp.z + 5.5) + 0.05, hp.z + 5.5)
	explorer.velocity = Vector3.ZERO
	await _frames(2)
	var just_out: String = hud.prompt_text
	print("P545 PROMPT_HOLD after_step_out='%s'" % just_out)
	_check(just_out.contains("pick up the hat page"), "P545 hat page: the prompt stays up just after stepping out of reach ('%s')" % just_out)
	await _seconds(WINDOW + 0.35)
	var settled: String = hud.prompt_text
	print("P545 PROMPT_CLEAR after_window='%s'" % settled)
	_check(settled.is_empty(), "P545 hat page: the prompt clears after the window ('%s')" % settled)

	# 6. A press older than the window does nothing when the reticle lands.
	await _stand_at_page("words-page-hat", 2.6, false)
	await _seconds(WINDOW + 0.15)
	_check(explorer.current_target == null and quest.carrying.is_empty(), "P545 hat page: reticle off the page, hands empty")
	await _tap(KEY_E)
	await _seconds(WINDOW + OUTSIDE_MARGIN)
	_aim_at(_page_pos("words-page-hat") + Vector3(0, 0.35, 0))
	await _frames(12)
	_check(explorer.current_target != null and explorer.current_target.get_parent() == quest.item_nodes["words-page-hat"], "P545 hat page: the reticle is on the page after the old press")
	_check(quest.carrying.is_empty(), "P545 hat page: a press older than the window does not take it (carrying '%s')" % quest.carrying)
	_check(zaps["words-page-hat"][0] == 0, "P545 hat page: the old press zaps nothing (%d)" % zaps["words-page-hat"][0])

	# 7. Two presses in the window take the page once.
	await _stand_at_page("words-page-hat", 2.6, false)
	await _seconds(WINDOW + 0.15)
	_check(explorer.current_target == null, "P545 hat page: the reticle is off the page before the two presses")
	await _tap(KEY_E)
	await _frames(3)
	await _tap(KEY_E)
	_aim_at(_page_pos("words-page-hat") + Vector3(0, 0.35, 0))
	await _frames(12)
	_check(quest.carrying == "words-page-hat", "P545 hat page: two early presses still take it once (carrying '%s')" % quest.carrying)
	_check(zaps["words-page-hat"][0] == 1, "P545 hat page: two presses zap the page once (%d)" % zaps["words-page-hat"][0])
	await _seconds(WINDOW + 0.4)
	_check(zaps["words-page-hat"][0] == 1, "P545 hat page: no second zap afterwards (%d)" % zaps["words-page-hat"][0])
	_check(quest.carrying == "words-page-hat" and quest.placed.size() == 2, "P545 hat page: carried once, two pages placed")
	_check(not (quest.item_nodes["words-page-hat"] as Node3D).visible, "P545 hat page: the page leaves the world once taken")
	_complete()
