class_name AdventureSound
extends Node

const RATE := 16000
var music: AudioStreamPlayer
var effects: AudioStreamPlayer
var clips := {}
var step_time := 0.0
var bus_volume := 1.0
var zone := "meadow"


func _ready() -> void:
	music = AudioStreamPlayer.new()
	effects = AudioStreamPlayer.new()
	add_child(music)
	add_child(effects)
	effects.max_polyphony = 3
	clips = {
		"zap": _tone([540.0, 890.0], 0.16, 0.15),
		"coin": _tone([784.0, 1174.7], 0.28, 0.15),
		"win": _tone([523.25, 659.25, 783.99, 1046.5], 0.72, 0.20),
		"step": _tone([82.0], 0.12, 0.11, 0.52),
	}
	music.stream = _tone([261.63, 392.0, 523.25, 329.63, 293.66, 440.0, 392.0, 329.63,
		261.63, 329.63, 392.0, 659.25, 293.66, 440.0, 349.23, 261.63], 16.0, 0.28, 0.0, true)
	music.volume_db = -26.0
	music.play()


func set_zone(id: String) -> void:
	zone = id
	var scales := {"meadow": 1.0, "grove": 0.94, "falls": 1.06, "peaks": 1.12, "words": 0.98, "cove": 0.89, "hollow": 0.78}
	music.pitch_scale = scales.get(id, 1.0)


func tick(delta: float, speech: bool, walking: bool) -> void:
	var target := (-32.0 if speech else -20.0) + linear_to_db(maxf(bus_volume, 0.0001))
	music.volume_db = move_toward(music.volume_db, target, delta * 30.0)
	step_time = maxf(0, step_time - delta)
	if walking and step_time < 0.01:
		effect("step")
		step_time = 0.38


func effect(key: String) -> void:
	effects.stream = clips[key]
	effects.volume_db = linear_to_db(maxf(bus_volume, 0.0001))
	effects.play()


func _tone(notes: Array, length: float, gain: float, texture := 0.0, repeat_music := false) -> AudioStreamWAV:
	var count := roundi(length * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = count
	var beat := length / notes.size()
	for i in count:
		var time := float(i) / RATE
		var pitch: float = notes[mini(notes.size() - 1, int(time / beat))]
		var t := fmod(time, beat)
		var env := sin(PI * t / beat) * exp(-t * (2.4 if repeat_music else 9.0))
		var wave := sin(TAU * pitch * t) * 0.76 + sin(TAU * pitch * t * 2.0) * 0.24
		var sample := lerpf(wave, random.randf_range(-1, 1), texture) * env * gain
		bytes.encode_s16(i * 2, roundi(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if repeat_music:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream


func stop() -> void:
	music.stop()
	effects.stop()
