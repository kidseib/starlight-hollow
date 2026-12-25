# Piece 587 guard (the Celebration Book prompt tells the truth at close range):
#   At close range in third person the pill used to say
#   `Turn to the celebration book` while one press already opened the book
#   (the child-facing-to-anchor rule fails close in, while the reticle ray is
#   on the page post). 587: when the press opens the book, the pill says
#   `Click  read the celebration book` and never asks to turn; a case where the
#   press really cannot open the book keeps the turn hint.
#
#   Sweep: 8 distances 0.2..1.2 m around the book x 8 bearings (48 poses),
#   third person, reticle aimed at the page post.  For each pose the probe
#   records the pill and the words, then makes one real E press and records
#   whether the book opened.  A pose agrees when the pill says Click if and
#   only if the press opens the book.  Four back-turned poses prove the turn
#   hint still shows where the press cannot open the book.
#   godot --headless --path godot --script res://tools/qa/qa_587_book_prompt_sweep.gd -- <out>
extends "res://tools/qa/qa_base.gd"

const SAVE_587 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\",\"falls\",\"peaks\",\"words\",\"cove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"star-lantern-lit\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"

const DISTANCES := [0.2, 0.3, 0.4, 0.5, 0.6, 0.8, 1.0, 1.2]
const BEARINGS := [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]
const BACK_DISTANCES := [0.4, 0.6, 0.8, 1.0]


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_587)
	f.close()


func _process_until(cond: Callable, limit := 90) -> void:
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


func _cname(col: Object) -> String:
	if col == null:
		return "none"
	if col is Node:
		return str(col.name)
	return str(col)


func _pill_kind(pill: String) -> String:
	if pill.begins_with("Click"):
		return "click"
	if pill.begins_with("↻") and pill.contains("Turn to the celebration book"):
		return "turn"
	if pill.begins_with("↻") and pill.contains("Find a clear view"):
		return "clear"
	if pill.begins_with("↻") and pill.contains("Move closer"):
		return "far"
	if pill.is_empty():
		return "none"
	return "other"


func _scenario() -> void:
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
	_check(ok, "587 sweep: the finished Lantern Hollow with its Celebration Book is built")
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
	_check(wl.book.visible and wl.page_post.collision_layer == 2, "587 sweep: the book shows and its page post is clickable (layer %d)" % wl.page_post.collision_layer)
	var counts := {"poses": 0, "click_open": 0, "click_dead": 0, "turn_open": 0, "turn_closed": 0, "clear_open": 0, "clear_closed": 0, "other": 0}
	var idx := 0
	for bearing in BEARINGS:
		var rad := deg_to_rad(float(bearing))
		var dir := Vector3(sin(rad), 0.0, cos(rad))
		for r in DISTANCES:
			idx += 1
			await _close_book()
			var at := Vector3(book.x + dir.x * float(r), book.y + 0.05, book.z + dir.z * float(r))
			await _stand(at, post)
			await _frames(16)
			var pill: String = str(hud.prompt_text)
			var kind := _pill_kind(pill)
			var block: String = explorer.named_click_block(wl.page_post, book, 3.7)
			var named: bool = explorer._named_prompt_target() == wl.page_post
			var is_target: bool = explorer.current_target == wl.page_post
			var blocked: bool = explorer.aim_blocked
			var ray_name := _cname(explorer.aim.get_collider())
			var before := int(fired[0])
			_clear_pending()
			await _tap_zap()
			var opened: bool = int(fired[0]) > before or hud.celebration_book_open()
			counts["poses"] = int(counts["poses"]) + 1
			if kind == "click":
				counts["click_open" if opened else "click_dead"] = int(counts["click_open" if opened else "click_dead"]) + 1
			elif kind == "turn":
				counts["turn_open" if opened else "turn_closed"] = int(counts["turn_open" if opened else "turn_closed"]) + 1
			elif kind == "clear":
				counts["clear_open" if opened else "clear_closed"] = int(counts["clear_open" if opened else "clear_closed"]) + 1
			else:
				counts["other"] = int(counts["other"]) + 1
			print("P587 pose=%d bearing=%s r=%.2f kind=%s pill='%s' block=%s named=%s target=%s blocked=%s ray=%s opens=%s" % [
				idx, str(bearing), float(r), kind, pill, block, str(named), str(is_target), str(blocked), ray_name, str(opened),
			])
			_check((kind == "click") == opened, "587 pose %d (bearing %s, r %.2f): the prompt matches the press (pill %s, opens=%s, block=%s, target=%s, blocked=%s)" % [
				idx, str(bearing), float(r), kind, str(opened), block, str(is_target), str(blocked),
			])
	# Back turned: the press cannot open the book, so the turn hint must stay.
	for r in BACK_DISTANCES:
		idx += 1
		await _close_book()
		var at := Vector3(book.x, book.y + 0.05, book.z + float(r))
		await _stand(at, post)
		await _frames(16)
		explorer.rotation.y = explorer.rotation.y + PI
		explorer._chase_started = false
		await _seconds(0.45)
		await _frames(6)
		var pill: String = str(hud.prompt_text)
		var kind := _pill_kind(pill)
		var block: String = explorer.named_click_block(wl.page_post, book, 3.7)
		var before := int(fired[0])
		_clear_pending()
		await _tap_zap()
		var opened: bool = int(fired[0]) > before or hud.celebration_book_open()
		counts["poses"] = int(counts["poses"]) + 1
		if kind == "click":
			counts["click_open" if opened else "click_dead"] = int(counts["click_open" if opened else "click_dead"]) + 1
		elif kind == "turn":
			counts["turn_open" if opened else "turn_closed"] = int(counts["turn_open" if opened else "turn_closed"]) + 1
		else:
			counts["other"] = int(counts["other"]) + 1
		print("P587 back pose=%d r=%.2f kind=%s pill='%s' block=%s opens=%s" % [
			idx, float(r), kind, pill, block, str(opened),
		])
		_check(kind == "turn" and not opened, "587 back pose %d (r %.2f): the turn hint stays where the press cannot open the book (pill %s, opens=%s)" % [
			idx, float(r), kind, str(opened),
		])
	print("P587 SWEEP %s" % str(counts))
	_check(int(counts["turn_open"]) == 0, "587 sweep: no pose says Turn while the press opens the book (turn_open=%d)" % int(counts["turn_open"]))
	_check(int(counts["click_dead"]) == 0, "587 sweep: no pose says Click while the press does nothing (click_dead=%d)" % int(counts["click_dead"]))
	_check(int(counts["other"]) == 0 and int(counts["clear_open"]) == 0, "587 sweep: every pose shows a known prompt that matches its press (other=%d clear_open=%d)" % [
		int(counts["other"]), int(counts["clear_open"]),
	])
	_check(int(counts["poses"]) >= 40, "587 sweep: at least 40 poses were measured (%d)" % int(counts["poses"]))
	_complete()
