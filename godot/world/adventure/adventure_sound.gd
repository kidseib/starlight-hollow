class_name AdventureSound
extends Node

const RATE := 22050
const THEME_LENGTH := 19.2
## Measured at unity, the loudest effect peaked at -14.0 dBFS (a landing) and the
## rest sat between -18 and -30, which is close enough to a voice line to cover
## it. One trim brings the whole effect set 4 dB down so the loudest peak is
## -18 dBFS and a line stays about 16 dB above any effect.
const SFX_TRIM := 0.631
## A theme measures -31.8 LUFS and an ambient loop -34.6 at unity, so these
## buses land them at -30 and -38 LUFS. Under a line they duck 6 and 8.5 dB.
const IDLE_MUSIC_DB := 1.8
const IDLE_AMBIENCE_DB := -3.4
const DUCKED_MUSIC_DB := -4.2
const DUCKED_AMBIENCE_DB := -11.9
## The Eater is never seen: it is a low hum under the wind, one layer deep,
## and it stops when the zone's lantern is lit. `EATER_*` are its two states,
## measured at the bus, not guessed.
const EATER_DARK_DB := -26.0
const EATER_LIT_DB := -80.0
var music: AudioStreamPlayer
var eater: AudioStreamPlayer
var eater_dark := true
## 643: the story's ending switches the Eater's hum off for good. Until then the
## hum always runs, at its dark level or its lit floor; after `stop_eater()`
## neither `set_eater` nor `tick` may start it again.
var eater_stopped := false
var wind_bed: AudioStreamPlayer
## The glide's own air. Its own player, so the opening's bed and the sail cannot
## start or stop each other.
var glide_bed: AudioStreamPlayer
var ambient: AudioStreamPlayer
var effects: AudioStreamPlayer
var steps: AudioStreamPlayer
var trail_chimes: AudioStreamPlayer
var clips := {}
var themes := {}
## Zone ambience is a 7 s procedural loop too. It was rebuilt on every zone
## change, which put 87 ms of synthesis on the lantern's reveal frame.
var ambients := {}
var step_time := 0.0
var step_alt := false
var step_zone := "grass"
var bus_volume := 1.0
var zone := ""
var ducked := false
## 331: the last effect asked for and how many have been asked for, so a probe
## can name the cue that played without listening (the suite uses Dummy audio).
var last_effect := ""
var effect_plays := 0
## 605: true once `stop()` ran on the way out. `tick()` re-starts any bed that is
## not playing, so without this latch the wait before quitting let the next
## frame start the three beds again and the exit leak came back.
var closing := false


func _ready() -> void:
	# 634: the zone's FunPass finds this node to play the pickup and milestone
	# clips on the same effects player as every other world sound.
	add_to_group("adventure_sound")
	music = AudioStreamPlayer.new()
	eater = AudioStreamPlayer.new()
	eater.stream = _eater_stream()
	eater.volume_db = EATER_DARK_DB
	eater.autoplay = false
	add_child(eater)
	ambient = AudioStreamPlayer.new()
	effects = AudioStreamPlayer.new()
	steps = AudioStreamPlayer.new()
	trail_chimes = AudioStreamPlayer.new()
	add_child(music)
	add_child(ambient)
	add_child(effects)
	add_child(steps)
	add_child(trail_chimes)
	effects.max_polyphony = 4
	steps.max_polyphony = 3
	clips = {
		# 492: the shot (miss = this alone) and its hit. Shaped clips now: soft
		# attack, warm low body, low-passed air and a smooth tail, matched to the
		# mix by peak in dBFS. The old two-note `_tone` pips peaked at 105 ms and
		# cut off 35 ms later with 10-14% of their energy above 2 kHz; see
		# docs/qa/492-hit-miss-sound.md.
		"zap": _shot_clip(false),
		"zap_hit": _shot_clip(true),
		# 634: a warm low arrival for a pickup, and a soft two-note answer for
		# every fifth pickup of a visit. Same generator shape as the 628 shot
		# pair (slow raised-cosine onset, low body, low-passed air, smooth
		# tail), measured in docs/qa/634-loop-juice.md.
		"pickup": _soft_clip(0.34, 0.040, 0.090, 261.63, 196.0, 0.10, -26.6, 0.070),
		"milestone": _milestone_clip(),
		"coin": _tone([784.0, 1174.7, 1568.0], 0.34, 0.15),
		"place": _tone([392.0, 523.25, 659.25], 0.46, 0.16),
		"rescue": _tone([523.25, 659.25, 880.0], 0.52, 0.15),
		"restore": _tone([392.0, 523.25, 659.25, 783.99, 1046.5, 1318.5, 1567.98], 1.9, 0.16),
		"win": _tone([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.86, 0.20),
		"trail-sun": _tone([523.25], 0.38, 0.20),
		"trail-star": _tone([783.99], 0.38, 0.20),
		"trail-leaf": _tone([659.25], 0.38, 0.20),
		"trail-motif": _tone([523.25, 783.99, 659.25], 1.14, 0.20),
		# 238: a find's own chime. Two notes, lower than the pickup's own answer and
		# softer than the trail motif, because a find is quiet and nothing else in
		# the game answers with this shape. It carries the whole reward: a find has
		# no line (see `found_secret.gd`).
		"find": _tone([783.99, 1046.5], 0.55, 0.16),
		# 331: the zone lantern catches and its way opens. A warm rising chord
		# that ends high and clear; it answers both the relight flash and the
		# portal ring pulse with one sound, so the moment is never muddy.
		"relight": _tone([392.0, 523.25, 659.25, 783.99, 1046.5, 1567.98], 1.35, 0.22, 0.04),
		"route-note-1": _tone([659.25], 0.18, 0.18),
		"route-note-2": _tone([783.99], 0.18, 0.18),
		"route-note-3": _tone([987.77], 0.18, 0.18),
		"route-wake": _tone([523.25, 659.25, 783.99, 1046.5], 1.1, 0.20),
		# A warm call from the far side of the gate, lower than the run's notes, so
		# the light that lands there sounds like a place and not another disc.
		"route-inside": _tone([349.23, 440.0, 523.25], 1.6, 0.15, 0.10),
		"sluice": _tone([293.66, 392.0, 523.25, 587.33], 0.76, 0.19, 0.13),
		"step": _tone([82.0], 0.12, 0.10, 0.55),
		"step-grass": _tone([92.0, 74.0], 0.13, 0.12, 0.60),
		"step-stone": _tone([148.0, 108.0], 0.11, 0.10, 0.46),
		"step-sand": _tone([66.0], 0.17, 0.09, 0.82),
		"step-wood": _tone([186.0, 128.0], 0.12, 0.12, 0.55),
		"step-cave": _tone([58.0, 42.0], 0.18, 0.10, 0.72),
		"jump": _tone([300.0, 420.0, 610.0], 0.21, 0.16, 0.08),
		"land": _tone([130.0, 84.0], 0.16, 0.30, 0.62),
		# A leaf pad: a springy rise and fall, quiet enough to sit under the
		# landing that already plays on the same frame (gain 0.18 against 0.30).
		"boing": _tone([720.0, 540.0, 860.0, 600.0], 0.40, 0.18, 0.04),
		# The wind column answers a glide with one soft gust, not a loop.
		"wind": _noise(0.85, 0.12),
		# 287: the leaf gun's puff. A real gust (soft noise, longer than the wind
		# column's answer) and a lift that rises two notes, so the child hears the
		# push and then hears the lift, one beat after it.
		"gust": _noise(0.62, 0.20),
		"lift": _tone([523.25, 783.99, 1046.5], 0.40, 0.17, 0.06),
		"tool": _tone([660.0, 940.0], 0.10, 0.18, 0.10),
		"rustle": _noise(0.32, 0.13),
		"sneeze": _noise(0.16, 0.22),
	}
	# 193: the market bell is a baked, measured clip, not a synthesised tone —
	# 48 kHz mono, 1.30 s, -16.00 LUFS integrated and -1.96 dBFS peak by BS.1770,
	# built by `godot/tools/audio/make_bell.py`. Loaded once here so the square's
	# first play does not decode on the frame the child hears it.
	var bell := load("res://assets/audio/bell_market.wav") as AudioStream
	if bell != null:
		clips["bell_market"] = bell
	_set_theme("meadow")
	eater.play()


## 7 s of a very low two-tone bed with a slow beat between the two. It is not a
## melody and it is never explained; it sits under the wind at -26 dB.
func _eater_stream() -> AudioStreamWAV:
	var count := roundi(7.0 * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		var time := float(i) / RATE
		# The beat is 0.11 Hz, so the loop holds one slow swell and no click.
		var swell := 0.65 + 0.35 * sin(TAU * time / 7.0)
		var sample := sin(TAU * 47.0 * time) * 0.55 + sin(TAU * 63.0 * time) * 0.30
		sample += sin(TAU * 94.0 * time) * 0.10 * swell
		var fade := minf(1.0, minf(time / 0.6, (7.0 - time) / 0.6))
		bytes.encode_s16(i * 2, roundi(clampf(sample * swell * fade, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = count
	return stream


## The zone owns its lantern, not the mixer. The mixer only follows the flag.
func set_eater(dark: bool) -> void:
	eater_dark = dark
	if closing or eater_stopped:
		return
	if not eater.playing:
		eater.play()


## 643: the story's ending. The hum stops and stays stopped: the player is
## stopped at its lit floor (-80 dB) and the tick no longer restarts it.
func stop_eater() -> void:
	eater_dark = false
	eater_stopped = true
	if is_instance_valid(eater):
		eater.stop()
		eater.volume_db = EATER_LIT_DB


## The opening's wind is the same noise the world uses, held under a loop so
## the black screen has a world behind it before anything is visible.
func wind_on(on: bool) -> void:
	if on:
		if wind_bed == null:
			wind_bed = AudioStreamPlayer.new()
			var stream := _noise(1.2, 0.14)
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = roundi(1.2 * RATE)
			wind_bed.stream = stream
			wind_bed.volume_db = -9.0
			add_child(wind_bed)
		wind_bed.play()
	elif is_instance_valid(wind_bed):
		wind_bed.stop()


## The glide: the same soft noise the world uses, held at -14 dB so it sits under
## the voice, looped so a long drift has no seam. Silent the frame the sail shuts.
func glide_wind(on: bool) -> void:
	if on:
		if glide_bed == null:
			glide_bed = AudioStreamPlayer.new()
			var noise := _noise(1.4, 0.10)
			noise.loop_mode = AudioStreamWAV.LOOP_FORWARD
			noise.loop_end = roundi(1.4 * RATE)
			glide_bed.stream = noise
			glide_bed.volume_db = -14.0
			add_child(glide_bed)
		if not glide_bed.playing:
			glide_bed.play()
	elif is_instance_valid(glide_bed) and glide_bed.playing:
		glide_bed.stop()


func _theme_stream(id: String) -> AudioStreamWAV:
	if themes.has(id):
		return themes[id]
	var root := 261.63
	var scale := [0, 2, 4, 7, 9, 12, 14, 16]
	var tempo := 78.0
	var motif := [0, 2, 4, 7, 4, 2, 0, -3, 0, 2, 4, 9, 7, 4, 2, 0]
	var chord_roots := [0, 5, 3, 4, 0, 5, 6, 4]
	match id:
		"grove":
			root = 220.0
			scale = [0, 2, 3, 7, 9, 12, 14, 15]
			tempo = 66.0
			motif = [0, 2, 3, 7, 9, 7, 3, 2, 0, 3, 7, 9, 12, 9, 7, 3]
			chord_roots = [0, 3, 5, 3, 0, 5, 6, 3]
		"falls":
			root = 293.66
			scale = [0, 2, 5, 7, 9, 12, 14, 17]
			tempo = 88.0
			motif = [0, 2, 5, 7, 9, 12, 9, 7, 5, 7, 9, 12, 14, 12, 9, 5]
			chord_roots = [0, 5, 3, 4, 0, 5, 6, 4]
		"peaks":
			root = 329.63
			scale = [0, 2, 4, 7, 9, 12, 16, 19]
			tempo = 72.0
			motif = [0, 4, 7, 12, 9, 7, 4, 2, 0, 4, 9, 12, 16, 12, 9, 4]
			chord_roots = [0, 5, 3, 4, 0, 5, 6, 4]
		"words":
			root = 349.23
			scale = [0, 2, 4, 5, 7, 9, 12, 14]
			tempo = 84.0
			motif = [0, 2, 4, 5, 7, 5, 4, 2, 0, 4, 7, 9, 12, 9, 7, 4]
			chord_roots = [0, 5, 3, 4, 0, 5, 6, 4]
		"cove":
			root = 196.0
			scale = [0, 3, 5, 7, 10, 12, 15, 17]
			tempo = 60.0
			motif = [0, 3, 5, 10, 7, 5, 3, 0, 0, 5, 7, 12, 10, 7, 5, 3]
			chord_roots = [0, 5, 3, 4, 0, 5, 6, 4]
		"wishing-lights":
			# Meadow's first phrase answers the three bell notes from Peaks.
			root = 261.63
			tempo = 68.0
			motif = [0, 2, 4, 7, 4, 2, 0, -3, 12, 19, 16, 12, 7, 4, 2, 0]
			chord_roots = [0, 5, 3, 4, 0, 5, 4, 0]
		"hollow":
			root = 174.61
			scale = [0, 3, 7, 10, 12, 15, 19, 22]
			tempo = 54.0
			motif = [0, 3, 7, 12, 10, 7, 3, 0, 0, 7, 10, 15, 12, 10, 7, 3]
			chord_roots = [0, 5, 3, 4, 0, 5, 6, 4]
	var beat := 60.0 / tempo
	var bars := 8
	var count := roundi(THEME_LENGTH * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = hash(id)
	for i in count:
		var time := float(i) / RATE
		var beat_pos := fmod(time, beat) / beat
		var bar := mini(bars - 1, int(time / (beat * 4.0)))
		var step := int(floor(time / (beat * 0.5))) % motif.size()
		var chord: int = chord_roots[bar]
		var note_index: int = int(motif[step]) + chord
		var melody_pitch := root * pow(2.0, float(note_index) / 12.0)
		var bass_pitch := root * 0.5 * pow(2.0, float(chord) / 12.0)
		var pad_pitch := root * pow(2.0, float(chord + scale[2]) / 12.0)
		var env := sin(PI * minf(1.0, beat_pos * 2.0)) * exp(-beat_pos * 3.0)
		var bass_env := exp(-fmod(time, beat * 2.0) * 2.6)
		var voice := sin(TAU * melody_pitch * time) * 0.30
		voice += sin(TAU * melody_pitch * 2.0 * time) * 0.08
		voice += sin(TAU * melody_pitch * 0.5 * time) * 0.07
		voice += sin(TAU * pad_pitch * time) * 0.12 * (0.55 + 0.45 * sin(time * 0.7))
		voice += sin(TAU * bass_pitch * time) * 0.18 * bass_env
		voice += sin(TAU * bass_pitch * 2.0 * time) * 0.04 * bass_env
		voice *= env * 0.38
		var breath := random.randf_range(-1.0, 1.0) * 0.005 * env
		var sample := clampf(voice + breath, -0.9, 0.9)
		bytes.encode_s16(i * 2, roundi(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = count
	themes[id] = stream
	return stream


## A zone theme is 19.2 s of 22 kHz audio synthesized sample by sample in
## GDScript. Building it inside `set_zone` put 584 ms of work on the exact frame
## the Starlight Lantern lit (measured 11.22: `PERF payoff audio=583.8`). The
## opening's own zones are synthesized while the first-view veil still covers
## the screen; later zones still synthesize on the travel that reaches them.
func prewarm_themes(ids: Array) -> void:
	for id: String in ids:
		if not themes.has(id):
			_theme_stream(id)
		# The zone change also swaps its ambience; warming only the music left
		# 87 ms of the payoff on the reveal frame (`PERF payoff audio=87.3`).
		if not ambients.has(id):
			_ambient_stream(id)


func _set_theme(id: String) -> void:
	zone = id
	step_zone = "stone" if id in ["peaks", "falls"] else ("sand" if id == "cove" else ("cave" if id == "hollow" else "grass"))
	music.stream = _theme_stream(id)
	# A new zone starts already at the idle bed, not 30 dB low and fading up.
	music.volume_db = IDLE_MUSIC_DB
	music.play()
	ambient.stream = _ambient_stream(id)
	ambient.volume_db = IDLE_AMBIENCE_DB
	ambient.play()


func set_zone(id: String) -> void:
	if id == zone:
		return
	trail_chimes.stop()
	_set_theme(id)


func tick(delta: float, speech: bool, walking: bool, speed := 0.0) -> void:
	if closing:
		return
	ducked = speech
	if not music.playing:
		music.play()
	var bus_db := linear_to_db(maxf(bus_volume, 0.0001))
	# Measured at unity, a theme is -31.8 LUFS and an ambient loop -34.6. These
	# buses land them at -30 and -38 LUFS, so the music is a bed 14 dB under the
	# -16 LUFS voice and the ambience 8 dB under the music. Before this the music
	# sat at about -47 and the ambience at -64: inaudible beside the voice.
	var target := (DUCKED_MUSIC_DB if speech else IDLE_MUSIC_DB) + bus_db
	music.volume_db = move_toward(music.volume_db, target, delta * 5.0)
	var ambient_target := (DUCKED_AMBIENCE_DB if speech else IDLE_AMBIENCE_DB) + bus_db
	ambient.volume_db = move_toward(ambient.volume_db, ambient_target, delta * 2.5)
	# One-shot effects used to play at unity under narration, so a zap or a
	# chime could sit on top of the line the child is listening to. Fade the
	# three effect players with the same speech flag that ducks music, and give
	# a freshly started effect the already-ducked level rather than a jump back
	# to unity.
	var effect_target := bus_db + (-10.0 if speech else 0.0)
	var step_target := bus_db + (-8.0 if speech else -2.0)
	var chime_target := bus_db + (-8.0 if speech else 0.0)
	effects.volume_db = move_toward(effects.volume_db, effect_target, delta * 40.0)
	steps.volume_db = move_toward(steps.volume_db, step_target, delta * 40.0)
	trail_chimes.volume_db = move_toward(trail_chimes.volume_db, chime_target, delta * 40.0)
	# The hum follows the lane, not a timer: dark is -26 dB, lit fades to -80.
	if is_instance_valid(eater) and not eater_stopped:
		if not eater.playing:
			eater.play()
		eater.volume_db = move_toward(eater.volume_db, EATER_DARK_DB if eater_dark else EATER_LIT_DB, delta * 18.0)
	if not ambient.playing:
		ambient.play()
	step_time = maxf(0, step_time - delta)
	if walking and step_time < 0.01:
		step_alt = not step_alt
		effect("step-" + step_zone)
		# A longer stride at a run, a shorter shuffle at a walk. The old fixed
		# 0.38 s cadence sounded identical at every speed.
		var pace := clampf(2.45 / maxf(speed, 0.8), 0.28, 0.52) if speed > 0.05 else 0.38
		step_time = pace


func effect(key: String) -> void:
	if not clips.has(key):
		return
	last_effect = key
	effect_plays += 1
	var bus_db := linear_to_db(maxf(bus_volume, 0.0001))
	if key.begins_with("step"):
		steps.stream = clips[key]
		steps.volume_db = bus_db + (-8.0 if ducked else -2.0)
		steps.pitch_scale = 1.06 if step_alt else 0.94
		steps.play()
		return
	var is_chime := key.begins_with("trail-")
	var player := trail_chimes if is_chime else effects
	player.stream = clips[key]
	player.volume_db = bus_db + (-8.0 if is_chime and ducked else (-10.0 if ducked else 0.0))
	player.play()


func _ambient_stream(id: String) -> AudioStreamWAV:
	if ambients.has(id):
		return ambients[id]
	var count := roundi(7.0 * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = hash(id) + 71
	var smooth := 0.0
	var low := 0.0
	var water := id == "falls" or id == "cove"
	var cave := id == "hollow"
	for i in count:
		var time := float(i) / RATE
		smooth = lerpf(smooth, random.randf_range(-1.0, 1.0), 0.012 if cave else 0.045)
		low = lerpf(low, smooth, 0.006)
		var sample := smooth * (0.32 if cave else 0.22) + low * 0.38
		if water:
			sample += sin(TAU * (74.0 + sin(time * 0.7) * 6.0) * time) * 0.08
			sample += sin(TAU * 41.0 * time + sin(time * 0.9)) * 0.035
		else:
			sample += sin(TAU * 196.0 * time) * 0.012
		if not water and not cave:
			# Two soft birds far off, never on the beat, so the loop does not
			# announce itself as a loop.
			for chirp_at in [1.15, 1.32, 4.42, 4.58]:
				var dt := time - float(chirp_at)
				if dt > 0.0 and dt < 0.16:
					var env := sin(PI * dt / 0.16) * exp(-dt * 8.0)
					sample += sin(TAU * (1750.0 + dt * 900.0) * dt) * env * 0.045
		elif cave:
			# A slow drip answers the cave's low bed without a second emitter.
			for drip_at in [2.4, 5.8]:
				var dt := time - float(drip_at)
				if dt > 0.0 and dt < 0.22:
					sample += sin(TAU * 1450.0 * dt) * exp(-dt * 24.0) * 0.05
		var fade := minf(1.0, minf(time / 0.8, (7.0 - time) / 0.8))
		bytes.encode_s16(i * 2, roundi(clampf(sample * fade, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = count
	ambients[id] = stream
	return stream


## 515: peak targets for the shot pair, in dBFS at unity (before the effects
## bus gain). The hit sits 7 dB under the loudest effect (`land`, -18 dBFS) and
## under the music bed; the shot alone, which is what a miss plays, sits 9 dB
## under the hit. 492's -20 / -29.5 pair read as still sharp on 11.82 and the
## hit mix (zap + zap_hit) peaked at -18.5 dBFS; see docs/qa/515-sound-and-signs.md.
## 628: both move down 0.6 dB (-25.0 / -34.0 -> -25.6 / -34.6) so the slower,
## fuller 628 swell keeps the hit's 50 ms K-weighted loudness where it was
## (-31.18 dBFS, 1.2 dB under the -30 LUFS music bed) and the hit-miss peak gap
## stays 9.0 dB; see docs/qa/628-sounds.md.
const ZAP_PEAK_DB := -34.6
const ZAP_HIT_PEAK_DB := -25.6


## 628: the shot effect, softened again after kidseib2 reported the pair as still
## sharp ("awful and unpleasant"). The 515 clips had no treble already, but they
## still reached 90% of peak in 19 ms and fell with a 70 / 34 ms exponential.
## 628 slows the onset to a 32 / 36 ms raised-cosine, lengthens the fall (tau
## 80 / 45 ms) with a raised-cosine tail over the last 90 / 60 ms, lowers the
## air cut to ~350 Hz and the final one-pole smoothing to 0.14. `hit` builds the
## soft rounded "boop" that answers a shot that found something (196->147 Hz
## body, soft fifth and second harmonic); without it this is the dull, quiet
## "thup" a miss plays on its own (147->110 Hz at 0.62 weight, mostly low-passed
## air). A 4 ms raised-cosine fade at each end keeps first and last samples at
## zero. Peaks: hit -25.6 dBFS, shot/miss -34.6 dBFS. Numbers: docs/qa/628-sounds.md.
## 634: a 628-style soft clip: falling low body (fundamental + soft fifth),
## low-passed air, a raised-cosine onset and a raised-cosine tail, normalised
## to a fixed dBFS peak. No treble edge, no click.
func _soft_clip(length: float, attack: float, tau: float, f0: float, f1: float, noise_mix: float, peak_db: float, fade_len: float) -> AudioStreamWAV:
	var count := roundi(length * RATE)
	var random := RandomNumberGenerator.new()
	random.seed = 63401 + count
	var cut := 0.10
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var smooth := 0.0
	for i in count:
		var time := float(i) / RATE
		var f := lerpf(f0, f1, time / length)
		phase += TAU * f / RATE
		var env := 0.0
		if time < attack:
			env = 0.5 - 0.5 * cos(PI * time / attack)
		else:
			env = exp(-(time - attack) / tau)
		var tail := 1.0
		if time > length - fade_len:
			tail = 0.5 + 0.5 * cos(PI * (time - (length - fade_len)) / fade_len)
		var body := sin(phase) * 0.90 + sin(phase * 1.5) * 0.06 + sin(phase * 2.0) * 0.03
		lp1 = lerpf(lp1, random.randf_range(-1.0, 1.0), cut)
		lp2 = lerpf(lp2, lp1, cut)
		var value := (body + lp2 * noise_mix) * env * tail
		smooth = lerpf(smooth, value, 0.14)
		samples[i] = smooth
	var edge := maxi(1, roundi(0.004 * RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[count - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var scale := db_to_linear(peak_db) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, roundi(clampf(samples[i] * scale, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream


## 634: the milestone answer: two soft low notes (C4 then G4) on one smooth
## envelope, same shape as `_soft_clip`, 0.52 s, peak -27.0 dBFS.
func _milestone_clip() -> AudioStreamWAV:
	var length := 0.52
	var count := roundi(length * RATE)
	var random := RandomNumberGenerator.new()
	random.seed = 63402
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase_a := 0.0
	var phase_b := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var smooth := 0.0
	for i in count:
		var time := float(i) / RATE
		phase_a += TAU * 261.63 / RATE
		phase_b += TAU * 392.0 / RATE
		var env_a := 0.0
		if time < 0.034:
			env_a = 0.5 - 0.5 * cos(PI * time / 0.034)
		else:
			env_a = exp(-(time - 0.034) / 0.080)
		var tb := time - 0.16
		var env_b := 0.0
		if tb >= 0.0:
			if tb < 0.034:
				env_b = 0.5 - 0.5 * cos(PI * tb / 0.034)
			else:
				env_b = exp(-(tb - 0.034) / 0.100)
		var tail := 1.0
		if time > length - 0.090:
			tail = 0.5 + 0.5 * cos(PI * (time - (length - 0.090)) / 0.090)
		var body := (sin(phase_a) * 0.85 + sin(phase_a * 2.0) * 0.03) * env_a * 0.72
		body += (sin(phase_b) * 0.85 + sin(phase_b * 2.0) * 0.03) * env_b * 0.80
		lp1 = lerpf(lp1, random.randf_range(-1.0, 1.0), 0.10)
		lp2 = lerpf(lp2, lp1, 0.10)
		var value := (body + lp2 * 0.06) * tail
		smooth = lerpf(smooth, value, 0.14)
		samples[i] = smooth
	var edge := maxi(1, roundi(0.004 * RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[count - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var scale := db_to_linear(-27.0) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, roundi(clampf(samples[i] * scale, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream


func _shot_clip(hit: bool) -> AudioStreamWAV:
	var length := 0.29 if hit else 0.17
	var count := roundi(length * RATE)
	var random := RandomNumberGenerator.new()
	random.seed = 51501 if hit else 51502
	var attack := 0.032 if hit else 0.036
	var tau := 0.080 if hit else 0.045
	var f0 := 196.0 if hit else 147.0
	var f1 := 147.0 if hit else 110.0
	var noise_mix := 0.18 if hit else 0.70
	var fade_len := 0.090 if hit else 0.060
	# Two cascaded one-pole low passes, cut 0.10: the air is about 350 Hz in
	# both clips, dull breath with no white-noise edge up at 10 kHz.
	var cut := 0.10
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var smooth := 0.0
	for i in count:
		var time := float(i) / RATE
		var f := lerpf(f0, f1, time / length)
		phase += TAU * f / RATE
		var env := 0.0
		if time < attack:
			env = 0.5 - 0.5 * cos(PI * time / attack)
		else:
			env = exp(-(time - attack) / tau)
		var tail := 1.0
		if time > length - fade_len:
			tail = 0.5 + 0.5 * cos(PI * (time - (length - fade_len)) / fade_len)
		# The hit is mostly pitched body (fundamental, soft fifth, touch of
		# second harmonic, all under 400 Hz); the miss is mostly dull air with a
		# quieter low thump so the two stay distinct.
		var body := sin(phase)
		if hit:
			body = body * 0.88 + sin(phase * 2.0) * 0.04 + sin(phase * 1.5) * 0.08
		else:
			body *= 0.62
		lp1 = lerpf(lp1, random.randf_range(-1.0, 1.0), cut)
		lp2 = lerpf(lp2, lp1, cut)
		var value := (body + lp2 * noise_mix) * env * tail
		# A final one-pole low-pass rounds the whole wave: no edge, no ping.
		smooth = lerpf(smooth, value, 0.14)
		samples[i] = smooth
	# 4 ms raised-cosine fade at both ends: first and last samples are zero and
	# the slope is zero, so the clip cannot click at start or stop.
	var edge := maxi(1, roundi(0.004 * RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[count - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var scale := db_to_linear(ZAP_HIT_PEAK_DB if hit else ZAP_PEAK_DB) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, roundi(clampf(samples[i] * scale, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream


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
		var wave := sin(TAU * pitch * t) * 0.76 + sin(TAU * pitch * 2.0 * t) * 0.24
		var sample := lerpf(wave, random.randf_range(-1, 1), texture) * env * gain * SFX_TRIM
		bytes.encode_s16(i * 2, roundi(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if repeat_music:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream


func _noise(length: float, gain: float) -> AudioStreamWAV:
	var count := roundi(length * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = 991
	var smooth := 0.0
	for i in count:
		var time := float(i) / RATE
		var env := sin(PI * minf(1.0, time / length))
		smooth = lerpf(smooth, random.randf_range(-1.0, 1.0), 0.18)
		bytes.encode_s16(i * 2, roundi(clampf(smooth, -1.0, 1.0) * env * gain * SFX_TRIM * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream


func stop() -> void:
	closing = true
	music.stop()
	if is_instance_valid(eater):
		eater.stop()
	if is_instance_valid(wind_bed):
		wind_bed.stop()
	if is_instance_valid(glide_bed):
		glide_bed.stop()
	ambient.stop()
	effects.stop()
	steps.stop()
	trail_chimes.stop()
