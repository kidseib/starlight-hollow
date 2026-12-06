extends SceneTree

const MEADOW := preload("res://world/meadow.tscn")

var errors := 0
var game: Node3D
var completions := 0
var base := "user://lesson-retry-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = MEADOW.instantiate()
	game.save_base = base
	root.add_child(game)
	game._enter()
	await _frames(4)
	# Wake the opening-first hub so the shape station is actually active.
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(8)
	var station: ShapeStation = game.station
	var lesson := station.lesson
	var wrong := 0
	for i in lesson.choices.size():
		if lesson.choices[i] != lesson.answer:
			wrong = i
			break
	var right := lesson.choices.find(lesson.answer)
	station.select(wrong)
	await _frames(2)
	_check(station.narrowed.is_empty(), "A first miss does not narrow the board")
	station.select(wrong)
	await _frames(2)
	_check(station.narrowed.size() == 1 and not station.narrowed.has(right), "A second miss dims one wrong choice")
	_check(station.pad_nodes[station.narrowed[0]].collision_layer == 0, "A dimmed choice cannot be zapped")
	_check(station.pad_nodes[right].collision_layer == 2, "The right choice stays zappable")
	station.select(right)
	await _frames(2)
	_check(station.solved and station.narrowed.is_empty(), "Solving restores every choice")
	for target in station.pad_nodes:
		_check(target.collision_layer == 2, "Every choice is solid after the round")

	# The solved sign is a replay button. Practice re-arms the stones, speaks a
	# fresh round, and must not emit a second completion (no duplicate page,
	# star or berry).
	station.completed.connect(_count_completion)
	var rearmed := station.start_practice()
	await _frames(2)
	_check(rearmed and station.practice and not station.solved, "The solved sign starts a practice round")
	_check(station.practice_ring.visible == false, "Practice hides the gold replay ring")
	_check(station.narrowed.is_empty(), "Practice clears every old hint")
	_check(station.beacon.visible and station.practice_ring != null, "Practice shows the beacon again")
	for target in station.pad_nodes:
		_check(target.collision_layer == 2, "Every stone is zappable again in practice")
	station.select(right)
	await _frames(2)
	_check(station.solved, "Practice reaches its own solved state")
	_check(completions == 0, "Practice pays no second completion")
	_check(station.practice_ring.visible, "The replay ring returns after practice")

	game.voice.stop()
	game.sound.stop()
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	game.queue_free()
	await process_frame
	print("Lesson retry smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _count_completion() -> void:
	completions += 1


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
