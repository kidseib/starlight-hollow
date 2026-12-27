# Piece 624f — `godot-alpha.11.110` built, sealed and delivered

27 December 2026 UTC. Branch `godot-development`, start HEAD
`66783dfb364453d8dd8bbbe9965476c30445f122` (piece 624e, bridge-camera fix;
tree clean, HEAD == origin). `godot/VERSION` in the main repo stayed
`godot-alpha.11.75` before and after (the stamp exists only in the export
clone; nothing was pushed from the clone). No game file was changed in this
piece; this was a build turn only. Evidence: `docs/qa/624f/`.

**STATUS: DELIVERED.** `godot-alpha.11.110` is on the Desktop as
`C:\Users\error\Desktop\StarlightHollow-11.110-2026-12-27` (30 files,
216,165,639 bytes, `SHA256SUMS` 29/29 OK, seal check exit 0) with
`StarlightHollow-ally-11.110.zip` beside it. `StarlightHollow-11.109-2026-12-26`
was moved off the Desktop (kept at
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.109-2026-12-26`,
not deleted). Ally zips 11.94–11.110 stay on the Desktop. Gate suite
**124 / 5,074 / 0, exit 0, SUITE PASSED** on `tree=clean` at the stamped commit
`c59f39d313d196da474cf3b301e2fbc447a852dc`.

Note: the first run of this piece (624d, from `497fe4e`) was red on
`bridge_cross` (`cam_jump=0.73 m`) and stopped before export; its record is in
git history (`333ea4b`) and its evidence in `docs/qa/624d/`. The fix is 624e
(`66783df`); this record covers the build from that HEAD.

## 1. Clone, stamp and pre-import

- Fresh local clone `C:\Users\error\freebuff\build\starlight-build-11.110`,
  `git -c core.autocrlf=false -c core.eol=lf clone --shared -b
  godot-development`, then `core.autocrlf=false` and `core.eol=lf` set in the
  clone's own config. HEAD **`66783dfb364453d8dd8bbbe9965476c30445f122`**,
  `godot/VERSION` = `godot-alpha.11.75`, status empty
  (`docs/qa/624f/logs/clone.log`, `clone-head.txt`, `clone-state-before.txt`).
- Local stamp commit (not pushed): **`c59f39d313d196da474cf3b301e2fbc447a852dc`**
  (`logs/stamp-sha.txt`) = `66783df` + `godot/VERSION` = `godot-alpha.11.110`
  and `godot/project.godot` `config/version="godot-alpha.11.110"`. Two files,
  two lines (`logs/stamp-stat.txt`, `logs/stamp.diff`: 2 files changed,
  2 insertions(+), 2 deletions(-)).
- Pre-import `--headless --path godot --import` in the clone, 13:51:05–13:52:29
  UTC, exit 0 (`logs/preimport.log`, `preimport-start.txt`, `preimport-end.txt`);
  then `git reset --hard HEAD`.
- Four untracked import artifacts were generated and removed, and added to the
  clone's `.git/info/exclude`: `qa_617_stills.gd.uid`, `qa_623_stills.gd.uid`,
  `qa_623d_pickups.gd.uid`, `qa_629_movement.gd.uid`
  (`logs/clone-untracked.txt`). `git status --porcelain` in the clone: empty
  before the gate (`logs/gate-status-before.txt`, 0 B) and empty after the gate
  (`logs/gate-status-after.txt`, 0 B).

## 2. Gate suite (stamped tree `c59f39d3`)

One run, `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out
build/qa/624f-gate` in the clone, 13:52:44–14:33:19 UTC (40 min 35 s;
`logs/gate-start-utc.txt`, `logs/gate-end-utc.txt`, `logs/gate-console.log`).
All 124 per-test logs + summary kept in `docs/qa/624f/gate/` (125 files):

```
suite run 2026-12-27 14:33:19 UTC
commit=c59f39d313d196da474cf3b301e2fbc447a852dc
tree=clean
entries=124
pass-lines=5074
fail-lines=0
exit=0
verdict=SUITE PASSED
```

| run | commit | entries | pass lines | fail lines | exit | verdict |
|---|---|---|---|---|---|---|
| Gate in clone | `c59f39d3` | 124 | 5,074 | 0 | **0** | **SUITE PASSED** |

Console summary: 124 entries `ok`, 0 `FAIL`, `gate-exit=0`. Recounted from the
124 kept logs: 124 `*.log` files, **5,074 `^PASS` lines, 0 `^FAIL` lines**.

ERROR lines: 19 logs with `^ERROR` lines, 15 exit-time
`resources still in use at exit` leak logs, 23 logs with the
`ObjectDB instances were leaked at exit` WARNING (11.109 gate: 16 / 12 / 19).
The 8 extra leak logs this gate are `caption_layout`, `character_beats`,
`developer_console`, `game_feel`, `moving_targets`, `narration`, `opening`,
`quest_pad_body`; 5 logs that leaked in 11.109 did not this run
(`collision_audit`, `facing`, `hollow_chapter`, `lesson_conversion`,
`movement_feel`). Every non-leak ERROR line is a known deliberate class:
`guard_fixture` (2 FAIL lines; the only log with a SCRIPT ERROR line),
`island_hours` (3 `LandmarkArt` red checks), `storage_paths` (`Could not create
directory`), `meadow_route` (`Condition "p.d == 0" is true`). 0 failures.

Key entries:

- `version_stamp`: 9 PASS / 0 failures (`godot/VERSION reads and is not empty
  (godot-alpha.11.110)`, VERSION/project.godot/engine agree).
- `first_sixty`: 23 PASS / 0 failures; `FIRST_SIXTY: seconds=59.85
  frames=3591 reached=40/40 interactions=33 per_minute=33.1 max_gap=4.3`.
- `bridge_cross`: **8 checks / 0 failures**, exit 0, `CROSS
  along_start=7.0 along_end=-6.1 frames_on=76 y_min=-1.62 y_max=-1.26
  lateral=0.02 step=0.10 cam_jump=0.04 fell=false` (624d gate: 8/1,
  `cam_jump=0.73`).
- `third_person`: 53 checks / 0 failures.
- `quest_campaign`: 0 failures.
- `exit_audio` (`qa_605_exit_audio_leak`): 3 checks / 0 failures.
- 124 of 124 entries `ok`.

## 3. Export, PACK guard, EXE, BUILD.txt

`build.ps1 -Godot <main toolchain console> -Gate build/qa/624f-gate -Out
build/windows-11.110-final -Transcript <docs/qa/624f/logs/export.log>`,
exit 0 (`logs/export-start.txt` 14:33:41 UTC, `logs/export-end.txt` 14:34:20
UTC, 39 s). Console `logs/export-console.log`; transcript `logs/export.log` =
`logs/build.log` in the seal:

- `GATE OK  commit=c59f39d313d196da474cf3b301e2fbc447a852dc entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` (2,250 / 2,250 / 0 / 0 / 0)
- `Built ...\StarlightHollow.exe (208,882,224 bytes) godot-alpha.11.110`
- **EXE: 208,882,224 bytes**, SHA-256
  **`67399e1bfd4bde0e6403eb870ef1cba1279ba02c8e248a1f266391f9f84e79a1`**
  (11.109: 208,858,480 bytes, `ded96ed2…b7b708a`; +23,744 bytes, different hash).
- **`BUILD.txt`:** `godot-alpha.11.110` / `StarlightHollow.exe` /
  `208882224 bytes` / `2026-12-27 14:34 UTC`.

## 4. Boots of the stamped EXE (`docs/qa/624f/logs/`)

Fresh copy of the stamp folder and a fresh data root for **every** run; cache
state read from the run's own `data/data/cache` (`logs/boots-console.log`).
Audio driver was **Dummy** on all runs.

| boot | exit | result | cache | stderr |
|---|---|---|---|---|
| Headless | 0 (25 s) | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`, 0 ERROR, 0 SCRIPT ERROR, `version=godot-alpha.11.110` | `absent` / `present` | 0 B |
| Windowed D3D12 `--resolution 1200x690` | 0 (44 s) | `BUILD170_EXPORT ok=true checks=38 failures=0`, adapter `AMD Radeon Graphics`, window `(1200, 690)`, 9 stills at 1200x690, 0 ERROR, 0 SCRIPT ERROR | `absent` / `present` | 0 B |
| GL fallback (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690), try 1 | 0 (69 s) | `START294 end`; `START294 summary tag=gl first_frame_ms=55160 enter_ms=55694 control_ms=62574 veil_ms=3086 frames=756 mean_dt_ms=75.69 worst_dt_ms=45167.61 lum_frames=0 near_black=0`; 0 ERROR in log | `absent` / `present` | 342 B (see note) |
| GL fallback, re-run fresh with the `--qa-out` folder created | 0 (38 s) | `START294 summary tag=gl first_frame_ms=24082 enter_ms=24155 control_ms=29015 veil_ms=1055 frames=1210 mean_dt_ms=25.62 worst_dt_ms=18982.76 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`, `START294 end`, 0 ERROR, 0 SCRIPT ERROR | `absent` / `present` | 133 B (see note) |

- Try 1 GL stderr 342 B: two `ERROR: Can't save PNG at path` lines
  (`start-picture.png`, `control.png`) because the scratch `--qa-out` folder
  was not created first — a harness slip, not a game error; kept as
  `logs/gl-fallback-attempt1.log` and `-attempt1-stderr.log`.
- Re-run GL stderr 133 B: one exit-time `WARNING: 6 ObjectDB instances were
  leaked at exit` (no ERROR lines).
- 11.109 read `control_ms=-1 veil_ms=-1 frames=193`; 11.110 reads real times
  (626 fixed the 45 s wall cap in `qa_294_start.gd`).

## 5. Seal, SHA256SUMS, Desktop and ally zip

- Stamp folder `godot/build/windows-11.110-final`: **30 files, 216,165,639
  bytes** (11.109: 216,140,520). Top level 9 (with `BUILD-NOTES.md`),
  `licenses/` 7, `logs/` 5 (`build.log`, `headless.log`, `window.log`,
  `gl-fallback.log`, `suite-summary.txt`), `stills/` 9 (at 1200x690).
  `START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` copied
  unchanged from `godot/releases/`.
- **`SHA256SUMS`: 29 lines over the 29 files besides itself.** `sha256sum -c`
  exit 0, **29/29 OK** on the stamp and on the Desktop copy
  (`logs/sha-check-stamp.log`, `logs/sha-check-desktop.log`).
- **Seal check (`seal_check.ps1 -Seal`): exit 0** on the stamp and on the
  Desktop folder; `SEAL LOGS OK: headless, windowed, fallback, build console
  and the gate summary are all present`; headless.log `ERROR=0 SCRIPT
  ERROR=0`; build.log `GATE OK=1 Built=1` (`logs/seal-console.log`,
  `logs/verify-desktop.log`).
- **Desktop folder** `C:\Users\error\Desktop\StarlightHollow-11.110-2026-12-27`:
  30 files, 216,165,639 bytes (= stamp); EXE 208,882,224 bytes, SHA-256
  `67399e1b…84e79a1` equal to the stamp; `BUILD.txt` `godot-alpha.11.110` /
  `2026-12-27 14:34 UTC`; seal check exit 0.
- **Ally zip** `C:\Users\error\Desktop\StarlightHollow-ally-11.110.zip` (whole
  Desktop folder, forward-slash entries only, no top-level folder entry):
  **139,852,743 bytes**, SHA-256
  **`0ab272a1a2d1c92f749b9c5dc3aeb8faccfe1c89b4056d801dd713603fd077a9`**,
  **entries 30, backslashes 0, dir entries 0**, `unzip -t` exit 0 ("No errors
  detected"); unzipped to scratch: 30 files, `sha256sum -c` **29/29 OK**
  (`logs/zip-console.log`, `logs/zip-hash.txt`, `logs/zip-test.log`,
  `logs/zip-entries.txt`, `logs/sha-check-unzip.log`).
- **Old folder moved, not deleted:** `StarlightHollow-11.109-2026-12-26` is
  now at `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.109-2026-12-26`
  (beside the kept 11.103–11.108 folders). `StarlightHollow-ally-11.109.zip`
  stays on the Desktop. The Desktop now holds one playable build (11.110) and
  ally zips 11.94–11.110.

## 6. What went in since 11.109 — what a player would notice

1. The chase camera no longer shows the inside of the market lantern spire,
   the bridge gate posts or the Cove arch. It also clears the Falls ledge
   pull-up, where the camera used to sit inside the rock for half a second.
2. The child can no longer walk into the market spire, the arch leg bases or
   the four bridge posts. Their stone bases are solid now, and every lane,
   bridge and arch path still passes.
3. The camera no longer sits inside a lesson station's own sign in any zone
   (it was 5 cm inside the Cove sign).
4. The camera stays behind the child when a thin post passes the head,
   instead of snapping to the head for 1.6 seconds.
5. Walking starts in 83 ms instead of 117, a short jump tap no longer floats
   higher than a full hold, and the stop is 67 ms over 0.16 m instead of
   117 ms over 0.32 m.
6. The hit and miss sounds are softer, as asked.

And the 624e bridge-camera fix, which is what made this build possible:

7. As the child walks across the pond bridge, the chase camera no longer drops
   over the crown at the far gate. The gate check reads `cam_jump=0.04 m`
   (was 0.73 m in the 624d red run; bar 0.12 m).

### Commits and files in the range (`a43c515..66783df`)

`a43c515` is the 11.109 docs commit on `godot-development`; `66783df` is the
start HEAD of this piece. 16 commits (newest first): `66783df` 624e bridge
camera fix, `333ea4b` 624d not-built record, `497fe4e` 541 station occluders,
`6225a95` 541 pool in both modes, `598abca` chase-camera head-overlap rewrite,
`1502d0b` merge 627-camera-clear, `fe9412b` 630 cleaner stop, `38a9753` 627c
qa_327 wait, `1217936` 627c qa_372 spire re-pin, `76bec42` 627b play colliders,
`e1ae699` 629 tighter run and jump, `4ea962a` 627 chase camera clear, `af24687`
628 softer sounds, `1f0698c` merge 626-gl-fallback, `a4b2ab3` 625 look pass,
`760ec28` 626 GL fallback boot cap.

- `253 files changed, 36,792 insertions(+), 157 deletions(-)` across the range
  (code, tools, docs and evidence, including the 624d and 624e records).
- Non-docs files: `godot/player/explorer.gd`,
  `godot/world/meadow_world.gd`, `godot/world/adventure/island_runtime.gd`,
  `godot/world/adventure/lesson_station.gd`,
  `godot/world/adventure/adventure_sound.gd`, `godot/world/route_lure.gd`,
  `godot/world/qa_draw_groups.gd`, `godot/world/qa_294_start.gd`,
  `godot/assets/models/market-lantern-spire.glb`,
  `godot/assets/models/words-puzzles.glb`,
  `godot/tools/audio/render_628_clips.mjs`, `src/world/puzzleArt.js`,
  `tools/blender/build_market_lantern.py`, and the QA probes
  `qa_327_reach.gd`, `qa_372_market_check.gd`, `qa_492_hit_miss_guard.gd`,
  `qa_541_cam_occluders.gd`, `qa_feel.gd` plus new probes
  `qa_625_stills.gd`, `qa_627_camera_clear.gd`, `qa_627_stills.gd`,
  `qa_627b_gaps.gd`, `qa_629_movement.gd` (each with its `.uid`).
- `godot/tools/qa/run_suite.sh` unchanged: 124 entries.
  `godot/tools/qa/windows/pack_allowlist.txt` unchanged: 2,250 rows.
  Two GLB files changed; triangle counts were not measured in this piece.

## 7. Sealed-EXE probe suite

All runs use the sealed Desktop 11.110 EXE as `--main-pack` in the 4.7.2
console engine (`--audio-driver Dummy --qa-no-focus-pause --data-root=<fresh
scratch> --script <scratch copy> -- <out>`; the copy only rewrites
`extends "res://tools/qa/qa_base.gd"` to `extends "qa_base.gd"`, with
`qa_base.gd` beside it), one at a time, windowed `--windowed --rendering-driver
d3d12 --resolution 1280x720 --position 0,0` or `--headless`. Logs in
`docs/qa/624f/probes/` (per-probe `.log` and `-stderr.log`, `probe-runs.txt`);
scripts in `docs/qa/624f/scripts/`. **22 probe runs + 2 stills runs** (the
624c list, plus `qa_bridge_cross` in both modes).

| probe | mode | checks / failures | exit | stderr | red mark | note |
|---|---|---|---|---|---|---|
| `qa_490_hub_guard` (hub) | headless | **39 / 0** | 0 | 249 B | green | stderr is exit-time WARNING 4 ObjectDB + ERROR 2 resources in use (624c: 0 B) |
| `qa_553_d29_star_seed` | headless | **19 / 0** | 0 | 0 B | green | |
| `qa_bridge_cross` | headless | **8 / 0** | 0 | 0 B | green | `cam_jump=0.04`, same `CROSS` line as the gate |
| `qa_bridge_cross` | windowed | **8 / 0** | 0 | 0 B | green | `cam_jump=0.04`, same `CROSS` line |
| `qa_611_windperch` | windowed | **42 / 0** | 0 | 0 B | green | |
| `qa_372_market_check` | windowed | **94 / 0** | 0 | 0 B | **green** | 11.109 had 94 / 1 (HEAD red on the spire body check); 627c re-pinned that check to the two bodies the spire has today; 0 failures here |
| `qa_623d_pickups` | windowed | **1 / 0** (40 pickup rows) | 0 | 0 B | green | |
| `qa_feel` | windowed | **13 / 0** | 0 | 0 B | green | `FEEL turn settle_ms=58 err=0.00 run=6.80 m/s`, land `settle_ms=186 cam_dip=0.053` |
| `qa_579_aim_quest_objects` (aim) | windowed | **21 / 0** | 0 | 0 B | green | |
| `qa_579_vines_pointer` (vines) | windowed | **12 / 0** | 0 | 0 B | green | |
| `qa_599_closing_card` (closing) | windowed | **23 / 0** | 0 | 0 B | green | |
| `qa_599_desktop_menus` (menus) | windowed | **23 / 0** | 0 | 0 B | green | |
| `qa_574_a5_seed_aim_redirect` (extra) | windowed | **11 / 0** | 0 | 0 B | green | |
| `qa_541_cam_occluders` | windowed | **11 / 0** | 0 | 0 B | green | 129 s; all seven zones `inside_poses=0 inside_spots=0`; pools hollow 121, meadow 184, grove 106, words 121, falls 147, peaks 109, cove 136 meshes / 100,884 tris |
| `qa_534_whisk_clicks` (extra) | windowed | **59 / 0** | 0 | 0 B | green | |
| `qa_327_reach` (reach) | headless | **128 / 0** | 0 | 0 B | green | 215 s |
| `island_hours_smoke` | headless | **290 PASS / 0 failures** | 0 | 1540 B | green | stderr is the three deliberate `LandmarkArt` ERROR lines (same as the gate: `KINDS.book must declare rotor_rest`, `StagePennantMissing`, `refusing to expose a wheel with no authored rest angle`); first launch from the wrong source path failed to load (harness, log kept as `island_hours_smoke-loadfail.log`), re-run from `godot/tests/` gave this result |
| `qa_first_fifteen` | windowed | **21 / 7** | 1 | 4277 B | **HEAD** | same as 11.109 (21/7) |
| `qa_opening_loop` | windowed | **7 / 2** | 1 | 1121 B | **HEAD** | same as 11.109 (7/2) |
| `qa_331_perf` | windowed | **7 / 1** | 1 | 492 B | **HEAD** | same as 11.109 (7/1) |
| `qa_331_stills` | windowed | **24 / 1** | 1 | 730 B | **HEAD** | same as 11.109 (24/1) |
| `qa_356_cove_check` | windowed | **90 / 1** | 1 | 494 B | **HEAD** | same as 11.109 (90/1) |
| stills ×2 (`qa_621_stills`, `qa_623_stills`) | windowed | **1 / 0** each | 0 | 0 B | green | 6 stills (§8) |

**Totals:** 16 green probe runs (512 checks, 0 failures) + `island_hours_smoke`
(290 PASS, 0 failures) + 2 green stills runs (2 checks) = **19 green runs**;
5 red runs (149 checks, 12 failures: the five known reds) — **0 new red**. The
only green runs with non-zero stderr are `qa_490_hub_guard` (249 B, exit-time
leak lines) and `island_hours_smoke` (1540 B, deliberate `LandmarkArt` ERROR
lines). Checks are counted as each probe reports them.

### The two extra windowed runs

- **`qa_bridge_cross`, windowed:** 8 checks / 0 failures, exit 0, stderr 0 B,
  `CROSS along_start=7.0 along_end=-6.1 frames_on=76 y_min=-1.62 y_max=-1.26
  lateral=0.02 step=0.10 cam_jump=0.04 fell=false`. The sealed headless run
  gave the same checks and the same numbers, and the gate headless run gave the
  same numbers. **No disagreement between windowed and headless.**
- **`qa_541_cam_occluders`, windowed:** 11 checks / 0 failures, exit 0, stderr
  0 B, 129 s. Every zone `inside_poses=0 inside_spots=0`; pool sizes match the
  624e headless record (cove 136 meshes / 100,884 tris). Ultra's headless run
  on the edited tree was also 11/0. There is no separate sealed headless run of
  `qa_541` in this piece (not in the gate list). **No disagreement found.**

## 8. Stills

`docs/qa/624f/stills/`: 6 PNGs at 1920x1050 from the sealed EXE, windowed
D3D12 (`qa_621_stills` with `S621_17006=1 S621_PREFIX=624f`; `qa_623_stills`
with `S623_PREFIX=624f S623_SHOTS=bridge,spawn,archpath,tree15,market`). Both
runs exit 0, 1 check / 0 failures, 0 B stderr. The agent opened all six at
760 px previews:

- `624f-170-06.png` — boot camera: "Pebblecount / Cove" and "Letterleaf /
  Grove" both read whole; market lantern spire in the gap; Sun Tree left.
- `624f-170-09-bridge.png` — bridge-deck view: "Letterleaf / Grove" reads
  whole; the "Pebblecount / Cove" plate has its first line cut by the frame top
  (known framing, unchanged from 11.109).
- `624f-arrival-spawn.png` — spawn chase camera: all five plates read whole.
- `624f-cove-arch-path.png` — Cove arch from the path: both plates read whole.
- `624f-market-lane-1p5m.png` — market lane: spire shaft, stalls, Sun Tree
  trunk at left; "Lantern / …low" plate partly behind a post and awning (same
  lane framing as 11.109).
- `624f-sun-tree-path-1p5m.png` — Sun Tree from the path: trunk, face,
  workshop board, crest; "…erleaf / …ove" plate cut at the left frame edge
  (same framing as 11.109).

**No person has viewed these stills.** The 9 boot stills inside the seal
(`stills/`, 1200x690) were not opened in this piece.

## 9. Files, bytes, hashes, stills

| item | value |
|---|---|
| Clone stamp commit (not pushed) | `c59f39d313d196da474cf3b301e2fbc447a852dc` |
| Gate | 124 entries / 5,074 pass lines / 0 fail lines / exit 0 / SUITE PASSED / tree clean |
| PACK | 2,250 / 2,250 / 0 / 0 / 0 |
| EXE size and SHA-256 | 208,882,224 bytes, `67399e1bfd4bde0e6403eb870ef1cba1279ba02c8e248a1f266391f9f84e79a1` |
| Seal file count / bytes | 30 files, 216,165,639 bytes; SHA256SUMS 29/29 OK; seal check exit 0 |
| Ally zip size and SHA-256 | 139,852,743 bytes, `0ab272a1a2d1c92f749b9c5dc3aeb8faccfe1c89b4056d801dd713603fd077a9`; 30 entries, 29/29 OK after unzip |
| Stills | 6 sealed-EXE PNGs at 1920x1050 in `docs/qa/624f/stills/`; 9 boot stills in the seal at 1200x690 |
| Desktop | `StarlightHollow-11.110-2026-12-27` (30 files, 216,165,639 bytes) + `StarlightHollow-ally-11.110.zip`; 11.109 folder moved to `build/old-builds/` |

Main repo `godot/VERSION` remains `godot-alpha.11.75`.

## 10. Known reds

Sealed-EXE red probes, by name and count, all the same as 11.109:

- `qa_first_fifteen` **21 checks / 7 failures** (exit 1)
- `qa_opening_loop` **7 checks / 2 failures** (exit 1)
- `qa_331_perf` **7 checks / 1 failure** (exit 1)
- `qa_331_stills` **24 checks / 1 failure** (exit 1)
- `qa_356_cove_check` **90 checks / 1 failure** (exit 1)

`qa_372_market_check` (windowed) is **green at 94 / 0** in this build (11.109:
94 / 1). No new red.

## 11. Not proven

- **No hand play on 11.110.** All proof is the gate, the boots, the sealed
  probes and the stills, with injected input or a scripted camera. No person
  played 11.110.
- **No ROG Ally run and no son play test.** The ally zip was verified as an
  archive only (30 entries, 29/29 hashes after unzip).
- **No real gamepad and no real touch screen used by a person.**
- **Dummy audio only.** No real audio device was used, and **no sound was
  checked by ear** (the softer hit and miss sounds are not heard here).
- **No frame-rate measurement or frame table** in this piece; no fps claim is
  made against 11.109.
- **No person has viewed the stills**; the 9 boot stills in the seal were not
  opened in this piece.
- **Triangle counts of the two changed GLB files were not measured here.**
- **`qa_541_cam_occluders` was run sealed windowed only** (11/0); the headless
  evidence for it is Ultra's editor-tree run (11/0 in the 624e record), not a
  sealed headless run.
- **Android is untested**; Windows-first.

## 12. State

- Main repo, `godot-development`: start `66783df` (no game code changed in this
  piece), then this record, `docs/qa/624f/` (`gate/` 124 logs + summary,
  `logs/`, `probes/`, `stills/` 6 PNGs, `scripts/`) and the `MISSION_STATE.md`
  / `HANDOFF.md` checkpoint lines, committed and pushed (docs only). HEAD =
  origin after the push; tree clean.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.110` and scratch
  `C:\Users\error\freebuff\build\qa\624f` deleted after this record; no
  StarlightHollow or Godot process left running.
- `godot/VERSION` in the main repo remains `godot-alpha.11.75`.
- Desktop: `StarlightHollow-11.110-2026-12-27` and ally zips 11.94–11.110.
  Old 11.109 folder kept at
  `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.109-2026-12-26`
  (with 11.103–11.108).

## 13. Next step

1. Hand play or a son play test of 11.110 on the Desktop, including a bridge
   crossing, a market lane walk and the Cove arch.
2. The five known red probes are unchanged and still open; `qa_372_market_check`
   is now green windowed.
