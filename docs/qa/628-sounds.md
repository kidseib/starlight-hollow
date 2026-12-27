# Piece 628 — softer hit and miss sounds

Start HEAD `1f0698c` (`godot-development`, clean except the three untracked
`.uid` files from 19–20 Dec, left alone). No build, no export,
`godot/VERSION` untouched, Desktop untouched.
Record: this file. Evidence: `docs/qa/628/` (logs, measurements) and
`docs/qa/628/audio/` (4 clips for listening).
**No one has heard the new sounds by ear yet.** Everything below is measured
from the real buffers the game plays. Whether kidseib2 finds the new pair
pleasant is the open question; the 4 clips exist for that.

## 1. The current hit and miss sounds

There are **no audio files** for the shot, hit or miss: the game synthesises
them at boot in `godot/world/adventure/adventure_sound.gd` and keeps them in
`clips` under two names:

| event / clip key | what plays it | sound |
|---|---|---|
| `"zap"` | `godot/world/meadow.gd:270-271` — `explorer.zap_fired` handler always calls `sound.effect("zap")` | the shot; a miss plays this alone |
| `"zap_hit"` | `godot/world/meadow.gd:272-273` — same handler, when `explorer.current_target` is valid or `explorer.zap_grace_fired` | the hit answer; a hit plays `zap` + `zap_hit` together on the same frame |

Both come from `_shot_clip(hit)` in `adventure_sound.gd` (clips `"zap":
_shot_clip(false)`, `"zap_hit": _shot_clip(true)`), played on the `effects`
player (`max_polyphony = 4`), 22050 Hz 16-bit mono WAV built in memory, peaks
normalised to `ZAP_PEAK_DB` / `ZAP_HIT_PEAK_DB`. Because there are no files,
"put the new files where the game already looks" means: the new sounds are
made in the same generator, in place, under the same two clip names and the
same trigger code. No event was renamed and `meadow.gd` was not touched.

History: 492 replaced two hard pips with shaped clips (`docs/qa/492-hit-miss-sound.md`);
515 softened them again after kidseib2's first report (`docs/qa/515-sound-and-signs.md`).

## 2. Before measurements (HEAD `1f0698c`, the 515 clips)

Dumped by `godot/tools/qa/qa_audio_levels.gd` to 16-bit mono WAV, measured by
`godot/tools/audio/measure_sfx_515.mjs` and by `qa_492_hit_miss_guard.gd`
(`docs/qa/628/measure_before.txt`, `guard_before.log`). "Played hit" is
`zap + zap_hit` summed from the same start (what a hit plays); "played miss" is
`zap` alone.

| Clip | Length s | Peak dBFS | RMS dBFS | K50 dBFS | Attack to 90% ms | Peak at ms | Centroid Hz | <500 Hz | >2 kHz | >4 kHz first 50 ms | Step/peak dB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `zap` (miss) | 0.160 | -34.00 | -47.66 | -43.61 | 19.0 | 19.3 | 140 | 99.6% | 0.0% | 0.00% | -26.2 |
| `zap_hit` (hit) | 0.240 | -25.00 | -36.28 | -31.17 | 19.3 | 19.6 | 180 | 100.0% | 0.0% | 0.00% | -23.7 |
| played hit (`zap`+`zap_hit`) | 0.240 | -22.47 | -35.91 | — | 19.2 | 19.5 | 179 | 100.0% | 0.0% | 0.00% | -24.4 |

10 ms RMS envelope relative to peak (dB):
- `zap`: `-20,-6,-8,-10,-11,-14,-17,-19,-22,-24,-27,-30,-35,-41,-53,-70`
- `zap_hit`: `-14,-5,-5,-6,-7,-8,-10,-11,-12,-13,-14,-16,-17,-18,-20,-20,-22,-24,-26,-29,-33,-40,-49,-63`

So the 515 miss already started quietly, but the **hit reached -14 dB in the
first 10 ms and 90% of peak in 19 ms**, and both fell fast (tau 70 / 34 ms).
Both already had no treble (0.00% above 4 kHz, centroid 140–180 Hz). What was
left of "sharp" is the onset speed and the quick drop, not high frequency.

## 3. The new sounds (same generator, same names, same triggers)

`adventure_sound.gd::_shot_clip`, 628 parameters vs 515:

| | Hit (`zap_hit`) 515 → 628 | Miss (`zap`) 515 → 628 |
|---|---|---|
| Length | 0.240 → **0.290 s** | 0.160 → **0.170 s** |
| Attack (raised-cosine) | 18 → **32 ms** | 22 → **36 ms** |
| Decay tau | 70 → **80 ms** | 34 → **45 ms** |
| Tail fade (raised-cosine) | 75 → **90 ms** | 55 → **60 ms** |
| Air mix / low-pass cut | 0.24 → **0.18** / 0.12 → **0.10** (~350 Hz) | 0.85 → **0.70** / 0.13 → **0.10** (~350 Hz) |
| Final one-pole smoothing | 0.22 → **0.14** | 0.22 → **0.14** |
| Body | 196→147 Hz, fundamental 0.88 + fifth 0.08 + 2nd harmonic 0.04 (was 0.84 / 0.10 / 0.06) | 147→110 Hz at 0.62 weight (was 0.55) |
| Peak target | `ZAP_HIT_PEAK_DB` -25.0 → **-25.6 dBFS** | `ZAP_PEAK_DB` -34.0 → **-34.6 dBFS** |

Both still: falling low glide, two cascaded low-passes on the noise, 4 ms
raised-cosine fade at both ends (first and last samples zero), peak normalised
to a fixed target, no reverb, no long tail. Hit stays a warm low "boop"; miss
stays a quieter dull "thup" (air + low thump).

## 4. After measurements, and the difference

Same tools, new buffers (`docs/qa/628/measure_after.txt`, `guard_after.log`).

| Clip | Length s | Peak dBFS | RMS dBFS | K50 dBFS | Attack to 90% ms | Peak at ms | Centroid Hz | <500 Hz | >4 kHz first 50 ms | Step/peak dB |
|---|---|---|---|---|---|---|---|---|---|---|
| `zap` (miss) | 0.170 | -34.60 | -44.71 | -40.86 | 33.2 | 40.2 | 134 | 99.9% | 0.00% | -26.8 |
| `zap_hit` (hit) | 0.290 | -25.60 | -36.68 | -31.18 | 29.7 | 30.0 | 179 | 100.0% | 0.00% | -24.5 |
| played hit (`zap`+`zap_hit`) | 0.290 | -23.58 | -36.27 | — | 40.1 | 40.5 | 177 | 100.0% | 0.00% | -25.5 |

10 ms RMS envelope relative to peak (dB):
- `zap`: `-25,-10,-6,-4,-4,-7,-9,-11,-12,-14,-16,-19,-21,-26,-33,-42,-57`
- `zap_hit`: `-23,-10,-5,-4,-5,-6,-7,-8,-9,-10,-11,-12,-14,-15,-16,-17,-18,-19,-20,-21,-22,-24,-26,-29,-33,-37,-43,-53,-69`
- played hit: `-27,-10,-7,-6,-6,-7,-9,-10,-11,-12,-14,-14,-17,-16,-18,-19,-20,-21,-22,-23,-24,-26,-28,-31,-35,-39,-45,-55,-71`

Before → after (decibels: dB change of the level; negative = quieter):

| Measure | Before | After | Change |
|---|---|---|---|
| Hit clip peak | -25.00 dBFS | -25.60 dBFS | **-0.60 dB** |
| Miss clip peak | -34.00 dBFS | -34.60 dBFS | **-0.60 dB** |
| Played hit peak (`zap`+`zap_hit`) | -22.47 dBFS | -23.58 dBFS | **-1.11 dB** |
| Hit peak vs miss peak (gap) | 9.00 dB | 9.00 dB | 0.00 dB |
| Hit RMS | -36.28 dBFS | -36.68 dBFS | -0.40 dB |
| Miss RMS | -47.66 dBFS | -44.71 dBFS | **+2.95 dB** |
| Hit K50 (50 ms K-weighted loudness) | -31.17 dBFS | -31.18 dBFS | -0.01 dB |
| Miss K50 | -43.61 dBFS | -40.86 dBFS | **+2.75 dB** |
| Hit–miss K50 gap | 12.44 dB | 9.68 dB | -2.76 dB |
| Hit–miss RMS gap | 11.38 dB | 8.03 dB | -3.35 dB |
| Attack to 90% — hit / miss | 19.3 / 19.0 ms | 29.7 / 33.2 ms | +10.4 / +14.2 ms |
| First 10 ms RMS under peak — hit / miss | -14.0 / -20.0 dB | -23.2 / -25.4 dB | 9.2 / 5.4 dB softer start |
| Peak time — hit / miss | 19.6 / 19.3 ms | 30.0 / 40.2 ms | +10.4 / +20.9 ms |
| Centroid — hit / miss | 180 / 140 Hz | 179 / 134 Hz | -1 / -6 Hz |
| Energy above 2 kHz (whole clip) | 0.0% / 0.0% | 0.0% / 0.0% | unchanged |
| Energy above 4 kHz, first 50 ms | 0.00% / 0.00% | 0.00% / 0.00% | unchanged |
| Largest sample step under peak — hit / miss | -23.7 / -26.2 dB | -24.5 / -26.8 dB | 0.8 / 0.6 dB smaller |
| Clipped samples | 0 | 0 | — |

Guard prints (`qa_492_hit_miss_guard.gd`, real buffers summed as the effects
player sums them):

| | Before | After | Change |
|---|---|---|---|
| 20-shot burst (10 hits + 10 misses, 120 ms apart) peak | -22.47 dBFS | -23.58 dBFS | -1.11 dB |
| 20-shot burst RMS | -36.18 dBFS | -35.32 dBFS | +0.86 dB |
| 20-shot burst loudest 400 ms K-weighted | -33.04 dBFS | -32.50 dBFS | +0.54 dB |
| Busy moment (hit + shot + pickup chime) peak, bus 1.0 | -19.77 dBFS | -18.59 dBFS | +1.18 dB |
| same at 0.6 / 0.3 / ducked 10 dB | -24.21 / -30.23 / -29.77 | -23.03 / -29.05 / -28.59 | +1.18 dB |

**Did the loudness balance move?** Partly.
- Peak balance hit : miss stayed **9.00 dB** (both targets came down 0.60 dB).
- The hit's loudness is where it was: K50 -31.18 dBFS (was -31.17), still
  **1.2 dB under the -30 LUFS music bed**; RMS -0.40 dB. The hit peak is 7.4 dB
  under the loudest effect (`land`, -18 dBFS) — was 7.0.
- The **miss got fuller**: RMS +2.95 dB, K50 +2.75 dB. A smooth 36 ms swell at
  the same peak carries more energy than the old 22 ms pop. So the hit–miss
  loudness gap narrowed: K50 12.44 → 9.68 dB, RMS 11.38 → 8.03 dB. The miss is
  still well under the hit (in peak 9.0 dB, K50 9.7 dB, RMS 8.0 dB) and
  10.9 dB under the music bed in K50.
- The busy moment (hit + shot + pickup chime) is 1.18 dB hotter because the
  hit tail is longer (0.29 s vs 0.24 s); it stays 12.6 dB under full scale.
- Both sounds are still far under the music and the voice: at 22050 Hz the
  hit K50 equals the previous clip; the new pair has no more treble than the
  old (0.00% above 4 kHz, 100% under 500 Hz).

## 5. Guard re-pinned, not weakened

`godot/tools/qa/qa_492_hit_miss_guard.gd` (headless, in the suite as
`hit_miss`): 34 → **36 checks**. Changes:
- attack to 90% window **8..28 ms → 26..44 ms**. The lower bound is tighter:
  the 515 clips (19.3 / 19.0 ms) **fail** it, the 628 clips (29.7 / 33.2 ms)
  pass.
- new check, one per clip: **first 10 ms RMS at most 21.5 dB under peak**
  (no sudden loud start). The 515 clips sat at -14.0 dB (hit) and -20.0 dB
  (miss) and **fail** it; 628 clips are at -23.2 / -25.4 dB and pass.
- all other bounds unchanged (hit peak -27..-23 dBFS, miss peak ≤ -32 dBFS,
  hit–miss gap ≥ 7 dB in peak, K50 and RMS, played hit ≤ -21 dBFS, warm ≥ 85%
  under 500 Hz, ≤ 3% above 2 kHz, ≤ 0.5% above 4 kHz in the first 50 ms,
  tail, edges, step, burst, busy, wiring).
Guard before (515 clips): 34 checks, 0 failures. Guard after (628 clips):
**36 checks, 0 failures**, exit 0.

## 6. Clips for kidseib2 (48 kHz, docs/qa/628/audio/)

`godot/tools/audio/render_628_clips.mjs` reads the dumped 22050 Hz clips (a hit
is `zap + zap_hit` from the same start; a miss is `zap`), resamples linearly to
48000 Hz and writes 16-bit mono WAV. Levels are **not** normalised, so the
files are as quiet relative to each other and as quiet in absolute terms as in
the game. Play them with the system volume normal. Order to listen:

| File | What it is | Length | Peak |
|---|---|---|---|
| `628-old-hit.wav` | HEAD before the change, a hit as the game plays it (`zap`+`zap_hit`) | 0.240 s | -22.47 dBFS |
| `628-old-miss.wav` | HEAD before the change, a miss (`zap`) | 0.160 s | -34.00 dBFS |
| `628-new-hit.wav` | 628, a hit as the game plays it (`zap`+`zap_hit`) | 0.290 s | -23.58 dBFS |
| `628-new-miss.wav` | 628, a miss (`zap`) | 0.170 s | -34.60 dBFS |

## 7. Smoke checks

| Check | Result |
|---|---|
| `qa_492_hit_miss_guard.gd` (headless) | before 34/0, after **36/0**, exit 0 |
| `tests/music_smoke.gd` (headless) | exit 0, `Music smoke: 0 failure(s)` |
| `tests/audio_mix_smoke.gd` (headless) | exit 0, 12 PASS, 0 failure(s) |
| `tools/qa/qa_605_exit_audio_leak.gd` (headless) | 3/0, exit 0: 12 of 12 boots reached the game with all three audio beds playing, exited 0, 0 leaks |
| `tools/qa/qa_audio_levels.gd` (headless dumper) | exit 0; `zap` -34.6 dBFS / 0.170 s, `zap_hit` -25.6 dBFS / 0.290 s; `AUDIO_WORST_SFX bell_market peak_db=0.0` in both the before and the after dump (unchanged) |
| plain D3D12 windowed boot, Dummy audio (`--rendering-driver d3d12 --resolution 1280x720 --quit-after 360`) | exit 0, `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`, `OPENING_LAMP build id=meadow made=true`; log has the known intermittent `WARNING: 6 ObjectDB instances were leaked at exit` (exit race, guarded for the normal close path by `qa_605`) |
| plain D3D12 windowed boot, real driver (`--audio-driver WASAPI`) | exit 0, same D3D12 adapter line, `OPENING_LAMP ... made=true`, 0 ERROR lines, no leak warning |
| `qa_372_market_check.gd` | not re-run; its one collider red is known at HEAD and nothing it checks was touched |

Note: a WASAPI boot with no error lines proves the audio device opened; it
does **not** prove that sound came out of the speakers, and no one has
listened to the new clips.

## 8. Not proven

- **No ear check.** Kidseib2 reported the old pair as sharp and awful; the
  numbers say the new pair starts slower (first 10 ms 9.2 dB / 5.4 dB softer
  under peak, attack to 90% +10.4 / +14.2 ms), falls longer and is rounder.
  That is not the same as sounding good. Listen to the 4 clips.
- The miss is 2.75 dB (K50) / 2.95 dB (RMS) fuller than before at the same
  -0.6 dB peak; if kidseib2 wants the old hit–miss gap kept exactly, the miss
  peak target (`ZAP_PEAK_DB`) can go to about -37 dBFS, which opens the peak
  gap to 11.4 dB.
- `qa_605_exit_audio_leak.gd` only checks the normal close path; the plain
  boot's `--quit-after` path still showed the known 6-object leak warning
  once (Dummy boot).
- Not rebuilt and not exported: the change is in the GDScript generator, so
  it reaches players only at the next build.

## 9. Commands used

```
GODOT="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
# dump the real game buffers as 16-bit WAV (before / after)
"$GODOT" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_audio_levels.gd -- "$PWD/godot/build/qa/628/after"
# measure (Bun)
"$FREEBUFF_BUN" godot/tools/audio/measure_sfx_515.mjs "$PWD/godot/build/qa/628/after" zap zap_hit
# guard
"$GODOT" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_492_hit_miss_guard.gd
# 48 kHz clips for listening
"$FREEBUFF_BUN" godot/tools/audio/render_628_clips.mjs godot/build/qa/628/before docs/qa/628/audio 628-old
"$FREEBUFF_BUN" godot/tools/audio/render_628_clips.mjs godot/build/qa/628/after  docs/qa/628/audio 628-new
# boots
"$GODOT" --path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver Dummy  --quit-after 360
"$GODOT" --path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver WASAPI --quit-after 360
```
