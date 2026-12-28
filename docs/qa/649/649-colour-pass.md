# 649 - colour pass: each island gets its own air and its own palette

- Repo `C:/Users/error/freebuff/projects/StarlightHollow`, branch `godot-development`, base `12500cd` (648 audit; docs only on top of `d63b285`).
- Turn: 28 December 2026. Part A doc fixes (648 notes/record) committed as `d63b285` before this pass.
- No new assets, no new systems, no geometry, layout or collision change, no new shader, no probe edit, no VERSION bump, no export, no full suite (as asked).

## What changed (2 files)

1. `godot/world/adventure/island_runtime.gd`
   - `ZONE_LIGHT` (the 213 table) now has one block for each of the five places: `meadow` (the hub, what a player calls the Cove), `grove`, `falls`, `peaks`, `words`. The old `words` dusk-only rule is replaced by the same block for every hour (the `hours` key is still supported by the code, no zone uses it now).
   - `apply_zone_light()` keeps its existing two steps (ambient lerp toward the hour ambience by `ambient_warmth`, ambient energy × `ambient_energy`), then adds `ambient_color` lerp and calls the new `_apply_zone_air()`, which lerps the fog light colour, the sky top and horizon colours and the sun light colour toward the zone's colour, scales the sun energy, optionally sets the sun angle (the cool SkyFill follows it) and scales the fog density, clamped to `RenderStyle.fog_ceiling_for()` so the look ceiling can never be crossed.
   - Every call prints one `ZONE_AIR zone=… fog=… fog_density=… ambient=… ambient_e=… sky_top=… sky_horizon=… sun=… sun_e=… sun_rot=…` line. These lines are the evidence in `docs/qa/649/logs/`.
   - It runs once on every island entry and on every hourglass turn (not per frame). The hour's own values are the starting point, so the hourglass still moves the light; the place keeps its hue.
2. `godot/world/adventure/content.json` - the palettes of the five zones (`palette` block of `meadow`, `grove`, `falls`, `peaks`, `words`). Written by `docs/qa/649/scripts/palettes_649.ts`; 67 palette values changed, all inside `.zones.<zone>.palette.*` (meadow 12, grove 14, falls 14, peaks 14, words 13); no value outside the palettes changed. The raw line diff is larger (79+/77-) because the script re-serialized the file (for example `0.0` -> `0`, a long decimal shortened, arrays split across lines); those are format changes with no meaning change. These values drive the island terrain shader (`grassA/grassB/grassC`, `edge` rim), the ridge/foliage colours (`leaf`, `leafAlt`), `trunk`, `crystal`, `accent`, and the hub's `_set_sky` pre-hour palette.

Not touched: the hero, the Star Tree, the lanterns and their glow materials, the HUD, the reticle, the campfire/berry materials, all geometry and collision, any probe, `RenderStyle` (exposure stays at the shared 0.96 Forward+ / 0.86 GL base because `tests/art_style_smoke.gd` pins it), the fog ceiling.

## The values (the table for the next pass)

### A. Zone air (`ZONE_LIGHT` in `island_runtime.gd`): the input numbers

| zone | ambient_energy | ambient_warmth | ambient_color / mix | fog_color / mix | fog_density_mul | sky_top | sky_horizon / mix | sun_color / mix | sun_energy_mul | sun_angle |
|---|---|---|---|---|---|---|---|---|---|---|
| meadow (Cove hub) | 1.08 | 0.00 | `#fff0d6` / 0.60 | `#e8f6ff` / 0.60 | - | `#4aa6e0` | `#ffedc4` / 0.70 | `#ffeeae` / 0.70 | 1.12 | - (hour's) |
| grove | 0.62 | 0.55 | `#2e5a44` / 0.60 | `#cfe8c8` / 0.60 | 1.25 | `#2c6e58` | `#b9d9a0` / 0.72 | `#ffd68a` / 0.70 | 0.82 | [-38, -22] |
| falls | 1.15 | 0.00 | `#d4f4ff` / 0.45 | `#f4fbff` / 0.80 | - | `#2fa6d6` | `#eafcff` / 0.72 | `#f6fdff` / 0.60 | 1.12 | [-34, -100] |
| peaks | 1.15 | 0.00 | `#9fabff` / 0.80 | `#dfe6ff` / 0.80 | - | `#4f63c8` | `#e4ebff` / 0.78 | `#e6efff` / 0.80 | 0.86 | [-42, -35] |
| words | 1.60 | 0.95 | `#ffe2b0` / 0.55 | `#ffe9c4` / 0.70 | - | `#b07840` | `#fff4dc` / 0.80 | `#ffd489` / 0.85 | 1.45 | [-24, -28] |

(no zone key light: `key_energy` 0 everywhere; `hours` not set anywhere; "hot" = no change from the hour)

### B. Measured result on the dev tree at 1200x690 (`QA649_LOOK` / `ZONE_AIR` lines)

| zone (hour_start) | fog | fog_density | ambient | ambient_e | sky_top | sky_horizon | sun | sun_e | sun_rot | exposure |
|---|---|---|---|---|---|---|---|---|---|---|
| meadow (dawn) before | f6ddc5 | 0.000665 | f8d9c1 | 0.550 | 5986a7 | ffd7ef | ffb56e | 0.78 | (-18, -50) | 0.960 |
| meadow (dawn) after | eeece8 | 0.000665 | fce7cd | 0.594 | 4f9ccf | ffe6d1 | ffdd9b | 0.87 | (-18, -50) | 0.960 |
| grove (green-noon) before | e9eed9 | 0.000418 | e1f2df | 0.540 | 508cb5 | e8f7e4 | fff6d6 | 0.95 | (-64, -22) | 0.960 |
| grove (green-noon) after | d9eacf | 0.000523 | 769780 | 0.335 | 367672 | c6e1b3 | ffe0a1 | 0.78 | (-38, -22) | 0.960 |
| falls (mist) before | e5e7dc | 0.001425 | d6e8e9 | 0.580 | 4f778d | dce1ea | fff0ce | 0.62 | (-22, -100) | 0.960 |
| falls (mist) after | f1f7f8 | 0.001425 | d5eef3 | 0.667 | 3899c2 | e6f4f9 | faf8eb | 0.69 | (-34, -100) | 0.960 |
| peaks (golden) before | ffd9aa | 0.000855 | f7d3aa | 0.500 | 755983 | ffc27a | ffa852 | 0.74 | (-10, -35) | 0.960 |
| peaks (golden) after | e5e3ee | 0.000855 | b1b3ee | 0.575 | 5761b9 | eae2e2 | ebe1dc | 0.64 | (-42, -35) | 0.960 |
| words (dusk) before | dbacac | 0.001140 | a78bb8 | 0.160 | 34315d | ff9e8a | ff8d6a | 0.55 | (-3, -28) | 0.960 |
| words (dusk) after | f4d7bd | 0.001140 | d8bbb4 | 0.640 | 976a46 | ffe3cc | ffc984 | 0.80 | (-24, -28) | 0.960 |

Fallback fill is unchanged (`#9fc4e8`, energy 0.09 on Forward+). Fog density stays at or under the 0.0015 Forward+ ceiling in every zone (grove 0.000523 is the only density that moved; it is clamped to the ceiling for any hour).

### C. Zone palettes (`content.json`), before → after (hex)

| zone | grassA | grassB | grassC | edge | trunk | leaf | leafAlt | crystal | accent | skyTop | skyBottom | fog | ambient | sun |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| meadow | #82a96e→#e3c98e | #527d60→#c7a56b | #b8c78a→#f2e2b8 | #e6c789→#f6e8c6 | #a9744f→#9c7a52 | #59c76e→#3fbf9a | #86e08a→#8fe8c8 | #ffe08a→#9ffff0 | keep #ffd166 | keep #5cc4ff | #e9fbff→#fff0d2 | #d6f4ff→#e8f6ff | #cbe9ff→#fff0d6 | #fff7dd→#fff3c8 |
| grove | #6a986b→#2f7a4c | #4f7d59→#245f3d | #a7c98a→#7f9a4a | #d9c48d→#55703f | #8e5f3f→#5c4030 | #3fbf7a→#1f9a5c | #7bef9a→#9ab84a | #a8ffe0→#b8ffd0 | #7ef0c9→#ffcf6b | #54c8ff→#2c6e58 | #e8fff6→#b9d9a0 | #d2ffe9→#cfe8c8 | #c6ffe9→#2e5a44 | #f4ffe6→#ffd68a |
| falls | #7fa86b→#3f9a5a | #5c8759→#2c7a48 | #c6b27e→#86c97a | #e4cf98→#e9eff0 | #7d6a58→#5a4a3c | #49c9ae→#26a87c | #8ef0d2→#6fdca6 | #9fe6ff→#7fe8ee | #8fd6ff→#49d0d8 | #3fb6ff→#3aa8d8 | #e4fbff→#eafcff | #cdf0ff→#f4fbff | #c9f0ff→#d4f4ff | #f0fdff→#f6fdff |
| peaks | #7f9270→#b3bccb | #657a63→#8f9bb4 | #b3bfa0→#d8dfea | #e8cfa0→#e6ecf5 | #6f5f9c→#58607e | #8fd6ff→#6f8fb5 | #ffb3d9→#a7c6e0 | #ffd0f4→#d6ecff | #ffb3d9→#b9d4ff | #6a6eff→#4f63c8 | #ffd6ec→#e4ebff | #f2dbff→#dfe6ff | #e4d5ff→#aab6ff | #ffe9f6→#e6efff |
| words | #9bae6a→#d9c08a | #758c52→#b89a62 | #c9c78c→#efe0bc | #e9c08a→#f2e6c8 | #a9744f→#4a3628 | #ff9a76→#d9a24a | #ffc48f→#f0c878 | keep #ffe08a | #ffc46b→#ffb347 | #ffb479→#b07840 | #fff3dc→#fff4dc | #ffe9cf→#ffe9c4 | #ffe6c9→#ffe2b0 | #fff1cf→#ffd489 |

(`cove` and `hollow` palettes are unchanged.)

## What each island looks like now (judged from the 1200x690 stills)

- **Cove / hub (`meadow`, dawn)**: a bright, warm morning. Blue sky with a warm cream horizon, pale golden sun on the stalls and the Star Tree, teal-green round tree and palms, a sea-green water tone at the pond (the water shader already had the teal/blue-green defaults), dark ink signs. The hero's teal and brown read clearly. The hub's own ground stays its green grass with the sand path: the hub floor is drawn from its own ground texture shader, which has a brightness knob only (no colour knob) and was not changed.
- **Grove (green-noon)**: the deep one. The sky is a muted deep teal-green, the ground is dark emerald, olive trees, dark earth paths, the light is honey-gold at a lower sun (-38) and the ambient is less than half the shared value, so the shadows and the path are noticeably darker. Clearly the darkest and most enclosed of the five.
- **Falls (mist)**: bright and wet. A turquoise-blue sky with white mist, the moss is a saturated cool green, the stepping stones and posts are near white, the light is high and pale. Cooler than the Grove and much brighter than the Peaks.
- **Peaks (golden hour start, cold air)**: cold and clean. Blue-violet sky, pale blue-grey stone ground, cold pale light at a high angle (-42), frost-blue pines. The pink crystal clusters still keep their baked pink (they are GLB vertex colour, not a palette material) and the berry stays warm; those are the only warm notes left there.
- **Words (dusk start, amber air)**: a parchment storybook page. Tan and cream ground, amber-gold light on the arch and the sign, a warm amber-brown sky with a cream horizon, dark ink-brown trunks and amber trees. Quiet and warm.

## Proof: before/after still pairs (same script, same camera)

Script `docs/qa/649/scripts/qa_649_island_stills.gd` (a new probe in docs; no game probe touched). It boots once, hides the HUD, travels to each zone directly, stands the child at the zone's spawn facing its centre, waits for the island and the handover splash to settle, makes the child's chase camera current and saves the frame after 45 frames. Same script, same numbers before and after; the camera position is in the file name.

| zone | before | after | camera (x, y, z) |
|---|---|---|---|
| meadow | `stills/before-meadow-px0.9_py2.5_pz34.0.png` | `stills/after-meadow-px0.9_py2.5_pz34.0.png` | (0.85, 2.50, 34.00) |
| grove | `stills/before-grove-px0.9_py3.2_pz36.0.png` | `stills/after-grove-px0.9_py3.2_pz36.0.png` | (0.85, 3.17, 36.00) |
| falls | `stills/before-falls-px0.9_py3.6_pz36.0.png` | `stills/after-falls-px0.9_py3.6_pz36.0.png` | (0.85, 3.63, 36.00) |
| peaks | `stills/before-peaks-px0.9_py2.3_pz36.0.png` | `stills/after-peaks-px0.9_py2.3_pz36.0.png` | (0.85, 2.28, 36.00) |
| words | `stills/before-words-px0.9_py3.4_pz36.0.png` | `stills/after-words-px0.9_py3.4_pz36.0.png` | (0.85, 3.39, 36.00) |

Both sets at a real 1200x690 window (D3D12, `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`, `START_WINDOW skipped=qa window=1200x690`), 18 checks / 0 failures each run; logs `docs/qa/649/logs/before-stills.log`, `after1-stills.log`. One refinement round was made between the first and the second after-shot (meadow warmer light and horizon, grove ambient 0.66→0.62 and mix 0.55→0.60, falls sky top 0x3aa8d8→0x2fa6d6, peaks ambient `#aab6ff`/0.70→`#9fabff`/0.80); the after files are from the final round.

## The 15 standard stills, re-shot at 1200x690 on the dev tree (`docs/qa/649/stills-15/`)

- 9 windowed boot stills from the game's own `--qa-build-170` boot probe (D3D12, 1200x690, 38 checks / 0 failures, 41 s, `window=(1200, 690)`): `170-01 .. 170-09` (meadow pads sign, sun wheel air, falls wide, words dusk, words night, meadow arrival, market path, market close, bridge lantern lit).
- 2 GL title stills from `--qa-start294 --qa-tag=gl` (opengl3 / gl_compatibility, 1200x690, exit 0, 71 s): `start-picture.png`, `control.png`.
- 4 ending stills from `qa_644_ending_stills.gd` (D3D12, 1200x690, 12 checks / 0 failures, 56 s): `644-ending-card.png`, `644-ending-star.png`, `644-ending-moss.png`, `644-ending-title.png`.
- All 15 are dev-tree captures, not from a packed EXE (no export this turn). They are the same 15 names and set as the 11.115 seal.

## Smoke check (dev tree, 1200x690 windowed where windowed; `docs/qa/649/logs/smoke-console.txt`)

| check | mode | result | note |
|---|---|---|---|
| boots: game `--qa-build-170` | headless | exit 0, 37 / 0, 28 s | `BUILD170_EXPORT ok=true` |
| boots: game `--qa-build-170` | windowed 1200x690 | exit 0, 38 / 0, 41 s | `window=(1200, 690)`, 9 stills |
| boots: GL fallback title (`--qa-start294`) | windowed 1200x690 | exit 0, 71 s | `START294 summary tag=gl first_frame_ms=35590 … mean_dt_ms=42.59` |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 / 0, exit 0 | no SCRIPT ERROR |
| `island_hours_smoke` | headless | 290 / 0 (290 PASS lines), exit 0 | no SCRIPT ERROR |
| `qa_third_person` | headless | 54 / 0, exit 0 | |
| `qa_third_person` | windowed 1200x690 | 56 / 0, exit 0, 43 s | `ASSIST band third=0.92 first=0.96`, `AIM283 gap=0.17258 rad` |
| `qa_opening_loop` run 1 | windowed 1200x690 | 37 / 1, exit 1, 126 s | destinations visible (343,87) / (344,88), Honey caption ok; only failure `PAYOFF_FRAME max=24.21 over_budget=2 over=[24.2, 22.9] samples=631` |
| `qa_opening_loop` run 2 | windowed 1200x690 | 37 / 1, exit 1, 126 s | same checks pass; only failure `PAYOFF_FRAME max=22.40 over_budget=1 over=[22.4] samples=631` |
| `qa_644_ending_stills` | windowed 1200x690 | 12 / 0, exit 0, 56 s | 4 ending stills |

## Frames: did the colour cost anything?

- Baseline: the 11.115 source itself (the sealed clone `build/starlight-build-11.115/godot`, VERSION `godot-alpha.11.115`), same dev-tree command, 1200x690: `PAYOFF_FRAME max=23.70 over_budget=1 over=[23.7] samples=631` (`logs/baseline-11.115-opening_loop.log`; that baseline run was cut short by a tool time limit after the PAYOFF_FRAME line, so it has no check summary).
- After this change, 1200x690, two runs: **24.21 ms (2 frames over) and 22.40 ms (1 frame over)** - mean 23.3 ms. The dev tree itself reads 22.4-24.2 ms with the same probe on both trees (11.114's dev-tree reading was 23.32 ms / 2 over; the packed 11.115 EXE read 21.35 ms / 0 over).
- So the change shows no measurable frame cost (after mean 23.3 ms vs 23.70 ms baseline on the same dev tree, inside the run-to-run spread). It also adds no per-frame work: the air is applied once on entry or hour turn. Nothing was backed out for frames.
- The dev tree is over the 22.2 ms ceiling by 0.2-2 ms before and after, exactly as it was on the 11.115 dev tree. The packed EXE number is not available this turn (no export).

## Tried and backed out

- Nothing was backed in and then out. Decided against and not done: per-zone exposure (the shared baseline is pinned by `tests/art_style_smoke.gd`); a colour uniform on the hub ground shader (the existing shader has a brightness knob only; no shader edits this turn), so the hub floor stays green grass with sand paths; tinting the Peaks crystals (they are baked pink in the GLB vertex colour, not a palette material); a `key` light in any zone (left at 0).

## Not proven

- No export and no packed-EXE probe this turn (as asked): the 15 stills and all smoke numbers are dev-tree runs (`--path godot`). The packed 11.115 read 21.35 ms payoff at 1200x690; the packed build of this change was not made.
- No full suite. The look probes and other suite entries that read the environment were not run; the two affected pins were checked only by reading `tests/art_style_smoke.gd` (fog ceiling, exposure) and `tests/prompt_contrast_smoke.gd` (palette contrast, badge is 87.5 % opaque, palette values are mid-tones).
- No human play, no pad/touch hardware, no handheld FPS.
- Judge of the look: only these stills at 1200x690 from one camera per island. The other hours (after an hourglass turn) were not shot; the air applies at every hour on the hour's own values, but no still was taken to prove it looks right at, say, Grove at night or Peaks at mist.
- Peaks crystals stay pink; the hub floor stays green; the Words "ink-dark accents" are the dark trunks and the existing ink signs, not a new prop tint.
- HUD, reticle and caption readability over the four re-coloured islands (grove, falls, peaks, words) is not shown by any still: the island stills and the 170 stills hide the HUD by design. It was checked on the hub ending stills and in the HUD code only (the reticle draws its own dark ink backing; no HUD code or colour changed in `d0222ce`).
- Only the final after log and stills are saved. The one refinement round between the first and the second after-shot is not evidenced by a saved log or still.
- These record fixes (meadow `trunk`/`crystal`, 67 changed palette values, the 71 s GL run, the two limits above) were made after the 649 audit (`8bbac23`, `docs/qa/649-audit.md`). No value in the game changed.
