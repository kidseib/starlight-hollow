# 649 audit - read-only look audit of the colour pass

- Repo `C:/Users/error/freebuff/projects/StarlightHollow`, branch `godot-development`, HEAD `d0222ce`.
- Both commits pulled and present: `d63b285` (648 doc fixes) and `d0222ce` (colour pass). Tracked tree is clean; only the old untracked `godot/tools/qa/qa_*.gd.uid` files remain.
- Read-only: no game code, probe, VERSION, export or full suite touched. This file is the only file written.
- Verdict: **GO**.
- Three record errors found (all documentation, none changes code or readability): section 5.

## 1. The change does what it claims and nothing more

Holds.

- `git diff d0222ce^ d0222ce --name-only` has two code files only: `godot/world/adventure/island_runtime.gd` and `godot/world/adventure/content.json`; all other files are under `docs/qa/649/`.
- `ZONE_LIGHT` (`island_runtime.gd:166`) now has one block per place: `meadow`, `grove`, `falls`, `peaks`, `words`.
- `_apply_zone_air()` (`island_runtime.gd:1469`) lerps fog colour, sky top/horizon (+ `ground_horizon_color`), and sun colour toward the zone colour, scales sun energy, sets sun angle + refills `SkyFill`, and clamps fog density to `RenderStyle.fog_ceiling_for()`. It is called from `apply_zone_light()` (`island_runtime.gd:1437`); the `ZONE_AIR` print is at `island_runtime.gd:1492`.
- Not per frame: `apply_zone_light()` is called only from `island_hour.gd:177` inside `apply_hour()`. `apply_hour()` runs on island entry (`island_hour.gd:81`, from `enter()`) and on an hourglass turn (`island_hour.gd:211`, `_cycle()`), plus event paths (`zone_lantern.gd:334` after relight, `meadow.gd:5191` after the story tree wakes, `set_zone_light()` for the QA control). No `_process` call.
- Hour values are reset before the zone air each time (`island_hour.gd:110-176` sets sky/ambient/fog/sun from the hour), so the lerps do not compound. The old `words` `hours: ["dusk"]` rule is removed; the `hours` key is still supported at `island_runtime.gd:1423-1428`, and no zone uses it.
- No geometry, collision, layout, probe, shader, exposure or `RenderStyle` change: the two code diffs touch only the `ZONE_LIGHT` table, `apply_zone_light()`, and the new `_apply_zone_air()`. Exposure prints `0.960` in every `QA649_LOOK` line before and after.
- Hero, Star Tree and lantern materials: no material code is changed; `explorer.gd` has no palette read; the Star Tree is built with its own fixed materials (`meadow_world.gd:696-726`, `#ffe4a0` star, vertex-colour leaves); `StageDressing._warm_materials()` skips emissive parts, so lantern glows keep their colour (`stage_dressing.gd:47-56`).
  - Note (not a gap in the code): two palette-driven side effects change with the new palette values. `meadow.gd:4937-4938` colours the five ending-bloom orbs from each island's `palette.accent` (grove/falls/peaks/words accents changed), and `StageDressing.sweep()` (`island_runtime.gd:388`) pulls non-emissive imported stage material toward `edge`/`grassB`. The record does not list these two readers of the palette; they are not the hero, Star Tree or lantern materials.
- `content.json` deep diff (parsed before/after): 67 changed values, all inside `.zones.<zone>.palette.*`; **0** changes outside the palette. `cove` and `hollow` palettes are unchanged.

## 2. The five places are different from each other

Holds. I looked at all 10 files in `docs/qa/649/stills/` (all 1200x690, same camera numbers in names and in `QA649_LOOK`).

- **meadow / Cove** (`before/after-meadow-px0.9_py2.5_pz34.0.png`, dawn): the purple-pink sky becomes a clear blue with a warm cream horizon; the light turns pale gold. The hub floor stays green grass with sand paths. Reads as a warm coastal morning.
- **grove** (`before/after-grove-px0.9_py3.2_pz36.0.png`, green-noon): blue-sky noon becomes a muted deep teal-green sky, dark emerald ground, honey-gold low sun; shadows and paths are much darker. Clearly the darkest place.
- **falls** (`before/after-falls-px0.9_py3.6_pz36.0.png`, mist): grey-gold haze becomes a bright turquoise-blue sky, saturated cool green moss, near-white stones and white mist. Reads bright and wet.
- **peaks** (`before/after-peaks-px0.9_py2.3_pz36.0.png`, golden): the warm sunset becomes a cold blue-violet sky, pale lavender-grey stone ground, frost-blue pines; only the crystals (still pink and pale blue) and lanterns stay warm.
- **words** (`before/after-words-px0.9_py3.4_pz36.0.png`, dusk): the dark violet-pink dusk becomes a parchment tan/cream ground with an amber-brown sky, cream horizon and amber-gold light. Reads as parchment and amber.

No two stills look the same. All five match their brief.

## 3. The game still looks like one game

Holds. I looked at all 15 files in `docs/qa/649/stills-15/` (all 1200x690).

- The 9 `170-*` stills (meadow, falls, words) keep the same painterly style, soft shapes and dark ink signs. Nothing looks washed out: the hub green with cream sand paths, the falls turquoise mist, and the words amber light all keep clear dark signs and readable characters.
- The 2 GL title stills (`start-picture.png`, `control.png`) and the 4 ending stills (`644-ending-*.png`) are unchanged in style. The warm amber Words stills (dusk and night) sit next to the green hub stills without looking out of place.
- No rendering defect seen (no black, blown highlights, or broken sky).

## 4. Readability is not hurt

Holds, with one visual limit and one island closest to a problem.

- **Character against ground and sky**: the hero (dark teal coat, cream hat, orange star, dark ink outline) reads clearly in all five after stills and in the 170 stills.
  - **Closest to a problem: Grove.** Its ambient energy is the lowest (0.335) and its ground and paths are dark emerald/dark earth. The hero's dark coat and boots sit closest to that ground. The cream hat, orange star and ink outline still keep the figure readable; I do not call it a problem.
- **Reticle and aim dot**: the 5 after island stills and the 9 `170-*` stills hide the HUD by design (`docs/qa/649/scripts/qa_649_island_stills.gd` sets `game.hud.visible = false`; `godot/world/qa_170_build.gd:111-114` does the same), so no after island still shows the reticle. The 4 ending stills do show it: in `644-ending-moss.png` and `644-ending-star.png` the third-person reticle is visible at the screen centre over the Star Tree trunk and eye. It draws its own dark ink backing (`hud.gd:751`: `draw_circle(center, 10.0, ink, ...)`), and no HUD or reticle code or colour changed in `d0222ce`, so its visibility does not depend on the new air colours.
- **HUD and captions**: visible only in the ending stills (hub). In `644-ending-star.png` the task card "SUNBEAM MEADOW / Visit Letterleaf Grove" is cream on dark navy and readable. In `644-ending-moss.png` the caption band ("I came. You kept a light on for me.") and the controls hint are readable on the hub green.
- **Limit**: no still shows the reticle, HUD or a caption over the four re-coloured island skies/grounds (grove, falls, peaks, words). This is not proven visually; it is covered only by the ink backing and by the fact that no HUD code changed.

## 5. The record matches reality

Mostly holds. Counts, zone-air table and measured table match; three record errors found, all documentation, none blocks.

**Zone air table (section A) vs `island_runtime.gd:166-239`**: matches for all five zones (ambient_energy, ambient_warmth, ambient_color/mix, fog_color/mix, fog_density_mul, sky_top, sky_horizon, sky_mix, sun_color/mix, sun_energy_mul, sun_angle; no `hours`, `key_energy` 0 everywhere).

**Measured table (section B) vs `after1-stills.log` / `before-stills.log`**: matches line for line, e.g. `ZONE_AIR zone=grove fog=d9eacf fog_density=0.000523 ambient=769780 ambient_e=0.335 sky_top=367672 sky_horizon=c6e1b3 sun=ffe0a1 sun_e=0.78 sun_rot=(-38, -22)` and `QA649_LOOK island=grove ... exp=0.960 ... fill=9fc4e8 fill_e=0.09 key=- key_e=0.00`. Before rows match the second set of `QA649_LOOK` lines in `before-stills.log` (no `ZONE_AIR` line there; only `ZONE_LIGHT zone=words ambient=0.160 warmth=0.85 key=0`, the old rule). Fallback fill is unchanged (`9fc4e8`, 0.09).

**Palette table (section C) vs `content.json`**: 4 of 5 rows match exactly. Errors:
1. **Meadow row wrong for two keys**: the record marks `trunk` "keep #9c7a52" and `crystal` "keep #9ffff0". Both changed: `trunk` `#a9744f -> #9c7a52`, `crystal` `#ffe08a -> #9ffff0`. Only `skyTop` and `accent` are kept in meadow.
2. **"the diff is 78 changed colour values only"** (line 14) is wrong: the parsed diff has **67** changed colour values (meadow 12, grove 14, falls 14, peaks 14, words 13). The raw line diff is 79+/77- also because `JSON.stringify` in `palettes_649.ts` re-serialized the file (e.g. `0.0 -> 0`, `-0.853691406250 -> -0.85369140625`, arrays split across lines). The meaning is unchanged (0 non-palette semantic diffs), but "no other content changed" is true only for meaning, not for the raw diff.

**Smoke counts vs saved logs**:
- boots headless 37/0: `boot-headless.log` 37 PASS, `BUILD170_EXPORT ok=true checks=37 failures=0`; `smoke-console.txt` exit=0 sec=28. ✓
- boots windowed 38/0: `boot-window.log` 38 PASS, `checks=38 failures=0`, `START_WINDOW skipped=runner sized it window=1200x690 project=(1280, 720)`; exit=0 sec=41. ✓
- `hit_miss` 36/0: 36 `HITMISS492 PASS` lines, `Hit/miss sound guard: 36 check(s), 0 failure(s)`, exit=0, stderr_errors=0. ✓
- `island_hours` 290/0: 290 `PASS` lines, `Island hours smoke: 0 failure(s)`, exit=0. ✓
- `qa_third_person` 54/0 headless (`QA qa_third_person: 54 check(s), 0 failure(s), 30 s`, exit=0) and 56/0 windowed (`56 check(s), 0 failure(s), 43 s`, exit=0). ✓
- `qa_opening_loop` 37/1 twice: both logs have 36 `PASS` lines + `ERROR: FAIL: The lit payoff has no frame over budget (max 24.2 ms)` (run 2: max 22.4 ms), summary `QA qa_opening_loop: 37 check(s), 1 failure(s), 126 s`, exit=1. ✓
- ending stills 12/0: `QA qa_644_ending_stills: 12 check(s), 0 failure(s), 56 s`, exit=0; `smoke-console.txt` wall sec=60. ✓
- GL title exit 0: `smoke-console.txt` `boot-gl exit=0 ... START294 summary tag=gl first_frame_ms=35590 ... mean_dt_ms=42.59` ✓, **but the record's "48 s" is wrong: the log and console say 71 s** (error 3).

**Frame claim**: honest in the numbers, with one caveat.
- Baseline: `baseline-11.115-opening_loop.log` has `PROBE_BIN ... pack=- ... version=godot-alpha.11.115` and `PAYOFF_FRAME max=23.70 over_budget=1 over=[23.7] samples=631`. ✓ unchanged 11.115 dev tree.
- After: `probes-1200-qa_opening_loop.log` `max=24.21 over_budget=2 over=[24.2, 22.9] samples=631`; `probes-1200-qa_opening_loop-run2.log` `max=22.40 over_budget=1 over=[22.4] samples=631`. Mean = 23.3 ms. ✓
- Spread is the same order (1-2 frames over out of 631 samples; ceiling 22.2 ms), and the record states the dev tree is over the ceiling before and after. No packed number is claimed; the record says the packed 11.115 read 21.35 ms / 0 over and that no packed build of this change was made. ✓
- Caveat: the baseline is one run cut short (no check summary line in the log), and the two after runs span 22.40-24.21 ms, so "no measurable frame cost" is a fair reading, not a proof. The record word "spread the same" is loose but the numbers are given.

Related numbers I could check: `docs/qa/647c/647c-third-person-ray.md:117` and its log have `PAYOFF_FRAME max=23.32 over_budget=2 samples=631` (11.114 dev tree), so the 23.32 ms remark is confirmed.

## 6. Known limits are written down

Holds. Each one is in `docs/qa/649/649-colour-pass.md`:
- Hub floor green grass with sand paths: "Tried and backed out" and "What each island looks like now", and "Not proven: ... the hub floor stays green".
- Peaks crystals still pink: "What each island looks like now" and "Not proven: Peaks crystals stay pink". The after still supports this (pink and pale blue crystals on lavender ground).
- Only the default hour of each island shot: "Not proven: ... The other hours (after an hourglass turn) were not shot".
- No packed EXE number: "Not proven: No export and no packed-EXE probe this turn".
- No full suite: "Not proven: No full suite".
- No human play: "Not proven: No human play, no pad/touch hardware, no handheld FPS".

## What I could not confirm

- The reticle, HUD and captions over the four re-coloured islands (grove, falls, peaks, words): no still shows the HUD there (the island stills and 170 stills hide it). Checked on the hub ending stills only, plus the HUD code.
- "One refinement round" between the first and the second after-shot: only the final after log and stills are saved.
- The "before" stills were taken on the pre-change tree: `before-stills.log` has no commit hash, but it prints `version=godot-alpha.11.75` and only the old `ZONE_LIGHT zone=words ambient=0.160 warmth=0.85` line, which matches the old code; the before values match the record's before rows.
- A fresh run of any check was not done (read-only audit).

## Record errors (non-blocking)

1. `docs/qa/649/649-colour-pass.md` section C meadow row: `trunk` and `crystal` are marked "keep" but both changed.
2. Same file line 14: "78 changed colour values only" is wrong (67 palette values changed; the raw diff also reformats some numbers with no meaning change).
3. Same file lines 86 and 96: the GL title run took 71 s (`smoke-console.txt`: `boot-gl exit=0 sec=71`), not 48 s.
