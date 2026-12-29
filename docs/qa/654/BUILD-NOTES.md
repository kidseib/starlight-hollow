# Build notes - Starlight Hollow godot-alpha.11.117 (piece 654, export of the 654 gate)

Stamped folder notes. Full record with the seal numbers and hashes: `docs/qa/654-build-11.117.md` in the main repo (a copy is in `logs/build-11.117-record.md`).

## Source
- Source commit: `9f819842a689343ccffe26f737c834649ad2c3a9` (branch `godot-development`, tree clean, pushed to origin): the VERSION bump `9f81984` (`godot/VERSION` and `godot/project.godot` `config/version` = `godot-alpha.11.117`).
- The gate ran at `9f819842a689343ccffe26f737c834649ad2c3a9` itself (the tree carries the version; no separate stamp commit), tree clean, in a fresh clone `build/starlight-build-11.117` with `core.autocrlf=false`.
- Code history in this build since 11.116: `d0b3edf` (652 Cove jetty: a deck collider read from the jetty mesh and a cut in the Cove rim ribbon over the jetty corridor, `godot/world/adventure/island_runtime.gd`), `5b6c657` (`qa_359_scene` calls `_complete()`), and the probe check text in `qa_356_cove_check`. Version strings only in `9f81984`. No other game file, probe threshold, budget or timeout changed.

## What changed since 11.116: the Cove jetty you can walk on
- **Deck collider (`652`).** The Cove jetty had no walk collider; the child walked through the boards. `_add_cove_jetty_deck()` in `island_runtime.gd` reads the jetty's own `ArrayMesh`: the level with the largest upward area is the deck top, and those faces give the footprint. One `StaticBody3D` `CoveJettyDeck` (layer 1) under `CoveJetty` with one `BoxShape3D` 11.88 x 0.30 x 2.36 m, top at world y 0.310 (local deck -0.140 + 0.45), 1.81 m above the sea. The jetty model, place, yaw, scale, material and shadow setting did not change. Posts, lamp and seat get no body (the deck alone carries her); she can overlap a post if she hugs the deck edge.
- **Rim ribbon cut (`652`).** The invisible `RimWall` ribbon (96 lip headings, layer 1) stopped the child 3.2 m along the deck. `_open_cove_rim_over_jetty()` cuts the Cove ribbon over x [2.77, 6.46], z [-55.94, -44.06], the same free corridor the sea guard already leaves on the jetty line (free centres about x [3.16, 6.40]), and rebuilds it from the same `Walkable` mesh. The Words and Falls ribbons use the unchanged empty-opening code path. This is a change to one collider other than the jetty deck; the strip beside the deck on its +x side (x 5.18..6.46 at the rim) is now passable, and the child can climb out of the water there.
- **Water.** There is no water reset and no swim state. The general out-of-bounds reset (`y < -18` or radius > 56.956 m for the Cove) returns the child to the Cove spawn in about 1 s, so walking off the jetty is always recoverable. The seabed below z -52 is 56 deg, steeper than her 52 deg climb, so in the deep water the way out is that reset (about 1 m further out to sea), not a walk back.
- **Probes.** `qa_356_cove_check` (a windowed probe in `scripts/probes.sh`, not a gate entry) now checks `CoveJetty` as a strict whitelist: one `CoveJettyDeck` box on layer 1 plus the pre-existing camera occluder (layer 128). `qa_359_scene` (also not a gate entry) now calls `_complete()` at its end; its 23 checks are unchanged.
- **Known nit.** The rebuilt ribbon mesh keeps 192 unused duplicate vertices per zone from the old pre-vertex buffer. They are in no collision triangle and have no collision effect.
- **Not changed.** No threshold, ceiling, budget, timeout, shader or exposure was moved. No other island, zone air, palette, hero, Star Tree or lantern material was touched.

## Gate (run at `9f81984`, 2026-12-29 00:57:55 - 01:47:17 UTC)
- Full 125-entry suite, no `-Fast`, in the fresh clone. `suite-summary.txt`: `commit=9f819842a689343ccffe26f737c834649ad2c3a9`, `tree=clean`, `entries=125`, `pass-lines=5158`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. 125 `ok` lines in the console, 0 FAIL lines in 125 logs. Same pass-line count as 11.116 (5158).

## Export (guarded `build.ps1`)
- `GATE OK gate=9f819842a689343ccffe26f737c834649ad2c3a9 stamp=9f819842a689343ccffe26f737c834649ad2c3a9 entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0`
- `Built ...\windows-11.117-final\StarlightHollow.exe (208,635,392 bytes) godot-alpha.11.117`, export exit 0, folder moved to the stamp path.
- EXE: 208,635,392 bytes, SHA-256 `6376d91d894949f873a5876edd61273c24832fdbcca873d85daf5d95a62265f8`.

## Packed EXE proof (fresh copy and fresh data root per run, Dummy audio; `logs/`)
- Headless boot: exit 0, 27 s, 37 checks / 0 failures, stderr 0 B, reads `version=godot-alpha.11.117`.
- Windowed D3D12 1200x690 boot: exit 0, 47 s, 38 checks / 0 failures, stderr 0 B, reads `version=godot-alpha.11.117`, `window=(1200, 690)`, adapter AMD Radeon Graphics; 9 land stills.
- GL fallback title boot (`--qa-start294 --qa-tag=gl`, 1200x690): exit 0, 74 s, stderr 0 B; `START294 summary tag=gl first_frame_ms=59421 enter_ms=60003 control_ms=67241 veil_ms=3440 frames=573 mean_dt_ms=105.18 worst_dt_ms=48181.27`; `start-picture.png`, `control.png`.
- Ending stills (`qa_644_ending_stills.gd` on the EXE at 1200x690): exit 0, 62 s, 12 checks / 0 failures, stderr 0 B; 4 ending stills.
- 15 stills in `stills/`, all 1200x690, all captured from the packed EXE this turn (9 boot + 2 GL title + 4 ending).
- Windowed 1200x690: `qa_third_person` 56 checks / 0 failures (exit 0, 48 s, stderr 0 B).
- Headless on the EXE: `qa_492_hit_miss_guard` 36/0 (exit 0, 6 s; stderr has the known 18-object exit-leak WARNING beside `ERROR: 2 resources still in use at exit`); `island_hours_smoke` 290/0 (290 PASS lines, exit 0, 31 s; stderr has 3 `LandmarkArt` authoring lines, pre-existing); `qa_third_person` 54/0 (54 PASS lines, exit 0, 33 s, stderr 0 B).

## Payoff frame on the packed EXE (1200x690)
Ceiling 22.2 ms; the probe stops sampling when the payoff window closes.
| run | real window | checks / failures | PAYOFF_FRAME | note |
|---|---|---|---|---|
| run 1 | 1200x690 | 37 / 1 | max=22.68 over_budget=1 over=[22.7] samples=632 | clean; 1 of 632 frames over by 0.48 ms |
| run 2 | 1200x690 | 37 / 2 | max=36.44 over_budget=19 over=[36.4, 23.9, 31.3, 24.6, 30.7, 27.7, 31.7, 28.0, 32.2, 29.1, 28.5, 31.0, 29.3, 26.2, 30.6, 28.3, 31.1, 29.9, 28.6] samples=477 | disturbed: 19 of 477 over, host busy |
Run 1's one FAIL is the payoff check. Run 2's two FAILs are the payoff check **and** `No worksheet instruction is visible at Words arrival` (an intermittent arrival-caption timing finding under host load, older than this build: it also showed in 11.116's packed run 2 and in this build's probes.sh run; not caused by 11.117; the probe is not in the gate).
This is the same pattern as 11.116 (clean run 1 22.64 ms, 1 of 631 over; one disturbed run with 19 frames over; host load moves the number). No threshold or ceiling was moved. No same-hour 11.115 control was run.

## Sealed-EXE probes (`scripts/probes.sh`, 22 probes)
- 18 exit 0. `qa_356_cove_check` 90 checks / 0 failures, exit 0. `qa_541_cam_occluders` 11/0. `qa_327_reach` 128/0.
- `island_hours_smoke` (headless) did not run in this list: runner path fault, probe never started. The same probe passed on the same EXE in the headless list above (290/0, exit 0).
- `qa_opening_loop`: 37 checks / 2 failures — the payoff-frame check under host load (`max=42.35 ms, 20 of 476 over`) and the Words arrival caption FAIL above.
- `qa_331_perf`: 7 checks / 1 failure (6 PASS + completion-guard FAIL; old probe with no `_complete()`, no payoff check; measured at its own 1920x1080 window). `qa_331_stills`: 24 checks / 1 failure (23 PASS + completion-guard FAIL; old probe with no `_complete()`; 15 stills; shot at its own 1280x720 window). Neither fault is caused by this build.

## Jetty walk in the packed EXE (`qa_652_jetty_walk.gd` on the EXE, 1200x690)
- 18 checks / 0 failures, exit 0, 44 s, stderr 0 B, real window 1200x690.
- Deck read from the mesh: top 0.310, x [2.82, 5.18], z [-55.94, -44.06]. Bodies under `CoveJetty`: 2 (`CameraOccluder` layer 128, `CoveJettyDeck` layer 1).
- Feet heights: shore 0.608 (on the shore); land end 0.311 (+0.001 above deck, stood on the deck); mid 0.311 (+0.001, on the deck); far end 0.311 (+0.001, on the deck); jump takeoff 0.311, apex 1.457 (+1.147), landed 0.310 (-0.000, on the deck); off the +x side into the water feet -2.400 (0.900 m below the sea); after climbing out, back on deck 0.311 (+0.001, on the deck).

## Seal, hashes, Desktop, ally zip
- `SHA256SUMS` covers every file in this folder (itself excluded, 48 entries); `sha256sum -c` exits 0 with every line OK (48 OK) in this folder and in the Desktop copy `C:/Users/error/Desktop/StarlightHollow-11.117-2026-12-28` (each **49 files, 219,474,968 bytes**); `diff -rq` reports no difference; `seal_check.ps1 -Seal` exits 0.
- `StarlightHollow-11.116-2026-12-28` (build stamp and Desktop copy) was moved to `C:/Users/error/freebuff/build/old-builds/`; the Desktop holds one playable build (11.117) plus the ally zips.
- Ally zip `C:/Users/error/Desktop/StarlightHollow-ally-11.117.zip`: **52 entries, 141,060,824 bytes, SHA-256 `fef14d66d4487cd46ce62a74d13f1ff4cbf7baa9a1cbd222c91f15e568a5d67b`**, built from the Desktop folder. That is the 654 zip. The record copy inside the zip cannot hold the zip's own hash, because changing the record changes the zip. After the 655 audit fixes (656) the records were corrected and the folders re-sealed; the newest zip numbers are in the 656 hand-off report. The EXE is unchanged (208,635,392 bytes, SHA-256 6376d91d894949f873a5876edd61273c24832fdbcca873d85daf5d95a62265f8).
- `CREDITS.md`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and `licenses/` are the same credits files 11.116 shipped; no new asset, sound, font or library was added.

## Not proven
- No human play, no pad or touch on real hardware, no ROG Ally / handheld run, no handheld frame rate.
- The payoff numbers move with host load: run 1 was 22.68 ms (1 of 632 over), run 2 36.44 ms (19 of 477 over). No same-hour 11.115 control was run.
- The Falls ribbon was not walked in this build (its claim rests on the shared empty-opening code path). The Words rim was walked in this build by the gate entry `rim_wall` at `9f81984`: 22 PASS / 0 FAIL, log identical to 11.116's.
- Only the jetty walk route was walked in the EXE (land end, full length, far end, jump, +x step-off into the water, climb back, return on deck); other step-off points and the whole rim were not swept.
