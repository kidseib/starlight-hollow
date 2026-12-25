# Piece 581 guard (item 5, the Celebration Book takes a truthful named click):
#   The 578 walk stood 0.6 m from the Lantern Hollow Celebration Book and two
#   presses did nothing while the pill offered the book. This guard boots a
#   finished Lantern Hollow, travels to the book and measures the named rules in
#   both views:
#     - third person, reticle on the book: pill `Click  read the celebration
#       book`, named target = page post, one press opens the closing card;
#     - third person, reticle just beside the book (centre ray misses the small
#       page post) with the named rules passing: pill Click, named target wins,
#       one press opens;
#     - third person, back turned: `Turn to the celebration book`, no named
#       target, a press opens nothing;
#     - third person, a solid slab between camera and book: `Find a clear view
#       of the celebration book`, no named target, a press opens nothing;
#     - first person, reticle just beside the book with the named rules passing:
#       the pill says Click, so the press must land (old code: Click pill and a
#       dead press);
#     - the press still opens the book while a caption is playing.
#   qa.ps1 -Out build/qa/581/book -Scenario tools/qa/qa_581_book_named_click.gd
extends "res://tools/qa/qa_base.gd"

const SAVE_581 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\",\"falls\",\"peaks\",\"words\",\"cove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"star-lantern-lit\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_581)
	f.close()


func _process_until(cond: Callable, limit := 90) -> void:
	for i in limit:
		if cond.call():
			return
		await process_frame


func _clear_pending() -> void:
	explorer.pending_zap = false
	explorer.zap_buffer = 0.0


func _stand(at: Vector3, look: Vector3, third: bool) -> void:
	_clear_pending()
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = third
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	# Let the camera settle at its new place before aiming from it (first person
	# aims from the eye, third person solves the chase boom).
	await _frames(4)
	if third:
		_aim_shot_at(look)
	else:
		_aim_at(look)


func _tap_zap() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(14)


func _cname(col: Object) -> String:
	if col == null:
		return "none"
	if col is Node:
		return str(col.name)
	return str(col)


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
	_check(ok, "book581: the finished Lantern Hollow with its Celebration Book is built")
	if not ok:
		_complete()
		return
	wl._refresh()
	await _frames(6)
	var book: Vector3 = wl.book.global_position
	var post: Vector3 = wl.page_post.global_position
	var ground_y: float = book.y
	var hud = game.hud
	var fired := [0]
	wl.credits_requested.connect(func() -> void: fired[0] += 1)
	var book_ok: bool = wl.book.visible and wl.page_post.collision_layer == 2
	print("BOOK581 book=%s post=%s layer=%d visible=%s" % [str(book.round()), str(post.round()), wl.page_post.collision_layer, str(wl.book.visible)])
	_check(book_ok, "book581: the book shows and its page post is clickable (layer %d)" % wl.page_post.collision_layer)
	var south := Vector3(book.x, ground_y + 0.05, book.z + 2.2)
	# 1. Third person, reticle on the book.
	await _stand(south, post, true)
	await _frames(16)
	var pill1: String = str(hud.prompt_text)
	var block1: String = explorer.named_click_block(wl.page_post, book, 3.7)
	var named1: bool = explorer._named_prompt_target() == wl.page_post
	var ret1: String = hud.third_reticle_state()
	var before1: int = int(fired[0])
	await _capture("581-book-named-click-1200x690")
	_clear_pending()
	await _tap_zap()
	var open1: bool = int(fired[0]) > before1 and hud.celebration_book_open()
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 FRONT pill='%s' block='%s' named=%s reticle=%s opened=%s" % [pill1, block1, str(named1), ret1, str(open1)])
	_check(pill1.begins_with("Click") and pill1.contains("read the celebration book"), "book581 front: the pill names the click ('%s')" % pill1)
	_check(named1, "book581 front: the named target resolves to the book's page post")
	_check(ret1 == "clear", "book581 front: the reticle reads clear under the Click pill (%s)" % ret1)
	_check(open1, "book581 front: one press opens the celebration book")
	# 2. Third person, reticle just beside the book (ray misses the small post).
	var beside := Vector3(book.x, ground_y + 0.05, book.z + 2.4)
	await _stand(beside, post + Vector3(0.95, 0.15, 0.0), true)
	await _frames(16)
	var pill2: String = str(hud.prompt_text)
	var block2: String = explorer.named_click_block(wl.page_post, book, 3.7)
	var ray2 = explorer.aim.get_collider()
	var named2: bool = explorer._named_prompt_target() == wl.page_post
	var before2: int = int(fired[0])
	await _tap_zap()
	var open2: bool = int(fired[0]) > before2
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 BESIDE pill='%s' block='%s' ray=%s named=%s opened=%s" % [pill2, block2, _cname(ray2), str(named2), str(open2)])
	_check(block2.is_empty() and ray2 != wl.page_post, "book581 beside: the named rules pass while the centre ray misses the post (block='%s' ray=%s)" % [block2, _cname(ray2)])
	_check(pill2.begins_with("Click") and pill2.contains("read the celebration book"), "book581 beside: the pill says Click ('%s')" % pill2)
	_check(explorer.current_target == wl.page_post, "book581 beside: the named target wins the aim")
	_check(open2, "book581 beside: one press beside the book opens the celebration book")
	# 3. Third person, back turned: turn wording, no named target, no opening.
	await _stand(south, post, true)
	await _frames(12)
	explorer.rotation.y = explorer.rotation.y + PI
	explorer.look_pitch = -0.1
	explorer._apply_view()
	explorer._chase_started = false
	# Outlast the 545 keep-window (0.30 s) so an earlier target cannot answer.
	await _seconds(0.5)
	await _frames(6)
	var pill3: String = str(hud.prompt_text)
	var named3: bool = explorer._named_prompt_target() != null
	var before3: int = int(fired[0])
	await _tap_zap()
	var open3: bool = int(fired[0]) > before3 or hud.celebration_book_open()
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 BACK pill='%s' named=%s opened=%s" % [pill3, str(named3), str(open3)])
	_check(pill3.begins_with("↻") and pill3.contains("Turn to the celebration book") and pill3.contains("then Click: read the celebration book"), "book581 back: the pill asks to turn first ('%s')" % pill3)
	_check(not named3, "book581 back: the named target does not resolve with the book behind the child")
	_check(not open3, "book581 back: a press with the back to the book opens nothing")
	# 4. Third person, a solid slab between the camera and the book.
	await _stand(south, post, true)
	await _frames(16)
	var slab := StaticBody3D.new()
	slab.name = "Book581Slab"
	slab.collision_layer = 1
	slab.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 7.0, 0.4)
	shape.shape = box
	slab.add_child(shape)
	game.add_child(slab)
	slab.global_position = Vector3(book.x, book.y + 2.0, book.z + 1.3)
	await _frames(20)
	var pill4: String = str(hud.prompt_text)
	var named4: bool = explorer._named_prompt_target() != null
	var before4: int = int(fired[0])
	await _tap_zap()
	var open4: bool = int(fired[0]) > before4 or hud.celebration_book_open()
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	_clear_pending()
	slab.queue_free()
	await _frames(20)
	_clear_pending()
	print("BOOK581 SLAB pill='%s' named=%s opened=%s" % [pill4, str(named4), str(open4)])
	_check(pill4.begins_with("↻") and pill4.contains("Find a clear view of the celebration book"), "book581 slab: a solid slab turns the pill into Find a clear view ('%s')" % pill4)
	_check(not named4, "book581 slab: the named target does not resolve through the slab")
	_check(not open4, "book581 slab: a press through the slab opens nothing")
	# 5. First person, reticle just beside the book with the named rules passing.
	await _stand(beside, post + Vector3(0.95, 0.15, 0.0), false)
	await _frames(16)
	var pill5: String = str(hud.prompt_text)
	var block5: String = explorer.named_click_block(wl.page_post, book, 3.7)
	var ray5 = explorer.aim.get_collider()
	var named5: bool = explorer._named_prompt_target() == wl.page_post
	var before5: int = int(fired[0])
	await _capture("581-book-first-beside-1200x690")
	_clear_pending()
	await _tap_zap()
	var open5: bool = int(fired[0]) > before5
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 FIRST_BESIDE pill='%s' block='%s' ray=%s named=%s target_is_post=%s opened=%s" % [pill5, block5, _cname(ray5), str(named5), str(explorer.current_target == wl.page_post), str(open5)])
	_check(block5.is_empty() and ray5 != wl.page_post, "book581 first beside: the named rules pass while the eye ray misses the post (block='%s' ray=%s)" % [block5, _cname(ray5)])
	_check(pill5.begins_with("Click") and pill5.contains("read the celebration book"), "book581 first beside: the pill says Click ('%s')" % pill5)
	_check(named5, "book581 first beside: the named target resolves to the page post")
	_check(open5, "book581 first beside: a Click pill lands in first person too (old: dead press)")
	# 6. First person, reticle on the book: still opens.
	await _stand(south, post, false)
	await _frames(16)
	var before6: int = int(fired[0])
	await _tap_zap()
	var open6: bool = int(fired[0]) > before6
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 FIRST_FRONT opened=%s" % str(open6))
	_check(open6, "book581 first front: one press on the book opens it")
	# 7. The press still lands while a caption is playing.
	await _stand(south, post, true)
	await _frames(16)
	hud.say("This is the Clapping Glade. Listen, then copy my beats on the three drums.", 4.0)
	await process_frame
	await process_frame
	var cap_up: bool = hud.caption_card.visible
	var pill7: String = str(hud.prompt_text)
	var before7: int = int(fired[0])
	await _tap_zap()
	var open7: bool = int(fired[0]) > before7
	if hud.celebration_book_open():
		hud.close_celebration_book()
	_ensure_playing()
	await _frames(6)
	_clear_pending()
	print("BOOK581 CAPTION up=%s pill='%s' opened=%s" % [str(cap_up), pill7, str(open7)])
	_check(cap_up and pill7.begins_with("Click") and open7, "book581 caption: the prompt stays under the caption and the first press opens the book")
	_complete()
