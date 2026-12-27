extends SceneTree

## Piece 634: measure the real sound buffers of the loop-juice changes, before
## and after, with the 628 methods (peak, RMS, K50, attack to 90%, centroid,
## band shares, first 50 ms above 4 kHz, step under peak).
##   godot --headless --audio-driver Dummy --path godot \
##     --script res://tools/qa/qa_634_audio.gd -- <out-dir> <tag>
## Dumps 22.05 kHz (or the clip's own rate) 16-bit WAVs as j634-<tag>-<name>.wav.

const RATE := 22050
var out_dir := "res://build/qa/634/audio/"
var tag := "run"


func _db(v: float) -> float:
	return 20.0 * log(maxf(v, 1e-9)) / log(10.0)


func _pcm(stream: AudioStreamWAV) -> PackedFloat32Array:
	var data: PackedByteArray = stream.data
	var count := data.size() / 2
	var out := PackedFloat32Array()
	out.resize(count)
	for i in count:
		out[i] = float(data.decode_s16(i * 2)) / 32768.0
	return out


func _k_weight(x: PackedFloat32Array, rate: int) -> PackedFloat32Array:
	var f0 := 1681.974450955533
	var g := 3.999843853973347
	var q := 0.7071752369554196
	var k := tan(PI * f0 / float(rate))
	var vh := pow(10.0, g / 20.0)
	var vb := pow(vh, 0.4996667741545416)
	var a0 := 1.0 + k / q + k * k
	var b0 := (vh + vb * k / q + k * k) / a0
	var b1 := 2.0 * (k * k - vh) / a0
	var b2 := (vh - vb * k / q + k * k) / a0
	var a1 := 2.0 * (k * k - 1.0) / a0
	var a2 := (1.0 - k / q + k * k) / a0
	var f1 := 38.13547087602444
	var q1 := 0.5003270373238773
	var k1 := tan(PI * f1 / float(rate))
	var d0 := 1.0 + k1 / q1 + k1 * k1
	var c0 := 1.0 / d0
	var c1 := -2.0 / d0
	var c2 := 1.0 / d0
	var d1 := 2.0 * (k1 * k1 - 1.0) / d0
	var d2 := (1.0 - k1 / q1 + k1 * k1) / d0
	var out := PackedFloat32Array()
	out.resize(x.size())
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	var u1 := 0.0
	var u2 := 0.0
	var v1 := 0.0
	var v2 := 0.0
	for i in x.size():
		var s := x[i]
		var o := b0 * s + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = s
		y2 = y1
		y1 = o
		var p := c0 * o + c1 * u1 + c2 * u2 - d1 * v1 - d2 * v2
		u2 = u1
		u1 = o
		v2 = v1
		v1 = p
		out[i] = p
	return out


func _k_max(x: PackedFloat32Array, seconds: float, rate: int) -> float:
	var y := _k_weight(x, rate)
	var win := maxi(1, roundi(seconds * float(rate)))
	var run := 0.0
	var best := 0.0
	for i in y.size():
		run += y[i] * y[i]
		if i >= win:
			run -= y[i - win] * y[i - win]
		if i + 1 >= win:
			best = maxf(best, sqrt(maxf(run, 0.0) / float(win)))
	return best


func _shape(x: PackedFloat32Array, rate: int) -> Dictionary:
	var n := x.size()
	var peak := 0.0
	var peak_at := 0
	var sum := 0.0
	var max_step := 0.0
	var clipped := 0
	for i in n:
		var a := absf(x[i])
		if a > peak:
			peak = a
			peak_at = i
		if a >= 32767.0 / 32768.0:
			clipped += 1
		sum += x[i] * x[i]
		if i > 0:
			max_step = maxf(max_step, absf(x[i] - x[i - 1]))
	var attack_at := 0
	for i in n:
		if absf(x[i]) >= peak * 0.9:
			attack_at = i
			break
	var head_n := mini(n, maxi(1, roundi(0.010 * float(rate))))
	var head_sum := 0.0
	for i in head_n:
		head_sum += x[i] * x[i]
	var start10_db := _db(sqrt(head_sum / float(head_n)) / maxf(peak, 1e-9))
	# Spectral shares by a Hann-window DFT on the first 2048 samples (same
	# intent as the 492 guard: under 500 Hz, over 2 kHz, over 4 kHz first 50 ms).
	var m := mini(n, maxi(64, roundi(0.05 * float(rate))))
	var low := 0.0
	var high2k := 0.0
	var high4k := 0.0
	var total := 0.0
	# Window into a copy: `x` must stay untouched for the K50 measure below.
	var winx := PackedFloat32Array()
	winx.resize(m)
	for i in m:
		winx[i] = x[i] * (0.5 - 0.5 * cos(TAU * float(i) / float(maxi(m - 1, 1))))
	# Direct DFT on a 1024-sample slice around the peak (cheap and clear).
	var slice_n := mini(1024, m)
	var b0 := maxi(0, mini(peak_at - slice_n / 2, m - slice_n))
	var bins := 256
	for b in range(1, bins + 1):
		var f := float(b) * float(rate) * 0.5 / float(bins)
		# 50 bins log spaced 20 Hz .. rate/2
		var freq := 20.0 * pow(float(rate) * 0.5 / 20.0, float(b) / float(bins))
		var re := 0.0
		var im := 0.0
		for i in slice_n:
			var ang := TAU * freq * float(i) / float(rate)
			var s := winx[b0 + i]
			re += s * cos(ang)
			im -= s * sin(ang)
		var p := re * re + im * im
		total += p
		if freq < 500.0:
			low += p
		if freq >= 2000.0:
			high2k += p
		if freq > 4000.0:
			high4k += p
	# Restore x (it was overwritten with the windowed copy) is not needed.
	return {
		"secs": float(n) / float(rate), "peak_db": _db(peak), "rms_db": _db(sqrt(sum / maxf(float(n), 1.0))),
		"k50_db": _db(_k_max(x, 0.05, rate)), "attack_ms": 1000.0 * float(attack_at) / float(rate),
		"peak_ms": 1000.0 * float(peak_at) / float(rate), "start10_db": start10_db,
		"step_db": _db(max_step / maxf(peak, 1e-9)),
		"low": low / maxf(total, 1e-12), "high2k": high2k / maxf(total, 1e-12),
		"head4k": high4k / maxf(total, 1e-12), "clipped": clipped,
	}


func _report(name: String, stream: AudioStreamWAV) -> Dictionary:
	var x := _pcm(stream)
	var s := _shape(x, stream.mix_rate)
	print("J634_AUD tag=%s clip=%s secs=%.3f peak_db=%.2f rms_db=%.2f k50_db=%.2f attack_ms=%.1f peak_ms=%.1f start10_db=%.1f step_db=%.1f low=%.4f high2k=%.5f head4k=%.5f clipped=%d" % [
		tag, name, s.secs, s.peak_db, s.rms_db, s.k50_db, s.attack_ms, s.peak_ms, s.start10_db, s.step_db,
		s.low, s.high2k, s.head4k, int(s.clipped),
	])
	_write(out_dir + "j634-" + tag + "-" + name + ".wav", stream)
	return {"pcm": x, "rate": stream.mix_rate, "s": s}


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


func _mix(parts: Array, rate: int) -> PackedFloat32Array:
	var n := 0
	for p: PackedFloat32Array in parts:
		n = maxi(n, p.size())
	var out := PackedFloat32Array()
	out.resize(n)
	for p: PackedFloat32Array in parts:
		for i in p.size():
			out[i] += p[i]
	return out


func _mix_report(name: String, parts: Array, rate: int) -> void:
	var m := _mix(parts, rate)
	var peak := 0.0
	var sum := 0.0
	for s in m:
		peak = maxf(peak, absf(s))
		sum += s * s
	print("J634_MIX tag=%s mix=%s secs=%.3f peak_db=%.2f rms_db=%.2f k50_db=%.2f clipped=%d" % [
		tag, name, float(m.size()) / float(rate), _db(peak), _db(sqrt(sum / maxf(float(m.size()), 1.0))),
		_db(_k_max(m, 0.05, rate)), 1 if peak >= 1.0 else 0,
	])


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = str(args[0])
	if not out_dir.ends_with("/"):
		out_dir += "/"
	if args.size() > 1:
		tag = str(args[1])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	call_deferred("_run")


func _run() -> void:
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	var clips := {}
	for key in ["zap", "zap_hit", "coin", "win", "pickup", "milestone"]:
		if sound.clips.has(key):
			clips[key] = _report(key, sound.clips[key])
	# Lesson station tones (real generator, no tree needed).
	var st := LessonStation.new()
	for spec in [["st_pick640", 640.0, 0.16, 0.10], ["st_miss150", 150.0, 0.18, 0.45],
			["st_correct800", 800.0, 0.16, 0.05], ["st_correct1000", 1000.0, 0.16, 0.05],
			["st_correct1100", 1100.0, 0.16, 0.05], ["st_deposit810", 810.0, 0.18, 0.06],
			["st_deposit1080", 1080.0, 0.18, 0.06], ["st_deposit1440", 1440.0, 0.18, 0.06]]:
		_report(spec[0], st._tone(float(spec[1]), float(spec[2]), float(spec[3])))
	_report("st_solve", st._chime_stream())
	st.queue_free()
	# FunPass zap tick and chime (real generator).
	var fun := FunPass.new()
	if fun.has_method("_zap_tick_stream"):
		_report("fun_zap_tick", fun._zap_tick_stream())
	else:
		_report("fun_zap_tick", fun._tone(760.0, 0.10, -4.0))
	_report("fun_chime", fun._chime_stream(FunPass.CHIME_NOTES))
	_report("fun_chime_low", fun._chime_stream([392.0, 523.25]))
	fun.free()
	# Sums at 22050 Hz, as the effects player sums them.
	var r := 22050
	var hitmix := _mix([clips["zap"]["pcm"], clips["zap_hit"]["pcm"]], r)
	_mix_report("played_hit", [clips["zap"]["pcm"], clips["zap_hit"]["pcm"]], r)
	_mix_report("hit_plus_coin", [hitmix, clips["coin"]["pcm"]], r)
	if clips.has("pickup"):
		_mix_report("hit_plus_coin_plus_pickup", [hitmix, clips["coin"]["pcm"], clips["pickup"]["pcm"]], r)
	if clips.has("pickup") and clips.has("milestone"):
		_mix_report("hit_plus_coin_plus_pickup_plus_milestone", [hitmix, clips["coin"]["pcm"], clips["pickup"]["pcm"], clips["milestone"]["pcm"]], r)
	print("J634_AUDIO_DONE tag=%s" % tag)
	quit(0)
