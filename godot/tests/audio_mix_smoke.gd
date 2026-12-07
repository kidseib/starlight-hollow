extends SceneTree

## The voice mix contract: music ducks 9 dB under narration, ambience ducks 5 dB,
## and one-shot effects/steps/chimes sit below the line instead of at unity.
## This exercises the shipped AdventureSound node, not a copy of its constants.

var errors := 0


func _initialize() -> void:
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	# Let the first theme play a frame with the dummy audio driver.
	sound.tick(0.016, false, false)
	_check(is_equal_approx(sound.music.volume_db, -18.0) or sound.music.volume_db < -15.0, "music starts below the voice bed")
	sound.tick(2.0, true, false)
	_check(is_equal_approx(sound.music.volume_db, -24.0), "music ducks 9 dB under speech (%.2f dB)" % sound.music.volume_db)
	_check(is_equal_approx(sound.ambient.volume_db, -34.0), "ambience ducks 5 dB under speech (%.2f dB)" % sound.ambient.volume_db)
	_check(sound.effects.volume_db <= -9.9, "effects fall below narration (%.2f dB)" % sound.effects.volume_db)
	_check(sound.steps.volume_db <= -7.9, "footsteps fall below narration (%.2f dB)" % sound.steps.volume_db)
	sound.effect("zap")
	_check(is_equal_approx(sound.effects.volume_db, -10.0), "a new effect starts already ducked (%.2f dB)" % sound.effects.volume_db)
	sound.effect("step-grass")
	_check(is_equal_approx(sound.steps.volume_db, -8.0), "a new footstep starts already ducked (%.2f dB)" % sound.steps.volume_db)
	sound.effect("trail-sun")
	_check(is_equal_approx(sound.trail_chimes.volume_db, -8.0), "a trail chime starts already ducked (%.2f dB)" % sound.trail_chimes.volume_db)
	sound.tick(2.0, false, false)
	_check(is_equal_approx(sound.music.volume_db, -15.0), "music returns to its idle bed (%.2f dB)" % sound.music.volume_db)
	_check(is_equal_approx(sound.ambient.volume_db, -29.0), "ambience returns to its idle bed (%.2f dB)" % sound.ambient.volume_db)
	_check(is_equal_approx(sound.effects.volume_db, 0.0), "effects return to unity outside speech (%.2f dB)" % sound.effects.volume_db)
	print("%d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
	else:
		errors += 1
		print("FAIL: ", message)
