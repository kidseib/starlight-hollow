extends SceneTree

## The voice mix contract, in levels measured from the shipped files: the voice
## is the loudest thing at -16 LUFS, music idles at -30 dB (about -30 LUFS) and
## ducks 6 dB under narration, ambience idles at -38 and ducks 8.5, and one-shot
## effects/steps/chimes sit below the line instead of at unity.
## This exercises the shipped AdventureSound node, not a copy of its constants.

var errors := 0


func _initialize() -> void:
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	# The beds fade at 5 and 2.5 dB a second, so settle them before reading.
	sound.tick(8.0, false, false)
	_check(is_equal_approx(sound.music.volume_db, 1.8), "music idles so its theme lands at -30 LUFS (%.2f dB)" % sound.music.volume_db)
	_check(is_equal_approx(sound.ambient.volume_db, -3.4), "ambience idles 8 dB under the music (%.2f dB)" % sound.ambient.volume_db)
	sound.tick(8.0, true, false)
	_check(is_equal_approx(sound.music.volume_db, -4.2), "music ducks 6 dB to -36 LUFS under speech (%.2f dB)" % sound.music.volume_db)
	_check(is_equal_approx(sound.ambient.volume_db, -11.9), "ambience ducks to -42.5 LUFS under speech (%.2f dB)" % sound.ambient.volume_db)
	_check(sound.effects.volume_db <= -9.9, "effects fall below narration (%.2f dB)" % sound.effects.volume_db)
	_check(sound.steps.volume_db <= -7.9, "footsteps fall below narration (%.2f dB)" % sound.steps.volume_db)
	sound.effect("zap")
	_check(is_equal_approx(sound.effects.volume_db, -10.0), "a new effect starts already ducked (%.2f dB)" % sound.effects.volume_db)
	sound.effect("step-grass")
	_check(is_equal_approx(sound.steps.volume_db, -8.0), "a new footstep starts already ducked (%.2f dB)" % sound.steps.volume_db)
	sound.effect("trail-sun")
	_check(is_equal_approx(sound.trail_chimes.volume_db, -8.0), "a trail chime starts already ducked (%.2f dB)" % sound.trail_chimes.volume_db)
	sound.tick(8.0, false, false)
	_check(is_equal_approx(sound.music.volume_db, 1.8), "music returns to its idle bed (%.2f dB)" % sound.music.volume_db)
	_check(is_equal_approx(sound.ambient.volume_db, -3.4), "ambience returns to its idle bed (%.2f dB)" % sound.ambient.volume_db)
	_check(is_equal_approx(sound.effects.volume_db, 0.0), "effects return to unity outside speech (%.2f dB)" % sound.effects.volume_db)
	print("%d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: ", message)
	else:
		errors += 1
		print("FAIL: ", message)
