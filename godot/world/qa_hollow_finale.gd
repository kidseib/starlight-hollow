class_name QaHollowFinale
extends QaNewBeats
## Packaged Lantern Hollow final-chapter route. Seed only the already-earned
## campaign ending, then walk through the real Meadow arch into the Hollow,
## light the welcome lantern by looking and pressing E, walk over all three bell
## stones, step the authored moon→star→moth pads, touch the moon lantern, save,
## reload the disk save, and prove the finished chapter restores without paying
## a second wish. The route also opens and closes the celebration book.
##
##   StarlightHollow.exe --qa-hollow-finale --qa-out=<folder> --data-root=<folder>
##
## This is a navigation fixture, not a claim that a child skips the campaign.
## The last chapter, its controls, its save and its one-payout path are real.

const PATTERN_ID := "hollow-lantern-pattern"
const WELCOME_ID := "hollow-welcome-light"
const WISH_ID := "hollow-wishing-light"

var welcome_lit := false
var bells_lit := 0
var pattern_solved := false
var wish_complete := false
var chapter_reloaded := false
var no_second_wish := false
var book_opened := false
var book_closed := false


func _ready() -> void:
	super._ready()
	phase = "hollow-finale"
	report_file = "hollow_finale.json"
	route_budget = 360.0
	control_timeout = 180.0
	focus_window = true
	performance_gate = false
	capture_spikes = false
	input_evidence_check = "The packaged route walked the Hollow and finished the chapter with injected mouse and W input, with no fallback path"


func _route() -> void:
	await _prepare_route()
	_stage("hollow_arch")
	if not await _walk_arch("hollow"):
		return
	await _frames(10)
	var finale = game.island.wishing_lights
	_check(finale != null, "The packaged Hollow builds its wishing-lights chapter")
	if finale == null:
		return
	_check(not game.progress.wishing_lights_complete(), "The packaged Hollow starts with the wish unlit")
	_checkpoint_probe("hollow-arrival")

	_stage("welcome_lantern")
	var welcome: Node3D = finale.welcome
	var welcome_target: ZapTarget = finale.lanterns[0].target
	var approach := welcome.global_position + Vector3(0, 0, 2.6)
	if not await _walk_checked(approach, 1.2, 70.0, "walk to the Hollow welcome lantern"):
		return
	await _turn_to(welcome_target.global_position, 0.06)
	await _pitch_to(welcome_target.global_position)
	await _frames(3)
	await _zap_at(welcome_target.global_position)
	await _frames(8)
	welcome_lit = game.progress.gates.has(WELCOME_ID)
	_check(welcome_lit, "The packaged route lights the welcome lantern with a real zap")

	_stage("bell_stones")
	var bell_order := [0, 1, 2]
	for index: int in bell_order:
		var bell: Dictionary = finale.bells[index]
		var bell_node: Node3D = bell.node
		# Stand inside the 0.92 m sensor, not on top of the pedestal.
		var toward := explorer.global_position - bell_node.global_position
		toward.y = 0.0
		if toward.length_squared() < 0.01:
			toward = Vector3(0, 0, 1)
		var stand := bell_node.global_position + toward.normalized() * 0.72
		if not await _walk_checked(stand, 0.55, 65.0, "walk onto bell stone %d" % (index + 1)):
			return
		await _frames(8)
		_check(game.progress.gates.has(str(bell.spec.id)), "Bell stone %d rings on foot" % (index + 1))
	bells_lit = 0
	for bell: Dictionary in finale.bells:
		if game.progress.gates.has(str(bell.spec.id)):
			bells_lit += 1
	_check(bells_lit == 3, "All three bell stones are singing")
	_checkpoint_probe("bells")

	_stage("lantern_pattern")
	var pattern: LessonStation = _find_lesson(PATTERN_ID)
	_check(pattern != null, "The packaged Hollow builds the lantern-pattern gate")
	if pattern == null:
		return
	var pattern_approach := pattern.to_global(Vector3(2.4, 0.35, 3.6))
	if not await _walk_checked(pattern_approach, 1.4, 70.0, "walk to the lantern-pattern clearing"):
		return
	while pattern.watching:
		await _frames(1)
	# A neutral front point keeps the walk between pads from crossing a wrong
	# pad; the sequence itself is still the three authored steps.
	var neutral := pattern.to_global(Vector3(0.0, 0.35, 4.2))
	for key: String in pattern.definition.answers:
		var index := _choice_index(pattern, key)
		if index < 0 or index >= pattern.step_pads.size():
			_check(false, "The lantern pattern exposes pad %s" % key)
			return
		if not await _walk_to(neutral, 0.9, 45.0):
			_check(false, "The route returns to the lantern-pattern front")
			return
		var pad_position: Vector3 = pattern.step_pads[index].global_position
		if not await _walk_checked(pad_position, 0.45, 45.0, "step the %s lantern pad" % key):
			return
		await _frames(8)
	pattern_solved = pattern.solved and game.progress.solved.has(PATTERN_ID)
	_check(pattern_solved, "The lantern pattern is solved by walking moon, star, moth")
	_checkpoint_probe("pattern")
	await _frames(8)
	_check(finale.lanterns[1].target.collision_layer == 2,
		"Solving the pattern wakes the moon-lantern wish target")

	_stage("wish")
	var wish: Node3D = finale.wish
	var wish_target: ZapTarget = finale.lanterns[1].target
	if not await _walk_checked(wish.global_position + Vector3(0, 0, 2.7), 1.2, 55.0, "walk to the moon lantern"):
		return
	await _turn_to(wish_target.global_position, 0.06)
	await _pitch_to(wish_target.global_position)
	await _frames(3)
	await _zap_at(wish_target.global_position)
	await _frames(12)
	wish_complete = game.progress.wishing_lights_complete()
	_check(wish_complete, "The packaged route completes the Hollow wish")
	_check(game.progress.gates.has(WISH_ID), "The wish writes its save flag")
	_checkpoint_probe("wish")

	_stage("save_reload")
	game.progress.write()
	await _frames(4)
	var loaded := AdventureSave.new(game.catalog, game.save_base)
	_check(loaded.solved.has(PATTERN_ID), "The disk save keeps the lantern pattern")
	_check(loaded.gates.has(WELCOME_ID) and loaded.gates.has(WISH_ID) and loaded.gates.has("hollow-bell-amber") and loaded.gates.has("hollow-bell-violet") and loaded.gates.has("hollow-bell-jade"),
		"The disk save keeps every Hollow gate")
	# The fully solved campaign fixture lets AdventureSave re-validate all five
	# stars on its own; the festival must come back from those disk fields alone.
	_check(loaded.wishing_lights_complete(), "The disk save still completes the festival")
	game.progress = loaded
	if is_instance_valid(game.hud):
		game.hud.save = loaded
	game._travel("hollow")
	await _seconds(1.4)
	var rebuilt = game.island.wishing_lights
	chapter_reloaded = rebuilt != null and game.progress.wishing_lights_complete() and rebuilt.book.visible
	_check(chapter_reloaded, "The reloaded Hollow shows the finished celebration book")
	if rebuilt != null:
		var gates_before: int = game.progress.gates.size()
		var sparkles_before: int = game.progress.sparkles()
		await _zap_at(rebuilt.lanterns[1].target.global_position)
		await _frames(10)
		no_second_wish = game.progress.gates.size() == gates_before and game.progress.sparkles() == sparkles_before
		_check(no_second_wish, "The reloaded wish pays no second chime, star or sparkle")

	_stage("celebration_book")
	if rebuilt != null:
		var book_target: ZapTarget = rebuilt.page_post
		if await _walk_checked(rebuilt.book.global_position + Vector3(0, 0, 2.4), 1.0, 45.0, "walk to the celebration book"):
			await _turn_to(book_target.global_position, 0.08)
			await _pitch_to(book_target.global_position)
			await _frames(3)
			await _zap_at(book_target.global_position)
			await _frames(10)
			book_opened = game.hud.celebration_book_open()
			_check(book_opened, "The celebration book opens the credits")
			if book_opened:
				await _press_escape()
				book_closed = not game.hud.celebration_book_open() and explorer.active
				_check(book_closed, "Closing the book restores player control")
	_stage("route_complete")


func _prepare_route() -> void:
	# A campaign-ending fixture: all five stars and the ending are already
	# earned, but the Hollow welcome, bells, pattern and wish are not seeded.
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
		game.progress.return_lights[id] = true
	# The ending's stars are re-validated against their quests on load. Seed the
	# already-earned quest ledger as well, or the fixture ending disappears on
	# the disk reload and the Hollow correctly refuses to open.
	for quest: Dictionary in game.catalog.quests.values():
		game.progress.quests[str(quest.id)] = true
		for item: Dictionary in quest.get("items", []):
			game.progress.quest_items[str(item.id)] = true
		if quest.has("sluice"):
			game.progress.gates[str(quest.sluice.id)] = true
		for choice: Dictionary in quest.get("finale", {}).get("choices", []):
			game.progress.gates[str(choice.id)] = true
	# A real completed campaign has every pre-Hollow lesson solved. Seed that
	# before the disk load so AdventureSave's star re-validation keeps the
	# ending; the Hollow lessons themselves stay unplayed and are earned below.
	for zone_id: String in game.catalog.zones:
		if zone_id == "hollow":
			continue
		var zone: Dictionary = game.catalog.zones[zone_id]
		for lesson: Dictionary in zone.stations + zone.puzzles:
			game.progress.solved[str(lesson.id)] = true
	game.progress.ended = true
	game.progress.write()
	game._refresh_status()
	game.island.refresh_portals()
	if is_instance_valid(game.moon_trail):
		game.moon_trail.visible = true
	await _frames(12)


func _find_lesson(id: String) -> LessonStation:
	for candidate: LessonStation in game.island.lessons:
		if str(candidate.definition.get("id", "")) == id:
			return candidate
	return null


func _choice_index(lesson: LessonStation, key: String) -> int:
	for i in lesson.choices.size():
		if str(lesson.choices[i].key) == key:
			return i
	return -1


func _checkpoint_probe(label: String) -> void:
	route_details[label + "_checkpoint"] = int(game.progress.checkpoint)
	route_details[label + "_solved"] = game.progress.solved.size()
	route_details[label + "_sparkles"] = game.progress.sparkles()


func _press_escape() -> void:
	_key(KEY_ESCAPE, true)
	await _frames(2)
	_key(KEY_ESCAPE, false)
	await _frames(5)


func _finish() -> void:
	route_details["welcome_lit"] = welcome_lit
	route_details["bells_lit"] = bells_lit
	route_details["pattern_solved"] = pattern_solved
	route_details["wish_complete"] = wish_complete
	route_details["chapter_reloaded"] = chapter_reloaded
	route_details["no_second_wish"] = no_second_wish
	route_details["book_opened"] = book_opened
	route_details["book_closed"] = book_closed
	super._finish()
