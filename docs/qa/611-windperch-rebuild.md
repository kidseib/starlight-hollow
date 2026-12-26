# Piece 611 — WindPerch rebuild, Falls plaza cleared, cairn stack fixed

Branch `godot-development`. Commits: `c9f0c1b` (fixes), `98d7e33` (stills
capture probe), `e8bdd64` (record, stills, scan and probe logs), then the
record-finish commit that adds the clean suite logs, the red probe logs and
section 11.

## 1. What this piece did

1. Rebuilt the WindPerch tower (`godot/world/adventure/island_runtime.gd`,
   `_add_wind_perch`) so no part cuts another, no two faces sit coplanar, and
   every height reads cleanly from the ground and from the pad.
2. Cleared the Falls wind plaza: scatter exclusions around the perch, wind
   column, ledge shelf, the three pads and the beacon plus the arrival sight
   line; removed the four dress props that crowded them.
3. Fixed the Counting Cairn stack in `src/world/puzzleArt.js`
   (`buildNumberCairn`) and rebuilt only `godot/assets/models/falls-puzzles.glb`
   — the stage art the Falls row belongs to. The other five zones' puzzle stage
   art (`cove`, `grove`, `hollow`, `peaks`, `words`) was rebuilt in a scratch
   folder and came out byte-identical, so it was left alone.
4. Corrected the three stale comments (`godot/world/ledge_shelf.gd:52`,
   `godot/world/wind_column.gd:45`, `src/world/puzzleArt.js:1507-1508`).
5. Added `godot/tools/qa/qa_611_windperch.gd` (in the suite as `windperch611`)
   and the evidence-only stills probe `godot/tools/qa/qa_611_stills.gd`.

No new system, no gameplay or puzzle rule change, no save schema change, no new
art style, no new asset. `godot/VERSION` stays `godot-alpha.11.75`.

## 2. Known defects: confirmed in scene data before the change

Data: fresh geometry dump of the clean tree at `00daaeb`
(`godot/build/qa/611-work/dump_before/`) read with
`godot/tools/roof_scan_496.mjs 15 falls` → `scan_before_falls.txt`.
Falls totals before: tris 254506, surfaces 605, coplanar pairs 128 (3353 tri
pairs), roof triangles 47279, roof crossing node pairs 34.

| Defect (as given) | Matched? | Scene data before |
|---|---|---|
| "the body crosses the column 4 plane coplanar at 5 mm" | Yes, with one detail | It is the **body bottom face** against the **four column bottom caps** at 5.00 mm: `@MeshInstance3D@4960 [WindPerch] \|\| 4961/4963/4965/4967`, 1908.46 cm² each, 8 tri pairs each (body local 0.995 vs columns 0.990). Not a side plane. The columns also sliced the body top plane the same way. |
| "two bands sit at 14.40 m and the cornice at 13.89 m" | Yes, exactly | Roof crossings: body (`4960`) vs band 1 (`4969`) 8 crossings / 14.40 m; body vs band 2 (`4970`) 8 / 14.40 m; body vs cornice (`4971`) 4 crossings / 13.89 m. Because the bands were 3.84 m boxes and the cornice a 3.98 m box, the 3.6 m body face passed through them. |
| "the row 5 puzzle rows show up in all six stages" | Yes for the row family, not for "all six stages" of Falls | The 503 scanner's section 5 (roof intersections) lists puzzle-stage rows in **all six zones'** puzzle stage art (words, hollow, falls, grove, peaks, cove). In the Falls art itself only **one of the six stages** has a roof row: `Puzzle5Closed` (falls-cairn) `StaticBatch1 \|\| StaticBatch2`: 84 crossings / 15.21 m. This piece fixes only the Falls stage the WindPerch zone belongs to. |

The other WindPerch rows in the 19 internal rows (all before, all gone after):

- body vs capitals (`4962/4964/4966/4968`): 3 crossings / 1.10 m ×2 and 4 / 0.96 m ×2
- capitals vs cornice (`4971`): 8 crossings / 2.80 m ×4
- columns (`4961/4963/4965/4967`) vs pale slab (`4972`): 8 crossings / 1.60 m ×4
- 4 coplanar rows body vs column bottom caps (5.00 mm, 1908.46 cm² each)

Two further rows touched WindPerch from outside: bands (`4969`, `4970`) vs the
IslandHour fog card (`5083`), 2 crossings / 3.84 m each (hidden in clear
weather). Both are gone too, because the bands are now strips.

## 3. WindPerch: what changed

Same 3.6 m collision box, same `top` meta = ground + 6.4, same outer look
language (stepped plinth, corner pilasters, two string courses, capital,
cornice, pale slab, moss). Parts go from 16 to 22 (+6 mesh instances).

| Part | Before (local y) | After (local y) | Size after |
|---|---|---|---|
| plinth | 0 .. 0.55 | 0 .. 0.55 (unchanged) | 4.1 × 4.1 |
| base | 0.545 .. 1.000 | 0.545 .. 1.000 (unchanged) | 3.86 × 3.86 |
| body | 0.995 .. 6.05 | **0.995 .. 5.525** | 3.6 × 3.6 |
| 4 pilasters | 0.990 .. 6.250, r 0.28 | **1.020 .. 5.500**, r 0.28 (buried in the body corner, 25 mm under its top) | 8-sided |
| 4 capitals | 5.680 .. 6.020 | **5.532 .. 5.872** | 0.70 × 0.70 |
| band 1 | one 3.84 box, 2.470 .. 2.730 | **4 face strips**, 2.470 .. 2.730, inner face 1.82 / outer 1.92, length 2.56 | 2.56 × 0.10 |
| band 2 | one 3.84 box, 4.570 .. 4.830 | **4 face strips**, 4.570 .. 4.830, inner face 1.82 / outer 1.92 | 2.56 × 0.10 |
| cornice | 5.870 .. 6.210, 3.98 | **5.877 .. 6.217**, 3.98 | 3.98 × 3.98 |
| pale slab | 6.180 .. 6.400 (0.22) | **6.222 .. 6.400** (0.178), 3.90 | 3.90 × 3.90 |
| moss | 6.380 .. 6.440 (0.06) | **6.405 .. 6.435** (0.030), 3.2 | 3.2 × 3.2 |
| landing disc (PerchDress, unchanged) | 6.442 .. 6.474 | 6.442 .. 6.474 | disc |

Air gaps: body face to band strip inner face **20 mm**; band strip end to
pilaster **40 mm**; body top to capital bottom **7 mm**; capital top to
cornice bottom **5 mm**; cornice top to pale slab **5 mm**; slab top to moss
**5 mm**; moss top to landing disc **7 mm**; pilaster top to body top **25 mm**
and pilaster bottom to body bottom **25 mm**. The 464 base stack (5 mm buried
caps) is unchanged.

## 4. Falls plaza: what changed

Code: `island_runtime.gd` `_scenery_exclusions()` (Falls only) and
`_add_falls_dress()`.

- Scatter exclusions added for the Falls: perch (14.0, 24.0, r 4.4), wind column
  (11.0, 24.0, 3.8), ledge shelf (4.2, 24.0, 3.4), pad (7.0, 24.0, 3.2), pad
  (7.0, 20.2, 3.0), pad (9.2, 28.4, 3.0), beacon (16.55, 24.0, 2.8) and the
  arrival sight line bubble (6.8, 28.4, 3.2).
- Dress props removed (lists in `_add_falls_dress`, so later RNG draws re-roll):
  frame shrubs (4.6, 30.2) and (6.4, 28.6) — they stood 1.0–1.5 m off the
  arrival → perch line at head height; bush (16.6, 26.6) — against the beacon
  pole; boulder (13.8, 20.8, 1.30) — in the open south apron of the perch.
- Dress instance counts (dump, before → after): frame shrubs 3 → 2, bushes
  6 → 5, boulders 8 → 7, flowers 16 → 19 (RNG shift only), grass 191 → 191,
  wind ring 7, wind posts 4, apron 24, pool 1 unchanged.
- Falls scatter counts are identical before and after (shrubs 32, rocks 44,
  trees 12 + 10). The dump stores every scatter multimesh transform as
  identity, so which scatter instances moved out of the new bubbles is **not
  measurable from the dump**. What is proven is the exclusion list itself:
  the probe reads `island._scenery_exclusions()` and checks all eight bubbles,
  and that no dress bush, boulder or frame shrub sits within 1.2 m of the
  arrival → perch segment or within 0.9 m of the four removed spots.

## 5. Counting Cairn stack: what changed

`src/world/puzzleArt.js`, `buildNumberCairn` (used by `falls-cairn` only —
`kind: 'next'` appears once in `worldPuzzles.js`):

- Four plinths: each started 15 mm inside the top of the one below (slab y
  0.3 + i·0.55). They now sit 20 mm clear: slab y = 0.30, 0.885, 1.44, 1.965
  → tops 0.59 / 1.16 / 1.73 / 2.21 (top was 2.195; cap and `capY` 2.23
  unchanged).
- Five step slabs: the ink rim (h 0.10, y blockH−0.02) and the slab (h 0.12, y
  blockH+0.05) used to sink into the block top (block top = blockH). Now the
  body is `blockH − 0.08` tall, the rim is 0.06 thick at `bodyH + 0.035`
  (5 mm above the block), the slab is 0.12 thick at `bodyH + 0.13` (5 mm above
  the rim), glyph face at `bodyH + 0.192`. Slab top stays at blockH + 0.11.

Rebuilt `godot/assets/models/falls-puzzles.glb` with
`node scripts/export-godot-puzzle-stages.mjs` (Node v22.14.0, repo deps).
Base check: the same exporter on the unmodified tree reproduced all six
committed GLBs byte-identical (sha256 `4b7274e7…` for falls). After the edit
the other five zone files are byte-identical; only the Falls file changed:
size 3,472,048 → 3,471,984 bytes, sha256
`4b7274e7fa938a687f3c20ad8f7d1f020af17238b4ef7883d057834928945013` →
`9eaddbb05881cf26a96837b327aff3ce9a298883824d3d3c381998833b2e6532`.
Reimported with `godot --headless --path godot --import` (exit 0).

## 6. Scan numbers after (same dump tool, same scan tol 15 mm, falls)

`dump_after_final/` → `scan_after_falls.txt`:

| Falls scan | Before | After | Change |
|---|---|---|---|
| visible triangles | 254506 | 254290 | −216 |
| surfaces | 605 | 610 | +5 |
| coplanar pairs ≤ 15 mm | 128 | **123** | −5 |
| coplanar triangle pairs | 3353 | 3303 | −50 |
| roof triangles | 47279 | 46361 | −918 |
| roof crossing node pairs | 34 | **17** | −17 |

Note on `roof_triangles` (**live snapshot**, 612 audit): the geometry dump is a
live capture, and bobbing props move a few triangles across the scanner's
`centre y >= 1.6` roof rule. A fresh dump at HEAD (`2e76671`, 612 audit) gave
**47,317** roof triangles, not 46,361, with the same node count (2,461) and
175 rows identical to the kept scan; only the summary count and section-5
heading differ. The 46,361 figure is one snapshot of the kept
`scan_after_falls.txt` and does not repeat. The defect row counts and every
listed row do repeat.

Rows removed, exactly:

- WindPerch internal: all 19 rows (4 coplanar + 15 roof rows). **No scan row
  names WindPerch or PerchDress after the change.**
- WindPerch bands vs IslandHour fog card: 2 roof rows (3.84 m each).
- `Puzzle5Closed` (falls-cairn) coplanar `StaticBatch0 || StaticBatch1`
  15.00 mm / 9245.43 cm², 18 tri pairs → gone.
- `Puzzle5Closed` roof `StaticBatch1 || StaticBatch2`: 84 crossings /
  15.21 m → **2 crossings / 0.44 m**.

Rows still there in the Falls puzzle art (left alone, all in the same stage
art but not the row-5 roof row; see section 9):

- `Puzzle5Closed` roof: 2 crossings / 0.44 m (`StaticBatch1 || StaticBatch2`
  at (35.58, 2.04, −19.23)); coplanar 13.05 mm / 483.79 cm² (4 tri pairs); and
  three stage-vs-lesson rows (`falls-cairn` StaticBatch0 vs Puzzle5Closed
  StaticBatch1 8.40 mm / 26546.81 cm², StaticBatch0 vs StaticBatch2 1.13 mm /
  19670.92 cm², StaticBatch2 vs StaticBatch4 6.37 mm / 14714.57 cm²).
- `Puzzle3Closed` 10.00 mm / 1798.84 cm² (3 tri pairs); `Puzzle4Closed`
  4.00 mm / 872.44 cm² (6) and 4.00 mm / 612.74 cm² (5); `Puzzle1Closed`
  4.00 mm / 846.36 cm² (10).
- `Puzzle0Closed` / `Puzzle1Closed` brook water sheet vs lesson base:
  10.51 mm / 66081.81 cm² and 3.29 mm / 66081.82 cm² (48 tri pairs each).

## 7. Probe: `qa_611_windperch.gd` (suite entry `windperch611`)

Headless run: 40 checks, 0 fail, 11 s. Windowed run (frame reading):
42 checks, 0 fail, 19 s. Log lines (edited for width):

```
P611 PARTS total=22 body_y=0.995..5.525 plinth=0.000..0.550 base=0.545..1.000
  columns=4 capitals=4 band_strips=8 cornice=5.877..6.217 slab=6.222..6.400 moss=6.405..6.435
P611 BAND_GAP body_to_strip=0.020 m
P611 OVERLAP non_buried_pairs=0 []
P611 DISC y=6.442..6.474
P611 DRESS bushes=5 boulders=7 frame_shrubs=2
P611 SIGHT line_hits=0 removed_hits=0 [] []
P611 CAM stand=arrival eye=(-3.05,3.58,34.72) gap=5.19 inside_tower=false sees_top=true sees_mid=true fov=70.0
P611 CAM stand=walk_path_a eye=(-0.65,3.68,32.72) gap=5.22 inside_tower=false sees_top=true sees_mid=true fov=70.0
P611 CAM stand=walk_path_b eye=(0.70,3.62,29.51) gap=5.22 inside_tower=false sees_top=true sees_mid=true fov=70.0
P611 CAM stand=ledge_shelf eye=(0.20,6.46,24.85) gap=5.22 inside_tower=false sees_top=true sees_mid=true fov=70.0
P611 CAM stand=pad_shelf eye=(3.03,6.35,24.61) gap=4.03 inside_tower=false sees_top=true sees_mid=true fov=70.0
P611 CAM stand=pad_shelf_north eye=(2.15,6.23,20.36) gap=4.96 inside_tower=false sees_top=true sees_mid=true fov=70.1
P611 CAM stand=pad_south eye=(6.61,6.41,32.14) gap=5.15 inside_tower=false sees_top=true sees_mid=true fov=70.0
```

The probe checks every part height above, the 20 mm body-to-band gap, that no
WindPerch part box overlaps another except the four pilasters buried in the
body and the 464 base stack, the collision box 3.6 × 6.4 × 3.6 at y 3.2, the
`top` meta = ground + 6.4, the landing disc clearing the moss, all eight
exclusion bubbles, the three dress counts, the cleared sight line, and that
the chase camera at seven stands is outside the tower box (grown 0.15 m) with
the perch mid and top in view (`is_position_in_frustum`).

## 8. Frame reading at WindPerch, before and after

Same windowed run (`qa_611_windperch.gd`, AMD Radeon Graphics D3D12,
window 1920×1044, vsync off, `Engine.max_fps = 0`), same fixed stand
`walk_path_b`: explorer at (4.2, ground, 27.4) turned to the perch, chase
camera at (0.70, 3.62, 29.51), 60 frames sampled after 20 warm-up frames.
"Before" = the same probe with `QA611_FRAME_ONLY=1` on the clean tree with
`island_runtime.gd` and `falls-puzzles.glb` stashed (`00daaeb` code).

| Reading | Before | After | Delta |
|---|---|---|---|
| draw calls min / med / max | 367 / **367** / 367 | 371 / **371** / 371 | **+4** |
| objects min / med / max | 601 / **601** / 601 | 656 / **656** / 656 | +55 |
| frame ms med / p95 / worst | 15.46 / 17.72 / 18.54 | 16.78 / 18.11 / 18.38 | +1.32 med |
| WindPerch mesh instances | 16 | 22 | +6 |

Worst frame 18.54 ms before and 18.38 ms after, both under the 45 fps floor
(22.22 ms). The +4 draw calls come from the WindPerch rebuild (+6 meshes, the
2 removed frame shrubs/bush/boulder multimesh instances do not add draws).
The +55 objects are **not isolated of anything else**: the cleared plaza
changes where Falls scatter lands (scatter counts are unchanged), and the
dress RNG re-rolled every later dress draw, not only the flowers 16 → 19.
The flag **apron re-rolled too** (24 slabs, plus the `FallsApronBody` collider
boxes rebuilt from the same transforms; counts unchanged), as the 612 audit
notes in its section 6 — anything drawn after the removed list entries in
`_add_falls_dress` re-rolls. I did not split the object delta between the
tower, the dress and the scatter.

## 9. Stills viewed

`docs/qa/611/` (windowed D3D12 1280×720, HUD hidden, one free camera per
shot, probe `qa_611_stills.gd`):

- `611-arrival-path.png` — arrival path (0.4, g+1.75, 32.4) → perch. Tower
  reads whole from the arrival; bands, cornice and cap clear; no z-fighting.
- `611-walk-path.png` — walk path (3.2, g+1.65, 29.2) → perch.
- `611-walk-path-perch.png` — nearer walk path (8.4, g+1.55, 27.6) → perch.
- `611-shelf-pad.png` — shelf view (6.2, g+1.75, 25.4) → perch.
- `611-ledge-shelf.png` — path by the ledge shelf (1.9, g+2.0, 26.4) → perch.
- `611-pad-south.png` — pad (9.2, g+1.85, 28.4) → perch.
- `611-pad-north.png` — pad (7.0, g+1.75, 20.2) → perch.
- `611-cap.png` — cap from above (10.2, g+8.4, 27.8) → cap: pale slab, moss
  ring, landing disc, corbels, beacon; no z-fighting.

All eight were opened and looked at. What I saw: the tower reads as one clean
stack from every stand; the band strips read as two raised string courses on
each face; the pilasters read as corner shafts between base and capital; the
cornice, pale slab and moss step in cleanly; no flicker, no coplanar faces, no
prop in front of the tower on the arrival or walk-path shots. A first version
of `611-ledge-shelf.png` put the camera inside the ledge shelf slab; the
camera was moved to the path beside it and re-shot.

## 10. Proof

- Full suite on clean tree at `e8bdd64`: logs and `suite-summary.txt` in
  `docs/qa/611/suite/` (124 per-test logs + summary), values in section 11.
- Five expected red probes re-run standalone, counts unchanged: logs in
  `docs/qa/611/red/`, values in section 11.
- Scan before/after: `scan_before_falls.txt`, `scan_after_falls.txt` (in the
  record commit under `docs/qa/611/`).
- Probe logs: `probe_after_headless.log`, `probe_after_windowed.log`,
  `frame_before.log`.
- Stills: section 9.

## 11. Suite and red probes

**Full suite, clean tree, commit `e8bdd64`** (`qa.ps1 -Out build/qa/611-suite-clean`,
per-test logs kept in `docs/qa/611/suite/`):

```
suite run 2026-12-26 08:33:21 UTC
commit=e8bdd64460d29ac37f58a216fa9ea97fe38a6822
tree=clean
entries=124
pass-lines=5074
fail-lines=0
exit=0
verdict=SUITE PASSED
```

124 entries = the 123 entries of the 608 gate plus the new `windperch611`.
`guard_fixture` (the unguarded crash fixture) fails on purpose, as in every
earlier run, and the suite counts it as expected. `windperch611` log line:
`QA qa_611_windperch: 40 check(s), 0 failure(s), 11 s`.

An earlier full run at `98d7e33` (`build/qa/611-suite/`) gave the same counts
(entries 124, pass-lines 5074, fail-lines 0, exit 0) but `tree=dirty` because
the record and stills were still untracked when it started; it was superseded
by the clean-tree run above.

**Five expected red probes, standalone, windowed, 1280×720, Dummy audio**
(logs in `docs/qa/611/red/`):

| Probe | Expected | Got | Moved? |
|---|---|---|---|
| `qa_first_fifteen` | 21 checks / 7 failures | 21 / 7 | no |
| `qa_opening_loop` | 7 / 2 | 7 / 2 | no |
| `qa_331_perf` | 7 / 1 | 7 / 1 | no |
| `qa_331_stills` | 24 / 1 | 24 / 1 | no |
| `qa_356_cove_check` | 90 / 1 | 90 / 1 | no |

All five still exit 1, as before; none was fixed or weakened here.

## 12. Not proven / left alone

- **WindPerch collider is still a plain 3.6 × 6.4 × 3.6 box**, as before; the
  dress pieces (corbels, landing disc, beacon) still have no collider. Not
  changed here.
- **The four pilasters are still buried in the body corners** (partly inside
  the 3.6 m body, protruding 8 cm as corner shafts). The scan reports no row
  for them; the body and pilasters do share volume by design, as in 464.
- **Small non-roof puzzle rows left in the Falls stage art** (listed in
  section 6): the remaining 2-crossing cairn row, the 10.00 / 4.00 mm internal
  coplanar rows in Puzzle1/3/4 and Puzzle5, the brook water sheets vs lesson
  base in Puzzle0/1, and the three `falls-cairn` lesson-vs-stage rows. They
  are not the row-5 roof rows; fixing them would touch the brook builders and
  the lesson station dressing.
- **The other five zones' puzzle stage art** (`cove`, `grove`, `hollow`,
  `peaks`, `words`) still carry their own section-5 puzzle rows. They were
  rebuilt in scratch and came out byte-identical, and were not edited, per
  "limit to the stage or stages they belong to".
- **Scatter positions in the plaza** are not readable from the geometry dump
  (multimesh instances store identity); proof is the exclusion list and the
  unchanged scatter counts, not a before/after tree position list.
- **The +55 objects in the frame reading** are not isolated (section 8).
- **No hand walk, no ROG Ally / gamepad test.** Camera checks and frame
  readings are from probes on this machine (AMD Radeon Graphics, D3D12,
  windowed 1920×1044), not from a person playing.
- **Frame reading is one stand, one run per state**, 60 frames each; not a
  zone-wide frame benchmark.
- **The two stills of the ledge shelf and the cap** are free-camera views, not
  player-eye views; the shelf camera had to be moved out of the shelf slab.
- **`godot/VERSION` untouched** (`godot-alpha.11.75`); no build, no stamp, no
  Desktop change.
