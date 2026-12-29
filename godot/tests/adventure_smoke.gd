extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://adventure-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_boot()
	await _frames(5)
	# The adventure chain is a first-person interaction test.
	if game.explorer.active and game.explorer.third_person:
		game.explorer.toggle_view()
		await _frames(3)
	if "--render-tour" in OS.get_cmdline_user_args():
		await _render_tour()
		await _stop_game()
		quit(1 if errors else 0)
		return
	if "--alpha-tour" in OS.get_cmdline_user_args():
		await _alpha_tour()
		await _stop_game()
		quit(1 if errors else 0)
		return
	await _exercise_hub()
	await _wake_meadow()
	_check(game.island.id == "meadow", "New adventure starts in Sunbeam Meadow")
	_check(game.island.portals.size() == 6 and game.island.portals[5].get_meta("locked"), "The meadow starts with the hollow arch asleep")
	await _solve_shape()
	await _solve(game.island.lessons[0])
	_check(game.progress.solved.has("meadow-shape") and game.progress.solved.has("meadow-color"), "Both meadow tutorial signs are playable")
	_check(game.progress.island_unlocked("grove") and not game.progress.island_unlocked("falls"), "Meadow signs wake the first island, not the second")
	var next_chapter: Array = game._next_chapter_line()
	_check(next_chapter.size() == 2 and next_chapter[0] == "story-grove-arrive", "The next chapter is spoken after a Starberry")
	var total := 0
	for id: String in game.catalog.star_order:
		await _cross_arch(id)
		await _frames(18)
		_check(game.island.id == id, "Walk-through arch loads " + id)
		_check(explorer.is_on_floor(), "Imported terrain supports the player in " + id)
		if id == "grove":
			await _capture("letterleaf-grove")
		for lesson: LessonStation in game.island.lessons:
			if lesson.definition.has("reward"):
				continue
			await _solve(lesson)
			_check(game.progress.solved.has(lesson.definition.id), "Solved " + lesson.definition.id)
			total += 1
		for puzzle: LessonStation in game.island.lessons:
			if puzzle.definition.has("reward") and puzzle.definition.id != "words-library":
				await _solve_bonus(puzzle)
		_check(is_instance_valid(game.island.berry), "All signs unlock the Starberry in " + id)
		if is_instance_valid(game.island.berry):
			explorer.position = game.island.berry.position + Vector3.DOWN
			await _frames(4)
		_check(game.progress.stars.has(id), "Walking into the Starberry collects it in " + id)
		await _cross_arch("meadow")
		await _frames(6)
		_check(game.island.id == "meadow", "Return arch leads home from " + id)
	_check(total == 27, "All 27 island signs were exercised")
	# 641: the Star Tree and its key moved to (-8, -5); stand 4.1 m south of the trunk.
	explorer.position = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 4.1)
	await _frames(5)
	# A real zap, not a method call: the key's aim, range and collision are part of
	# the feature, and the campaign gate is where that has to be provable.
	await _finish_finale(true)
	_check(game.progress.ended, "Returning five Starberries wakes the Star Tree")
	_check(game.ending_bloom.visible and game.ending_stars.size() == 5, "The Star Tree ending blooms with five island lights")
	await _capture("star-tree")
	await _exercise_clock()
	await _exercise_hollow()
	await _exercise_writer()
	await _cross_arch("words")
	await _frames(6)
	await _exercise_library()
	var saved_revision: int = game.progress.checkpoint
	await _stop_game()
	_boot()
	await _frames(5)
	_check(game.island.id == "words" and game.progress.stars.size() == 5 and game.progress.ended, "Restart restores island, Starberries and the ending")
	_check(game.progress.solved.has("meadow-sundial"), "Sun Clock completion survives restart")
	_check(int(game.progress.pages.get("words-library", 0)) == 1, "Library page survives restart")
	_check(game.progress.wishes == 1 and game.progress.garden_full(), "Garden gifts and first wish survive restart")
	var broken := FileAccess.open("%s-%d.json" % [base, saved_revision % 2], FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	var recovered := AdventureSave.new(game.catalog, base)
	_check(recovered.checkpoint == saved_revision - 1 and recovered.stars.size() == 5, "Corrupted latest save recovers the previous checkpoint")
	# The new story-page ledger is allow-listed and must neither disappear on an
	# old save nor accept an invented id (or a non-string) from an edited save.
	var hostile_base := "%s-hostile" % base
	var hostile_file := FileAccess.open("%s-0.json" % hostile_base, FileAccess.WRITE)
	hostile_file.store_string(JSON.stringify({
		"version": 1, "revision": 1,
		"story": ["honey-nest", "wick-bench", "grove-story-mossy", "invented-page"],
		"story_pages": ["honey-nest", "wick-bench", "grove-story-mossy", "invented-page", 7],
	}))
	hostile_file.close()
	var hostile := AdventureSave.new(game.catalog, hostile_base)
	_check(hostile.story.has("honey-nest") and hostile.story_pages.has("honey-nest") and hostile.story_pages.has("wick-bench") and hostile.story_pages.has("grove-story-mossy") and hostile.story_pages.size() == 3, "An edited save keeps the known pages but cannot invent a story page")
	# The two Grove endings are mutually exclusive. A hand-edited save with both
	# known ids must normalise to one page, not make the Codex count two endings.
	var both_base := "%s-both" % base
	var both_file := FileAccess.open("%s-0.json" % both_base, FileAccess.WRITE)
	both_file.store_string(JSON.stringify({
		"version": 1, "revision": 1,
		"story": ["grove-story-mossy", "grove-story-starry"],
		"story_pages": ["grove-story-mossy", "grove-story-starry"],
	}))
	both_file.close()
	var both := AdventureSave.new(game.catalog, both_base)
	_check(both.story_pages.size() == 1 and both.story_pages.has("grove-story-mossy") and both.story.has("grove-story-mossy"), "A save with both Grove endings normalises to exactly one page")
	DirAccess.remove_absolute("%s-0.json" % both_base)
	var starry_base := "%s-starry" % base
	var starry_file := FileAccess.open("%s-0.json" % starry_base, FileAccess.WRITE)
	starry_file.store_string(JSON.stringify({
		"version": 1, "revision": 1,
		"story": ["grove-story-starry"],
		"story_pages": ["grove-story-mossy", "grove-story-starry"],
	}))
	starry_file.close()
	var starry := AdventureSave.new(game.catalog, starry_base)
	_check(starry.story_pages.size() == 1 and starry.story_pages.has("grove-story-starry") and starry.story.has("grove-story-starry"), "A both-pages save keeps the narrative daring ending")
	DirAccess.remove_absolute("%s-0.json" % starry_base)
	var legacy_base := "%s-legacy" % base
	var legacy_file := FileAccess.open("%s-0.json" % legacy_base, FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify({"version": 1, "revision": 1, "story": ["honey-nest"]}))
	legacy_file.close()
	var legacy := AdventureSave.new(game.catalog, legacy_base)
	_check(legacy.story.has("honey-nest") and legacy.story_pages.has("honey-nest"), "An older story-only save migrates one story page")
	DirAccess.remove_absolute("%s-0.json" % hostile_base)
	DirAccess.remove_absolute("%s-0.json" % legacy_base)
	await _exercise_legacy()
	for lesson: LessonStation in game.island.lessons:
		if lesson.definition.id == "words-library":
			await _solve_bonus(lesson)
			break
	await _exercise_return_lantern()
	await _stop_game()
	# Boot the real Meadow from a story-only legacy checkpoint. This proves the
	# migration reaches the world, not just the save object: the nest is lit and
	# zapping cannot strand the child at Story pages 0.
	var legacy_world_base := "%s-legacy-world" % base
	var legacy_world_file := FileAccess.open("%s-0.json" % legacy_world_base, FileAccess.WRITE)
	legacy_world_file.store_string(JSON.stringify({"version": 1, "revision": 1, "zone": "meadow", "story": ["honey-nest"]}))
	legacy_world_file.close()
	var legacy_game = GAME.instantiate()
	legacy_game.save_base = legacy_world_base
	root.add_child(legacy_game)
	await _frames(5)
	legacy_game._enter()
	if is_instance_valid(legacy_game.cinematic) and legacy_game.cinematic.playing:
		legacy_game.cinematic.finish()
	await _frames(4)
	legacy_game.explorer.reduced_motion = true
	_check(legacy_game.progress.story_pages.has("honey-nest") and legacy_game.honey_nest_page_ready, "A legacy story-only world boots with its migrated page")
	_check(legacy_game.honey_nest_halo.visible and legacy_game.honey_nest_light.light_energy > 0.0, "The migrated legacy nest is warm before any zap")
	legacy_game.honey_nest_target.zap()
	await _frames(3)
	_check(legacy_game.progress.story_pages.size() == 1, "Zapping a migrated legacy nest cannot strand Story pages at zero")
	legacy_game.explorer.set_active(false)
	legacy_game.voice.stop()
	legacy_game.sound.stop()
	await _frames(2)
	legacy_game.queue_free()
	await _frames(3)
	DirAccess.remove_absolute("%s-0.json" % legacy_world_base)
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	print("Adventure smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _exercise_hub() -> void:
	var store: MoonMarket = game.market
	store.choose(0)
	store.choose(0)
	_check(store.order == -1, "A purchase cannot open an unaffordable coin tray")
	game.progress.legacy_bonus = 130
	store.choose(0)
	store.add_coin(2)
	_check(game.progress.upgrades.has("magnet") and game.progress.sparkles() == 90,
		"Fifty paid for the 40-sparkle magnet returns 10 change")
	store.choose(2)
	store.choose(2)
	store.add_coin(2)
	store.add_coin(1)
	store.add_coin(1)
	_check(game.progress.upgrades.has("lantern") and game.progress.sparkles() == 0,
		"The coin tray opens for a second purchase and settles an exact payment")
	var lantern: Dictionary = game.catalog.hub.ornaments.back()
	game.workshop.hang(lantern)
	_check(game.progress.placed.has("lantern"), "A purchased lantern becomes a hanging ornament")
	var workshop: TreeWorkshop = game.workshop
	_check(not game.progress.grotto_unlocked(), "The Moonwell starts locked")
	for item: Dictionary in game.catalog.hub.keepsakes:
		game.progress.discoveries[item.id] = true
	workshop.refresh()
	var before: int = game.progress.sparkles()
	workshop._take_treasure()
	workshop._take_treasure()
	_check(game.progress.grotto and game.progress.sparkles() == before + 30, "Thirteen keepsakes open the one-time Moonwell treasure")
	var reloaded := AdventureSave.new(game.catalog, base)
	_check(reloaded.upgrades.size() == 2 and reloaded.placed.has("lantern") and reloaded.grotto, "Hub purchases and rewards survive reload")
	var hud: Control = game.hud
	game._pause()
	hud.import_button.pressed.emit()
	await _frames(3)
	_check(hud.get_rect().encloses(hud.import_window.get_rect()), "The beta import panel fits the game viewport")
	hud._close_modal(hud.import_window)
	game._enter()


func _alpha_tour() -> void:
	_unlock_all_for_tour()
	var market: MoonMarket = game.market
	explorer.position = market.to_global(Vector3(0, 0.24, 6.6))
	_aim(market.global_position + Vector3.UP * 1.97)
	game.progress.legacy_bonus = 130
	game.opening_step = -1
	game.hud.practice_step = -1
	game._refresh_status()
	market.choose(0)
	market.choose(0)
	await _frames(10)
	await _capture("alpha-momo-market")
	game._pause()
	game.hud.import_button.pressed.emit()
	await _frames(5)
	await _capture("alpha-import-save")
	game.hud._close_modal(game.hud.import_window)
	game._enter()
	await _cross_arch("cove")
	await _frames(12)
	var lesson: LessonStation = game.island.lessons[0]
	explorer.position = lesson.to_global(Vector3(-2.4, 0.24, 6.8))
	_aim(lesson.global_position + Vector3.UP * 2.15)
	await _frames(5)
	await _capture("alpha-pebblecount-cove")
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _render_tour() -> void:
	_unlock_all_for_tour()
	await _capture("sunbeam-meadow")
	for id in ["grove", "falls", "peaks", "words", "cove"]:
		await _cross_arch(id)
		await _frames(8)
		var lesson: LessonStation = game.island.lessons[0]
		explorer.position = lesson.to_global(Vector3(-0.6, 0.3, 7.0))
		_aim(lesson.global_position + Vector3.UP * 2.0)
		await _frames(4)
		await _capture(id)
		await _cross_arch("meadow")
		await _frames(8)
	for kind in ["petal", "dust", "mote"]:
		game.progress.gifts[kind] = 3
	game.progress.arbor = 6
	game.progress.wishes = 1
	game.island.unlock_hollow()
	await _cross_arch("hollow")
	await _frames(11)
	await _capture("lantern-hollow")
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _exercise_clock() -> void:
	var clock: SunClock = game.sun_clock
	explorer.position = clock.to_global(Vector3(0, 0.15, 4.0))
	await _frames(4)
	var limit := 1200
	while not clock.waiting_line.is_empty() and limit > 0:
		limit -= 1
		await physics_frame
	for round_spec: Dictionary in clock.definition.rounds:
		_aim(clock.to_global(Vector3(0, 1.68, 0.70)))
		_key(KEY_E, true)
		await _frames(3)
		var angle: float = round_spec.angle
		_aim(clock.to_global(Vector3(sin(angle) * 1.05, 1.68 + cos(angle) * 1.05, 0.46)))
		await _frames(38)
		_key(KEY_E, false)
		limit = 1200
		while not clock.waiting_line.is_empty() and limit > 0:
			limit -= 1
			await physics_frame
	_check(clock.unlocked and game.progress.solved.has("meadow-sundial"), "Held aim sets sunrise, midday and sunset")


func _exercise_hollow() -> void:
	await _cross_arch("grove")
	await _frames(16)
	for item: Dictionary in game.island.curios:
		if item.spec.kind == "petal":
			var target: ZapTarget = item.target
			explorer.position = target.global_position + Vector3(0, -0.8, 3.1)
			_aim(target.global_position)
			_key(KEY_Q, true)
			_key(KEY_Q, false)
			_key(KEY_E, true)
			await _frames(112)
			_key(KEY_E, false)
			_key(KEY_Q, true)
			_key(KEY_Q, false)
			break
	_check(game.progress.bundles.petal == 1, "Leafwhisk gathering puts a posy in the basket")
	await _cross_arch("meadow")
	await _frames(12)
	for kind in ["petal", "dust", "mote"]:
		game.progress.bundles[kind] = 9
		for i in 3:
			game.garden._give(kind)
	for i in 7:
		game.garden._offer()
	_check(game.progress.garden_full() and game.progress.arbor == 6 and game.progress.wishes == 1,
		"Nine gifts fill the garden, six light the arbor, and the next makes a wish")
	await _cross_arch("hollow")
	await _frames(18)
	_check(game.island.id == "hollow" and explorer.is_on_floor(), "The first real wish opens Lantern Hollow")
	_check(game.island.gate_items.has("hollow-ferns"), "The Ferny Music Box remains behind its fern veil")
	await _solve_bonus(game.island.lessons[0])
	await _capture("lantern-hollow")
	await _cross_arch("meadow")
	await _frames(16)


func _exercise_writer() -> void:
	await _cross_arch("peaks")
	await _frames(18)
	var writer: SkyWriter = game.sky_writer
	explorer.position = writer.to_global(Vector3(0, 0.15, 4.5))
	await _frames(8)
	for round_spec: Dictionary in writer.definition.rounds:
		for pair: Array in round_spec.strokes:
			var start := Vector2(pair[0][0], pair[0][1])
			var stop := Vector2(pair[1][0], pair[1][1])
			var center := SkyWriter.PANEL_CENTER
			var at := start * SkyWriter.STROKE_SCALE
			_aim(writer.to_global(center + Vector3(at.x, at.y, 0)))
			_key(KEY_E, true)
			await _frames(3)
			for i in range(1, 12):
				at = start.lerp(stop, i / 11.0) * SkyWriter.STROKE_SCALE
				_aim(writer.to_global(center + Vector3(at.x, at.y, 0)))
				await _frames(2)
			_key(KEY_E, false)
			await _frames(3)
	_check(writer.finished and game.progress.solved.has("peaks-trace"), "Holding and tracing writes capital L and T")
	await _cross_arch("meadow")
	await _frames(16)


func _exercise_legacy() -> void:
	var imported := AdventureSave.new(game.catalog, base + "-old")
	# Produced by the beta JavaScript exportSave function, with a Unicode field.
	var old := "SH1.bc26dc28.eyJzcGFya2xlcyI6MTIzLCJzb2x2ZWQiOlsibWVhZG93LWNvbG9yIiwibm90LWEtbGVzc29uIl0sInN0YXJzIjp7Imdyb3ZlIjp0cnVlfSwicHV6emxlcyI6WyJwZWFrcy10cmFjZSJdLCJ2aXNpdGVkIjpbIvCfjrUiXX0"
	_check(not imported.import_legacy(old + "x"), "Damaged legacy code is rejected")
	_check(imported.import_legacy(old), "Beta SH1 save with Unicode imports")
	_check(imported.solved.has("meadow-color") and imported.solved.has("peaks-trace") and
		not imported.solved.has("not-a-lesson") and not imported.stars.has("grove") and imported.sparkles() == 123,
		"Legacy import restores supported progress and rejects unknown or unearned unlocks")
	for slot in 2:
		DirAccess.remove_absolute("%s-old-%d.json" % [base, slot])


func _exercise_return_lantern() -> void:
	_check(is_instance_valid(game.island.return_lantern), "A finished story leaves a return lantern")
	if is_instance_valid(game.island.return_lantern):
		var zone: String = game.island.id
		game.island._light_return_lantern()
		await _frames(2)
		_check(game.progress.return_lights.has(zone), "Lighting a return lantern is saved")
		_check(not is_instance_valid(game.island.return_lantern), "A lit return lantern leaves the island")


func _exercise_library() -> void:
	var lesson: LessonStation
	for candidate: LessonStation in game.island.lessons:
		if candidate.definition.id == "words-library":
			lesson = candidate
			break
	explorer.position = lesson.to_global(Vector3(0, 0.1, 6))
	await _frames(4)
	var limit := 2400
	while (not lesson.round_ask.is_empty() or lesson.feedback > 0.0) and limit > 0:
		limit -= 1
		await physics_frame
	# The station remixes page order on every visit, so the live row (not the
	# authored dictionary order) is what the child sees and what the ray hits.
	for i in lesson.choices.size():
		if lesson.choices[i].key == lesson.answers[0]:
			await _zap(lesson.targets[i].global_position)
			break
	_check(lesson.definition.rounds.size() == 27 and lesson.page == 1, "Library changes art, answers and narration between pages")


func _solve(lesson: LessonStation) -> void:
	if not lesson.physical.is_empty():
		await _solve_physical(lesson)
		return
	explorer.position = lesson.to_global(Vector3(0, 0.35, 5.5))
	await _frames(4)
	var limit := 3000
	while lesson.watching and limit > 0:
		limit -= 1
		await physics_frame
	for answer: String in lesson.definition.answers:
		for i in lesson.choices.size():
			if lesson.choices[i].key == answer:
				await _zap(lesson.targets[i].global_position)
				break


func _solve_physical(lesson: LessonStation) -> void:
	lesson.approach()
	await _frames(4)
	if lesson.physical == "echo":
		# Watch the demonstration, then walk the same stones in order. This is
		# the 11.18 conversion of the two memory rows; there are no answer cards
		# to zap, so the old target walk would index an empty array.
		lesson._start_echo_demo()
		var watch := 600
		while lesson.watching and watch > 0:
			watch -= 1
			await physics_frame
		for answer: String in lesson.definition.answers:
			var echo_index := -1
			for i in lesson.choices.size():
				if lesson.choices[i].key == answer:
					echo_index = i
					break
			if echo_index < 0:
				continue
			explorer.position = lesson.step_pads[echo_index].global_position + Vector3.UP * 0.12
			await _frames(12)
		return
	for answer: String in lesson.definition.answers:
		var index := -1
		for i in lesson.choices.size():
			if lesson.choices[i].key == answer:
				index = i
				break
		if index < 0:
			continue
		if lesson.physical == "step":
			explorer.position = lesson.step_pads[index].global_position + Vector3.UP * 0.12
			await _frames(9)
			continue
		explorer.position = lesson.item_nodes[index].global_position + Vector3.UP * 0.15
		await _frames(7)
		explorer.position = lesson.fixture.global_position + Vector3(0, 0.15, 1.1)
		await _frames(10)


func _solve_bonus(lesson: LessonStation) -> void:
	if lesson.solved:
		_check(lesson.solved and lesson.definition.id in game.progress.solved, "Completed " + lesson.definition.id)
		return
	if not lesson.physical.is_empty():
		await _solve_physical(lesson)
		_check(lesson.solved and lesson.definition.id in game.progress.solved, "Completed " + lesson.definition.id)
		return
	explorer.position = lesson.to_global(Vector3(0, 0.35, 5.5))
	await _frames(6)
	lesson.approach()
	var left := 55
	while not lesson.solved and left > 0:
		left -= 1
		var wait := 2400
		while (lesson.watching or not lesson.round_ask.is_empty() or lesson.feedback > 0.0) and wait > 0:
			wait -= 1
			await physics_frame
		var index := lesson.progress if lesson.definition.kind != "pages" else 0
		for i in lesson.choices.size():
			if lesson.choices[i].key == lesson.answers[index]:
				await _zap(lesson.targets[i].global_position)
				break
	_check(lesson.solved and lesson.definition.id in game.progress.solved, "Completed " + lesson.definition.id)
	if game.island.stage_parts.has(lesson.definition.id):
		var stages: Array = game.island.stage_parts[lesson.definition.id]
		_check(stages[1].visible and not stages[0].visible, "Opened the scenery for " + lesson.definition.id)


func _zap(point: Vector3) -> void:
	_aim(point)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(17)


func _aim(point: Vector3) -> void:
	# 497: in third person the shot travels on the chase camera's centre ray
	# (491), so solve the child yaw and look_pitch that put the point on that
	# ray and snap the boom so the next tick aims from the settled camera.
	if not explorer.third_person:
		var eye: Vector3 = explorer.camera.global_position
		var offset := point - eye
		explorer.rotation.y = atan2(-offset.x, -offset.z)
		explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
		explorer.camera.rotation.x = explorer.look_pitch
		return
	var head: Vector3 = explorer.global_position + Vector3(0, 1.45 + explorer.landing_dip + explorer.pad_bob, 0)
	var want := point - head
	var yaw := atan2(-want.x, -want.z)
	var pitch: float = clampf(atan2(want.y, Vector2(want.x, want.z).length()), -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
	for i in 30:
		var orbit: Vector3 = Basis(Vector3.RIGHT, clampf(pitch, -explorer.CHASE_ORBIT_LIMIT, explorer.CHASE_ORBIT_LIMIT)) * Vector3(explorer.CAM_SIDE, explorer.CAM_HEIGHT, explorer.CAM_DISTANCE)
		var look: Vector3 = Basis(Vector3.RIGHT, pitch) * Vector3(0, 0, -explorer.AIM_REACH)
		var cam_off: Vector3 = Basis(Vector3.UP, yaw) * orbit
		var fwd: Vector3 = Basis(Vector3.UP, yaw) * look - cam_off
		var to_point: Vector3 = want - cam_off
		var yaw_err := atan2(-to_point.x, -to_point.z) - atan2(-fwd.x, -fwd.z)
		var elev_err := atan2(to_point.y, Vector2(to_point.x, to_point.z).length()) - atan2(fwd.y, Vector2(fwd.x, fwd.z).length())
		yaw += yaw_err
		pitch = clampf(pitch + elev_err, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
		if absf(yaw_err) < 0.00001 and absf(elev_err) < 0.00001:
			break
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false


func _cross_arch(destination: String) -> void:
	var from: String = game.island.id
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination") == destination:
			_check(not portal.get_meta("locked"), "Arch to %s is awake before travel" % destination)
			explorer.position = portal.position + Vector3.UP * 0.14
			# 671: while an ending owns the channel the arch refuses travel until
			# the ending's own lines finish; the portal emits every tick the child
			# stands in it, so the move runs on the first tick after release. These
			# runs use --fixed-fps 60, so frames alone pass in milliseconds of real
			# time; wait in real time, bounded, for the move.
			var deadline := Time.get_ticks_msec() + 40000
			while game.island.id == from and Time.get_ticks_msec() < deadline:
				await physics_frame
			return
	_check(false, "Missing arch to " + destination)


func _wake_meadow() -> void:
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(4)


func _solve_shape() -> void:
	explorer.position = game.station.to_global(Vector3(0, 0.35, 5.5))
	await _frames(4)
	for i in game.station.lesson.choices.size():
		if game.station.lesson.choices[i] == game.station.lesson.answer:
			explorer.position = game.station.pad_nodes[i].global_position + Vector3.DOWN * 0.62
			break
	await _frames(12)
	_check(game.station.solved and game.progress.solved.has("meadow-shape"), "Stepping on the triangle stone solves the meadow shape sign")


func _unlock_all_for_tour() -> void:
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.island.refresh_portals()


func _boot() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()


func _stop_game() -> void:
	game.explorer.set_active(false)
	game.voice.stop()
	game.sound.stop()
	await process_frame
	OS.delay_msec(140)
	await process_frame
	game.queue_free()
	await process_frame


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _capture(name: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	var directory := args[1] if args[0].begins_with("--") and args.size() > 1 else args[0]
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(directory.path_join(name + ".png"))
	_check(result == OK, "Captured " + name)


## The tree no longer wakes because the child is near it. The key has to be
## turned, so this gate does what a child does: hears the confession, waits for
## the key to reach the lock, and turns it.
func _finish_finale(use_zap := false) -> void:
	var finale: StarFinale = game.star_finale
	_check(is_instance_valid(finale), "The Star Tree finale exists")
	if not is_instance_valid(finale):
		return
	finale.approach(explorer.position, false)
	for i in 700:
		if finale.stage == 3:
			break
		finale.tick(0.05)
	_check(finale.stage == 3, "Honey puts the key on the lock")
	if finale.stage != 3:
		return
	if use_zap:
		await _zap(finale.key.global_position)
	else:
		finale.turn()
	for i in 400:
		if game.progress.ended:
			break
		finale.tick(0.05)


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
