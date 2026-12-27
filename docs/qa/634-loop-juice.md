# Piece 634 — loop juice: pickup, pass milestone, hit and correct answer

Start HEAD `0f27611` (`godot-development`, clean except four old untracked
`.uid` files, left alone). No build, no export, `godot/VERSION` stays
`godot-alpha.11.75`. No new system, no economy change, no change to what a
pickup gives or when a station completes. Record: this file. Evidence:
`docs/qa/634/` (logs, stills at 1920x1050, 48 kHz clips, guard logs).

**No person has seen or heard any of this yet.** The numbers below are measured
from the real buffers and the real D3D12 window; the ear and the hand are still
the open question.

## 0. What was wrong (measured before editing, `docs/qa/634/audio-before.log`)

The three repeated moments already had 331 feedback (pop, flash, sparkles,
chime, star flight, tally). Two sounds in the same moments were not soft at all,
and a pickup had no low arrival sound of its own:

| real buffer at HEAD `0f27611` | Peak dBFS | K50 dBFS | Attack to 90% | Energy > 2 kHz | > 4 kHz (first 50 ms) | Step under peak |
|---|---|---|---|---|---|---|
| **FunPass hit answer** (`_on_zap`: `_tone(760, 0.10, -4.0)`) | **−4.73** | **−5.51** | 11.3 ms | **7.85%** | **4.90%** | **+6.0 dB (a jump bigger than the peak)** |
| **LessonStation correct answer** (`_tone(1000, 0.16, 0.05)`) | **−5.58** | **−12.77** | **1.2 ms** | 0.03% | 0.01% | −7.2 dB |
| LessonStation deposit step (`_tone(1440, 0.18, 0.06)`) | −5.24 | −11.61 | 1.3 ms | 0.07% | 0.04% | −5.0 dB |
| LessonStation pickup tone (`_tone(640, …)`) | −5.63 | −13.66 | 1.1 ms | 0.09% | 0.05% | −8.8 dB |
| LessonStation miss thump (`_tone(150, …)`) | −6.11 | −15.69 | 1.3 ms | 1.05% | 0.54% | −0.5 dB |
| LessonStation solve chime (`_chime_stream`) | −11.39 | −18.56 | 154 ms | 0.00% | 0.00% | 1.4% under 500 Hz |
| FunPass pickup chime (buffer, played at −1.5 dB) | −12.06 | −18.11 | 124 ms | 0.00% | 0.00% | 0.00% under 500 Hz |
| The 628 shot pair `zap` / `zap_hit` (unchanged here) | −34.60 / −25.60 | −40.86 / −31.18 | 33.2 / 29.7 ms | 0% | 0% | — |

So the 628 shot pair was soft, but the moment a shot **hit** also played a
760 Hz FunPass blip that was **21 dB louder than the hit answer** and carried
7.9% of its energy above 2 kHz with a sample step above its own peak, and each
correct station answer was a **1.2 ms** blip at −5.6 dBFS. That is where the
"sharp" came from. The pickup's only sound was a chime already at −13.6 dBFS
effective, with an octave harmonic on notes up to 2.6 kHz.

## 1. Moment 1 — picking something up

What already existed and is kept: orb pop tween (331), one pooled additive
flash, one CPU sparkle burst, camera kick, the star flight to the top-right
tally, the tally bump and the streak line.Everything below is added to that, no
new node type beyond one pooled sound clip and one HUD badge.

Changes:
- **New soft arrival clip `"pickup"`** in `adventure_sound.gd` (`_soft_clip`,
  628-style: 40 ms raised-cosine onset, falling 262→196 Hz body + soft fifth /
  low 2nd harmonic, two low-passed noise stages, 4 ms edge fade), 0.34 s,
  peak **−26.60 dBFS**, played on the zone's effects player
  (`FunPass._take_pickup` finds `adventure_sound` group). The 628 shot pair is
  untouched.
- **The FunAudio chime is quieter and has no octave harmonic**: 2nd harmonic
  0.16 → 0.04, player gain −1.5 → **−4.5 dB** (effective peak −13.56 →
  −17.03 dBFS). It is now a small sparkle over the warm arrival instead of the
  whole reward.
- **Counter reacts at the take**: `hud.prize_flight` pre-bumps/flashes the chip
  on the take frame (`tally_bump ≥ 0.35`, `tally_flash ≥ 0.45`), the number
  still goes up when the star lands, and the flight is shorter (0.56 → **0.42
  s**, big 0.68 → 0.52 s) so the change reads quickly. Before, the chip did not
  move until the star landed (`bump=0.00` at the take frame in the before log).
- Fast double pickup: the pre-bump is a cap (`maxf`), the flash pool is 4 and
  the star list is capped at 8. Measured with two takes in the same frame
  (`J634_DOUBLE` in `juice-after2.log`): `taken=2 sound_plays=2
  flash_visible=2 flights=2 burst_emitting=true` — two flashes, two stars, one
  burst emitter, no stack. Same result before the change.

## 2. Moment 2 — progress on a pass (every fifth pickup)

New, without a screen or a menu:
- `FunPass.milestone(count)` is emitted when the visit tally reaches a multiple
  of `MILESTONE_EVERY` (5); `island_runtime` forwards it; `meadow` calls
  `hud.pickup_milestone(count)` and `sound.effect("milestone")`. No reward, no
  save change.
- **HUD**: one wider slow gold ring around the tally chip, one `tally_bump`
  pulse and a short star badge under it (`✦ 5!`, `✦ 10!`, …) for 1.2 s. The
  still `docs/qa/634/stills/after-market-milestone.png` shows the chip, the
  ring and the `✦ 5!` badge; `before-market-milestone.png` shows the same frame
  with no reaction.
- **Sound `"milestone"`**: two soft low notes (C4 261.63 Hz then G4 392.0 Hz)
  on one smooth envelope, 0.52 s, peak **−27.00 dBFS**, K50 −32.26, attack
  33.7 ms, 0% above 2 kHz. **This clip is the only sound the milestone plays.**
  No low FunAudio chime plays (correction from audit 635, see the note after the
  master-level table). The milestone stays one soft clip, no extra chime.
- Station progress already answered per step (green ring / socket, answer
  sparkle, beacon); its step sounds are softened in section 3 and the station
  completion keeps its existing win sound and celebration. No new station
  mechanic.

## 3. Moment 3 — landing a hit or a correct answer (628 pair kept)

- **FunPass hit answer** replaced: `_zap_tick_stream()` — 220→164.8 Hz body,
  36 ms raised-cosine onset, tau 75 ms, low-passed air, 5 ms edge fade, peak
  **−24.00 dBFS**, 0.26 s. The 628 `zap` / `zap_hit` clips are unchanged
  (re-measured before and after: same numbers, same guard 36/0).
- **LessonStation tones** (`_tone`, same call sites and pitch ladder): 500 Hz
  and up now lands at 30% of the old pitch (700–1100 → 210–330 Hz, 1440 →
  432 Hz, 640 → 192 Hz), 30 ms raised-cosine onset, falling body + soft fifth,
  low-passed noise, 4 ms edge fade, peak normalised to **−25.0 dBFS** (−27.0
  for the low miss thump).
- **LessonStation solve chime**: notes one octave lower (261.63 / 329.63 /
  392.0), 32 ms onset (was 3.8 ms), soft fifth instead of the octave, peak
  **−25.0 dBFS**.
- HUD hit flash and the existing camera kick are untouched.

Sound after (`docs/qa/634/audio-after.log`, real buffers):

| Clip | Secs | Peak dBFS | RMS dBFS | K50 dBFS | Attack ms | First 10 ms under peak | Step under peak | < 500 Hz | > 2 kHz | > 4 kHz head | Clipped |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `pickup` (new) | 0.340 | −26.60 | −37.54 | −31.59 | 37.8 | −27.7 | −22.0 | 99.97% | 0.00% | 0.00% | 0 |
| `milestone` (new) | 0.520 | −27.00 | −37.49 | −32.26 | 33.7 | −26.1 | −19.0 | 99.96% | 0.00% | 0.00% | 0 |
| FunPass hit answer | 0.260 | −24.00 | −34.32 | −29.14 | 28.8 | −26.0 | −23.5 | 100.0% | 0.00% | 0.00% | 0 |
| Station correct 1000 | 0.160 | −25.00 | −34.25 | −30.39 | 25.9 | −22.1 | −21.1 | 100.0% | 0.00% | 0.00% | 0 |
| Station correct 800 / 1100 | 0.160 | −25.00 | −34.11 / −34.49 | −30.33 / −30.60 | 24.1 / 25.1 | −21.4 / −22.9 | −23.2 / −20.4 | 100.0% | 0% | 0% | 0 |
| Station deposit 810 / 1080 / 1440 | 0.180 | −25.00 | −34.32 / −34.50 / −34.47 | −30.22 / −30.31 / −30.21 | 23.9 / 24.2 / 26.3 | −21.5 / −23.1 / −22.3 | −23.0 / −20.4 / −18.0 | 99.86–100% | 0% | 0% | 0 |
| Station pickup 640 / miss 150 | 0.16 / 0.18 | −25.00 / −27.00 | −34.46 / −36.63 | −30.77 / −32.88 | 27.6 / 25.2 | −21.7 / −22.7 | −25.2 / −27.1 | 100.0% | 0% | 0% | 0 |
| Station solve chime | 0.780 | −25.00 | −35.98 | −30.83 | 181.0 | −25.0 | −19.8 | 100.0% | 0.00% | 0.00% | 0 |

Before → after, decibels (negative = quieter):

| Sound | Peak | K50 | Attack to 90% | First 10 ms under peak | Energy > 2 kHz | Step under peak |
|---|---|---|---|---|---|---|
| FunPass hit answer | −4.73 → −24.00 (**−19.27 dB**) | −5.51 → −29.14 (**−23.63 dB**) | 11.3 → 28.8 ms | −11.9 → −26.0 | 7.85% → 0.00% | +6.0 → −23.5 |
| Station correct 1000 | −5.58 → −25.00 (**−19.42 dB**) | −12.77 → −30.39 (−17.62 dB) | 1.2 → 25.9 ms | −4.3 → −22.1 | 0.03% → 0% | −7.2 → −21.1 |
| Station deposit 1440 | −5.24 → −25.00 (−19.76 dB) | −11.61 → −30.21 (−18.60 dB) | 1.3 → 26.3 ms | −4.6 → −22.3 | 0.07% → 0% | −5.0 → −18.0 |
| Station pickup 640 | −5.63 → −25.00 (−19.37 dB) | −13.66 → −30.77 (−17.11 dB) | 1.1 → 27.6 ms | −4.6 → −21.7 | 0.09% → 0% | −8.8 → −25.2 |
| Station miss 150 | −6.11 → −27.00 (−20.89 dB) | −15.69 → −32.88 (−17.19 dB) | 1.3 → 25.2 ms | −6.6 → −22.7 | 1.05% → 0% | −0.5 → −27.1 |
| Station solve chime | −11.39 → −25.00 (−13.61 dB) | −18.56 → −30.83 (−12.27 dB) | 154.3 → 181.0 ms | −8.0 → −25.0 | 0% → 0% | < 500 Hz 1.4% → 100% |
| FunPass pickup chime (played) | −13.56 → −17.03 (−3.47 dB) | −18.11 → −18.40 (buffer) | 124 ms | −26.2 | 0% | 0% |

Master peak and K50 on each moment (real buffers summed as the players sum
them):

| Moment | Before peak | After peak | Before K50 | After K50 |
|---|---|---|---|---|
| Hit: FunPass answer + `zap` + `zap_hit` | **−3.80 dBFS** | **−18.36 dBFS** | — | — |
| Pickup: pickup clip + shaded FunAudio chime | −13.56 dBFS | **−16.35 dBFS** | — | — |
| Milestone (new): `milestone` clip only (no chime plays) | — | **−27.00 dBFS** | — | — |
| Station correct answer | −5.58 dBFS | −25.00 dBFS | −12.77 | −30.39 |
| 628 guard busy moment (`hit+shot+coin`) | −18.59 dBFS | −18.59 dBFS (unchanged profile) | −27.16 | −27.16 |
| Synthetic worst case: `hit+shot+coin+pickup+milestone` all at once | — | **−15.81 dBFS** | −24.56 | — |

Correction (audit 635, must-fix 1): a milestone in the game plays **only** the
`milestone` clip, at −27.00 dBFS on the zone sound's effects player (0 dB bus,
−10 dB when the sound is ducked). The low FunAudio chime described earlier
never plays: `_play_chime` is called only from `pickup_answer` with
`CHIME_NOTES`, `CHIME_BIG_NOTES` or `CHIME_STREAK_NOTES`, never with
`MILESTONE_NOTES`, so the `MILESTONE_NOTES` pre-warm (`fun_pass.gd:229`) and
the `-3.0` gain branch (`fun_pass.gd:1086`) never run. The owner's decision:
the milestone stays one soft clip, no extra chime. The 48 kHz clip
`docs/qa/634/audio/634-after-milestone.wav` was re-rendered from the
`j634-after-milestone.wav` buffer alone (peak **−27.00 dBFS**; the mix line in
`godot/tools/audio/render_634_clips.mjs` was changed to match). Before this
fix it also mixed the unused `fun_chime_low` buffer at −3.0 dB and read
−17.84 dBFS, i.e. 9.2 dB louder than the game. No game code was changed by
this correction. The synthetic all-at-once row below uses the real `milestone`
clip and is unchanged.

The loudest moment in the game drops from **−3.8 dBFS** (a hit) to
**−15.8 dBFS** (the synthetic all-at-once sum); no real moment is louder than
before. The 20-shot burst guard is unchanged: peak −23.58 dBFS, 400 ms K
weighted −32.50 dBFS.

## 4. Frame cost (same three places as the 632 perf record)

Probe `godot/tools/qa/qa_634_juice.gd`: 1920x1050, D3D12, quality low, one
process, per place: 40 idle frames, then three pickups 0.38 s apart, five
`_on_zap` answers 0.15 s apart, one milestone take; it prints the mean/p95/max
frame time and the frame time at each event frame. Before = HEAD `0f27611`
probe run; after = this tree, same probe (`docs/qa/634/juice-*.log`). Cove has
no FunPass layer (it exists in meadow, grove and words only), so Cove measures
the HUD + audio part of the same effects: three `prize_flight` calls +
`sound.effect("pickup")`, then `pickup_milestone(5)` + `sound.effect("milestone")`.

| Place | Sample | Before mean / p95 / max ms, over 22.2 ms | After mean / p95 / max ms, over 22.2 ms | Event frames after | Event frames before |
|---|---|---|---|---|---|
| market | idle | 13.96 / 16.02 / 16.64, 0 | 18.34 / 21.09 / 22.41, 1 | — | — |
| market | 3 pickups | 14.14 / 16.09 / 18.47, 0 | 17.49 / 19.14 / 20.21, 0 | 18.55, 17.76, 17.26 | 14.19, 14.08, 14.49 |
| market | 5 hits | 13.92 / 16.08 / 16.37, 0 | 17.04 / 18.81 / 24.57, 1 | 16.46, 15.95, 17.25, 16.33, 16.93 | 14.02, 13.25, 16.08, 14.88, 14.10 |
| market | milestone take | 13.97 / 16.24 / 18.46, 0 | 16.69 / 18.35 / 20.60, 0 | 17.86 | 11.98 |
| bridge | idle | 13.98 / 15.89 / 16.35, 0 | 16.52 / 17.70 / 18.16, 0 | — | — |
| bridge | 3 pickups | 15.04 / 16.91 / 17.38, 0 | 17.07 / 21.97 / 24.49, 6 | 17.54, 18.11, 16.94 | 14.64, 14.82, 15.31 |
| bridge | 5 hits | 15.21 / 16.99 / 17.90, 0 | 16.19 / 17.61 / 18.11, 0 | 16.28, 17.04, 17.33, 15.86, 16.38 | 14.72, 17.53, 15.64, 15.53, 15.51 |
| bridge | milestone take | 17.76 / 19.53 / 20.62, 0 | 16.35 / 17.83 / 18.34, 0 | 16.49 | 18.48 |
| cove | idle | 16.65 / 16.91 / 17.01, 0 | 15.20 / 16.54 / 16.89, 0 | — | — |
| cove | 3 HUD flights + pickup clip | 16.65 / 16.93 / 17.14, 0 | 15.17 / 16.75 / 17.55, 0 | 15.07, 15.43, 15.18 | 16.40, 16.75, 16.40 |
| cove | milestone pulse + clip | 16.47 / 17.11 / 17.47, 0 | 14.57 / 17.46 / 18.09, 0 | 15.49 | 16.30 |

Reading, honestly (numbers corrected by audit 635, must-fix 2; there is no
"delta ≤ 0.2 ms" claim any more — it was not measured):
- The machine's present pacing moved between the before and after sessions:
  idle mean market 13.96 → 18.34 ms (+4.38), bridge 13.98 → 16.52 ms (+2.54),
  cove 16.65 → 15.20 ms (−1.45). The before and after idle means differ by
  **1.5–4.4 ms**, so absolute frame time, or a sub-millisecond before/after
  difference, cannot be read from these two runs.
- Within the clean after run, the **event frames are 15.86–18.55 ms** (market
  15.95–18.55 against idle mean 18.34; bridge 15.86–18.11 against 16.52; cove
  15.07–15.49 against 15.20). The **bridge take event frame at 18.11 ms is
  +1.59 ms over its own idle mean 16.52 ms**. The event frames sit inside the
  run's own frame-time spread, and no event frame is the run's slowest frame.
- **No event frame is over 22.2 ms** in the clean after run (the 45 fps floor).
  **8 non-event frames of 871 are over 22.2 ms, max 24.57 ms** (market idle 1,
  max 22.41; market hit 1, max 24.57; bridge take 6, max 24.49). The floor
  still holds. The 24.57 ms frame is a non-event frame in the market hit sample
  whose idle p95 was already 21.09 ms.
- **Nothing here shows a frame cost from the juice.** All new work is one cached
  sound clip start, one HUD badge drawn only on a milestone, and two extra
  `maxf` in `prize_flight`. Nothing new is created per event. A
  sub-millisecond delta is not measured here and would need a before/after run
  at the same idle pacing.
- One honest note: the first after run (`juice-after.log`) showed a 39.5 ms
  frame at the market milestone and later spikes; the cause was the probe's own
  `print("J634_MILESTONE …")` on the take frame (stdout capture, known from
  343). The print is now behind `STARLIGHT_QA_LOG_TOUCH=1`; the rerun
  (`juice-after2.log`) is clean and is the table above.
- Before/after stills are in `docs/qa/634/stills/` (`before|after-market-*`,
  `after-cove-hud-milestone.png`), all 1920x1050.

## 5. What was rejected, and why

- **A new pickup sound as a bright "ding"/"coin"**: rejected; the 628 lesson
  was that more treble or a faster onset reads as sharp. A low warm falling
  "bloop" was chosen and the old chime was turned down instead of adding a
  second bright voice.
- **A screen, popup counter, or progress bar for the pass milestone**: rejected
  by the brief (no new screen or menu); the chip ring + one short star line is
  the whole reaction.
- **Changing the station's reward, its completion condition or any count**:
  out of scope; only the sound shape was changed.
- **A new particle system for the milestone**: rejected; the HUD ring and the
  chip bump use the existing draw path, so the cost stays zero-node.
- **Leaving the FunPass 760 Hz answer in place and only softening the 628
  pair again**: rejected; the 760 Hz blip was 21 dB louder than the pair and
  carried the treble — softening the pair while leaving it would have changed
  nothing audible on a hit.
- **Lowering the 628 hit/miss peaks further**: rejected; they were already
  measured at −25.6 / −34.6 dBFS and the 492 guard pins them.

## 6. Checks

All exit 0, run one at a time on the final tree (`docs/qa/634/guards/summary.txt`, logs beside it):

| Check | Result |
|---|---|
| `qa_492_hit_miss_guard.gd` (headless) | **36 / 0**; 628 pair numbers identical before/after (hit −25.60, miss −34.60, played hit −23.58, burst −23.58 / K400 −32.50, busy −18.59) |
| `qa_611_windperch` (headless) | 40 / 0 |
| `qa_490_hub_guard` (headless) | 39 / 0 |
| `island_hours_smoke` (headless) | 290 PASS / 0 FAIL, `0 failure(s)` |
| `qa_327_reach` (headless) | 128 / 0 |
| `qa_feel` (window) | 13 / 0 |
| `qa_579_aim_quest_objects` (window) | 21 / 0 |
| `qa_579_vines_pointer` (window) | 12 / 0 |
| `qa_599_closing_card` (window) | 23 / 0 |
| `qa_599_desktop_menus` (window) | 23 / 0 |
| `qa_541_cam_occluders` (window) | 11 / 0 |
| `qa_372_market_check` (window) | 94 / 0 |
| `qa_553_d29_star_seed` (headless) | 19 / 0 |
| `qa_623d_pickups` (window) | 1 / 0 |
| `qa_meadow_route` (headless) | 39 / 0 |
| `qa_634_audio.gd` before / after | exit 0, buffers in `docs/qa/634/audio-before.log`, `audio-after.log` |
| `qa_634_juice.gd` before / after | before: market + bridge + cove (`juice-before.log`, `juice-before-cove.log`, exit 0 except the first run's cove-stage assert before the probe learned Cove has no FunPass — fixed); after: 9 checks / 0 failures, exit 0 (`juice-after2.log`) |
| D3D12 windowed boot, Dummy audio (`--rendering-driver d3d12 --resolution 1280x720 --audio-driver Dummy --quit-after 360`) | exit 0; `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`; `OPENING_LAMP build id=meadow made=true`; 0 `ERROR` lines; no leak warning (`boot_d3d12_dummy.log`) |
| D3D12 windowed boot, real audio driver (`--audio-driver WASAPI`) | exit 0; same D3D12 adapter line; `OPENING_LAMP ... made=true`; 0 `ERROR` lines; no leak warning (`boot_d3d12_wasapi.log`). This proves the device opened, not that sound came out |

Stills checked by eye: `after-market-pickup-take.png` (orb flash/burst and a star in flight), `after-market-milestone.png` (top-right chip `✦ 1`, wide gold ring, `✦ 5!` badge under it), `before-market-pickup-take.png` and `before-market-milestone.png` (same spots, no ring or badge), `after-market-pickup-counter.png`, `after-market-hit.png`, `after-cove-hud-milestone.png` (Cove chip after a HUD flight, `✦ 3`).

## 7. Not proven

- **No person has seen or heard it.** No ear check on any of the 9 clips in
  `docs/qa/634/audio/`; kidseib2 has not judged whether the new soft low
  answer and arrival are pleasant, only that they are far quieter, slower and
  free of treble in the buffer measurements.
- **No hand play.** The probe drives pickups and `_on_zap` directly and reads
  frame time; it is not a player walking the route with a mouse, gamepad or
  touch.
- **No ROG Ally run.** Frame cost was measured on this AMD Radeon Graphics
  iGPU desktop at 1920x1050 D3D12; not on Ally Z1 Extreme hardware.
- **The full 124-entry gate was not re-run.** Ran the fast guards listed above
  plus `qa_492_hit_miss_guard` and `qa_feel`, `island_hours`, the juice/audio
  probes, and the two boots; the full suite (`qa.ps1`) and a Windows export
  were not run.
- **No WASAPI listening.** A boot with the real audio driver only proves the
  device opened.
- The milestone fires on `taken_count % 5` of the visit tally, which includes
  pickups already saved from earlier visits; so a returning child can get the
  pulse on their first new pickup if their saved count was 4 mod 5. Not
  observed in a playthrough; stated as a known behaviour.
- The synthetic `hit+shot+coin+pickup+milestone` sum is a worst-case arithmetic
  mix, not one real frame; the real moments are the rows above it.

## 8. Commands used

```
GODOT="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
# sound dump before / after (headless)
"$GODOT" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_634_audio.gd -- "$PWD/godot/build/qa/634/<tag>-audio" <tag>
# frame cost + stills at 1920x1050 (D3D12)
"$GODOT" --audio-driver Dummy --rendering-driver d3d12 --resolution 1920x1050 --qa-no-focus-pause --path godot --script res://tools/qa/qa_634_juice.gd -- "$PWD/godot/build/qa/634/<tag>-shots" --tag=<tag>
# 48 kHz clips for listening
"$FREEBUFF_BUN" godot/tools/audio/render_634_clips.mjs godot/build/qa/634/before-audio godot/build/qa/634/after-audio docs/qa/634/audio
# guards, hit/miss guard, boots
bash godot/build/qa/634-guards.sh
"$GODOT" --path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver Dummy  --quit-after 360
"$GODOT" --path godot --rendering-driver d3d12 --resolution 1280x720 --audio-driver WASAPI --quit-after 360
```

## 9. Files changed

- `godot/world/adventure/adventure_sound.gd` — new `pickup` and `milestone`
  clips (`_soft_clip`, `_milestone_clip`), `adventure_sound` group.
- `godot/world/fun_pass.gd` — `milestone` signal, `_zap_tick_stream()` soft hit
  answer, quieter chime with a smaller octave harmonic, pickup clip on take,
  milestone every 5.
- `godot/world/adventure/island_runtime.gd` — forwards `milestone`.
- `godot/world/meadow.gd` — `_on_fun_milestone` (HUD pulse + sound, opt-in log).
- `godot/ui/hud.gd` — chip pre-bump, shorter star flight, `pickup_milestone`
  ring and badge.
- `godot/world/adventure/lesson_station.gd` — soft `_tone` and solve chime.
- `godot/tools/qa/qa_634_juice.gd`, `godot/tools/qa/qa_634_audio.gd`,
  `godot/tools/audio/render_634_clips.mjs` — evidence probes and clip renderer.
- `docs/qa/634-loop-juice.md`, `docs/qa/634/`.
