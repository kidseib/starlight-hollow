# 505 — independent audit before the 11.80 build

Branch `godot-development`, start HEAD = origin =
`fbea57ebda0fdd584c8cec31e232bb21f7b15a17`, clean tree. Audit only: no game
code, scene, model or test was edited. Five record claims that did not match
their logs or files were corrected (section 3); nothing else changed.

## Verdict

**PASS.** The two clean-tree full-suite runs at `a56ecda` agree with their
summary files and logs (98 entries, 4,623 PASS lines, 0 FAIL lines, exit 0,
`SUITE PASSED`, `tree=clean`). HEAD is one docs-only commit after `a56ecda`.
Fresh double geometry dump and double scan of the current tree show no clip rows
on any asset changed in 501–503, the WindColumn gameplay radius is still 1.55 m,
and no collision, reachability, zone-flow or hub-clarity check regressed. The
false record claims found in 501, 502, 503 and 498 are fixed in those records.

### A human must look at before release

1. The rebuilt art with their own eyes at 1280x720 or 1920x1080: Storysong
   stage (beam/caps/valance), Cove lighthouse (stacked tower, gallery, beacon),
   Peaks spire (diagonal ribs, sills, medallions, banner trim), Falls mill wheel
   (no paddle brackets, moved pins/dividers/beams), Falls FindLedge, LedgeShelf
   stack (20 mm gaps under the lip and band) and WindColumn air body (0.97 m).
   Look especially at whether the LedgeShelf stack and the mill wheel still read
   as solid, supported shapes at play distance.
2. Run and listen to the Windows export (voice, music, SFX mix) on the build
   machine; the suite uses the Dummy audio driver for 92 of 98 entries.
3. A gamepad and a touch pass; neither was run.
4. A short child or adult playtest of the Falls LedgeShelf grab, the WindColumn
   glidethrough and the mill wheel area.

### What is not proven

- No Windows export, pack, seal or installer ran (no `build.ps1`). The 11.80
  build itself and its boot are not tested here.
- No FPS measurement or claim. The six windowed suite entries ran 1280x720 on
  the host GPU; the other 92 ran headless with the Dummy audio driver.
- No pad, touch, controller, human, child or audio playtest.
- No visual review of any rebuilt art or of the LedgeShelf / WindColumn /
  FindLedge changes by this audit. Geometry and guards are numbers only.
- The scanner lists at most 40 roof rows per zone and has ±1 row scatter
  between dumps; open clipped rows remain by design (section 5).
- The probes `qa_find_line`, `qa_175_story` and `qa_second_run` are not suite
  entries and did not run.

## 1. Suite evidence (doc 504 vs the files)

Checked from the files themselves at `godot/build/qa/504-full/`,
`godot/build/qa/504-full-2/`, `godot/build/qa/504-run1-console.log`,
`godot/build/qa/504-run2-console.log`:

| Item | Run 1 | Run 2 |
|---|---|---|
| `suite-summary.txt` commit | `a56ecda86d75a92bf6c419679d439ad72c662d45` | same |
| tree | clean | clean |
| entries | 98 | 98 |
| pass-lines (`^PASS` in logs) | 4623 | 4623 |
| fail-lines (`^FAIL` in logs) | 0 | 0 |
| exit | 0 | 0 |
| verdict | `SUITE PASSED` | `SUITE PASSED` |
| `.log` files in folder | 98 | 98 |
| console `ok` lines / `FAIL` lines | 98 / 0 | 98 / 0 |

- `a56ecda` is the 503 record commit. Its tree includes the code of 501–503 and
  the earlier 498/499 work. HEAD `fbea57e` changes only `HANDOFF.md`,
  `MISSION_STATE.md` and `docs/qa/504-full-suite.md`.
- Every one of the 98 table rows in `docs/qa/504-full-suite.md` was compared
  with the `^PASS` / `^FAIL` counts of `504-full/<script>.log` and
  `504-full-2/<script>.log`: 0 mismatches. Run 1 and run 2 counts are identical
  for every log.
- Named checks in the 504 record match the logs: `collision` 103 PASS / 0
  failures with solid counts Grove 29, Falls 28, Peaks 28, Words 27, Cove 28;
  `reachability` `REACH327_SUMMARY taken=126/126 failures=0` (128 checks, 0);
  `third_person` `STEEP down look=-1.1424`, `AIM283 gap=0.00000`;
  `island_hours` 290 PASS / 0 with Cove stage 419 sources / 45 draws / 457
  meshes, wheel 14 meshes, spire 12 meshes; `close_clean` 15 / 0,
  `CLOSE234 cached=2 meadow_same=true`, no `ERROR` line; `flicker` 63 / 0 with
  FindLedge / WindPerch / WindColumn / LedgeShelf clear-face PASS lines;
  `look_flicker` 15 / 0; `zone_flow` 7 / 0; `hub_clarity` 33 / 0; `first_guide`
  89 / 0; `aim_491` 41 / 0; `hit_miss` 31 / 0; `loading_splash` 23 / 0;
  `adventure` 140 / 0; `quest` 78 / 0; `quest_campaign` 214 / 0; `guard_fixture`
  expected loud crash exit 1, 2 failures, 2 PASS lines.
- Run 1 vs run 2: no script was flaky. **No number in the 504 record is false.**
- Run 1 start 2026-12-21 03:58:12 UTC, run 2 start 04:31:32 UTC; the summary
  timestamps match the summary files (`2026-12-20 19:58:12` and `20:31:32`
  local, PST = UTC−8).

## 2. Fresh scan of the current tree (dump twice)

Commands (headless, current HEAD, `godot/build/qa/505-work/`):

```
dump_458_geometry.gd -> dump_a, dump_b   (each 14 files, 32 s)
roof_scan_496.mjs dump_a scan_a.txt 15
roof_scan_496.mjs dump_b scan_b.txt 15
```

Fresh totals (run a / run b):

| Zone | coplanar pairs | roof crossing pairs |
|---|---|---|
| meadow | 35 / 35 | 10 / 10 |
| grove | 88 / 88 | 28 / 28 |
| falls | 128 / 128 | 34 / 34 |
| peaks | 52 / 51 | 6 / 6 |
| words | 113 / 113 | 19 / 19 |
| cove | 61 / 62 | 14 / 14 |
| hollow | 42 / 42 | 14 / 14 |

- Falls `128 / 34` matches 503 `scan_503d.txt`; words `113 / 19` and cove
  `61–62 / 14` match 501 after scans; peaks `51–52 / 6` matches 501 after
  (`scan_p2.txt`, 52). The ±1 differences between dumps are the scanner's
  run-to-run scatter in unrelated pre-existing rows (FunPass/BonkBuddy,
  honey_sculpt, story_page, cove-memory), not in the 501–503 assets.
- Rows on the changed assets in both fresh scans: Lighthouse 0, FallsWheel 0,
  FindLedge 0, WindColumn 0, PeaksSpire 0; LedgeShelf 3 rows (all three are the
  hidden island-hour fog card 4676: 2.24 / 2.18 / 1.59 m); Storysong
  `Stage_Story_velvet || Stage_Story_velvet_shadow` 1 row (0.68 m, pre-existing
  curtain fold). Both dumps agree.

## 3. Claims in 498, 499, 501, 502, 503

### 3.1 False claims found and fixed (in the records only)

| Record | Claim was | Proven value | Fix |
|---|---|---|---|
| `501-clip-rows.md` | Cove lighthouse before: "10 roof crossing rows (42×15.02, 42×13.50, 30×9.78, 30×8.76, 14×7.65, 12×6.26, 31×4.86, 4×1.39, 2×0.51, 2×0.50, 1×0.19)" | 11 rows in `scan_before.txt` (lines 517–540; the list has 11 entries) | 10 → 11 |
| `501-clip-rows.md` | `qa_490_hub_guard`, `qa_492_hit_miss_guard`, `qa_493_zone_flow` "were not finished" | Logs in `501-work/guards/` finish them at 18:45: 33/0, 31/0, 7/0 summary lines | record now reports those logged results |
| `502-clip-rows.md` | Guard lines quoted as `FLICKER=0 PASS=63 FAIL=0` and `LOOK=0 PASS=15 FAIL=0` | Logs print `QA qa_458_flicker: 63 check(s), 0 failure(s), 54 s` and `QA qa_489_look_flicker: 15 check(s), 0 failure(s), 44 s`; the PASS lines quoted are present | heading and quotes replaced with the logged lines |
| `503-clip-rows.md` | Roof crossing pairs 43→34 "(rows: 5 LedgeShelf + 5 WindPerch\|WindColumn gone)" | 4 LedgeShelf crossing rows gone (`4539\|\|4548`, `4547\|\|4548`, `4542\|\|4547`, `4539\|\|4547`) + 5 WindPerch\|\|WindColumn = 9; 43−9 = 34 | 5 → 4 LedgeShelf |
| `503-clip-rows.md` | `zoom_flow`: "run headless `FLOW=0 PASS=0 FAIL=0`" | `501-work/guards/flow_503.log`: `Zone flow guard: 7 check(s), 0 failure(s)` | record now reports the logged result |
| `503-clip-rows.md` | Guard lines quoted as `FLICKER=0 PASS=63 FAIL=0` and `LOOK=0 PASS=15 FAIL=0` | Logs print `QA qa_458_flicker: 63 check(s), 0 failure(s), 52 s` and `QA qa_489_look_flicker: 15 check(s), 0 failure(s), 45 s` | heading and quotes replaced with the logged lines |
| `498-stage-roof-rebuild.md` | GLB table "before" bytes were the rebuild-base bytes, not the committed 496 files, and the text said falls/words/cove/hollow were "byte-for-byte the same as committed except JSON float text noise of equal length" | Committed at `8ff7c31^` (= `765b744`): cove 1404804, falls 3471656, grove 2346676, hollow 489440, peaks 831236, words 2423820; after: 1404792, 3472048, 2346816, 489444, 831120, 2423868. `glbdiff`: 0 differing vertices for cove/falls/hollow/words; 2 meshes / 78 verts (max 0.04 m) for grove and peaks | table before column corrected to committed sizes; note rewritten to say bytes changed by JSON float text and in grove/peaks positions too |
| `498-stage-roof-rebuild.md` | `shelfUnder` "base 34 mm below the slab base face" | `ConeGeometry(2.7, 3.32)` at y 3.46, flipped: base y 5.12; shelf disc bottom 5.5−0.35 = 5.15; gap 30 mm | 34 mm → 30 mm below the shelf disc bottom (5.12 vs 5.15) |

### 3.2 Claims proven correct

- **498**: all 7 zone pairs in the before/after table match `496-work/scan_after.txt`
  and `498-work/scan_after3.txt` (coplanar 35→35, 86→87, 141→138, 58→55,
  116→114, 64→64, 42→43; roof 10→10, 33→28, 52→54, 10→6, 21→21, 25→25,
  14→14). The "puzzle roof len" numbers recomputed from the listed rows match:
  grove 79.24 (10) → 6.44 (5), falls 49.73 (3) → 15.21 (1), peaks 77.47 (9) →
  15.40 (5), words 47.45 (14) → 47.45 (14), cove 20.77 (6) → 4.69 (6), hollow
  2.40 (1) → 2.40 (1), meadow 0.00 both. Tri/vertex/mesh/node counts for all
  six puzzle GLBs match the current files. `BouncePad` is absent from
  `scan_after3.txt` (0 rows) and present in `496-work/scan_after.txt` (1 row,
  0.21 mm, 7068.87 cm²). Falls `hour_at` is `[7.0, 0.0, 27.0]` in
  `content.json`; the located hourglass mesh in `498-work/dump_after3/falls.json`
  is at x 7, y 0.39085, z 27, base bottom 0.3209 (ground 0.321 m), 3.00 m from
  pad-shelf-south (7, 24) and 2.80 m from x 4.2. `stone_slab`, `dress()` and
  `buildPatternLift` source changes match the record; `glbdiff` of committed
  496 vs current shows the stated changes (grove/peaks 2 meshes, 78 verts,
  max 0.04 m; cove/falls/hollow/words 0 differing verts).
- **499**: `ZONE_FLOW` still has the 493 keep values and 2.8 m route margin
  (grove trees 0.65/rocks 0.55, falls 0.65/0.50, peaks 0.60/0.50, words
  0.60/0.50, cove 0.60/0.50); `EDGE_SOLID_TREES = 12`, rings 28/32/36/40/44,
  48 angles, `_blocked_padded(..., 2.0)`, route clearance 2.8 + 0.9 = 3.7 m,
  4.0 m tree spacing, scale 1.25–1.43. Logs: `collision-before.log` shows the
  five zones at 17/16/16/15/16 (5 failures, exit 1); `collision-after.log`
  shows 29/28/28/27/28 and 0 failure(s); `reach.log` 128 checks / 0 failures,
  219 s, 126/126; `zone_flow.log` 7 / 0 with grove 28.0 m / 57 samples,
  falls/peaks/words/cove 14.6 m / 30 samples each, meadow 26.6 / 54, hollow
  9.4 / 19, blocked 0 everywhere; `hub_clarity.log` 33 / 0; `first_guide.log`
  89 / 0, 40 s. The probe `solids=29 trees=26 rocks=3 …` split was printed by
  `probe.gd` but its stdout was not saved in `499-work/`; the totals match the
  collision log. Not false, only not reproduced from a log.
- **501**: words 114→113 coplanar and 21→19 roof (scan_s3); cove 64→61 and
  25→14 (scan_c3); falls 138→134 and 54→51 (scan_w1); peaks 55→52 and 6→6
  (scan_p2); before rows on PeaksSpire 4 coplanar, after 0; Storysong rows
  before 12×3.55 m oak/gold, 3×5.41 m oak/velvet and coplanar 8.04 mm
  4232 cm², after none of the three, only the 3×0.68 m velvet fold; Storysong
  GLB 12112 tris / 19255 verts / 701304 bytes (was 701300); Cove GLB
  8112→8200 tris, 14365→14465 verts, 516320→520048 bytes; Falls wheel
  31568 tris / 50933 verts before and after 501, 1819212→1819196 bytes; all
  11 before FallsWheel rows in `scan_before.txt` and the 7 after rows in
  `scan_w1.txt` match the listed crossings/lengths; after 502/503 fresh scans
  show 0 Lighthouse rows and 0 FallsWheel rows, confirming the caveat that the
  final 5 mm Cove tweak was not rescanned in 501 (fresh cove totals 61 and 62
  coplanar, 14 roof, within the scanner's ±1 scatter). PeaksSpire is not
  actually skipped by the scanner for coplanar rows (before scan lists 4);
  the after rebuild removes them (fresh scans show 0), so the table's parenthetical
  "spire crossings are skipped" describes the roof-crossing class, not the
  coplanar list. Guard log `flicker_w.log`: 63 checks / 0 failures with the
  Storysong, Cove gallery/stone/slate/window, mill-wheel, FindLedge, WindPerch,
  WindColumn and LedgeShelf lines.
- **502**: all 8 table rows match `scan_w1.txt` and `scan_w3.txt` (0 after;
  coplanar 134→133, roof 51→44); `FindLedge` 3.00 mm / 450000 cm² coplanar and
  8 crossings / 26.93 m before in `scan_w4.txt`, 0 in `scan_w5.txt` (132/43);
  wheel GLB 31568→27056 tris, 50933→41717 verts, 1819196→1497204 bytes verified
  from git and `glbinfo.mjs`; builder has no `PaddleBracket`, `SpokePin` at
  1.205, `PaddleDivider` 0.32 thick, `Chute` y 0.83, `FlumeFloor` length 3.06.
  Guard log `flicker_502.log` 63/0 with FindLedge and mill wheel lines;
  `look_502.log` 15/0.
- **503**: all listed before rows match `scan_w5.txt`; after `scan_503d.txt`
  and both fresh scans show 0 WindColumn rows, 0 LedgeShelf internal rows and
  only the 3 fog-card LedgeShelf rows; WindPerch internal rows 19 before
  (26 total lines: 19 internal + 2 fog card + 5 WindColumn) and 19 after
  (21 total lines: 19 + 2 fog card); totals 132→128 coplanar, 43→34 roof;
  `ledge_shelf.gd` and `wind_column.gd` source match the listed changes
  (block/band/lip/upright/chunk/patch values; `height` passed as 2.9 in
  `island_runtime.gd:1610`; air body radius 0.97, bottom 0.104, top unchanged);
  guard logs `flicker_503b.log` 63/0, `look_503b.log` 15/0, `flow_503.log` 7/0.

### 3.3 Not proven by the records or this audit

- 3D stills of the 501–503 rebuilt assets were not taken or viewed for this
  audit; only numbers, scans and guards were checked.
- 499 probe solid split stdout was not saved (see above).
- 498 "nearest authored prop within 2.6 m" and the grab-stand clearance printed
  as 3.25 m (coordinate-to-coordinate with (4.2, 25.4) is 3.22 m) were not
  re-derived; left as written, not used by any guard.
- Scanner listed rows are truncated at 40 per zone and vary by ±1–2 pairs
  between dumps; totals are evidence of reduction, not a proof of zero hidden
  crossings below the listing cutoff.

## 4. Scene changes and gameplay dependencies

- **WindColumn gameplay radius:** `godot/world/wind_column.gd:14`
  `const RADIUS := 1.55`; `contains()` compares flat distance to `RADIUS`; ring
  and foot sizes still use `RADIUS`. Only the visual air body changed to
  radius 0.97 (bottom 0.104, top at `height`); `LIFT_SPEED` 1.8, `LIFT_ACCEL`
  5.4 and `CAP` 7.6 are unchanged. `qa_458_flicker` WindColumn line passes.
- **LedgeShelf:** collision body unchanged: `BoxShape3D` 2.05 × `height` × 1.85
  at `(0, height * 0.5, 0)`, `height` = 2.9 from `island_runtime.gd:1610`,
  `top = ground + height`, same `ledge_shelves` group; grab constants unchanged.
  Visual top: lip still spans `height−0.28 .. height`, so the landing face and
  wet lip top are still at 2.9 m visually and in collision. Stack: block
  −0.02..2.53, band 2.55..2.60, lip 2.62..2.90; uprights, chunks, rock band and
  worn stones still present (no node or type removed). The 20 mm gaps sit hidden
  under the wider lip/band, so the stack still has a continuous visual support;
  not viewed on screen by this audit.
- **Falls mill wheel:** builder keeps plinth, posts/caps/knobs/feet, head beam,
  flumes, chute, feeder, rims, tires, spokes, hub, 12 paddles, 12 dividers,
  12 pins, tally dial/mark and lantern; `glbinfo.mjs` still reports 14 meshes,
  15 nodes, 27056 tris / 41717 verts; `island_hours` confirms 14 merged meshes
  and all wheel collision lines (plinth, pier, gantry, disc, both post rows).
  The 24 `PaddleBracket` bars were removed by design in 502 (no remaining bar
  from rim to paddle could avoid the near tire or divider); dividers now pass
  through the rims (same oak node) and stop 1 cm short of the paddle inner face,
  pins sit at radius 1.205 on the outer stud position, so the wheel loses those
  bracket bars only. It still collides and merges as before; its visual read at
  play distance was not reviewed.
- **Puzzle and pickups:** the full suite on the tree that contains all 498–503
  code (`a56ecda`) passes `reachability` 126/126, `finds` 83/0, `adventure`
  140/0, `quest` 78/0, `quest_campaign` 214/0, `island_hours` 290/0,
  `physical_lessons` 24/0, `puzzle_variety` 40/0, `collision` 103/0,
  `zone_flow` 7/0, `hub_clarity` 33/0 and all six named guards. No node or mesh
  was removed from any puzzle GLB or rebuilt asset (node/mesh counts unchanged;
  `FallsWheel` wheel rows 0, `LedgeShelf`/`WindColumn` rows 0 internal). Nothing
  cut was needed by a puzzle, station or pickup.

## 5. Defects found but not fixed (no game-code edits in this piece)

- **Code comments that no longer match the code** (comments only; behaviour and
  scans agree with the records):
  - `godot/world/ledge_shelf.gd:52` says block "Top 2.51, 40 mm under band";
    the code gives height 2.9: block top `height − 0.37 = 2.53`, 20 mm under the
    band at `height − 0.35 = 2.55`.
  - `godot/world/wind_column.gd:45` says the air body radius "drops ... to 1.0";
    the code and 503 record use 0.97 (radius 1.0 had one 0.32 m cornice row).
  - `src/world/puzzleArt.js:1507-1508` says the cone "stops 34 mm below the slab
    base and 14 mm above the authored disc bottom"; the cone base is y 5.12,
    30 mm below the shelf disc bottom 5.15.
- **Open scan rows left by design** (records already list them; not new):
  WindPerch internal 19 rows (4 coplanar 1908.46 cm² at 5 mm, band/cornice
  crossings, capital/pale-slab/body rows); island-hour fog card 4676 x
  LedgeShelf (2.24 / 2.18 / 1.59 m) and 4677 x WindPerch (3.84 m x2);
  Storysong curtain fold velvet x velvet_shadow 0.68 m; row-5 puzzle rows
  (words hollow/story trees, hollow gate stones, falls cairn, grove sockets/
  shelf accent, peaks lift shelf/measure bridge, cove shell-gate stones);
  falls-count / falls-more 12.50 mm puzzle rows that appear after rebuilds
  (pre-existing).
- **Scanner scatter:** fresh double dump shows peaks 52 vs 51 coplanar and cove
  61 vs 62; the 501 record's after numbers are one sample of that range, not a
  fixed constant.

## 6. Tree state

| Check | Result |
|---|---|
| branch | `godot-development` |
| HEAD | `fbea57ebda0fdd584c8cec31e232bb21f7b15a17` |
| `origin/godot-development` | same commit |
| `git status --short` | empty (clean) |
| unpushed commits (`origin..HEAD`) | 0 |
| behind origin | 0 |
| `godot/VERSION` | `godot-alpha.11.75` |

Evidence (gitignored): `godot/build/qa/505-work/` (`dump_a.log`,
`dump_b.log`, `dump_a/`, `dump_b/`, `scan_a.txt`, `scan_b.txt`,
`scan_a.log`, `scan_b.log`, `verify505.mjs`). Suite evidence:
`godot/build/qa/504-full/`, `godot/build/qa/504-full-2/`,
`godot/build/qa/504-run{1,2}-console.log`. Record edits:
`docs/qa/501-clip-rows.md`, `docs/qa/502-clip-rows.md`,
`docs/qa/503-clip-rows.md`, `docs/qa/498-stage-roof-rebuild.md`,
`docs/qa/505-audit.md`.
