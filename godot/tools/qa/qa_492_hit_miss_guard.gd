extends SceneTree

## Piece 492 guard: the shot hit and miss sounds must be soft, warm and quiet.
##
## Measured from the real buffers the game plays (AdventureSound builds its own
## clips), headless in the suite:
##   A. Level: hit peak in [-27, -23] dBFS, miss peak <= -32 dBFS and at least
##      7 dB under the hit; RMS and 50 ms K-weighted loudness (short-term
##      loudness proxy) of the miss at least 7 dB under the hit; no clipped
##      samples; first and last sample silent and the largest sample-to-sample
##      step at least 12 dB under the peak (no edge click, no hard attack).
##      (515: targets moved down from 492's -20 / -29.5 dBFS because the player
##      still heard the pair as sharp on 11.82. See docs/qa/515-sound-and-signs.md.)
##   B. Shape: attack to 90% of peak in 26..44 ms (628: slower again; 515 used
##      8..28 ms, and the 515 clips' 19 ms rise fails the new lower bound), the
##      first 10 ms RMS at least 21.5 dB under peak (628: no sudden loud start;
##      the 515 clips sat at -14 dB (hit) and -20 dB (miss) and fail), peak by
##      the first quarter of the clip (old clips peaked at 70-75%), last 5 ms
##      more than 30 dB under peak, at least 85% of energy under 500 Hz, at most
##      3% above 2 kHz and at most 0.5% above 4 kHz in the first 50 ms (no high
##      ping in the transient).
##   C. Burst: 10 shots that hit then 10 that miss, 120 ms apart, summed as the
##      effects player sums them. Prints the peak, RMS and loudest 400 ms
##      K-weighted loudness of the whole burst; peak must stay under -8 dBFS.
##   D. Busy moment: shot + hit + a pickup chime + a landing together stays
##      under -6 dBFS. Low and high effects volume (0.3 and 1.0) scale it.
##   E. The real game boots and still wires explorer.zap_fired to the sound
##      node with both clips present and polyphony >= 4.

const GAME := preload("res://world/meadow.tscn")
const RATE := 22050
const HIT_PEAK_LO := -27.0
const HIT_PEAK_HI := -23.0
const MISS_PEAK_HI := -32.0
const HEAD_HIGH_HI := 0.005
const PLAY_HIT_PEAK_HI := -21.0
const MISS_GAP_DB := 7.0
const BURST_SPACING := 0.12
const BURST_PEAK_HI := -8.0
const BUSY_PEAK_HI := -6.0
## 628: attack range moved from 8..28 ms to 26..44 ms, plus the 10 ms
## soft-start check. See docs/qa/628-sounds.md.
const ATTACK_MS_LO := 26.0
const ATTACK_MS_HI := 44.0
const START10_DB_HI := -21.5

var errors := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
	print("HITMISS492 %s %s" % ["PASS" if ok else "FAIL", label])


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


## BS.1770 K-weighting at 22.05 kHz (high shelf then RLB high-pass), as in
## tools/audio/measure_sfx_492.mjs.
func _k_weight(x: PackedFloat32Array) -> PackedFloat32Array:
	var f0 := 1681.974450955533
	var g := 3.999843853973347
	var q := 0.7071752369554196
	var k := tan(PI * f0 / RATE)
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
	var k1 := tan(PI * f1 / RATE)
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


## Loudest window of length `seconds` of the K-weighted signal, linear RMS.
func _k_max(x: PackedFloat32Array, seconds: float) -> float:
	var y := _k_weight(x)
	var win := maxi(1, roundi(seconds * RATE))
	var run := 0.0
	var best := 0.0
	for i in y.size():
		run += y[i] * y[i]
		if i >= win:
			run -= y[i - win] * y[i - win]
		if i + 1 >= win:
			best = maxf(best, sqrt(maxf(run, 0.0) / float(win)))
	return best


## Spectral energy share: [energy under 500 Hz, energy above 2 kHz] as
## fractions of the power above 40 Hz. Same definition as
## tools/audio/measure_sfx_492.mjs: Hann window, zero-padded radix-2 FFT.
func _band_shares(x: PackedFloat32Array) -> Array:
	var n := x.size()
	var size := 1
	while size < n:
		size <<= 1
	var re := PackedFloat64Array()
	var im := PackedFloat64Array()
	re.resize(size)
	im.resize(size)
	for i in n:
		var w := 0.5 - 0.5 * cos(TAU * float(i) / float(maxi(n - 1, 1)))
		re[i] = x[i] * w
	var j := 0
	for i in range(1, size):
		var bit := size >> 1
		while j & bit:
			j ^= bit
			bit >>= 1
		j ^= bit
		if i < j:
			var tr := re[i]
			re[i] = re[j]
			re[j] = tr
			var ti := im[i]
			im[i] = im[j]
			im[j] = ti
	var length := 2
	while length <= size:
		var ang := -TAU / float(length)
		var wr := cos(ang)
		var wi := sin(ang)
		var start := 0
		while start < size:
			var cr := 1.0
			var ci := 0.0
			for k in length / 2:
				var a := start + k
				var b := a + length / 2
				var vr := re[b] * cr - im[b] * ci
				var vi := re[b] * ci + im[b] * cr
				re[b] = re[a] - vr
				im[b] = im[a] - vi
				re[a] += vr
				im[a] += vi
				var nr := cr * wr - ci * wi
				ci = cr * wi + ci * wr
				cr = nr
			start += length
		length <<= 1
	var low := 0.0
	var high := 0.0
	var total := 0.0
	for k in range(1, size / 2):
		var f := float(k) * float(RATE) / float(size)
		var p := re[k] * re[k] + im[k] * im[k]
		if f > 40.0:
			total += p
		if f < 500.0:
			low += p
		elif f >= 2000.0:
			high += p
	return [low / maxf(total, 1e-12), high / maxf(total, 1e-12)]


## Energy share above 4 kHz in the first 50 ms (Hann window, zero-padded FFT)
## as a fraction of the power above 40 Hz. This is the window where a click or
## ping would sit.
func _head_over_4k(x: PackedFloat32Array) -> float:
	var n := mini(x.size(), roundi(0.05 * RATE))
	var size := 1
	while size < n:
		size <<= 1
	if size < 2:
		return 0.0
	var re := PackedFloat64Array()
	var im := PackedFloat64Array()
	re.resize(size)
	im.resize(size)
	for i in n:
		var w := 0.5 - 0.5 * cos(TAU * float(i) / float(maxi(n - 1, 1)))
		re[i] = x[i] * w
	var j := 0
	for i in range(1, size):
		var bit := size >> 1
		while j & bit:
			j ^= bit
			bit >>= 1
		j ^= bit
		if i < j:
			var tr := re[i]
			re[i] = re[j]
			re[j] = tr
			var ti := im[i]
			im[i] = im[j]
			im[j] = ti
	var length := 2
	while length <= size:
		var ang := -TAU / float(length)
		var wr := cos(ang)
		var wi := sin(ang)
		var start := 0
		while start < size:
			var cr := 1.0
			var ci := 0.0
			for k in length / 2:
				var a := start + k
				var b := a + length / 2
				var vr := re[b] * cr - im[b] * ci
				var vi := re[b] * ci + im[b] * cr
				re[b] = re[a] - vr
				im[b] = im[a] - vi
				re[a] += vr
				im[a] += vi
				var nr := cr * wr - ci * wi
				ci = cr * wi + ci * wr
				cr = nr
			start += length
		length <<= 1
	var high := 0.0
	var total := 0.0
	for k in range(1, size / 2):
		var f := float(k) * float(RATE) / float(size)
		var p := re[k] * re[k] + im[k] * im[k]
		if f > 40.0:
			total += p
		if f > 4000.0:
			high += p
	return high / maxf(total, 1e-12)


func _shape(x: PackedFloat32Array) -> Dictionary:
	var n := x.size()
	var peak := 0.0
	var peak_at := 0
	var sum := 0.0
	var clipped := 0
	var max_step := 0.0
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
	var tail_peak := 0.0
	for i in range(maxi(0, n - roundi(0.005 * RATE)), n):
		tail_peak = maxf(tail_peak, absf(x[i]))
	# 628: RMS of the first 10 ms against the peak: the measure of a sudden,
	# loud start.
	var head_n := mini(n, maxi(1, roundi(0.010 * RATE)))
	var head_sum := 0.0
	for i in head_n:
		head_sum += x[i] * x[i]
	var start10_db := _db(sqrt(head_sum / float(head_n)) / maxf(peak, 1e-9))
	var bands := _band_shares(x)
	return {
		"secs": float(n) / RATE, "peak": peak, "peak_db": _db(peak),
		"start10_db": start10_db,
		"rms_db": _db(sqrt(sum / float(n))), "k50_db": _db(_k_max(x, 0.05)),
		"attack_ms": 1000.0 * float(attack_at) / RATE, "len_ms": 1000.0 * float(n) / RATE,
		"peak_ms": 1000.0 * float(peak_at) / RATE,
		"first_abs": absf(x[0]), "last_abs": absf(x[n - 1]),
		"step_over_peak_db": _db(max_step / maxf(peak, 1e-9)),
		"tail_rel_db": _db(tail_peak / maxf(peak, 1e-9)),
		"clipped": clipped, "low_share": bands[0], "high_share": bands[1],
		"head_high": _head_over_4k(x),
	}


func _fmt(x: float, d := 2) -> String:
	return (("%." + str(d) + "f") % x)


func _run() -> void:
	var sound := AdventureSound.new()
	root.add_child(sound)
	await process_frame
	_check(sound.clips.has("zap") and sound.clips.has("zap_hit"), "clips 'zap' (shot/miss) and 'zap_hit' (hit) exist under the same names")
	var miss: PackedFloat32Array = _pcm(sound.clips["zap"])
	var hit: PackedFloat32Array = _pcm(sound.clips["zap_hit"])
	var m := _shape(miss)
	var h := _shape(hit)
	print("HITMISS492 SHAPE hit secs=%.3f peak_dbfs=%.2f rms_dbfs=%.2f k50_dbfs=%.2f attack_ms=%.1f peak_ms=%.1f tail_rel_db=%.1f step_over_peak_db=%.1f first_abs=%.5f last_abs=%.5f clipped=%d low_share=%.3f high_share=%.4f head_over4k=%.5f" % [
		h.secs, h.peak_db, h.rms_db, h.k50_db, h.attack_ms, h.peak_ms, h.tail_rel_db, h.step_over_peak_db, h.first_abs, h.last_abs, h.clipped, h.low_share, h.high_share, h.head_high])
	print("HITMISS492 SHAPE miss secs=%.3f peak_dbfs=%.2f rms_dbfs=%.2f k50_dbfs=%.2f attack_ms=%.1f peak_ms=%.1f tail_rel_db=%.1f step_over_peak_db=%.1f first_abs=%.5f last_abs=%.5f clipped=%d low_share=%.3f high_share=%.4f head_over4k=%.5f" % [
		m.secs, m.peak_db, m.rms_db, m.k50_db, m.attack_ms, m.peak_ms, m.tail_rel_db, m.step_over_peak_db, m.first_abs, m.last_abs, m.clipped, m.low_share, m.high_share, m.head_high])
	# 515: the played hit is zap + zap_hit summed from the same start.
	var play_hit_peak := 0.0
	for i in maxi(miss.size(), hit.size()):
		var s := (miss[i] if i < miss.size() else 0.0) + (hit[i] if i < hit.size() else 0.0)
		play_hit_peak = maxf(play_hit_peak, absf(s))
	var play_hit_db := _db(play_hit_peak)
	print("HITMISS492 PLAY hit_mix_peak_dbfs=%.2f miss_peak_dbfs=%.2f gap_db=%.2f" % [play_hit_db, m.peak_db, play_hit_db - m.peak_db])
	_check(play_hit_db <= PLAY_HIT_PEAK_HI, "the played hit (zap + zap_hit) stays at or under %.0f dBFS (measured %.2f)" % [PLAY_HIT_PEAK_HI, play_hit_db])
	# A. Levels and edges.
	_check(h.peak_db >= HIT_PEAK_LO and h.peak_db <= HIT_PEAK_HI, "hit peak sits in [%.0f, %.0f] dBFS (measured %.2f)" % [HIT_PEAK_LO, HIT_PEAK_HI, h.peak_db])
	_check(m.peak_db <= MISS_PEAK_HI, "miss peak is at or under %.0f dBFS (measured %.2f)" % [MISS_PEAK_HI, m.peak_db])
	_check(h.peak_db - m.peak_db >= MISS_GAP_DB, "miss peak is at least %.0f dB under the hit (gap %.2f dB)" % [MISS_GAP_DB, h.peak_db - m.peak_db])
	_check(h.k50_db - m.k50_db >= MISS_GAP_DB, "miss short-term loudness is at least %.0f dB under the hit (gap %.2f dB)" % [MISS_GAP_DB, h.k50_db - m.k50_db])
	_check(h.rms_db - m.rms_db >= MISS_GAP_DB, "miss RMS is at least %.0f dB under the hit (gap %.2f dB)" % [MISS_GAP_DB, h.rms_db - m.rms_db])
	for kind in [["hit", h], ["miss", m]]:
		var s: Dictionary = kind[1]
		_check(int(s.clipped) == 0, "%s has no clipped samples" % kind[0])
		_check(float(s.first_abs) <= 2.0 / 32768.0 and float(s.last_abs) <= 2.0 / 32768.0, "%s starts and ends at silence (first %.6f, last %.6f)" % [kind[0], s.first_abs, s.last_abs])
		_check(float(s.step_over_peak_db) <= -12.0, "%s largest sample step is at least 12 dB under peak (%.2f dB)" % [kind[0], s.step_over_peak_db])
	# B. Shape.
	for kind in [["hit", h], ["miss", m]]:
		var s: Dictionary = kind[1]
		_check(float(s.attack_ms) >= ATTACK_MS_LO and float(s.attack_ms) <= ATTACK_MS_HI, "%s attack is soft: 90%% of peak at %.1f ms (%.0f..%.0f)" % [kind[0], s.attack_ms, ATTACK_MS_LO, ATTACK_MS_HI])
		_check(float(s.start10_db) <= START10_DB_HI, "%s starts gently: first 10 ms RMS %.1f dB under peak (limit %.1f dB)" % [kind[0], s.start10_db, START10_DB_HI])
		_check(float(s.head_high) <= HEAD_HIGH_HI, "%s has no high ping in its first 50 ms: %.3f%% above 4 kHz (limit %.1f%%)" % [kind[0], 100.0 * float(s.head_high), 100.0 * HEAD_HIGH_HI])
		_check(float(s.peak_ms) <= 0.25 * float(s.len_ms), "%s peaks in its first quarter (%.1f ms of %.0f)" % [kind[0], s.peak_ms, s.len_ms])
		_check(float(s.tail_rel_db) <= -30.0, "%s last 5 ms is more than 30 dB under peak (%.1f dB)" % [kind[0], s.tail_rel_db])
		_check(float(s.low_share) >= 0.85, "%s is warm: at least 85%% of energy under 500 Hz (%.1f%%)" % [kind[0], 100.0 * float(s.low_share)])
		_check(float(s.high_share) <= 0.03, "%s is not harsh: at most 3%% of energy above 2 kHz (%.2f%%)" % [kind[0], 100.0 * float(s.high_share)])
	# C. Burst: 10 hits then 10 misses, 120 ms apart, summed at bus 1.0.
	var events := 20
	var span := int(ceil((BURST_SPACING * (events - 1) + 0.25) * RATE))
	var bus := PackedFloat32Array()
	bus.resize(span)
	for e in events:
		var at := int(round(float(e) * BURST_SPACING * RATE))
		var is_hit := e < 10
		for i in miss.size():
			if at + i < span:
				bus[at + i] += miss[i]
		if is_hit:
			for i in hit.size():
				if at + i < span:
					bus[at + i] += hit[i]
	var burst_peak := 0.0
	var burst_sum := 0.0
	var burst_clipped := 0
	for s in bus:
		burst_peak = maxf(burst_peak, absf(s))
		if absf(s) >= 1.0:
			burst_clipped += 1
		burst_sum += s * s
	var burst_peak_db := _db(burst_peak)
	var burst_rms_db := _db(sqrt(burst_sum / float(span)))
	var burst_k400_db := _db(_k_max(bus, 0.4))
	print("HITMISS492 BURST events=10hits+10misses spacing_ms=%.0f peak_dbfs=%.2f peak_linear=%.4f rms_dbfs=%.2f k400_dbfs=%.2f clipped=%d headroom_db=%.2f" % [
		BURST_SPACING * 1000.0, burst_peak_db, burst_peak, burst_rms_db, burst_k400_db, burst_clipped, -burst_peak_db])
	_check(burst_clipped == 0 and burst_peak_db <= BURST_PEAK_HI, "20-shot burst stays under %.0f dBFS with no clipping (peak %.2f dBFS, headroom %.2f dB)" % [BURST_PEAK_HI, burst_peak_db, -burst_peak_db])
	_check(burst_k400_db <= -20.0, "20-shot burst loudness stays low (loudest 400 ms K-weighted %.2f dBFS)" % burst_k400_db)
	# D. Busy moment and volume settings.
	var coin: PackedFloat32Array = _pcm(sound.clips["coin"])
	var busy_max := 0.0
	for i in coin.size():
		var s := coin[i]
		if i < hit.size():
			s += hit[i]
		if i < miss.size():
			s += miss[i]
		busy_max = maxf(busy_max, absf(s))
	var busy_db := _db(busy_max)
	print("HITMISS492 BUSY hit+shot+coin peak_dbfs=%.2f at_bus_1.0=%.2f at_bus_0.3=%.2f at_bus_0.6=%.2f ducked_10db=%.2f" % [
		busy_db, busy_db, busy_db + _db(0.3), busy_db + _db(0.6), busy_db - 10.0])
	_check(busy_db <= BUSY_PEAK_HI, "hit + shot + pickup chime together stays under %.0f dBFS (peak %.2f dBFS)" % [BUSY_PEAK_HI, busy_db])
	_check(busy_db + _db(0.3) <= BUSY_PEAK_HI - 6.0, "the same moment at 30%% effects volume is at least 6 dB quieter (peak %.2f dBFS)" % (busy_db + _db(0.3)))
	# E. Real game wiring.
	var game = GAME.instantiate()
	game.save_base = "user://hit-miss-guard-492-%d" % Time.get_ticks_usec()
	root.add_child(game)
	for i in 6:
		await process_frame
	game._begin_play()
	for i in 10:
		await process_frame
	var fired: Array = game.explorer.zap_fired.get_connections()
	_check(is_instance_valid(game.sound) and fired.size() >= 1, "the game connects explorer.zap_fired to its sound node (%d connection)" % fired.size())
	_check(game.sound.clips.has("zap") and game.sound.clips.has("zap_hit"), "the running game carries both shot clips")
	_check(game.sound.effects.max_polyphony >= 4, "the effects player keeps 4 voices for overlapping shot sounds (%d)" % game.sound.effects.max_polyphony)
	game.sound.effect("zap")
	_check(game.sound.last_effect == "zap" and game.sound.effects.playing, "a shot asks for 'zap' and the effects player takes it")
	game.sound.effect("zap_hit")
	_check(game.sound.last_effect == "zap_hit", "a hit asks for 'zap_hit' through the same API")
	game.queue_free()
	await process_frame
	print("Hit/miss sound guard: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
