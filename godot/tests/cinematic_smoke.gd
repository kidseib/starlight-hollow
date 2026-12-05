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

	game._enter()
	await _frames(2)
	_check(cine.playing, "Cinematic starts on the first enter")
	_check(not game.explorer.active, "Player waits while the cinematic plays")

	cine.finish()
	await _frames(2)
	_check(not cine.playing and cine.finished_once, "Cinematic skip reaches its finished state")
	_check(game.explorer.active, "Player is active after a skip")

	cine.finished_once = false
	cine.playing = false
	game.entered = false
	game.explorer.set_active(false)
	_check(cine.play(), "Cinematic can start again for the completion check")
	_check(game.hud.force_captions, "Cinematic captions stay visible while the explorer is inactive")
	cine.elapsed = cine.cold_open_start + 0.1
	cine._process(0.1)
	_check(cine.cold_open != null and cine.cold_open.fired, "The cinematic starts the cold-open beat")
	cine.cold_open.complete()
	cine._process(0.1)
	await _frames(2)
	_check(cine.finished_once and not cine.playing, "Cinematic completes on its own timer")
	_check(cine.cold_open.line_ids.size() == 2, "The cinematic delivers both cold-open lines")
	_check(not game.hud.force_captions, "Cinematic caption override ends with the beat")
	_check(game.explorer.active, "Player is active after automatic completion")

	cine.lines = []
	cine.finished_once = false
	cine.playing = false
	game.entered = false
	game.explorer.set_active(false)
	game._enter()
	await _frames(2)
	_check(not cine.playing and game.explorer.active, "Missing cinematic lines fall through to play")

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	_stop_game()
	quit(1 if errors else 0)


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
