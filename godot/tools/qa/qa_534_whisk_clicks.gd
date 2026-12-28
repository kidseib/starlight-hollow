# Piece 534 guard: a Leafwhisk click does the work at every place from 529 §5
# and at the Hollow celebration book (533 check 4).
#   * The built target of each listed place carries the `whisk` meta, so the
#     explorer's whisk swing zaps it (explorer.gd: `current_target.has_meta("whisk")`).
#   * A real whisk swing (Leafwhisk out, reticle on the target, E) performs the
#     action at the Falls paddle, wheel and sluice, the Glade post, the Cove lens,
#     the Peaks board, the Hollow welcome lantern, wish lantern and book, the
#     Meadow sun clock, sky writer and Star Tree key.
#   qa.ps1 -Out build/qa/534/guard -Scenario tools/qa/qa_534_whisk_clicks.gd
# Fixture: the 525 save shape (opening-lantern-ask, Grove letters done) with the
# Falls wheel quest, its paddles and the sluice gate removed so the Falls targets
# are live; each later zone's state is written before travel.
extends "res://tools/qa/qa_base.gd"

const SAVE_534 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\"],\"quests\":[\"grove-lost-letters\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_534)
	f.close()


func _wait_quiet(limit := 20.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(limit * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			return true
		await _frames(1)
	return false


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


func _all_targets(root: Node) -> Array:
	var out: Array = []
	if root == null or not is_instance_valid(root):
		return out
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is ZapTarget:
			out.append(n)
	return out


func _first_target(root: Node) -> ZapTarget:
	var list := _all_targets(root)
	if list.is_empty():
		return null
	return list[0] as ZapTarget


func _rel_path(n: Node) -> String:
	var parts: Array = []
	var cur: Node = n
	for i in 4:
		if cur == null:
			break
		parts.push_front(str(cur.name))
		cur = cur.get_parent()
	return "/".join(parts)


func _has_all_whisk(list: Array, label: String) -> void:
	var count := 0
	var missing: Array = []
	for t in list:
		if t is ZapTarget:
			count += 1
			if not (t as ZapTarget).has_meta("whisk"):
				missing.append(_rel_path(t))
	print("G534 META %s targets=%d missing=%d" % [label, count, missing.size()])
	_check(count > 0 and missing.is_empty(), "%s: all %d built targets carry the `whisk` meta (missing: %s)" % [label, count, str(missing)])


func _sweep(zone: String) -> void:
	var list := _all_targets(game.island)
	var whisk := 0
	var no_whisk: Array = []
	for t in list:
		if (t as ZapTarget).has_meta("whisk"):
			whisk += 1
		else:
			no_whisk.append(_rel_path(t))
	var shown: Array = no_whisk.slice(0, 24)
	print("G534 SWEEP zone=%s targets=%d whisk=%d no_whisk=%d [%s]%s" % [zone, list.size(), whisk, no_whisk.size(), ", ".join(shown), " ..." if no_whisk.size() > shown.size() else ""])


func _lesson_whisk(label: String, lessons: Array) -> void:
	var count := 0
	var missing: Array = []
	for lesson in lessons:
		var ls: LessonStation = lesson
		if ls == null:
			continue
		var list: Array = [ls.center_target]
		list.append_array(ls.targets)
		list.append_array(ls.item_targets)
		for t in list:
			if t is ZapTarget:
				count += 1
				if not (t as ZapTarget).has_meta("whisk"):
					missing.append(_rel_path(t))
	print("G534 META %s lessons targets=%d missing=%d" % [label, count, missing.size()])
	_check(count > 0 and missing.is_empty(), "%s lessons: all %d station targets (sign, cards, loose stones) carry the `whisk` meta (missing: %s)" % [label, count, str(missing)])


func _whisk_on() -> bool:
	if not explorer.using_whisk:
		await _tap(KEY_Q)
		await _seconds(0.3)
		await _frames(4)
	return explorer.using_whisk


func _place_aim(point: Vector3, back: float) -> void:
	var y: float = game.island._ground_at(point.x, point.z + back)
	explorer.global_position = Vector3(point.x, y + 0.05, point.z + back)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(point)
	await _frames(8)


func _zap(seconds := 0.3) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _whisk_click(target: ZapTarget, back := 2.6) -> void:
	var p: Vector3 = target.global_position
	await _place_aim(p, back)
	# Re-aim at the target's live position (the Star Tree key drops in a tween).
	_aim_at(target.global_position)
	await _frames(4)
	await _zap(0.3)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)

	# ======================= Falls: paddle, wheel, sluice =====================
	_check(await _travel_to("falls"), "the probe travels into Tallybrook Falls")
	var quest: IslandQuest = game.island.quest
	_check(quest != null and quest.kind == "wheel" and not quest.complete, "Falls: the counting-wheel quest is live and unfinished")
	if quest != null:
		_has_all_whisk([quest.target_zap], "Falls counting wheel target")
		var paddle_targets: Array = []
		for id in quest.item_nodes:
			paddle_targets.append(_first_target(quest.item_nodes[id]))
		_check(paddle_targets.size() == 3, "Falls: three paddles are built (%d)" % paddle_targets.size())
		_has_all_whisk(paddle_targets, "Falls paddle pickups")
		var sluice = game.island.sluice
		_check(sluice != null and sluice.target != null, "Falls: the sluice handle is built")
		if sluice != null and sluice.target != null:
			_has_all_whisk([sluice.target], "Falls sluice handle")
		await _whisk_on()
		_check(explorer.using_whisk, "Falls: Q brings out the Leafwhisk")
		var p1: ZapTarget = _first_target(quest.item_nodes.get("falls-paddle-one"))
		if p1 != null:
			await _whisk_click(p1, 2.5)
			_check(quest.carrying == "falls-paddle-one", "Falls: a Leafwhisk click on paddle 1 picks it up (carrying '%s')" % quest.carrying)
			if quest.carrying == "falls-paddle-one":
				await _whisk_click(quest.target_zap, 2.8)
				_check(quest.placed.has("falls-paddle-one"), "Falls: a Leafwhisk click on the wheel fits paddle 1 (%d placed)" % quest.placed.size())
		for id in ["falls-paddle-two", "falls-paddle-three"]:
			quest._take_item(id, false)
			await _frames(4)
			await _whisk_click(quest.target_zap, 2.8)
		_check(quest.complete, "Falls: three Leafwhisk clicks fit the three paddles and finish the wheel (%d placed, complete %s)" % [quest.placed.size(), str(quest.complete)])
		await _seconds(0.4)
		if sluice != null and sluice.target != null and sluice.target.collision_layer != 0:
			await _whisk_click(sluice.target, 2.2)
			_check(sluice.is_open and game.progress.gates.has("falls-mill-sluice"), "Falls: a Leafwhisk click pulls the sluice handle and opens the crossing (open %s)" % str(sluice.is_open))
		else:
			_check(false, "Falls: the sluice handle is live after the wheel is complete")
	_lesson_whisk("Falls", game.island.lessons)
	_sweep("falls")

	# ======================= Glade: choice posts and page puffs ===============
	game.progress.story.erase("star-lantern-lit")
	if not game.progress.story.has("opening-lantern-ask"):
		game.progress.story["opening-lantern-ask"] = true
	for gate in ["words-ending-hat", "words-ending-shade"]:
		game.progress.gates.erase(gate)
	if not game.progress.quests.has("words-story-pages"):
		game.progress.quests["words-story-pages"] = true
	for page in ["words-page-sun", "words-page-dog", "words-page-hat"]:
		game.progress.quest_items[page] = true
	_check(await _travel_to("words"), "the probe travels into Storysong Glade")
	var ending = game.island.regional_ending
	_check(ending != null and ending.pending() and ending.choices.size() == 2, "Glade: the hat/shade choice posts are waiting (pending %s, %d posts)" % [str(ending != null and ending.pending()), ending.choices.size() if ending != null else 0])
	if ending != null and ending.pending() and ending.choices.size() == 2:
		var post_targets: Array = []
		var hat_target: ZapTarget = null
		for entry: Dictionary in ending.choices:
			post_targets.append(entry.target)
			if str(entry.spec.id) == "words-ending-hat":
				hat_target = entry.target as ZapTarget
		_has_all_whisk(post_targets, "Glade choice posts")
		await _whisk_on()
		if hat_target != null:
			await _whisk_click(hat_target, 1.8)
			_check(not ending.pending() and game.progress.gates.has("words-ending-hat"), "Glade: a Leafwhisk click on the hat post chooses 'Wear the hat' (pending %s)" % str(ending.pending()))
	var page_story = game.island.get("page_story")
	_check(page_story != null, "Glade: the Page Puff story stand is built")
	if page_story != null:
		var puff_targets: Array = []
		for id in page_story.targets:
			puff_targets.append(page_story.targets[id])
		puff_targets.append(page_story.replay_target)
		_has_all_whisk(puff_targets, "Glade page-puff cards and retell target")
	_lesson_whisk("Glade", game.island.lessons)
	_sweep("words")

	# ======================= Cove: the lighthouse lens ========================
	if not game.progress.quests.has("cove-treasure-dive"):
		game.progress.quests["cove-treasure-dive"] = true
	for id in ["cove-shell-one", "cove-shell-two", "cove-shell-three"]:
		game.progress.quest_items[id] = true
	game.progress.gates.erase("cove-beacon-lit")
	game.progress.stars.erase("cove")
	_check(await _travel_to("cove"), "the probe travels into Pebblecount Cove")
	var cove: IslandQuest = game.island.quest
	_check(cove != null and cove.kind == "treasure" and cove.complete, "Cove: the tidewreck quest is complete in the probe state")
	if cove != null:
		_has_all_whisk([cove.target_zap], "Cove Tidewreck Chest target (the reference pattern)")
	var cend = game.island.regional_ending
	_check(cend != null and cend.pending() and cend.choices.size() == 1, "Cove: the lighthouse lens is waiting (pending %s)" % str(cend != null and cend.pending()))
	if cend != null and cend.pending() and cend.choices.size() == 1:
		var lens_target: ZapTarget = cend.choices[0].target as ZapTarget
		_has_all_whisk([lens_target], "Cove lighthouse lens")
		await _whisk_on()
		await _whisk_click(lens_target, 1.8)
		_check(not cend.pending() and game.progress.gates.has("cove-beacon-lit"), "Cove: a Leafwhisk click turns the lighthouse lens (pending %s)" % str(cend.pending()))
	_lesson_whisk("Cove", game.island.lessons)
	_sweep("cove")

	# ======================= Peaks: the pattern board =========================
	_check(await _travel_to("peaks"), "the probe travels into Pattern Peaks")
	var peaks: IslandQuest = game.island.quest
	_check(peaks != null and peaks.kind == "pattern" and not peaks.complete, "Peaks: the remembering-stones quest is live and unfinished")
	if peaks != null and peaks.kind == "pattern" and not peaks.complete:
		var preview: ZapTarget = _first_target(peaks.target_node)
		_check(preview != null and preview.has_meta("whisk"), "Peaks: the pattern board preview target carries the `whisk` meta")
		await _whisk_on()
		if preview != null:
			await _whisk_click(preview, 3.0)
			_check(peaks.pattern_preview >= 0.0, "Peaks: a Leafwhisk click on the pattern board plays the song (pattern_preview %.2f)" % peaks.pattern_preview)
	_lesson_whisk("Peaks", game.island.lessons)
	_sweep("peaks")
	# Sky writer: built on Pattern Peaks, a child of the island.
	var writer = game.sky_writer
	if writer == null:
		writer = game.island.get_node_or_null("SkyWriter")
	var writer_target: ZapTarget = _first_target(writer)
	_check(writer != null and writer_target != null and writer_target.has_meta("whisk"), "Peaks: the sky writer panel carries the `whisk` meta")
	if writer != null and writer_target != null:
		await _whisk_on()
		var was_finished: bool = bool(writer.get("finished"))
		if was_finished:
			writer.finished = false
		await _wait_quiet(20.0)
		await _place_aim(writer_target.global_position, 3.2)
		_key(KEY_E, true)
		await _seconds(0.25)
		var writing: bool = bool(writer.get("holding"))
		_key(KEY_E, false)
		await _frames(10)
		if was_finished:
			writer.finished = true
		print("G534 WRITER holding_with_whisk=%s was_finished=%s" % [str(writing), str(was_finished)])
		_check(writing, "Peaks: holding the click with the Leafwhisk out on the sky writer starts a stroke (holding=%s)" % str(writing))

	# ======================= Hollow: lanterns and the book ====================
	for star in game.catalog.star_order:
		if not game.progress.stars.has(star):
			game.progress.stars[star] = true
	game.progress.ended = true
	_check(await _travel_to("hollow"), "the probe travels into Lantern Hollow")
	var wl = game.island.wishing_lights
	_check(wl != null, "Hollow: the wishing-lights court is built")
	if wl != null:
		var lantern_targets: Array = []
		for entry: Dictionary in wl.lanterns:
			if entry.get("target") != null:
				lantern_targets.append(entry.target)
		_check(lantern_targets.size() == 2, "Hollow: the welcome and wish lanterns carry targets (%d)" % lantern_targets.size())
		_has_all_whisk(lantern_targets, "Hollow welcome and wish lanterns")
		_check(wl.page_post != null, "Hollow: the celebration book target is built")
		if wl.page_post != null:
			_has_all_whisk([wl.page_post], "Hollow celebration book")
		await _whisk_on()
		var welcome_target: ZapTarget = _first_target(wl.welcome)
		if welcome_target != null:
			await _whisk_click(welcome_target, 3.0)
			_check(game.progress.gates.has(str(wl.data.welcome.id)), "Hollow: a Leafwhisk click lights the welcome lantern ('%s')" % str(wl.data.welcome.id))
		else:
			_check(false, "Hollow: the welcome lantern target exists")
		# Wish lantern: bells and pattern lit in the probe state.
		for spec: Dictionary in wl.data.bells:
			game.progress.gates[str(spec.id)] = true
		game.progress.solved["hollow-lantern-pattern"] = true
		game.progress.gates.erase(str(wl.data.wish.id))
		wl._refresh()
		await _frames(8)
		var wish_target: ZapTarget = _first_target(wl.wish)
		if wish_target != null:
			await _whisk_click(wish_target, 3.0)
			_check(game.progress.gates.has(str(wl.data.wish.id)), "Hollow: a Leafwhisk click sends the wish to the moon ('%s')" % str(wl.data.wish.id))
		else:
			_check(false, "Hollow: the wish lantern target exists")
		if wl.page_post != null:
			var fired := [false]
			wl.credits_requested.connect(func() -> void: fired[0] = true)
			await _whisk_click(wl.page_post, 2.0)
			_check(fired[0], "Hollow: a Leafwhisk click on the celebration book opens the closing card (credits_requested %s)" % str(fired[0]))
			# Close the card so the Meadow checks run in normal play.
			if game.hud.celebration_book_open():
				game.hud.close_celebration_book()
			await _frames(8)
			_ensure_playing()
			await _frames(8)
	_lesson_whisk("Hollow", game.island.lessons)
	_sweep("hollow")

	# ======================= Meadow: clock, writer, toys, key =================
	_check(await _travel_to("meadow"), "the probe travels into Sunbeam Meadow")
	var clock = game.sun_clock
	var clock_target: ZapTarget = _first_target(clock)
	_check(clock != null and clock_target != null and clock_target.has_meta("whisk"), "Meadow: the sun clock handle carries the `whisk` meta")
	var shape = game.station
	_check(shape != null, "Meadow: the shape station is built")
	if shape != null:
		_has_all_whisk(shape.pad_nodes, "Meadow shape station pads")
		_check(shape.signpost != null and shape.signpost.has_meta("whisk"), "Meadow: the shape station sign carries the `whisk` meta")
	var garden = game.garden
	_check(garden != null and _all_targets(garden).size() >= 4, "Meadow: the garden marks and arbor are built (%d targets)" % _all_targets(garden).size())
	_has_all_whisk(_all_targets(garden), "Meadow garden marks and arbor")
	var market = game.market
	_check(market != null and _all_targets(market).size() >= 7, "Meadow: the market jars and coins are built (%d targets)" % _all_targets(market).size())
	_has_all_whisk(_all_targets(market), "Meadow market jars and coins")
	_lesson_whisk("Meadow", game.island.lessons)
	_sweep("meadow")

	await _whisk_on()
	# Sun clock: hold the click on the handle with the Leafwhisk out.
	if clock_target != null:
		await _wait_quiet(20.0)
		await _place_aim(clock_target.global_position, 3.2)
		_key(KEY_E, true)
		await _seconds(0.25)
		var clock_held: bool = bool(clock.get("held"))
		_key(KEY_E, false)
		await _frames(10)
		print("G534 CLOCK held_with_whisk=%s" % str(clock_held))
		_check(clock_held, "Meadow: holding the click with the Leafwhisk out on the sun clock grabs the handle (held=%s)" % str(clock_held))
	# Star Tree key: all five stars, Seed planted, opening arc, key offered.
	game.progress.ended = false
	game.progress.story.erase("star-lantern-lit")
	game.progress.story["star-planted"] = true
	for star in game.catalog.star_order:
		if not game.progress.stars.has(star):
			game.progress.stars[star] = true
	game._refresh_status()
	await _frames(6)
	game.star_finale.refresh()
	if game.star_finale.stage == 1:
		game.star_finale.honey = game.island.honey
		game.star_finale.player = explorer
		game.star_finale.approach(Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 2.6), false)
		await _frames(10)
		game.star_finale._offer_key()
		await _seconds(1.1)
	_check(game.star_finale.stage == 3, "Meadow: the Star Tree key is offered for the probe (stage %d)" % game.star_finale.stage)
	var key_target: ZapTarget = game.star_finale.target
	_check(key_target != null and key_target.has_meta("whisk"), "Meadow: the Star Tree key target carries the `whisk` meta")
	if game.star_finale.stage == 3 and key_target != null:
		await _whisk_on()
		# Approach from the side: the south path holds other large hit boxes in the probe state.
		var kp: Vector3 = key_target.global_position
		var ky: float = game.island._ground_at(kp.x + 3.0, kp.z)
		explorer.global_position = Vector3(kp.x + 3.0, ky + 0.05, kp.z)
		explorer.velocity = Vector3.ZERO
		explorer.third_person = false
		explorer._apply_view()
		await _frames(6)
		_aim_at(kp)
		await _frames(8)
		var hit = explorer.current_target
		print("G534 KEYAIM key=%s layer=%d current=%s path=%s hit=%s" % [str(key_target), key_target.collision_layer, str(hit), _rel_path(hit) if hit != null else "-", str((hit as Node3D).global_position) if hit is Node3D else "-"])
		if hit == key_target:
			await _zap(0.3)
		print("G534 KEY stage=%d layer=%d whisk=%s" % [game.star_finale.stage, key_target.collision_layer, str(explorer.using_whisk)])
		_check(game.star_finale.stage == 4, "Meadow: a Leafwhisk click turns the key of starlight (stage %d, layer %d, whisk %s)" % [game.star_finale.stage, key_target.collision_layer, str(explorer.using_whisk)])

	print("G534 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
