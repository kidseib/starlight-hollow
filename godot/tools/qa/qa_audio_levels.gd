extends SceneTree

## Every music theme, every ambient loop and every effect the game synthesises is
## measured here: peak, average and duration, printed and written to
## build/qa/audio/ as a 16-bit WAV so the same numbers can be re-checked outside.
##
##   godot --headless --path godot --script res://tools/qa/qa_audio_levels.gd

const THEMES := ["meadow", "grove", "falls", "peaks", "words", "cove", "wishing-lights", "hollow"]
## The WAVs default to the engine build folder; pass another directory after `--`
## so a measurement run does not write inside a stamped build tree.
var out_dir := "res://build/qa/audio/"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out_dir = str(args[0])
	if not out_dir.ends_with("/"):
		out_dir += "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	var worst_peak := -999.0
	var worst_key := ""
	for key: String in sound.clips.keys():
		var row := _measure(sound.clips[key])
		print("SFX %s peak_db=%.1f rms_db=%.1f seconds=%.3f" % [key, row[0], row[1], row[2]])
		_write(out_dir + "sfx-" + key + ".wav", sound.clips[key])
		if row[0] > worst_peak:
			worst_peak = row[0]
			worst_key = key
	for id: String in THEMES:
		var stream: AudioStreamWAV = sound._theme_stream(id)
		var row := _measure(stream)
		print("MUSIC %s peak_db=%.1f rms_db=%.1f seconds=%.3f" % [id, row[0], row[1], row[2]])
		_write(out_dir + "music-" + id + ".wav", stream)
	for id: String in ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]:
		var stream: AudioStreamWAV = sound._ambient_stream(id)
		var row := _measure(stream)
		print("AMBIENCE %s peak_db=%.1f rms_db=%.1f seconds=%.3f" % [id, row[0], row[1], row[2]])
		_write(out_dir + "amb-" + id + ".wav", stream)
	print("AUDIO_WORST_SFX %s peak_db=%.1f" % [worst_key, worst_peak])
	print("AUDIO_DUMP done")
	quit(0)


## Peak dBFS, RMS dBFS and seconds from a 16-bit mono AudioStreamWAV.
func _measure(stream: AudioStreamWAV) -> Array:
	var data: PackedByteArray = stream.data
	var count := data.size() / 2
	var peak := 0
	var sum := 0.0
	for i in count:
		var v := float(data.decode_s16(i * 2)) / 32768.0
		peak = maxi(peak, absi(data.decode_s16(i * 2)))
		sum += v * v
	var peak_db := 20.0 * log(maxf(float(peak) / 32768.0, 1e-6)) / log(10.0)
	var rms_db := 20.0 * log(maxf(sqrt(sum / maxf(float(count), 1.0)), 1e-6)) / log(10.0)
	return [peak_db, rms_db, float(count) / float(stream.mix_rate)]


func _write(path: String, stream: AudioStreamWAV) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	var bytes: PackedByteArray = stream.data
	var rate := stream.mix_rate
	file.store_buffer("RIFF".to_ascii_buffer())
	file.store_32(36 + bytes.size())
	file.store_buffer("WAVEfmt ".to_ascii_buffer())
	file.store_32(16)
	file.store_16(1)
	file.store_16(1)
	file.store_32(rate)
	file.store_32(rate * 2)
	file.store_16(2)
	file.store_16(16)
	file.store_buffer("data".to_ascii_buffer())
	file.store_32(bytes.size())
	file.store_buffer(bytes)
	file.close()
