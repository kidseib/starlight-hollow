extends SceneTree

## 11.18 conversion proof. The 31 physical station rows and the eleven stage
## rows with a body verb must really build it, not just carry a label. The test
## walks a converted letter sequence, carries a converted shape to its hollow,
## and checks that the four memory rows and five Falls bridge rows deliberately
## keep their answer rows. Three page rows and one rhythm row are staged
## performances, not answer rows, but they are not body verbs either.

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://lesson-conversion-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(6)
	game._enter()
	await _frames(5)
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _wake_meadow()

	var quiz_stations := 0
	var physical_stations := 0
	var quiz_puzzles := 0
	var physical_puzzles := 0
	var non_quiz_puzzles := 0
	var page_puzzles := 0
	var rhythm_puzzles := 0
	var quiz_station_ids := []
	var quiz_puzzle_ids := []
	for zone: Dictionary in game.catalog.zones.values():
		for spec: Dictionary in zone.stations:
			var station_quiz := str(spec.get("kind", "")) in ["pick", "sequence", "pattern", "memory", "pages", "rhythm"] and not spec.has("physical")
			if station_quiz:
				quiz_stations += 1
				quiz_station_ids.append(str(spec.get("id", "")))
			if spec.has("physical"):
				physical_stations += 1
		for spec: Dictionary in zone.puzzles:
			if str(spec.get("kind", "")) in ["pick", "sequence"]:
				quiz_puzzles += 1
				quiz_puzzle_ids.append(str(spec.get("id", "")))
			else:
				non_quiz_puzzles += 1
			if spec.has("physical"):
				physical_puzzles += 1
			if str(spec.get("kind", "")) == "pages":
				page_puzzles += 1
			if str(spec.get("kind", "")) == "rhythm":
				rhythm_puzzles += 1
	_check(physical_stations == 31, "31 of 33 station lessons are physical (%d)" % physical_stations)
	_check(quiz_stations == 2, "Only two station rows remain quiz-shaped (%d)" % quiz_stations)
	_check(physical_puzzles == 11, "Eleven staged mechanisms attach a body verb (%d)" % physical_puzzles)
	_check(non_quiz_puzzles == 15, "Fifteen staged mechanisms are not answer rows (%d)" % non_quiz_puzzles)
	_check(page_puzzles == 3 and rhythm_puzzles == 1, "The other four staged rows are three page and one rhythm performance (%d / %d)" % [page_puzzles, rhythm_puzzles])
	_check(quiz_puzzles == 5, "Only five staged rows remain quiz-shaped (%d)" % quiz_puzzles)

	# Two survivors remain demonstrated memory rows.
	for id in ["peaks-memory4", "cove-memory"]:
		var spec := _spec(id)
		_check(not spec.is_empty() and str(spec.get("kind", "")) == "memory" and not spec.has("physical"),
			"%s deliberately keeps its demonstrated memory row" % id)
	for id in ["peaks-memory3", "words-animals"]:
		var echoed := _spec(id)
		_check(not echoed.is_empty() and str(echoed.get("physical", "")) == "echo",
			"%s now teaches memory by walking an echo" % id)
		var prompt_clip := str(echoed.get("prompt", ["", ""])[0])
		_check(prompt_clip.begins_with("physical-") and FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % prompt_clip),
			"%s speaks the walking prompt, not the old copy-and-zap clip" % id)
	# The five staged survivors are the Falls rising-bridge mechanisms. Their
	# answer rows are what make the authored bridge pieces rise one at a time.
	for id in ["falls-steps", "falls-twenty", "falls-spouts", "falls-fives", "falls-bridge"]:
		var spec := _spec(id)
		_check(not spec.is_empty() and str(spec.get("kind", "")) in ["pick", "sequence"] and not spec.has("physical"),
			"%s deliberately keeps its staged bridge row" % id)

	# A converted pattern keeps the visible pattern card; without it the body
	# verb would turn "what comes next?" into a blind guess.
	game._travel("peaks")
	await _frames(12)
	var pattern: LessonStation = _lesson("peaks-ab")
	_check(pattern != null and pattern.physical == "carry" and pattern.item_nodes.size() == 3,
		"The pattern lesson is a carry lesson")
	if pattern != null:
		_check(pattern.targets.is_empty(), "The pattern lesson has no answer row")
		_check(pattern.find_child("PatternCard", true, false) != null, "The pattern lesson still shows its pattern card")
		_check(pattern.definition.pattern.size() == 5, "The pattern itself is unchanged")

	# The Peaks three-light memory is a body verb: watch the stones, then walk them.
	var echo: LessonStation = _lesson("peaks-memory3")
	_check(echo != null and echo.physical == "echo" and echo.targets.is_empty(),
		"The Peaks memory row is an echo lesson with no answer targets")
	if echo != null:
		explorer.position = echo.global_position + Vector3(0, 0.3, 4.4)
		explorer.velocity = Vector3.ZERO
		await _frames(10)
		echo._start_echo_demo()
		for i in 180:
			echo._tick_echo(0.02)
			await process_frame
		for key in ["star", "flower", "moon"]:
			var echo_index := _choice_index(echo, key)
			explorer.position = echo.step_pads[echo_index].global_position + Vector3.UP * 0.12
			explorer.velocity = Vector3.ZERO
			await _frames(12)
		_check(echo.solved and game.progress.solved.has("peaks-memory3"),
			"Walking the demonstrated Peaks order solves the memory lesson")

	# Carry the circle to the hollow with the ordinary body. No select() call.
	var shape: LessonStation = _lesson("peaks-shape")
	_check(shape != null and shape.physical == "carry" and shape.targets.is_empty(),
		"The shape pick is a carry lesson with no answer row")
	if shape != null:
		var index := _choice_index(shape, "circle")
		_check(index >= 0, "The circle stone exists")
		explorer.position = shape.item_nodes[index].global_position + Vector3.UP * 0.2
		await _frames(9)
		_check(shape.carrying == index, "Walking onto the circle picks it up")
		explorer.position = shape.fixture.global_position + Vector3(0, 0.2, 1.05)
		await _frames(12)
		_check(shape.solved and game.progress.solved.has("peaks-shape"),
			"Carrying the circle solves the shape pick")

	# Storysong Glade's letter sequence is a real step circuit.
	game._travel("words")
	await _frames(12)
	var word: LessonStation = _lesson("words-cat")
	_check(word != null and word.physical == "step" and word.targets.is_empty(),
		"The word-building sequence is a step lesson with no answer row")
	if word != null:
		for i in 3:
			var letter: String = ["C", "A", "T"][i]
			var index := _choice_index(word, letter)
			explorer.position = word.step_pads[index].global_position + Vector3.UP * 0.12
			await _frames(10)
			_check(word.progress == i + 1, "Walking %s advances the word to %d/3" % [letter, i + 1])
		_check(word.solved and game.progress.solved.has("words-cat"), "Walking C, A, T solves the word")

	# The Grove sound sequence and two-word stage preserve their answer data and
	# build a body verb; the stage itself opens from the same completed signal.
	game._travel("grove")
	await _frames(12)
	var sounds: LessonStation = _puzzle_lesson("grove-sounds")
	_check(sounds != null and sounds.physical == "step" and sounds.targets.is_empty(),
		"The Grove sound sequence is a step lesson with no answer row")
	if sounds != null:
		_check(sounds.definition.answers == ["s", "u", "n"], "The Grove sound answer did not change")
		_check(game.island.stage_parts.has("grove-sounds"), "The converted Grove sound row is still a staged mechanism")
	var bramble: LessonStation = _puzzle_lesson("grove-bramble")
	_check(bramble != null and bramble.physical == "carry" and bramble.targets.is_empty(),
		"The Grove word pick is a carry lesson with no answer row")
	if bramble != null:
		_check(bramble.definition.answers == ["moss"], "The Grove word answer did not change")

	await _stop()
	print("Lesson conversion smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _spec(id: String) -> Dictionary:
	for zone: Dictionary in game.catalog.zones.values():
		for spec: Dictionary in zone.stations + zone.puzzles:
			if str(spec.get("id", "")) == id:
				return spec
	return {}


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id:
			return item
	return null


func _puzzle_lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id and game.island.stage_parts.has(id):
			return item
	return null


func _choice_index(lesson: LessonStation, key: String) -> int:
	for i in lesson.choices.size():
		if str(lesson.choices[i].get("key", "")) == key:
			return i
	return -1


func _wake_meadow() -> void:
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(6)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
		return
	errors += 1
	printerr("FAIL: " + message)


func _stop() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
