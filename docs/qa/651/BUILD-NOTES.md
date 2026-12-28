# Build notes - Starlight Hollow godot-alpha.11.116 (piece 651, export of the 651 gate)

Stamped folder notes. Full record with the seal numbers and hashes: `docs/qa/651-build-11.116.md` in the main repo (a copy is in `logs/build-11.116-record.md`).

## Source
- Source commit: `8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf` (branch `godot-development`, tree clean, pushed to origin): the VERSION bump `e0e6202` (`godot/VERSION` and `godot/project.godot` `config/version` = `godot-alpha.11.116`) plus the ending-skip fix `8e1fe4d` (`godot/world/adventure/island_runtime.gd`, `apply_zone_light()`).
- The gate ran at `8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf` itself (the tree carries the version; no separate stamp commit), tree clean, in a fresh clone `build/starlight-build-11.116` with `core.autocrlf=false`.
- Code history in this build since 11.115: `d0222ce` (649 colour pass: `island_runtime.gd`, `content.json`), `e0e6202` (version strings only) and `8e1fe4d` (the story ending skips the hub's zone air).

## What changed since 11.115: the colour pass (649)
Each of the five places now has its own air (fog, ambient, sky, sun colour/energy/angle, set per zone in `ZONE_LIGHT` and `_apply_zone_air()` in `island_runtime.gd`) and its own palette (`content.json`). It is applied once on island entry and on an hourglass turn, not per frame. No geometry, layout, collision, probe, shader, exposure, hero, Star Tree or lantern material change.

**Ending rule (651, `8e1fe4d`):** the story ending keeps its 11.115 dusk values on purpose, so it does not take the hub's morning air. While the ending is playing or done, the hub takes nothing from the zone air: no ambient, fog, sky or sun change. The five island palettes and the other four islands' air are unchanged.

**Shot rule carried from 11.115, unchanged on purpose:** the forgiving named-target rule. The fix to the shot does not make every near miss fail: a press at empty sky 12 degrees above a named seed still plants it, and a press 0.95 m beside the book post still opens the book.

**What each island looks like now:**
- **Cove / hub (`meadow`, dawn)**: a bright, warm morning. Clear blue sky with a warm cream horizon, pale golden sun on the stalls, the Star Tree and the bridge, teal-green round tree and palms, a blue-green pond with cream bridge rails, dark ink signs.
  - **The one line to notice first at the hub: the sky is now a clear warm morning blue with a soft cream horizon, and the whole hub is lit in pale golden sunlight** (it used to be a purple-pink dawn).
- **Grove (green-noon)**: the deep one. Muted deep teal-green sky, dark emerald ground, olive trees, dark earth paths, honey-gold light from a lower sun, much less ambient. The darkest and most enclosed of the five.
- **Falls (mist)**: bright and wet. Turquoise-blue sky with white mist, saturated cool-green moss, near-white stones, high pale light. Cooler than the Grove, much brighter than the Peaks.
- **Peaks (golden hour start, cold air)**: cold and clean. Blue-violet sky, pale blue-grey stone ground, cold pale light at a high angle, frost-blue pines. Only the pink crystal clusters (baked into the model) and the warm berry/lanterns stay warm.
- **Words (dusk start, amber air)**: a parchment storybook page. Tan and cream ground, amber-gold light, warm amber-brown sky with a cream horizon, dark ink-brown trunks and amber trees.

**Before/after pairs** (same camera, 1200x690): `docs/qa/649/stills/` in the main repo, files `before-<zone>-px…png` and `after-<zone>-px…png` for meadow, grove, falls, peaks and words. **The strongest change is Peaks** (`before-peaks-px0.9_py2.3_pz36.0.png` → `after-peaks-px0.9_py2.3_pz36.0.png`): a warm orange sunset over green-grey ground becomes a cold blue-violet sky over pale stone.

## Known limits
- The hub floor is still green grass with sand paths (the hub ground texture shader has a brightness knob only and was not changed); the warm sand look comes from the props, trees and light.
- The Peaks crystal clusters are still pink (baked vertex colour in the model, not a palette material).
- Only the default hour of each island was checked by eye (dawn hub, green-noon grove, mist falls, golden peaks, dusk words). The other hours after an hourglass turn were not shot.
- Exposure is shared at 0.960 (Forward+) because `tests/art_style_smoke.gd` pins it.
- No human play, no pad, no touch hardware, no handheld FPS.
- HUD, reticle and caption readability over the four re-coloured islands was checked on the hub ending stills and in the HUD code only (the island and 170 stills hide the HUD).

## Gate (run at `8e1fe4d`, 2026-12-28 21:40:57 - 22:31:20 UTC)
- Full 125-entry suite, no `-Fast`, in the fresh clone. `suite-summary.txt`: `commit=8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf`, `tree=clean`, `entries=125`, `pass-lines=5158`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. Console: `SUITE PASSED`. Clone `git status --short` empty before and after.
- The four entries of the ruling: `ending643` 69 checks / 0 failures (ending reads fog 0.000306, ambient 0.759 - the 11.115 pull-back); `art_style` 0 failures; `prompt_contrast` 0 failures; `version_stamp` 0 failures. No other red.
- First gate run on the pre-fix tree `e0e6202` was red on `ending643` only (69 checks, 1 failure: ambient 0.820); export refused; nothing stamped; that run is in the main repo `docs/qa/651/run-651/`.

## Export
- `GATE OK gate=8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf stamp=8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0`
- `Built ... windows-11.116-final\StarlightHollow.exe (208,629,072 bytes) godot-alpha.11.116`
- `StarlightHollow.exe`: 208,629,072 bytes, SHA-256 `b089ada4df20908f7d148981a395a09bf27fdd025cb2540606cae69bf96b1034`.

## Boots (fresh copy and fresh data root for every run, Dummy audio; logs in `logs/`)
- Headless: exit 0, 28 s, 37 checks / 0 failures, stderr 0 B, reads `version=godot-alpha.11.116`.
- Windowed D3D12 1200x690: exit 0, 48 s, 38 checks / 0 failures, stderr 0 B, reads `version=godot-alpha.11.116`, `window=(1200, 690)`, adapter AMD Radeon Graphics; 9 land stills (`stills/170-01 .. 170-09`).
- GL fallback title boot (`--qa-start294 --qa-tag=gl`, 1200x690, opengl3/gl_compatibility): exit 0, 74 s, stderr 0 B; `START294 summary tag=gl first_frame_ms=59301 enter_ms=59845 control_ms=67036 veil_ms=3402 frames=574 mean_dt_ms=104.96 worst_dt_ms=48158.60`; 2 title stills.
- Ending stills (`qa_644_ending_stills.gd` on the EXE at 1200x690): exit 0, 61 s, 12 checks / 0 failures, stderr 0 B; 4 stills.
- `stills/` holds 15 files, all 1200x690: 9 land stills, `start-picture.png`, `control.png`, 4 ending stills.

## Packed-EXE probes at 1200x690 (sealed EXE, real window 1200x690)
- `qa_opening_loop` run 1: 37 checks / 1 failure, `PAYOFF_FRAME max=22.64 over_budget=1 over=[22.6] samples=631`.
- `qa_opening_loop` run 2: 37 / 2, `PAYOFF_FRAME max=34.74 over_budget=19 over=[22.4, 25.0, 27.9, 32.2, 30.0, 28.9, 27.0, 31.9, 27.1, 31.7, 25.6, 29.4, 34.7, 27.5, 27.5, 31.8, 29.1, 30.1, 28.2] samples=479` - a disturbed run: 19 of 479 frames over (22.4 and 25.0 ms just over the ceiling, then 17 frames at 25.6-34.7 ms; host busy, Windows Defender active). Not representative.
- `qa_opening_loop` run 3: 37 / 1, `max=23.43 over_budget=2 over=[23.4, 22.8] samples=631`.
- **Like-for-like control, same host, same hour: the 11.115 EXE (Desktop copy, sha256 9b1c38c7…) read `max=23.78 over_budget=1 over=[23.8] samples=631`** - slower than both clean 11.116 runs. So on this host today 11.116 is not worse than 11.115; the 11.115 figure of 21.35 ms / 0 over came from a quieter host earlier.
- `qa_third_person` windowed: 56 checks / 0 failures, `ASSIST band third=0.92 first=0.96`, `AIM283 gap=0.17258 rad`.
- Destinations and Honey pass in every `qa_opening_loop` run (Grove (343,87), Words (344,88); `HANDOFF ... queue=0`).
- Headless on the EXE: `qa_492_hit_miss_guard` 36/0 (exit 0, 6 s); `island_hours_smoke` 290/0 (290 PASS lines, exit 0, 32 s); `qa_third_person` 54/0 (exit 0, 34 s).

## Payoff frame on the packed EXE
- 1200x690: clean runs 22.64 ms (1 of 631 over the 22.2 ms ceiling, by 0.44 ms) and 23.43 ms (2 of 631 over, by 1.23 and 0.63 ms); one disturbed run 34.74 ms (19 of 479 over, 22.4-34.7 ms). Same-host 11.115 control: 23.78 ms (1 of 631 over). **Not worse than 11.115.**
- 1280x720: run 1 32.14 ms, 19 of 476 over (23.6 ms once, then 18 frames at 26.8-32.1 ms; disturbed, same host busy period as the 1200 run 2); run 2 25.39 ms, 1 of 630 over by 3.19 ms (`over=[25.4]`). 11.115 read 24.17 ms, 1 of 631 over by 1.97 ms on the quieter host. No same-host 1280x720 control was run. Recorded as is; no ceiling was touched.

## Seal, hashes, Desktop, ally zip
- `SHA256SUMS` covers every file in this folder (itself excluded); `sha256sum -c` exits 0 with every line OK in this folder and in the Desktop copy `C:/Users/error/Desktop/StarlightHollow-11.116-2026-12-28`; `seal_check.ps1 -Seal` exits 0.
- `StarlightHollow-11.115-2026-12-28` was moved from the Desktop to `C:/Users/error/freebuff/build/old-builds/`; the Desktop holds one playable build (11.116) plus the ally zips.
- Ally zip `C:/Users/error/Desktop/StarlightHollow-ally-11.116.zip`: built from the Desktop folder; its entry count, size and SHA-256 are in `docs/qa/651-build-11.116.md`.

## Not proven
- No human play, no pad or touch on real hardware, no ROG Ally / handheld run, no handheld frame rate.
- The payoff readings move with host load: the same EXE read 22.64, 23.43 and 34.74 ms at 1200x690 within one hour, and the 11.115 EXE read 23.78 ms at that hour (21.35 ms earlier). The 1280x720 reading (25.39 ms, 1 over) is above 11.115's 24.17 ms on the quieter host; no same-hour 11.115 control was run at 1280x720.
- The 1280x720 windowed set is one probe (`qa_opening_loop`, twice); the rest of the windowed list is the 1200x690 set.
- The full 125-entry suite ran at `8e1fe4d`, the same commit that was exported.
- HUD, reticle and caption readability over the four re-coloured islands: hub ending stills and HUD code only.
