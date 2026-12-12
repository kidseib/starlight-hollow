extends "res://tools/qa/qa_base.gd"

## 193: does the baked market bell actually reach the game? A WAV that fails to
## import loads as null and the bell would be missing with no error anywhere, so
## this probe asserts the clip is in the sound set, is the measured clip, and that
## the existing effects player starts it.


func _scenario() -> void:
	await _wait_control()
	await _seconds(1.0)
	var sound = game.sound
	_check(sound != null and sound.clips.has("bell_market"), "The market bell is in the effect set")
	var stream: AudioStream = sound.clips.get("bell_market")
	_check(stream is AudioStreamWAV, "The bell is a WAV stream, not a synthesised tone")
	if stream is AudioStreamWAV:
		_check(absf((stream as AudioStreamWAV).get_length() - 1.3) < 0.05,
			"The bell is the 1.30 s clip (%.2f s)" % (stream as AudioStreamWAV).get_length())
		_check((stream as AudioStreamWAV).mix_rate == 48000, "The bell keeps its 48 kHz rate")
	sound.effect("bell_market")
	await _frames(2)
	_check(sound.effects.playing, "The effects player starts the bell")
	_check(is_equal_approx(sound.effects.volume_db, 0.0) or sound.ducked,
		"The bell plays at unity unless a line is speaking (%.1f dB)" % sound.effects.volume_db)
