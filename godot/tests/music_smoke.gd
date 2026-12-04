extends SceneTree

const SOUND := preload("res://world/adventure/adventure_sound.gd")

var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _run() -> void:
	var sound = SOUND.new()
	root.add_child(sound)
	await _frames(3)
	_check(is_instance_valid(sound.music), "The music player exists")
	_check(sound.music.playing, "Music starts with the first zone")
	var first: AudioStreamWAV = sound.music.stream
	_check(first != null and first.get_length() > 12.0, "The meadow theme is a long generated loop")
	_check(first.loop_mode == AudioStreamWAV.LOOP_FORWARD, "The theme loops without a seam")
	sound.set_zone("falls")
	await _frames(2)
	var second: AudioStreamWAV = sound.music.stream
	_check(second != null and second != first, "Each island gets its own melody")
	_check(sound.music.volume_db <= -8.0, "Music sits under narration and effects")
	_check(sound.clips.has("zap") and sound.effects != null, "Sound effects are ready")
	sound.effect("zap")
	await _frames(2)
	sound.tick(0.1, true, false)
	_check(sound.music.volume_db < -12.0, "Narration ducks the music")
	sound.tick(3.0, false, false)
	_check(sound.music.volume_db >= -16.0, "Music returns after narration")
	sound.set_zone("peaks")
	sound.effect("trail-motif")
	sound.effect("step")
	_check(sound.trail_chimes.playing and sound.trail_chimes.stream == sound.clips["trail-motif"], "Footsteps do not interrupt the Peaks motif")
	sound.set_zone("meadow")
	_check(not sound.trail_chimes.playing, "Leaving Peaks stops its chimes")
	sound.queue_free()
	await process_frame
	print("Music smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
