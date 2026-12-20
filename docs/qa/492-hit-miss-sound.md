# Piece 492 — Shot hit and miss sounds made soft and pleasant

Tester report (kidseib2): *"the hit sound when u hit or miss is awfuyl and unpleasnt"*.

## Where the sounds are

- Synthesised in `godot/world/adventure/adventure_sound.gd` (`_ready()`, the `clips` table):
  - `"zap_hit"` — the **hit** sound.
  - `"zap"` — the **shot** sound, played on every shot; on a **miss** nothing else plays, so this alone is what the child hears when the shot hits nothing.
- Wired in `godot/world/meadow.gd` (around line 235):

  ```gdscript
  explorer.zap_fired.connect(func() -> void:
      sound.effect("zap")
      if is_instance_valid(explorer.current_target):
          sound.effect("zap_hit")
      hud.hit_flash = 1.0
  )
  ```

- Both are played on the single `effects` AudioStreamPlayer (`max_polyphony = 4`, `SFX_TRIM = 0.631` already inside the clip gains), so a shot + hit can sound together and up to 4 effects overlap.
- Old clips were both built by the generic `_tone(notes, length, gain, texture)` helper:
  `"zap": _tone([680.0, 1240.0], 0.15, 0.16, 0.12)`, `"zap_hit": _tone([1046.5, 1568.0], 0.14, 0.11, 0.08)`.
- File names / API unchanged: still `sound.clips["zap"]`, `sound.clips["zap_hit"]`, `sound.effect("zap")`, `sound.effect("zap_hit")`, and `qa_alpha11_5_capture.gd` / `music_smoke.gd` / `audio_mix_smoke.gd` keep working. No external source was added, so `godot/ASSET_CREDITS.md` is unchanged (the material is generated in code, as before).

## Old clips, measured

Measured from the exact buffers `qa_audio_levels.gd` writes (`godot/build/qa/492/old/sfx-*.wav`) with `godot/tools/audio/measure_sfx_492.mjs` (bun) and ffmpeg `astats` / `ebur128` for a cross-check. Peak and RMS are dBFS at unity, "K50" is the loudest 50 ms window of the BS.1770 K-weighted signal (a short-term loudness proxy; the BS.1770 integrated gate ignores clips under 0.4 s, ffmpeg reports `I: -70.0 LUFS` for both old and new as expected). Band shares are power above 40 Hz from a Hann-windowed FFT. "Step/peak" is the largest sample-to-sample jump relative to the peak (an edge click / hard slope measure).

| Clip | Seconds | Peak dBFS | RMS dBFS | K50 dBFS | Centroid Hz | <500 Hz | 500 Hz–2 kHz | 2–5 kHz | >5 kHz | Attack to 90% | Peak time | Last sample | Step/peak | Clipped |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| old `zap` (shot / miss) | 0.150 | -23.85 (TP -23.7) | -31.75 | -28.71 | 1186 | 0.1% | 93.3% | 5.6% | 1.0% | 25.3 ms | 107.4 ms (72%) | 0.000 | -3.8 dB | 0 |
| old `zap_hit` (hit) | 0.140 | -26.96 (TP -26.8) | -34.46 | -30.82 | 1504 | 0.0% | 90.5% | 9.1% | 0.4% | 23.7 ms | 102.6 ms (73%) | 0.000 | -3.2 dB | 0 |
| for reference: `land` | 0.160 | -18.00 | -28.12 | -23.67 | 3950 | 30.5% | 9.2% | 21.2% | 39.0% | 24.4 ms | 37.1 ms | 0.000 | +2.1 dB | 0 |

## Why they sound unpleasant (from the code and the numbers)

1. **Thin, high, two-pip "laser" timbre.** `_tone` builds `sin(p) * 0.76 + sin(2p) * 0.24`: a pure sine plus a strong second harmonic, and **no energy below 500 Hz at all** (0.0–0.1%). `zap` plays 680 Hz then jumps to 1240 Hz; `zap_hit` plays 1046.5 Hz then jumps to 1568 Hz, with the second harmonic at 2093 Hz → 3136 Hz — right in the ear's most sensitive band. The measured centroids (1186 and 1504 Hz) and the 2–5 kHz share (5.6% and 9.1%) are the proof: 90–93% of the energy sits in 500 Hz–2 kHz and the rest is treble, with almost no body.
2. **Raw white noise mixed in.** The `texture` argument adds `randf_range(-1, 1)` noise directly: 12% of the `zap` mix and 8% of `zap_hit` is full-band white noise up to the 11 kHz Nyquist limit, unfiltered — a hiss on top of the pure tone. That is the 1.0% (>5 kHz) and part of the 2–5 kHz share.
3. **A hard pitch step in the middle.** Each note resets its phase and envelope: the pitch jumps 680 → 1240 Hz (`zap`) or 1046.5 → 1568 Hz (`zap_hit`) at half way, so it reads as two glued beeps rather than one sound.
4. **Envelope shape: peaking late, then cut.** `env = sin(π t / beat) * exp(-9 t)` makes each pip swell from silence to its loudest at the *end* of the second pip — measured peak at 102.6 ms of 140 ms (73%) and 107.4 ms of 150 ms (72%) — and after that peak the clip has only ~35–45 ms left before it stops at silence. Combined with the steep slope at full level (largest sample step only 3.2–3.8 dB under the peak), it is a needle-like sting: a sharp late peak with a chopped tail. ffmpeg `astats` confirms a low crest factor (2.49 and 2.37), i.e. loud and dense for a 0.14 s blip.
5. **Not clipping and no edge click.** 0 clipped samples, DC offset 0.00005 and the first/last samples are 0. The defect is timbre and envelope, not clipping or a DC/edge click. (It was not too loud in peak terms: the hit sat at -27 dBFS, 9 dB under `land`; it was just concentrated in the most painful frequencies.)

## What I made

Both clips now come from `AdventureSound._shot_clip(hit: bool)` (new helper in `godot/world/adventure/adventure_sound.gd`), replacing the two `_tone(...)` entries with `_shot_clip(false)` and `_shot_clip(true)`:

- **Hit (`zap_hit`)**: 0.200 s. A warm "bop": a sine body falling smoothly 294 → 233 Hz with sub-octave (0.5×) weight, a fifth (1.5×) and a touch of second harmonic (2×) so it still reads on small speakers while all partials stay under 1 kHz; air is two cascaded one-pole low-passes (~800 Hz cutoff) at 0.30 mix. Raised-cosine attack 8 ms, exponential decay tau 58 ms, raised-cosine tail fade 45 ms. Peak normalised to **-20.0 dBFS**.
- **Miss (`zap`, the shot alone)**: 0.130 s. A soft airy "pff": a gentle falling tone 220 → 176 Hz with the same two-stage low-passed air (~980 Hz cutoff) at 0.85 mix; attack 11 ms, tau 28 ms, fade 35 ms. Peak normalised to **-29.5 dBFS**, 9.5 dB under the hit and 5.7 dB under the old shot.
- Both have no raw white noise (the noise now goes through two low-passes, removing the top end), no pitch step (a continuous glide), start at zero and fade to zero before the clip ends, and have their peak fixed in dBFS by `ZAP_PEAK_DB` / `ZAP_HIT_PEAK_DB` so the level cannot drift.
- Deterministic: fixed noise seeds (49201/49202), 16-bit mono at 22050 Hz, same `AudioStreamWAV` type and clip size class as before (0.13 s / 0.20 s = 5.7 KB / 8.8 KB of PCM). No new files.

### New numbers (same measurement tools, `godot/build/qa/492/new/`)

| Clip | Seconds | Peak dBFS | RMS dBFS | K50 dBFS | Centroid Hz | <500 Hz | 500 Hz–2 kHz | 2–5 kHz | >5 kHz | Attack to 90% | Peak time | Last sample | Step/peak | Clipped |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| new `zap` (shot / miss) | 0.130 | -29.50 (TP -29.5) | -41.66 | -37.92 | 222 | 98.2% | 1.6% | 0.1% | 0.0% | 8.0 ms | 10.2 ms (8%) | 0.000 | -18.5 dB | 0 |
| new `zap_hit` (hit) | 0.200 | -20.00 (TP -20.0) | -33.39 | -28.52 | 262 | 97.0% | 2.9% | 0.0% | 0.0% | 6.1 ms | 7.6 ms (4%) | 0.000 | -19.2 dB | 0 |

Against the mix: the hit peaks 2 dB under `land` (-18.00, the loudest effect in the set) and its K50 (-28.5) sits about 5 dB under `land` (-23.7); the miss peaks 9.5 dB under the hit and its K50 is 9.4 dB under the hit. Centroid drops from 1186/1504 Hz to 222/262 Hz; energy above 2 kHz drops from 6.6%/9.5% to 0.1%/0.02%.

## Burst, volume and busy-moment measurements

From the guard (`tools/qa/qa_492_hit_miss_guard.gd`), read from the real clip buffers and summed the way the `effects` player sums its voices (additive, 4 voices):

| Case | Measured |
|---|---|
| 10 hits then 10 misses, one shot every 120 ms (2.3 s burst), summed at bus 1.0 | peak **-18.49 dBFS** (linear 0.1189), RMS **-33.71 dBFS**, loudest 400 ms K-weighted **-30.53 dBFS**, 0 clipped, headroom 18.49 dB |
| busy moment: shot + hit + a pickup chime (`coin`) on the same frame | peak **-16.98 dBFS** at effects volume 1.0; **-21.41 dBFS** at 0.6; **-27.43 dBFS** at 0.3; **-26.98 dBFS** when ducked 10 dB under narration |
| single hit | peak -20.00 dBFS; K50 -28.52 dBFS; first/last sample 0; largest step -19.2 dB under peak |
| single miss | peak -29.50 dBFS; K50 -37.92 dBFS; first/last sample 0; largest step -18.5 dB under peak |

Low volume (effects volume 0.3) and high volume (1.0) are the two ends of the guard's scaling check; the 20-shot burst and the busy moment both stay at least 16 dB under full scale at 1.0, so nothing clips or piles up even at full effects volume. "Headphones off" (a speaker-only listen) is not something a measurement can prove: the new miss is 98% under 500 Hz and 0.0% above 5 kHz, and the hit is 97% under 500 Hz and 0.0% above 2 kHz, so neither depends on a headphone seal, but this needs ears (below).

## Guard and suite

`godot/tools/qa/qa_492_hit_miss_guard.gd` (headless, new suite entry `hit_miss` in `godot/tools/qa/run_suite.sh`, after `audio_mix`). It boots `AdventureSound`, reads both clips, and checks: clip names; hit peak in [-22, -18] dBFS; miss peak ≤ -27 dBFS and ≥ 7 dB under the hit; miss K50 and RMS ≥ 7 dB under the hit; zero clipped samples; first and last samples at silence; largest sample step ≥ 12 dB under peak; attack in 3–15 ms; peak in the first quarter of the clip; last 5 ms more than 30 dB under peak; ≥ 85% of energy under 500 Hz and ≤ 3% above 2 kHz (measured twice: with FFT power shares and again by the `measure_sfx_492.mjs` tool); the 20-shot burst peak and K400 loudness with no clipping; the busy shot+hit+pickup peak at bus 1.0, 0.6, 0.3 and ducked; and it boots the real game to confirm `explorer.zap_fired` is still connected to the sound node, both clips exist, `effects.max_polyphony >= 4`, and `effect("zap")` / `effect("zap_hit")` go through the same API.

Run on its own: **31 check(s), 0 failure(s)**. Measured lines:

```
HITMISS492 SHAPE hit secs=0.200 peak_dbfs=-20.00 rms_dbfs=-33.39 k50_dbfs=-28.52 attack_ms=6.1 peak_ms=7.6 tail_rel_db=-60.8 step_over_peak_db=-19.2 first_abs=0.00000 last_abs=0.00000 clipped=0 low_share=0.971 high_share=0.0003
HITMISS492 SHAPE miss secs=0.130 peak_dbfs=-29.50 rms_dbfs=-41.66 k50_dbfs=-37.92 attack_ms=8.0 peak_ms=10.2 tail_rel_db=-60.8 step_over_peak_db=-18.5 first_abs=0.00000 last_abs=0.00000 clipped=0 low_share=0.983 high_share=0.0016
HITMISS492 BURST events=10hits+10misses spacing_ms=120 peak_dbfs=-18.49 peak_linear=0.1189 rms_dbfs=-33.71 k400_dbfs=-30.53 clipped=0 headroom_db=18.49
HITMISS492 BUSY hit+shot+coin peak_dbfs=-16.98 at_bus_1.0=-16.98 at_bus_0.3=-27.43 at_bus_0.6=-21.41 ducked_10db=-26.98
Hit/miss sound guard: 31 check(s), 0 failure(s)
```

The old clips would fail this guard on the shape checks: peak time 102.6–107.4 ms is 72–73% of the clip (limit 25%), attack 23.7–25.3 ms (limit 15 ms), fraction above 2 kHz 6.6% and 9.5% (limit 3%), under 500 Hz 0.0–0.1% (limit ≥ 85%).

`look_flicker` status: piece 491's fix (`b70ebac`, chasing view focused on a fixed point) landed in the tree while this piece ran; with my files checked out `qa_489_look_flicker` now gives **15 check(s), 0 failure(s)** (run on the tree that carries my `adventure_sound.gd` change: `godot/build/qa/492/look_flicker_cur.log`). It is no longer red, and none of my changes touch the camera or look code.

### Full suite

Run in a fresh output directory `godot/build/qa/492-suite` (started 21:10 UTC, finished 21:45 UTC). The worktree is shared: another chat landed piece 495 (`a36e138`, touching `godot/ui/hud.gd`, `godot/world/adventure/opening_quest.gd`, `godot/world/meadow.gd`, `run_suite.sh` and a new guard) at 21:21, while the suite was running. The suite summary therefore reads `entries=95` (93 + my `hit_miss` + 495's new entry, which was picked up mid-run) and `commit=a36e138 tree=dirty`:

```
suite run 2026-12-20 21:45:17 UTC
commit=a36e138c9c0f048a48ddc271f7769816f086c544
tree=dirty
entries=95
pass-lines=4290
fail-lines=0
exit=1
verdict=SUITE FAILED: 5 script(s)
```

Sound-related entries are all green:

- `hit_miss` (new, 492): **31 check(s), 0 failure(s)**.
- `look_flicker`: **15 check(s), 0 failure(s)** — 491's fix `b70ebac` landed before the suite started; it is no longer red (the brief's expectation that it is mid-change and red is no longer true on this tree).
- `hub_clarity`: **33 check(s), 0 failure(s)**.
- `flicker` (`qa_458_flicker`): **63 check(s), 0 failure(s)**.
- `audio_mix`, `music_smoke` and the rest of the sound entries: no FAIL lines (`fail-lines=0` in the summary).

The five failing scripts are `reachability` (22 failures), `close_clean` (1), `adventure` (2), `quest` (13) and `quest_campaign`. All five log files were written after 495's commit (`reachability` 13:26, `close_clean` 13:28, `adventure` 13:44, `quest` 13:45, `quest_campaign` 13:45 local; 495 committed 13:21), so they ran 495's `hud.gd` / `opening_quest.gd` / `meadow.gd` changes. They are not caused by 492: my only game-code change is `adventure_sound.gd` (the other three files are a QA guard, a QA tool and a suite entry), and re-running `quest_smoke.gd` on the same tree with the **pre-492 `adventure_sound.gd` checked out** gives the identical 13 failures (`godot/build/qa/492/oldsound_quest.log`: 65 PASS, 13 failures, same first three lines: "The Leafwhisk frees the first letterling", "Carrying S keeps the later U asleep", "A real zap ray places the letter at the arch"). The failures are in aiming/prompt/quest/cache areas that the sound clips never touch (`reachability`'s elevated pickups stop with `could not aim ... prompt=''`, `close_clean` is a cache assertion, `quest`/`adventure`/`quest_campaign` are opening-flow assertions).

I could not get a clean full-suite pass inside this piece's time box: the tree moved under the run (another chat's in-progress piece), and a fresh 35-minute suite would exceed the hard stop. **Handoff:** once piece 495's follow-up is settled, re-run the full suite into a fresh folder; the expected result for 492 is every entry green, with `hit_miss` 31/0 and the suite at 94 entries plus whatever other pieces add. No 492 file needs to change for that.

## Files changed

- `godot/world/adventure/adventure_sound.gd` — new `ZAP_PEAK_DB`, `ZAP_HIT_PEAK_DB` and `_shot_clip(hit)` helper; the `clips` table now uses `_shot_clip(false)` for `"zap"` and `_shot_clip(true)` for `"zap_hit"`. Nothing else in the sound node changed.
- `godot/tools/qa/qa_492_hit_miss_guard.gd` (+ `.uid`) — new headless guard, new suite entry `hit_miss`.
- `godot/tools/qa/run_suite.sh` — one entry added: `"hit_miss||tools/qa/qa_492_hit_miss_guard.gd"` (suite entries 93 → 94).
- `godot/tools/audio/measure_sfx_492.mjs` — measurement tool (bun) used for the tables above, reading the WAVs `qa_audio_levels.gd` writes; not part of the game.
- `docs/qa/492-hit-miss-sound.md` — this record.

No change to `godot/player/explorer.gd`, the shooting or reticle code (owned by piece 491), to `VERSION`, the Desktop or any build clone. No new audio source, so `godot/ASSET_CREDITS.md` is unchanged.

## What I did not prove

- **I cannot hear it.** Every number here is a measurement of the PCM buffer; whether the new hit reads as a warm, soft "bop" and the miss as a quiet airy "pff" to a child, and whether the pair feels pleasant at close range with music on, needs one human listen (hit + miss + a short burst). The next step after that is ears, not another number.
- **Filter shape is an approximation:** the band shares come from a whole-clip Hann FFT of the mono clip, and the K50 figure is a 50 ms BS.1770-weighted window, not a certified LUFS meter on a long program; ffmpeg `ebur128` gates these sub-0.4 s clips to -70 LUFS integrated, so true peak and `astats` were used only as cross-checks.
- **Speaker-only listening ("headphones off")** is not measured; only the frequency balance that suggests it will be fine on speakers is.
- **How the clips sit against the voices and themes in real play** is not measured here (they sit 2 dB under the loudest effect `land` in peak and were checked against the mix constants in `adventure_sound.gd`, not by listening to a dialogue + shot + music mix).
- **The guard's band-share FFT** is checked against the bun tool's FFT on these two clips only (97.1/0.03 vs 97.0/0.02 and 98.3/0.16 vs 98.2/0.1), not against an external spectrum analyzer.
- The suite's total pass lines change because the guard adds 31 PASS lines and one entry; see the suite section for the exact numbers.
