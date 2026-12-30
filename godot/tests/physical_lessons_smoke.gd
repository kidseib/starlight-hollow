extends SceneTree

## 10.9 regression: the converted lessons must be solvable with the body.
## The test walks the explorer onto loose stones, carries them to the hollow and
## steps the spelling stones in order. It never calls select() and never zaps a
## choice, so an answer row cannot make it pass.

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://physical-lessons-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(5)
	game._enter()
	await _frames(4)
	await _wake_meadow()

	var color: LessonStation = _lesson("meadow-color")
	_check(color != null and color.physical == "carry", "The colour lesson is a carry lesson")
	if color != null:
		# Start in front of the hollow, not on the centre stone (which now sits
		# beyond it). This is the child's arrival line.
		explorer.position = color.to_global(Vector3(0, 0.3, 3.4))
		await _frames(6)
		_check(color.prompted, "Walking up starts the colour lesson")
		_check(color.item_nodes.size() == 3 and color.fixture != null, "Three loose stones and a hollow exist in the world")
		# A stone inside the hollow's reach would be picked up and delivered on
		# the approach, turning the carry into a touch. Keep every stone at least
		# pickup (1.12) + deposit (1.54) = 2.66 m away from the hollow (683).
		for i in color.item_homes.size():
			var home: Vector3 = color.item_homes[i]
			var gap := Vector2(home.x - color.fixture.position.x, home.z - color.fixture.position.z).length()
			_check(gap > LessonStation.PICKUP_REACH + LessonStation.DEPOSIT_REACH, "Loose stone %d sits outside the hollow's reach (%.2f m)" % [i, gap])
		explorer.position = color.to_global(Vector3(0, 0.3, 3.6))
		await _frames(8)
		_check(color.carrying < 0 and not color.solved, "Walking to the hollow does not pick up or deliver a stone")
		var right := _choice_index(color, str(color.answers[0]))
		var wrong := 0
		for i in color.choices.size():
			if i != right:
				wrong = i
				break
		explorer.position = color.item_nodes[wrong].global_position + Vector3.UP * 0.2
		await _frames(8)
		_check(color.carrying == wrong, "Walking onto a loose stone picks it up")
		explorer.position = color.fixture.global_position + Vector3(0, 0.2, 1.05)
		await _frames(10)
		_check(color.carrying == -1 and not color.solved, "The wrong stone is put down without solving the lesson")
		_check(color.progress == 0 and color.misses == 1, "A wrong delivery is a loss-free miss")
		_check(color.item_nodes[wrong].visible, "The refused stone returns to its plinth")
		explorer.position = color.item_nodes[right].global_position + Vector3.UP * 0.2
		await _frames(8)
		_check(color.carrying == right, "The blue stone can be picked up")
		explorer.position = color.fixture.global_position + Vector3(0, 0.2, 1.05)
		await _frames(12)
		_check(color.solved and game.progress.solved.has("meadow-color"), "Carrying the blue star completes the colour lesson")
		var saved := AdventureSave.new(game.catalog, base)
		_check(saved.solved.has("meadow-color"), "The physical solve survives a reload")

	# Grove: the word lesson is a stepping lesson. A wrong stone resets without
	# loss, then S, U and N spell the word with the body.
	game._travel("grove")
	await _frames(12)
	var sun: LessonStation = _lesson("grove-sun")
	_check(sun != null and sun.physical == "step", "The spelling lesson is a stepping lesson")
	if sun != null:
		explorer.position = sun.to_global(Vector3(0, 0.3, 6.0))
		await _frames(6)
		var letters := ["S", "U", "N"]
		var n := _choice_index(sun, "N")
		explorer.position = sun.step_pads[n].global_position + Vector3.UP * 0.12
		await _frames(10)
		_check(sun.progress == 0 and sun.misses == 1, "Stepping N first is refused and resets the word")
		for letter: String in letters:
			var index := _choice_index(sun, letter)
			explorer.velocity = Vector3.ZERO
			explorer.position = sun.step_pads[index].global_position + Vector3.UP * 0.12
			await _frames(9)
			_check(sun.progress == letters.find(letter) + 1, "Stepping %s advances the word" % letter)
			if letter == "S":
				# Checking your work: step off, then back onto the S that is already
				# part of the word. It must not reset to zero.
				explorer.position = sun.to_global(Vector3(0, 0.3, 5.5))
				await _frames(5)
				explorer.position = sun.step_pads[index].global_position + Vector3.UP * 0.12
				await _frames(9)
				_check(sun.progress == 1 and sun.misses == 1, "Stepping back on S keeps the word and is not a miss")
				# The fan puts the wrong N stone between S and U. Walk onto it and
				# keep walking; a child crossing it must not lose the word.
				var wrong: Vector3 = sun.step_pads[n].global_position
				var away := Vector3(wrong.x, 0, wrong.z).normalized()
				explorer.global_position = wrong + away * 1.4 + Vector3.UP * 0.12
				explorer.look_at(Vector3(wrong.x, explorer.global_position.y, wrong.z), Vector3.UP)
				sun.step_latch = -1
				Input.action_press("forward")
				for walked in 22:
					await physics_frame
					if explorer.global_position.distance_to(wrong) < 0.55:
						break
				_check(sun.progress == 1 and sun.misses == 1, "Walking across a wrong stone keeps the word")
				Input.action_release("forward")
				explorer.velocity = Vector3.ZERO
				explorer.global_position = sun.to_global(Vector3(0, 0.3, 5.5))
				explorer.velocity = Vector3.ZERO
				await _frames(4)
		_check(sun.solved and game.progress.solved.has("grove-sun"), "S, U and N complete the word on foot")

	# The shape tutorial uses the same body verb and still reports through the
	# old ShapeStation API, so the opening cannot fall back to a card row.
	game._travel("meadow")
	await _frames(12)
	var shape: ShapeStation = game.station
	if shape != null and not shape.solved:
		var index := shape.lesson.choices.find(shape.lesson.answer)
		explorer.position = shape.pad_nodes[index].global_position + Vector3.DOWN * 0.62
		await _frames(12)
		_check(shape.solved, "Standing on the triangle stone solves the shape tutorial")
		_check(game.progress.solved.has("meadow-shape"), "The shape tutorial is saved")

	await _stop()
	print("Physical lessons smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if item.definition.id == id:
			return item
	return null


func _choice_index(lesson: LessonStation, key: String) -> int:
	for i in lesson.choices.size():
		if str(lesson.choices[i].key) == key:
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


func _stop() -> void:
	game.explorer.set_active(false)
	game.voice.stop()
	game.sound.stop()
	await process_frame
	OS.delay_msec(140)
	await process_frame
	game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		errors += 1
		push_error(description)
