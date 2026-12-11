extends "res://tools/qa/qa_base.gd"

## What a voice line meets when it plays, read from the running game.
##
## The engine's audio capture returns silence on this machine, so the balance is
## measured from the real players instead: start a real story line, fire the
## loudest effect of the whole set (a landing) while it speaks, and read every
## gain the game has actually set on that frame. Each shipped stream's own peak
## and average come from the same buffer the player is using.
##
## The voice file's own peak is measured from the Ogg by
## godot/tools/audio/measure_voice.mjs; this probe prints the runtime gains that
## turn one into the other. tools/audio/mix_margin.mjs combines the two.

const LINE := ["landmark-cove", "This lighthouse has kept every boat safe. Its light still remembers the way home."]
const LOUDEST := "land"


func _scenario() -> void:
	await _wait_control()
	game._record(LINE)
	await _frames(4)
	_check(game.voice.playing, "A real voice line takes the channel")
	# The beds duck at 5 and 2.5 dB a second, so the slowest duck (ambience, 8.5 dB)
	# needs 3.4 s to land. Wait for it before the numbers are read.
	await _seconds(4.0)
	_check(game.voice.playing, "The line is still speaking when the effect fires")
	game.sound.effect(LOUDEST)
	await _frames(3)
	_check(game.sound.effects.playing, "A landing sounds while the line speaks")
	_check(game.sound.ducked, "The beds and effects are ducked under the line")
	var voice_db: float = game.voice.volume_db
	var effect := _wav(game.sound.clips[LOUDEST])
	var music := _wav(game.sound.music.stream)
	var ambience := _wav(game.sound.ambient.stream)
	print("MIXRUNTIME voice_db=%.2f effect_db=%.2f step_db=%.2f chime_db=%.2f bus_db=%.2f" % [
		voice_db, game.sound.effects.volume_db, game.sound.steps.volume_db, game.sound.trail_chimes.volume_db,
		linear_to_db(maxf(game.sound.bus_volume, 0.0001))])
	print("MIXRUNTIME music=%s music_db=%.2f ambience=%s ambience_db=%.2f" % [
		game.sound.zone, game.sound.music.volume_db, game.sound.zone, game.sound.ambient.volume_db])
	print("MIXRUNTIME effect_id=%s effect_peak_db=%.2f effect_rms_db=%.2f" % [LOUDEST, effect[0], effect[1]])
	print("MIXRUNTIME music_peak_db=%.2f music_rms_db=%.2f" % [music[0], music[1]])
	print("MIXRUNTIME ambience_peak_db=%.2f ambience_rms_db=%.2f" % [ambience[0], ambience[1]])
	print("MIXRUNTIME ogg_playing=%d" % _ogg_playing())


## Peak dBFS and RMS dBFS of the buffer a player is actually sounding.
func _wav(stream: AudioStream) -> Array:
	if not stream is AudioStreamWAV:
		return [0.0, 0.0]
	var data: PackedByteArray = (stream as AudioStreamWAV).data
	var count := data.size() / 2
	var peak := 0
	var sum := 0.0
	for i in count:
		var v := float(data.decode_s16(i * 2)) / 32768.0
		peak = maxi(peak, absi(data.decode_s16(i * 2)))
		sum += v * v
	return [20.0 * log(maxf(float(peak) / 32768.0, 1e-6)) / log(10.0),
		20.0 * log(maxf(sqrt(sum / maxf(float(count), 1.0)), 1e-6)) / log(10.0)]


func _ogg_playing() -> int:
	var count := 0
	for node in game.find_children("*", "AudioStreamPlayer", true, false):
		var player := node as AudioStreamPlayer
		if player != null and player.playing and player.stream is AudioStreamOggVorbis:
			count += 1
	return count
