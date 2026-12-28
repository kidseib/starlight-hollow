# Build notes - Starlight Hollow godot-alpha.11.115 (piece 648, export of the 648 gate)

Stamped folder notes. Full record: `docs/qa/648-build-11.115.md` in the main repo.

## Source
- Source commit: `12d9872eaf905cb574b5d0368147938e5f4bc5bf` (647f: sleepy ending check aims the way a player aims), branch `godot-development`, tree clean, pushed to origin.
- The gate (`648-gate`) ran at `12d9872eaf905cb574b5d0368147938e5f4bc5bf`, tree clean, in a fresh clone `build/starlight-build-11.115` with `core.autocrlf=false`.
- Local stamp commit (not pushed): `df5967a4ed0bc5d80f11c0ccde79f4b9e3bd2756` = `12d9872` + `godot/VERSION` = `godot-alpha.11.115` and `godot/project.godot` `config/version="godot-alpha.11.115"`. Two files only (`docs/qa/648/logs/stamp.diff`).
- Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.

## What changed since 11.114
1. **The opening's sky-lantern marker and Honey's next-want line** (`a9e35ca`, `godot/world/meadow.gd` and `godot/world/adventure/starlight_lantern.gd`):
   - Arriving at the Grove and at Words kept the look pitch from the island just left, so the arrival view looked at the sky and the sky-lantern marker sat 1 to 3 px under the bottom edge (1200x690: y 663 and 665 of 690; 1280x720: y 649 and 651 of 720). `_enter_island()` now resets `explorer.look_pitch = 0.0` on arrival, the spawn look. The lantern now sits at (343, 87) / (344, 88) at 1200x690 and (348, 85) / (348, 86) at 1280x720, visible.
   - Honey's next-want line waited behind the payoff line because the payoff line was parked behind her near line ("There it is, under the dark lantern..."). `_light_lantern()` now stops the near line with a small helper `_cut_line_for(line)` when the wick lands, so the payoff line takes the channel and the next-want line plays right after it.
2. **Third person: the shot follows the dot** (`8c7f8d2` 647c, `27e68a3` 647d, `godot/player/explorer.gd`):
   - The third-person shot ray starts at the child's head, not at the chase camera. A pickup or other target between the camera and her back is no longer a target, is not zapped, and no longer switches the aim help off.
   - The camera centre ray (the reticle dot) says what the shot can hit: when the dot is on an ordinary target in front of her, the shot ray runs from her head to that hit; when the dot is on empty sky or on something that is not a target, the shot ray is a 1 cm ray from her head and hits nothing. A box beside or above the dot is not touched: a press at empty sky or beside an unnamed post gets nothing. **Named quest targets are the exception: the old forgiving snap still applies to them (see item 3).**
   - Aim help (near-miss help) is 0.92 third person / 0.96 first person at both launches (headless and 1280x720), against 0.04 / 0.14 third person in 11.114.
3. **CORRECTION - the forgiving named-target rule is unchanged on purpose.** This fix is not "every near miss now fails". A press near a named quest target still snaps to it: a press 12 degrees above the Star Seed still plants it, and a press 0.95 m beside the celebration book post still opens the book. The pill says Click, the named target wins the aim, and the press lands (`qa_579_aim_quest_objects.gd` 21/0, gate entry `audit579_aim`; `qa_581_book_named_click.gd` 23/0, gate entry `audit581_book`; the sleepy ending `island_hours` 290/0). What changed is only the raw shot ray: it no longer finds a target the dot is not on, and a target behind the child's back is not a target at all.
4. Probe changes (no bar changed): `audit574_a5` three checks reworded, with the user's approval, to the new intent (the dummy clickable between the camera and the child is not a target; the aim is empty with the Leafwhisk out; the named seed still wins with the whisk stowed). `tests/island_hours_smoke.gd`: the sleepy ending check now turns the look until the chase camera centre ray is on the card and lets the game's own target tick run (it used to turn the private aim ray by hand, which since 647c starts at her head with 1 cm when the dot is not on a target). It asserts more than before: shot ray hits the card, reticle picks it, not blocked, on screen.
5. Nothing else: no movement, camera feel, hud layout, timing, save, ending line or opening sequence change beyond item 1.

## Gate (run at `12d9872`, 2026-12-28 17:49:02 - 18:37:46 UTC)
- Command: `powershell -File godot/tools/qa/windows/qa.ps1 -Godot <toolchain console exe> -Out build/qa/648-gate` in the fresh clone at `12d9872`, full 125-entry suite, no `-Fast`.
- `suite-summary.txt`: `commit=12d9872eaf905cb574b5d0368147938e5f4bc5bf`, `tree=clean`, `entries=125`, `pass-lines=5158`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. Console: `SUITE PASSED`. Clone `git status --short` empty before and after the run. The stamp commit differs from the gated commit in `godot/VERSION` and `godot/project.godot` only.
- Gate line: `GATE OK gate=12d9872eaf905cb574b5d0368147938e5f4bc5bf stamp=df5967a4ed0bc5d80f11c0ccde79f4b9e3bd2756 entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean`.

## Export
- `PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0`
- `Built ...\godot\build\windows-11.115-final\StarlightHollow.exe (208,626,320 bytes) godot-alpha.11.115`
- `StarlightHollow.exe`: 208,626,320 bytes, SHA-256 `9b1c38c73c07d6ffdf7ec8d18d224c12ca166d95ac86f4899d4485a3b486fbf4`.

## Boots (fresh copy and fresh data root for every run, Dummy audio)
- Headless: exit 0, 27 s, 37 checks / 0 failures, 0 ERROR, stderr 0 B; reads `version=godot-alpha.11.115`.
- Windowed D3D12 1200x690: exit 0, 47 s, 38 checks / 0 failures, 9 land stills (170-01 .. 170-09), 0 ERROR, stderr 0 B; reads `version=godot-alpha.11.115`, `window=(1200, 690)`, adapter AMD Radeon Graphics.
- GL fallback title boot (`--qa-start294 --qa-tag=gl`, 1200x690, opengl3/gl_compatibility): exit 0, 75 s, 0 ERROR, stderr 0 B; `START294 summary tag=gl first_frame_ms=60557 enter_ms=61131 control_ms=68319 veil_ms=3386 frames=594 mean_dt_ms=103.43 worst_dt_ms=49362.31`.
- Logs: `logs/headless.log`, `logs/window.log`, `logs/gl-fallback.log`; stills `stills/start-picture.png`, `stills/control.png`, `stills/170-01 .. 170-09`.

## Packed-EXE probes at real window sizes
- How the size was made real: on this host `--resolution` alone (no `--windowed`) does not resize the window (the dev-tree check read `window=1920x1010 viewport=1231x648`). Every windowed probe was launched `--windowed --rendering-driver d3d12 --resolution WxH --position 0,0` against the sealed EXE (`sha256 9b1c38c7...`) with a fresh data root and `STARLIGHT_QA_GRABBER=0`. Each probe prints its own real window in `START_WINDOW skipped=qa window=WxH` (`DisplayServer.window_get_size()`); every probe line reports `ask=WxH real_window=WxH size_ok=true`. All 21 probes at 1200x690 read `real_window=1200x690`, all 5 at 1280x720 read `real_window=1280x720`.
- Viewport: at the real 1200x690 window it is 1152x662, at 1280x720 it is 1152x648. Measured on the same sealed EXE by the closing-card probe's own `END645_CARD viewport=[P: (0.0, 0.0), S: (1152.0, 662.0)] window=(1200, 690)` and `S: (1152.0, 648.0) window=(1280, 720)` lines (probe logs are in the main repo `docs/qa/648/logs/`).
- A standalone `size_check.gd` (no probe base) read `window=1920x1010 viewport=1231x648` at both requested sizes even after waiting; that reading is not the probe window and is not proof. **The `viewport=1231x648` field inside every probe log's `PROBE_SIZE` line and every `probe-runs.txt` line is that stale reading; it is not the probe's viewport and must not be read as one.** The real viewports are the `END645_CARD` values above.
- 1200x690, windowed, sealed EXE (21 probes): `qa_opening_loop` 37/0; `qa_bridge_cross` 8/0; `qa_611_windperch` 42/0; `qa_372_market_check` 94/0; `qa_623d_pickups` 1/0; `qa_feel` 13/0; `qa_579_aim_quest_objects` 21/0; `qa_579_vines_pointer` 12/0; `qa_599_closing_card` 23/0; `qa_599_desktop_menus` 23/0; `qa_574_a5_seed_aim_redirect` 11/0; `qa_541_cam_occluders` 11/0; `qa_534_whisk_clicks` 59/0; `qa_first_fifteen` 20/0; `qa_331_perf` 7/1; `qa_331_stills` 24/1; `qa_356_cove_check` 90/1; `qa_637_pad_touch_hold` 30/0; `qa_637_words_rim` 13/0; `qa_643_ending` 69/0; `qa_third_person` 56/0 (0.92 third / 0.96 first, AIM283 gap 0.17258 rad).
- 1280x720, windowed, sealed EXE (5 probes): `qa_opening_loop` 37/1 (payoff frame, below); `qa_third_person` 56/0 (0.92 / 0.96, gap 0.17250 rad); `qa_356_cove_check` 90/1; `qa_331_stills` 24/1; `qa_331_perf` 7/1.
- Headless on the sealed EXE: `qa_492_hit_miss_guard` 36/0, `island_hours_smoke` 290/0, `qa_third_person` 54/0.
- The three windowed reds are the same single failure each as in the 11.114 seal: `qa_356_cove_check` `CoveJetty adds no collision body`; `qa_331_stills` and `qa_331_perf` `the probe reached its own end (no script error aborted it)`.

## Payoff frame on the packed EXE (the question this build answers)
- 1200x690, real window 1200x690, packed EXE: `PAYOFF_FRAME max=21.35 over_budget=0 over=[] samples=631` - **21.35 ms, 0 frames over the 22.2 ms ceiling**. `qa_opening_loop` 37 checks / **0 failures** (11.114 at this size: 37 / 4, payoff max 38.80, 18 over).
- 1280x720, real window 1280x720, packed EXE: `PAYOFF_FRAME max=24.17 over_budget=1 over=[24.2] samples=631` - **24.17 ms, 1 lit frame of 631 over the 22.2 ms ceiling, over by 1.97 ms**. `qa_opening_loop` 37 checks / 1 failure, `The lit payoff has no frame over budget (max 24.2 ms)`. 11.114 at this size read 21.94 ms / 0 over. **Recorded as an accepted item**; no ceiling or threshold was touched. The 1280x720 reading was one run and was not repeated.
- Destinations at both sizes: 1200x690 visible at (343, 87) Grove / (344, 88) Words (spawn (336, 76)); 1280x720 visible at (348, 85) / (348, 86) (spawn (341, 75)), all `rect=true frustum=true behind=false occluded=false`.
- Honey hand-off at both sizes: `HANDOFF caption='I wonder who lit the other return lanterns. Let's go find them.' voice=opening-lantern-next.ogg playing=true queue=0`.

## Closing card and ending stills from the sealed EXE
- Runs: `qa_644_ending_stills.gd` on a copy of the sealed EXE via `--main-pack`, fresh data root per run.
- 1200x690: exit 0, 56 s, 12 checks / 0 failures; `END645_CARD viewport=[P: (0.0, 0.0), S: (1152.0, 662.0)] window=(1200, 690) panel=[P: (346.0, 234.0), S: (460.0, 194.0)] visible=true inside=true`; label "Every lantern is lit. The night is soft now." `P(368,301) S(416,31)` visible, inside; button "Back to the title" `P(368,378) S(416,37)` visible, inside.
- 1280x720: exit 0, 61 s, 12 checks / 0 failures; `viewport=[P: (0.0, 0.0), S: (1152.0, 648.0)] window=(1280, 720) panel=[P: (346.0, 227.0), S: (460.0, 194.0)] visible=true inside=true`; label `P(368,294)` and button `P(368,371)` visible, inside.
- Stills in `stills/` (15, all 1200x690): 9 land stills `170-01 .. 170-09`, `start-picture.png`, `control.png`, and the 4 ending stills `644-ending-star.png` (882,968 B), `644-ending-moss.png` (845,587 B), `644-ending-card.png`, `644-ending-title.png`.

## Seal, hashes, Desktop, ally zip
- `sha256sum -c SHA256SUMS` in the stamp: exit 0, 35 OK. Stamp folder `StarlightHollow-11.115-2026-12-28`: 36 files, SHA256SUMS lists 35 files (itself excluded), about 219.1 MB.
- `seal_check.ps1 -Seal` on the stamp: exit 0, all logs present (headless 0 ERROR, windowed, gl fallback, build.log GATE OK=1 Built=1, suite-summary exit=0).
- Desktop copy `C:/Users/error/Desktop/StarlightHollow-11.115-2026-12-28`: `sha256sum -c` exit 0, 35 OK.
- 11.114 moved to `build/old-builds/StarlightHollow-11.114-2026-12-28`; the Desktop holds one playable build, `StarlightHollow-11.115-2026-12-28`, plus the ally zips.
- Ally zip `C:/Users/error/Desktop/StarlightHollow-ally-11.115.zip`: 39 entries; size and hash are in the main repo record `docs/qa/648-build-11.115.md` (the zip was rebuilt once after these notes were filled in; the seal run's zip was 140,992,870 bytes, sha256 e367382b8bb34bcbe530b0d39788d507b7e3beb41b4f71947344136ed556f390).

## Not proven
- No human play, no pad or touch on real hardware, no ROG Ally / handheld run, no handheld frame rate.
- Payoff frame at 1280x720 is 1 frame over by 1.97 ms (24.17 ms vs 22.2 ms) on the packed EXE; the 1200x690 run is 21.35 ms, 0 over. The 1280x720 reading was not repeated.
- The 1280x720 windowed set is the 5 probes listed above; the 21-probe windowed list ran at 1200x690.
- The full 125-entry suite ran at `12d9872`; the stamp differs from it in VERSION strings only.
- The standalone `size_check.gd` reading (1920x1010) is not the probe window; the real window and viewport proof is the probe `START_WINDOW` lines and the `END645_CARD` viewport lines.
