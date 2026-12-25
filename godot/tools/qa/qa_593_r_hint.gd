# Piece 593 guard (item 7, Listen does not restart the same guide clip):
#   The 578 walk saw R away from a Letterling restart the same guide voice clip
#   twice in 4 s, and R at a completed Letterling fell through to the same guide
#   line. This guard uses the Grove fixture, stands well away from every
#   Letterling and lesson, presses R, then R again 1 s later, and requires:
#     - the first R plays the guide clip once;
#     - the second R inside the hold does not restart the same guide clip (one
#       playing event, not two) and keeps a caption on screen;
#     - after rescuing S, R beside the completed S Letterling gives the next
#       useful hint (place the letter S in the Sun Arch), not the guide line.
#   qa.ps1 -Out build/qa/593/r_hint -Scenario tools/qa/qa_593_r_hint.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\",\"grove:25\",\"grove:3\",\"grove:9\",\"grove:8\",\"grove:5\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[\"meadow:28\",\"meadow:9\",\"meadow:1\",\"meadow:13\",\"meadow:8\",\"meadow:4\",\"meadow:11\",\"meadow:5\",\"meadow:14\",\"meadow:16\",\"grove:34\",\"grove:21\",\"grove:35\",\"grove:38\",\"grove:15\"],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"
const GUIDE_CLIP := "call-site-33a3f8f5.ogg"
const GUIDE_TEXT := "Explore this island"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _guide_events(since: int) -> int:
	var n := 0
	for j in range(since, NarrationLog.events.size()):
		var e: Dictionary = NarrationLog.events[j]
		if str(e.status) == "playing" and str(e.id) == GUIDE_CLIP:
			n += 1
	return n


func _guide_queued(since: int) -> int:
	var n := 0
	for j in range(since, NarrationLog.events.size()):
		var e: Dictionary = NarrationLog.events[j]
		if str(e.status) == "queued" and str(e.id) == "call-site-33a3f8f5":
			n += 1
	return n


func _safe_spot(story: GroveStory, island) -> Vector3:
	for cand in [Vector3(0, 0, 24), Vector3(0, 0, 21), Vector3(-10, 0, 24), Vector3(10, 0, 24), Vector3(-6, 0, 18)]:
		var p := Vector3(cand.x, game.island._ground_at(cand.x, cand.z) + 0.12, cand.z)
		var ok := true
		for id: String in story.entries:
			var entry: Dictionary = story.entries[id]
			var node: Node3D = entry.node
			if is_instance_valid(node) and Vector2(p.x - node.global_position.x, p.z - node.global_position.z).length() < 6.5:
				ok = false
			for key in ["treadle", "spring"]:
				if entry.has(key) and is_instance_valid(entry[key]):
					var t: Node3D = entry[key]
					if Vector2(p.x - t.global_position.x, p.z - t.global_position.z).length() < 6.5:
						ok = false
		var lesson = island.nearest_lesson(p)
		if is_instance_valid(lesson) and lesson.position.distance_to(p) < 5.0:
			ok = false
		if ok:
			return p
	return Vector3(0, game.island._ground_at(0, 24) + 0.12, 24)


func _stand_front(node: Vector3, gap: float) -> void:
	var at := Vector3(node.x, 0.0, node.z + gap)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.12, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()
	await _frames(4)
	_aim_shot_at(node + Vector3(0, 0.55, 0))
	await _frames(8)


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
	_check(game.island.id == "grove" and story != null and quest != null, "593 R: the Grove fixture loads")

	# --- Away from every Letterling: R twice, the same guide clip plays once. --
	var spot := _safe_spot(story, game.island)
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	await _frames(8)
	game._cancel_narration("qa593")
	game.hud.caption_time = 0.0
	game.hud.caption.text = ""
	await _frames(10)
	_check(not game.voice.playing and game._chirp_until_msec == 0, "593 R: the channel is quiet before the Listen test")
	var mark := NarrationLog.events.size()
	await _tap(KEY_R)
	await _seconds(0.6)
	var first_caption: String = str(game.hud.caption.text)
	var first_playing := _guide_events(mark)
	print("P593 R_FIRST caption='%s' playing=%d queued=%d spot=%s" % [first_caption, first_playing, _guide_queued(mark), str(spot)])
	_check(first_playing == 1, "593 R: the first R plays the guide clip once (%d)" % first_playing)
	_check(first_caption.contains(GUIDE_TEXT), "593 R: the first R shows the guide line ('%s')" % first_caption)
	await _tap(KEY_R)
	await _seconds(0.6)
	var second_caption: String = str(game.hud.caption.text)
	var second_playing := _guide_events(mark)
	var second_queued := _guide_queued(mark)
	print("P593 R_SECOND caption='%s' playing=%d queued=%d gap_ms=%d" % [second_caption, second_playing, second_queued, 1200])
	_check(second_playing == 1, "593 R: the second R inside the hold does not restart the same guide clip (old: 2, now %d)" % second_playing)
	_check(second_queued == 1, "593 R: the second R does not queue the same guide clip again (old: 2, now %d)" % second_queued)
	_check(second_caption.contains(GUIDE_TEXT), "593 R: the guide caption stays on screen after the capped second R ('%s')" % second_caption)
	await _capture("593_r_repeat")

	# --- Beside a completed Letterling: R gives the next useful hint. ---------
	var s_node: Node3D = story.entries["grove-letter-s"].node
	await _stand_front(s_node.global_position, 4.2)
	game._cancel_narration("qa593")
	await _frames(10)
	await _tap(KEY_Q)
	await _frames(3)
	_aim_shot_at(s_node.global_position + Vector3(0, 0.55, 0))
	await _frames(6)
	_key(KEY_E, true)
	await _seconds(1.0)
	_key(KEY_E, false)
	await _frames(10)
	_check(quest.carrying == "grove-letter-s" and bool(story.entries["grove-letter-s"].get("done", false)), "593 R: S is rescued beside its Letterling ('%s')" % quest.carrying)
	game._cancel_narration("qa593")
	game.hud.caption_time = 0.0
	game.hud.caption.text = ""
	await _frames(10)
	await _tap(KEY_R)
	await _frames(4)
	var done_caption: String = str(game.hud.caption.text)
	print("P593 R_DONE caption='%s' carrying='%s'" % [done_caption, quest.carrying])
	_check(done_caption.contains("Place the letter S"), "593 R: R at the completed letter S gives the next useful hint ('%s')" % done_caption)
	_check(not done_caption.contains(GUIDE_TEXT) and not done_caption.is_empty(), "593 R: R at the completed letter S is not the same guide line ('%s')" % done_caption)
	await _capture("593_r_done")
	_complete()
