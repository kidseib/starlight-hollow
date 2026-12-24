# Piece 571 guard (L1, Story Stage first): the Story Stage place pill and the
# story page pickup pill claimed "Click" from distance only, like the Sun Arch
# pill did before 568. A click only lands when `explorer._named_target_ok`
# passes (child facing within 60 degrees, camera within 30 degrees, range, line
# of sight), so a child with the back turned was told to click and nothing
# happened.
#   1. Story page: back to the sun page the pill asks to turn first
#      (`↻  Turn to the sun page  •  then Click: pick up the sun page`), the named
#      target is null, a press takes nothing; facing and aiming the pill is
#      `Click  pick up the sun page`, the named target resolves, one press takes
#      the page;
#   2. Story Stage with the sun page carried: back to the Stage the pill asks to
#      turn first (`↻  Turn to the Story Stage  •  then Click: place the sun page
#      on the Story Stage`), named target null, a press places nothing; facing
#      and aiming the pill is `Click  place the sun page on the Story Stage`, the
#      named target resolves, one press places the page.
# Still output (engine grab in the -Out folder, taken while the pill is up):
# `571-story-page-back-turned.png`, `571-story-page-facing.png`,
# `571-stage-back-turned.png`, `571-stage-facing.png`.
#
#   qa.ps1 -Out build/qa/571/words -Scenario tools/qa/qa_571_l1_words_pills.gd
extends "res://tools/qa/qa_base.gd"

const FALLS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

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

func _place_at(at: Vector3, yaw: float, pitch: float) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._apply_view()
	explorer._chase_started = false

func _item_zap(id: String) -> ZapTarget:
	for child in game.island.quest.item_nodes[id].get_children():
		if child is ZapTarget:
			return child
	return null

func _still(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(out_dir.path_join(name + ".png"))

func _zap_hold(seconds: float) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)

func _scenario() -> void:
	await _skip_cinematic()
	_ensure_playing()
	var ok: bool = await _travel_to("words")
	_check(ok, "L1 words: the guard travels into Storysong Glade")
	if not ok:
		_allow_early_exit()
		return
	await _seconds(1.5)
	_ensure_playing()
	await _frames(8)
	var quest: IslandQuest = game.island.quest
	var hud = game.hud
	_check(quest != null and quest.kind == "story" and not quest.complete, "L1 words: the story quest is live")
	if quest == null or quest.kind != "story":
		_allow_early_exit()
		return
	# 1. Story page pickup (sun page).
	var page_node: Node3D = quest.item_nodes["words-page-sun"]
	var page_at: Vector3 = page_node.global_position
	var page_target: ZapTarget = _item_zap("words-page-sun")
	_place_at(Vector3(page_at.x, 0, page_at.z + 2.6), PI, -0.15)
	await _frames(24)
	var pill_back: String = hud.prompt_text
	print("P571_L1 page back pill='%s' named=%s pt=%s" % [pill_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	game.hud.clear_hint()
	await _frames(3)
	await _still("571-story-page-back-turned")
	_check(pill_back.begins_with("↻") and pill_back.contains("Turn to the sun page") and pill_back.contains("then Click: pick up the sun page"), "L1 page back: back to the page the pill asks to turn first ('%s')" % pill_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 page back: the named target does not resolve with the page behind the child")
	await _zap_hold(0.5)
	_check(quest.carrying.is_empty() and page_node.visible, "L1 page back: a press with the back to the page takes nothing (carrying '%s')" % quest.carrying)
	_place_at(Vector3(page_at.x, 0, page_at.z + 2.6), 0.0, -0.15)
	await _frames(6)
	_aim_shot_at(page_at + Vector3(0, 0.35, 0))
	await _frames(14)
	var pill_front: String = hud.prompt_text
	print("P571_L1 page front pill='%s' named=%s" % [pill_front, str(explorer._named_prompt_target() == page_target)])
	game.hud.clear_hint()
	await _frames(3)
	await _still("571-story-page-facing")
	_check(pill_front.begins_with("Click") and pill_front.contains("pick up the sun page"), "L1 page front: facing the page the pill names the click ('%s')" % pill_front)
	_check(explorer._named_prompt_target() == page_target, "L1 page front: facing the page the named target resolves")
	await _zap_hold(0.5)
	await _frames(8)
	_check(quest.carrying == "words-page-sun", "L1 page front: one press facing the page takes it (carrying '%s')" % quest.carrying)
	if quest.carrying != "words-page-sun":
		_complete()
		return
	# 2. Story Stage place.
	var stage: Node3D = quest.target_node
	var stage_target: ZapTarget = null
	for child in stage.get_children():
		if child is ZapTarget:
			stage_target = child
	if stage_target == null:
		stage_target = quest.target_zap
	var stage_at := Vector3(stage.global_position.x, 0, stage.global_position.z + 4.2)
	_place_at(stage_at, PI, -0.10)
	await _frames(24)
	var s_back: String = hud.prompt_text
	print("P571_L1 stage back pill='%s' named=%s pt=%s" % [s_back, str(explorer._named_prompt_target() != null), str(explorer.prompt_target != null)])
	game.hud.clear_hint()
	await _frames(3)
	await _still("571-stage-back-turned")
	_check(s_back.begins_with("↻") and s_back.contains("Turn to the Story Stage") and s_back.contains("then Click: place the sun page on the Story Stage"), "L1 stage back: back to the Stage the pill asks to turn first ('%s')" % s_back)
	_check(explorer._named_prompt_target() == null and explorer.prompt_target == null, "L1 stage back: the named target does not resolve with the Stage behind the child")
	await _zap_hold(0.5)
	_check(quest.carrying == "words-page-sun" and not quest.placed.has("words-page-sun"), "L1 stage back: a press with the Stage behind places nothing (carrying '%s')" % quest.carrying)
	_place_at(stage_at, 0.0, -0.10)
	await _frames(6)
	_aim_shot_at(stage.global_position + Vector3(0, 1.1, 0))
	await _frames(14)
	var s_front: String = hud.prompt_text
	print("P571_L1 stage front pill='%s' named=%s" % [s_front, str(explorer._named_prompt_target() != null)])
	game.hud.clear_hint()
	await _frames(3)
	await _still("571-stage-facing")
	_check(s_front.begins_with("Click") and s_front.contains("place the sun page on the Story Stage"), "L1 stage front: facing the Stage the pill names the click ('%s')" % s_front)
	_check(explorer._named_prompt_target() != null and explorer.prompt_target == explorer._named_prompt_target(), "L1 stage front: facing the Stage the named target resolves")
	await _zap_hold(0.5)
	await _frames(8)
	print("P571_L1 stage placed placed=%s carrying='%s' pill='%s'" % [str(quest.placed.has("words-page-sun")), quest.carrying, hud.prompt_text])
	_check(quest.placed.has("words-page-sun") and quest.carrying.is_empty(), "L1 stage front: one press facing the Stage places the sun page")
	_complete()
