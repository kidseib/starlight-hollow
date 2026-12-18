extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var base := "user://cinematic-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(5)
	var cine: IntroCinematic = game.cinematic
	_check(is_instance_valid(cine), "Opening cinematic exists with a display")
	_check(cine.timeline != null and cine.timeline.cinematic_lines.size() == 2, "The opening has one timeline owner for its two cinematic lines")
	if cine.timeline != null and cine.timeline.cinematic_lines.size() == 2:
		_check(float(cine.timeline.cinematic_lines[0]["at"]) == 0.4 and float(cine.timeline.cinematic_lines[1]["at"]) == 2.0, "Cinematic line times come from content, not a second hardcoded table")
		_check(str(cine.timeline.cinematic_lines[0]["line"][0]) == "story-open-one" and str(cine.timeline.cinematic_lines[1]["line"][0]) == "story-open-two", "Cinematic lines are the two opening story lines")
	_check(not cine.cold_open.has_content(), "The cold-open beat is a timing marker with no lines of its own")
	_check(is_equal_approx(cine.finish_at, cine.cold_open.end_at() + 0.4), "The finish is derived from the cold-open end")
	_check(is_equal_approx(cine.cold_open_start, cine.cold_open.start_at), "The cold-open start has one owner")

	game._enter()
	await _frames(2)
	_check(cine.playing, "Cinematic starts on the first enter")
	_check(not game.explorer.active, "Player waits while the cinematic plays")

	cine.finish()
	await _frames(2)
	_check(not cine.playing and cine.finished_once, "Cinematic skip reaches its finished state")
	await _wait_active()
	_check(game.explorer.active, "Player is active after a skip")

	cine.finished_once = false
	cine.playing = false
	game.entered = false
	game.explorer.set_active(false)
	_check(cine.play(), "Cinematic can start again for the completion check")
	_check(game.hud.captions_held(), "Cinematic captions stay visible while the explorer is inactive")
	# Let each authored opening line come due before the cold-open beat starts.
	cine.elapsed = 0.3
	cine._process(0.1)
	cine.elapsed = 1.9
	cine._process(0.1)
	_check(cine.lines_spoken == ["story-open-one", "story-open-two"], "The cinematic delivers both opening lines")
	cine.elapsed = cine.cold_open_start + 0.1
	cine._process(0.1)
	_check(cine.cold_open != null and cine.cold_open.fired, "The cinematic starts the cold-open beat")
	cine.cold_open.complete()
	cine._process(0.1)
	await _frames(2)
	_check(cine.finished_once and not cine.playing, "Cinematic completes on its own timer")
	_check(not game.hud.captions_held(), "Cinematic caption override ends with the beat")
	await _wait_active()
	_check(game.explorer.active, "Player is active after automatic completion")

	cine.lines = []
	cine.finished_once = false
	cine.playing = false
	game.entered = false
	game.explorer.set_active(false)
	game._enter()
	await _frames(2)
	await _wait_active()
	_check(not cine.playing and game.explorer.active, "Missing cinematic lines fall through to play")

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	_stop_game()
	quit(1 if errors else 0)


## Handing control to the player warms hidden views behind the veil when the
## game is not headless. Under the xvfb software renderer that took about 6 s
## in run 50380122708, so two fixed physics frames are not a fair wait. Wait
## for the game's own active state, bounded by a wall-clock cap so a broken
## handover still fails the check instead of hanging.
func _wait_active(max_ms: int = 30000) -> void:
	var deadline := Time.get_ticks_msec() + max_ms
	while not game.explorer.active and Time.get_ticks_msec() < deadline:
		await physics_frame


func _stop_game() -> void:
	game.explorer.set_active(false)
	game.voice.stop()
	game.sound.stop()
	await process_frame
	OS.delay_msec(140)
	await process_frame
	game.queue_free()
	await process_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		print("FAIL: ", message)
