# Piece 587 stills and guard (windowed 1200x690, Lantern Hollow book):
#   Third person at the Celebration Book, reticle on the page post:
#     1. about 0.4 m south of the book: the pill says `Click  read the
#        celebration book` (old: `↻  Turn to the celebration book ...` while a
#        press already opened it) and one press opens the book. Still:
#        587-book-0.4m.png.
#     2. about 1.0 m south of the book: the pill says Click and one press opens
#        the book. Still: 587-book-1.0m.png.
#   qa.ps1 -Out build/qa/587/stills-run -Scenario tools/qa/qa_587_book_prompt_stills.gd
extends "res://tools/qa/qa_base.gd"

const SAVE_587 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\",\"falls\",\"peaks\",\"words\",\"cove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"star-lantern-lit\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_587)
	f.close()


func _process_until(cond: Callable, limit := 120) -> void:
	for i in limit:
		if cond.call():
			return
		await process_frame


func _clear_pending() -> void:
	explorer.pending_zap = false
	explorer.zap_buffer = 0.0
	explorer.zap_reach_left = 0.0
	explorer.zap_reach_target = null


func _close_book() -> void:
	if game.hud.celebration_book_open():
		game.hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()


func _stand(at: Vector3, look: Vector3) -> void:
	_clear_pending()
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	await _frames(4)
	_aim_shot_at(look)


func _tap_zap() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(14)


func _scenario() -> void:
	DisplayServer.window_set_size(Vector2i(1200, 690))
	await _process_until(func() -> bool: return root.size == Vector2i(1200, 690), 120)
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	_clear_pending()
	if game.island.id != "hollow":
		game.progress.zone = "hollow"
		game.progress.write()
		game._travel("hollow")
		for i in 900:
			await _frames(1)
			if is_instance_valid(game.island) and game.island.id == "hollow" and not game.travel_queued:
				break
		await _seconds(0.8)
		_ensure_playing()
		await _frames(8)
	for z in ["grove", "falls", "peaks", "words", "cove"]:
		game.progress.stars[z] = true
	game.progress.ended = true
	for g in ["hollow-welcome-light", "hollow-bell-amber", "hollow-bell-violet", "hollow-bell-jade", "hollow-wishing-light"]:
		game.progress.gates[g] = true
	game.progress.solved["hollow-lantern-pattern"] = true
	game.hud.captions_enabled = true
	var wl = game.island.wishing_lights
	var ok: bool = game.island.id == "hollow" and is_instance_valid(wl) and is_instance_valid(wl.book) and is_instance_valid(wl.page_post)
	_check(ok, "587 stills: the finished Lantern Hollow with its Celebration Book is built")
	if not ok:
		_complete()
		return
	wl._refresh()
	await _frames(6)
	var book: Vector3 = wl.book.global_position
	var post: Vector3 = wl.page_post.global_position
	var hud = game.hud
	var fired := [0]
	wl.credits_requested.connect(func() -> void: fired[0] += 1)
	_check(wl.book.visible and wl.page_post.collision_layer == 2, "587 stills: the book shows and its page post is clickable (layer %d)" % wl.page_post.collision_layer)
	for entry in [{"r": 0.4, "shot": "587-book-0.4m"}, {"r": 1.0, "shot": "587-book-1.0m"}]:
		await _close_book()
		var r := float(entry["r"])
		await _stand(Vector3(book.x, book.y + 0.05, book.z + r), post)
		await _frames(16)
		var pill: String = str(hud.prompt_text)
		var block: String = explorer.named_click_block(wl.page_post, book, 3.7)
		var is_target: bool = explorer.current_target == wl.page_post
		var before := int(fired[0])
		await _capture(str(entry["shot"]))
		_clear_pending()
		await _tap_zap()
		var opened: bool = int(fired[0]) > before or hud.celebration_book_open()
		print("P587STILL r=%.2f book=%s post=%s pill='%s' block=%s target=%s opens=%s" % [
			r, str(book.round()), str(post.round()), pill, block, str(is_target), str(opened),
		])
		_check(pill.begins_with("Click") and pill.contains("read the celebration book") and not pill.contains("Turn to"),
			"587 stills r %.1f: the pill names the click and never says turn ('%s')" % [r, pill])
		_check(opened, "587 stills r %.1f: one press opens the celebration book" % r)
	_complete()
