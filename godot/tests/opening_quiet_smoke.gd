# Regression: hidden hub stations must stay silent until the opening is done.
extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var failures := 0
var heard: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = "user://opening-quiet-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(8)

	var color_station: LessonStation = null
	for lesson: LessonStation in game.island.lessons:
		lesson.narrated.connect(func(line: Array) -> void: heard.append(line))
		if lesson.definition.id == "meadow-color":
			color_station = lesson
	_check(color_station != null, "Meadow has a colour station")
	if color_station == null:
		quit(1)
		return
	_check(not color_station.is_visible_in_tree(), "The colour station starts hidden")

	game.explorer.global_position = color_station.global_position + Vector3(0, 0, 2.0)
	await _frames(40)
	_check(not color_station.prompted, "Hidden station does not start its quiz during the opening")
	_check(heard.is_empty(), "No station narration plays during the opening")

	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(40)
	_check(color_station.is_visible_in_tree(), "The colour station appears once the opening is done")
	_check(color_station.prompted, "The visible station still prompts after the opening")

	print("Opening quiet smoke: %d failure(s)" % failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
