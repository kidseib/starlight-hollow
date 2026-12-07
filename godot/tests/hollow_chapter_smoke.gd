extends SceneTree

## 11.17 Hollow chapter proof. Lantern Hollow now has four physical stations,
## three physical staged puzzles, four finds and a spoken moon-landmark wonder.
## This test builds the real island, steps/carries each new lesson, positions the
## explorer on both finds, and checks the disc save keeps the same solved ids.
## It is a construction/mechanics proof, not a walking route: the explorer is
## placed on the authored pads and stones so an unreachable pad cannot hide.

const GAME := preload("res://world/meadow.tscn")
const NEW_STATIONS := ["hollow-lantern-pattern", "hollow-wish-count", "hollow-moon-word", "hollow-lantern-count"]
const NEW_PUZZLES := ["hollow-bell-sequence", "hollow-moth-word"]
const NEW_SECRETS := ["hollow-starwell", "hollow-paper-boat"]

var game
var explorer: Explorer
var errors := 0
var base := "user://hollow-chapter-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(6)
	game._enter()
	await _frames(5)
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _frames(5)
	game.island.unlock_hollow()
	game._travel("hollow")
	await _frames(18)
	explorer = game.explorer
	_check(game.island.id == "hollow", "The Hollow chapter builds its island")
	if game.island.id != "hollow":
		_finish()
		return
	var zone: Dictionary = game.catalog.zones.hollow
	_check(zone.stations.size() == 4, "Hollow has four station lessons (%d)" % zone.stations.size())
	_check(zone.puzzles.size() == 3, "Hollow has three staged puzzles (%d)" % zone.puzzles.size())
	_check(zone.secrets.size() == 4, "Hollow has four finds (%d)" % zone.secrets.size())
	_check(zone.get("landmark", {}).get("wonder", []).size() == 2,
		"Hollow's moon landmark has its spoken wonder")
	var all_ids: Array = []
	for spec: Dictionary in zone.stations + zone.puzzles:
		all_ids.append(str(spec.id))
	for id: String in NEW_STATIONS + NEW_PUZZLES:
		_check(all_ids.has(id), "The Hollow chapter builds %s" % id)
		var lesson: LessonStation = _lesson(id)
		_check(lesson != null and lesson.physical in ["step", "carry"] and lesson.targets.is_empty(),
			"%s uses a body verb, not an answer row" % id)
		if lesson != null:
			_check(FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % str(lesson.definition.prompt[0])),
				"%s prompt has a baked clip" % id)
			_check(FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % str(lesson.definition.hint[0])),
				"%s hint has a baked clip" % id)

	await _solve_pattern(_lesson("hollow-lantern-pattern"), ["moon", "star", "moth"])
	await _solve_carry(_lesson("hollow-wish-count"), "4")
	await _solve_step(_lesson("hollow-moon-word"), "moon")
	await _solve_carry(_lesson("hollow-lantern-count"), "3")
	await _solve_pattern(_lesson("hollow-bell-sequence"), ["low", "middle", "high"])
	await _solve_carry(_lesson("hollow-moth-word"), "moth")

	for id: String in NEW_STATIONS + NEW_PUZZLES:
		_check(game.progress.solved.has(id), "The Hollow chapter writes %s to the save" % id)

	for id: String in NEW_SECRETS:
		var treasure: Node3D = game.island.secrets.get(id)
		_check(treasure != null, "The Hollow chapter builds %s" % id)
		if treasure == null:
			continue
		explorer.global_position = treasure.global_position + Vector3(0, 0.05, 0.9)
		await _frames(10)
		_check(game.progress.discoveries.has(id), "The player finds %s at its authored spot" % id)

	for id: String in NEW_STATIONS + NEW_PUZZLES:
		var lesson: LessonStation = _lesson(id)
		if lesson == null:
			continue
		_check(lesson.solved, "%s stays solved in the live island" % id)
	game.progress.write()
	await _frames(4)
	var loaded := AdventureSave.new(game.catalog, game.save_base)
	var saved := true
	for id: String in NEW_STATIONS + NEW_PUZZLES:
		saved = saved and loaded.solved.has(id)
	for id: String in NEW_SECRETS:
		saved = saved and loaded.discoveries.has(id)
	_check(saved, "The Hollow lessons and finds survive a disk reload")
	_check(loaded.discoveries.size() >= 2, "The Hollow finds are counted in the save (%d)" % loaded.discoveries.size())

	_finish()


func _solve_pattern(lesson: LessonStation, order: Array) -> void:
	if lesson == null:
		_check(false, "Missing Hollow pattern lesson")
		return
	for i in order.size():
		var index := _choice_index(lesson, str(order[i]))
		if index < 0:
			_check(false, "Missing %s pad" % str(order[i]))
			return
		explorer.global_position = lesson.step_pads[index].global_position + Vector3.UP * 0.15
		await _frames(10)
		_check(lesson.progress == i + 1, "%s steps %s (%d/%d)" % [lesson.definition.id, str(order[i]), i + 1, order.size()])
	_check(lesson.solved and game.progress.solved.has(lesson.definition.id),
		"%s completes through its step pads" % lesson.definition.id)


func _solve_step(lesson: LessonStation, key: String) -> void:
	if lesson == null:
		_check(false, "Missing Hollow step lesson")
		return
	var index := _choice_index(lesson, key)
	if index < 0:
		_check(false, "Missing %s step pad" % key)
		return
	explorer.global_position = lesson.step_pads[index].global_position + Vector3.UP * 0.15
	await _frames(12)
	_check(lesson.solved and game.progress.solved.has(lesson.definition.id),
		"%s completes through its step pad" % lesson.definition.id)


func _solve_carry(lesson: LessonStation, key: String) -> void:
	if lesson == null:
		_check(false, "Missing Hollow carry lesson")
		return
	var index := _choice_index(lesson, key)
	if index < 0:
		_check(false, "Missing %s carry stone" % key)
		return
	explorer.global_position = lesson.item_nodes[index].global_position + Vector3.UP * 0.2
	await _frames(10)
	_check(lesson.carrying == index, "%s picks up %s" % [lesson.definition.id, key])
	explorer.global_position = lesson.fixture.global_position + Vector3(0, 0.2, 1.05)
	await _frames(12)
	_check(lesson.solved and game.progress.solved.has(lesson.definition.id),
		"%s completes by carrying %s" % [lesson.definition.id, key])


func _choice_index(lesson: LessonStation, key: String) -> int:
	for i in lesson.choices.size():
		if str(lesson.choices[i].get("key", "")) == key:
			return i
	return -1


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id:
			return item
	return null


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
		return
	errors += 1
	printerr("FAIL: " + message)


func _finish() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	print("Hollow chapter smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)
