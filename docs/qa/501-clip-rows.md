# 501 — clip rows after 496 and 498

Branch `godot-development`, start HEAD `e23c4a8`. Work stopped at the 90 minute hard stop.
Nothing was built or exported.

## Commits

| Commit | Asset | Files |
| --- | --- | --- |
| `337866f` | Words Storysong stage | `godot/tools/build_storysong_stage.py`, `godot/assets/models/storysong-stage.glb` |
| `5e52182` | Peaks spire | `godot/tools/build_peaks_spire.py`, `godot/assets/models/peaks-spire.glb` |
| `aaa880d` | Cove lighthouse | `godot/tools/build_cove_lighthouse.py`, `godot/assets/models/cove-lighthouse.glb`, `godot/world/adventure/landmark_art.gd`, `godot/world/adventure/island_runtime.gd` |
| `d5b7c43` | Storysong + Cove guard fix | `build_storysong_stage.py`, `storysong-stage.glb`, `build_cove_lighthouse.py`, `cove-lighthouse.glb`, `landmark_art.gd` |
| `385a066` | Falls mill wheel | `godot/tools/build_falls_wheel.py`, `godot/assets/models/falls-wheel.glb` |
| (this record) | Record | `docs/qa/501-clip-rows.md` |

## Scan tool

`godot/tools/roof_scan_496.mjs <dump> <out> 15 <zones>`, dump from
`dump_458_geometry.gd`. Baseline dump `godot/build/qa/501-work/dump_before`,
scan `scan_before.txt`. Zone totals before → after (after scans are zooms on
the changed zone: words `scan_s3.txt`, peaks `scan_p2.txt`, cove `scan_c3.txt`,
falls `scan_w1.txt`; cove after the 5 mm gallery gap tweak was not rescanned,
the tweak only separates opposite-facing faces and removes no crossing):

| Zone | coplanar pairs | roof crossing node pairs |
| --- | --- | --- |
| words | 114 → 113 | 21 → 19 |
| cove | 64 → 61 | 25 → 14 |
| falls | 138 → 134 | 54 → 51 |
| peaks | 55 → 52 | 6 → 6 (spire crossings are skipped: path contains `PeaksSpire` / `Peak`, see 498) |
| grove, hollow, meadow | not changed | not changed |

No new row was added on any touched asset (new rows on Falls mill wheel are
listed below; they come from Frame_Brass and Frame oak, not from a new asset).

### 1. Storysong stage (337866f, d5b7c43)

- `TopBeam` 4.86 m wide ran through both `PostCap` boxes. Shortened to 3.76 m
  (ends x ±1.88, 30 mm short of the cap inner faces at ±1.91; 3.82 m in the
  first commit touched the cap face at 0.00 mm and the 458 guard failed).
- `PostCap` height 0.22 → 0.150, centre z 4.006 → 4.036 (bottom 3.961, 1 mm
  above post top 3.960; top 4.111).
- `Valance` height 0.54 → 0.44, centre z 3.60 → 3.55 (z 3.33..3.77, top meets
  the beam underside, 50 mm clear of the gold `ArchTop` at 3.28).
- Rows before (scan_before):
  - `Stage_Stage_oak || Stage_Story_gold`: 12 crossings, 3.55 m, max 0.52 m.
  - `Stage_Stage_oak || Stage_Story_velvet`: 3 crossings, 5.41 m, max 3.67 m.
  - `Stage_Stage_oak || Stage_Story_gold` coplanar 8.04 mm, 4232 cm².
- Rows after: none of the three. Remaining on StorysongStage:
  `Stage_Story_velvet || Stage_Story_velvet_shadow` 3 crossings 0.68 m
  (pre-existing curtain fold, not started).
- GLB: tris 12112, verts 19255 unchanged; bytes 701300 → 701304.

### 2. Cove lighthouse (aaa880d, d5b7c43)

- Tower rebuilt as one profile: `tower_r(z)` + `tower_slice(name, z0, z1,
  surface, bottom_in=0, top_out=0)`, 12 sides, stacked with each band
  starting 5 mm inside the slice below and flaring proud upward. Heights:
  TowerLower 0.58–2.21, CoralBand 2.21–2.39 (+0.05), TowerLowerMid
  2.39–2.70, TowerCollar 2.70–2.82 (+0.05), TowerLowerTop 2.82–3.13,
  CoralBandHigh 3.13–3.27 (+0.04), TowerUpper 3.27–4.41, TowerCornice
  4.41–4.55 (+0.085).
- Gallery restacked: GalleryDeck centre 4.625 h 0.13 r 1.10 (4.56..4.69),
  GalleryLip centre 4.730 h 0.07 bottom r 1.095 top r 1.18 (4.695..4.765),
  GalleryNeck centre 4.81 h 0.08 r 0.73 (4.77..4.85). The first version had
  deck top and lip bottom on the same plane and the 458 stone/slate guard
  failed at 0.02 mm; 5 mm gaps added in d5b7c43.
- Door/windows: DoorRecess y −1.42, Door −1.47, DoorLintel −1.61, knob
  −1.565; windows per index i: rear/glass/frame/sill y
  (−1.24, −1.36, −1.39, −1.40) for i=0 and (−1.15, −1.27, −1.30, −1.31) for
  i=1, sill stone (0.52, 0.17, 0.07) at z−0.26; TideMark y
  −(tower_r(z)+0.045+0.02).
- Beacon (scene code): procedural gallery disc
  `Scenery.column(landmark, 1.08, 0.02, Vector3(0, 4.592, 0), stone, 12)`
  hidden inside the GLB deck; lens 5.395, cage columns r 0.063 h 1.12 centre
  y 5.36, roof 6.25, beam/light 5.395; `island_runtime.gd` landmark_beam
  position 5.08 → 5.395.
- Rows before (scan_before, lighthouse nodes `@Node3D@7836` and GLB children):
  11 roof crossing rows (42×15.02, 42×13.50, 30×9.78, 30×8.76, 14×7.65,
  12×6.26, 31×4.86, 4×1.39, 2×0.51, 2×0.50, 1×0.19 m; gallery disc 42+12 m,
  stone/whitewash 13.50, stone/slate 9.78, coral/whitewash 8.76,
  slate/whitewash 7.65, disc/slate 4.86, coral/slate 1.39, window/slate 0.51,
  coral/window 0.50, window/whitewash 0.19) and 3 coplanar rows:
  disc/whitewash 8.10 mm 34992 cm², stone/slate 13.56 mm 2528 cm²,
  tide door/slate 4.21 mm 57 cm².
- Rows after: 0 roof, 0 coplanar for every lighthouse node.
  Zone coplanar 64 → 61, roof pairs 25 → 14.
- GLB: tris 8112 → 8200, verts 14365 → 14465, bytes 516320 → 520048
  (from the last cove build; slice caps added at every band).
- Guard: 458 flicker lighthouse gallery-disc line, stone/slate/window line,
  Storysong oak/gold line all PASS.

### 3. Falls mill wheel (385a066)

- `Post` height 2.96 → 2.90, centre z 1.48 → 1.47 (0.02..2.92, bottom off the
  plinth bottom plane); `PostCap` z 2.98 → 3.00 (2.94..3.06);
  `PostKnob` z 3.09 → 3.07.
- `TallyPointerMount` y −0.34 → −0.36 (clear of the head beam back face).
- `FlumeFloor` (0.52 wide at z 2.70, inside the head beam) → 0.48 wide at
  (0, 0.05, 2.805) z 2.77..2.84; `FlumeLip±` z 2.78 → 2.88 (2.77..2.99).
- `Chute` z 2.63 → 2.43 (clear of the raised flume floor).
- Feeder: `FeederLip±` and `FeederFloor` length 1.90 → 1.60, y centre −1.08 →
  −1.22, z +0.06 (lips 2.78, floor 2.70), floor width 0.62 → 0.40.
- Rotor: `Tire` major radius 0.935/1.115 → 0.97/1.15 (clears the oak rim
  radially); `dial_y` −0.34 → −0.40; `PaddleDivider` (0.10, 0.57, 0.52) at
  r 0.98 → (0.10, 0.54, 0.30) at r 0.90; `PaddleBracket` (0.12, 0.08, 0.36)
  at r 0.93 → (0.12, 0.08, 0.26) at r 0.90.
- Rows before (scan_before, `FallsWheel`):
  - roof: Frame oak||paddle 28×26.85 m; Rotor oak||paddle 28×9.70 m;
    Rotor oak||iron 23×9.26 m; Frame brass||oak 9×2.90 m; Rotor
    paddle||iron 10×2.37 m; Frame oak||Rotor oak 7×2.21 m; Frame
    oak||Rotor paddle 6×1.61 m; Frame brass||paddle 2×0.42 m; Frame
    paddle||Rotor paddle 1×0.41 m; Frame paddle||ink 2×0.33 m. 11 rows.
  - coplanar: oak||iron 13.53 mm 26251 cm²; oak||paddle 13.51 mm 17349 cm²;
    oak||paddle 6.76 mm 3220 cm²; oak||stone 13.48 mm 2452 cm². 4 rows.
- Rows after (scan_w1, `FallsWheel`):
  - roof: Rotor oak||iron 25×7.61 m; Frame oak||paddle 10×3.37 m; Rotor
    paddle||iron 10×2.37 m; Frame oak||Rotor paddle 8×1.95 m; Frame
    brass||ink 2×0.32 m (new); Frame brass||paddle 1×0.24 m; Frame
    oak||Rotor iron 1×0.17 m (new). 7 rows.
  - coplanar: oak||iron 13.53 mm 18903 cm²; oak||stone 13.55 mm 2452 cm².
    2 rows.
  - Gone: Frame oak||paddle 26.85 m; Rotor oak||paddle 9.70 m and 6.76 mm;
    Frame brass||oak 2.90 m; Frame oak||Rotor oak 2.21 m; Frame
    paddle||Rotor paddle 0.41 m; Frame paddle||ink 0.33 m; oak||paddle
    13.51 mm.
  - Open on the wheel: Frame oak|paddle 3.37 m (FlumeLip/FlumeFloor vs
    Chute/HeadBeamUpper); Frame oak|Rotor paddle 1.95 m (frame vs wheel
    at rear); Rotor oak|iron 7.61 m + 13.53 mm and Rotor paddle|iron 2.37 m
    (spoke pin in spoke/paddle, brackets through rim/spoke); Frame brass|ink
    and brass|paddle (pointer vs mount/feeder); Frame oak|stone 13.55 mm.
- GLB: tris 31568, verts 50933 unchanged; bytes 1819212 → 1819196.
- Guard: 458 flicker mill wheel line PASS.

## Guards run

Headless with `--script res://tools/qa/<probe>.gd`:
- `qa_458_flicker` (last run after wheel): 63 PASS, 0 FAIL. Covers Storysong
  oak/gold, Cove gallery disc and stone/slate/window, mill wheel paddle and
  divider, FindLedge top faces, WindPerch, WindColumn, LedgeShelf.
- `qa_489_look_flicker`: 15 PASS, 0 FAIL.
- `qa_490_hub_guard`, `qa_492_hit_miss_guard`, `qa_493_zone_flow`: logs in
  `501-work/guards/` show them finished at 18:45 with `Hub clarity guard: 33
  check(s), 0 failure(s)`, `Hit/miss sound guard: 31 check(s), 0 failure(s)` and
  `Zone flow guard: 7 check(s), 0 failure(s)` (no PASS lines; each reports its own
  summary line).
- `qa_495_first_guide`: started, did not finish before the stop.
- `qa_494_loading_splash`: not run.

Full suite: `godot/tools/qa/windows/qa.ps1 -Out build/qa/501-suite` was
started on the quiet tree and stopped at the hard stop after 21 entries
(`bounce_pad` … `village_stalls`), 0 fail-lines in those logs, no suite
summary line produced. The suite verdict is NOT proven by this piece.

## Not proven

- Full suite verdict: not reached. No SUITE PASSED line, no collision or
  reachability count from 501. The last full clean-tree suite is piece 500
  (`e23c4a8`).
- No fps measurement or claim.
- No human look at any changed model or scene.
- No pad or touch test.
- No export or build started.
- Cove lighthouse GLB tri/vert increase not re-verified by a full all-zone
  dump after the last 5 mm gallery gap tweak (only the 458 flicker guard and
  a cove-only scan before the tweak).
- The new Falls wheel rows (Frame brass|ink, brass|paddle, oak|Rotor iron)
  were not fixed.

## Open rows (handoff)

- Row 3 remaining: Falls mill wheel rows above; scene layers FindLedge
  (26.93 m), LedgeShelf (7.87/7.17/7.17 m + coplanar 5 mm rows), WindPerch
  (14.40/14.40/13.89 m + 1908 cm² rows), WindColumn coplanar 69704 cm² in
  `island_runtime.gd`, `wind_column.gd`, `ledge_shelf.gd`.
- Row 5 not started: words hollow tree StaticBatch4||5 16.10 m, 0||5 6.20 m,
  0||4 3.16 m; story-tree 5||6 4.92 m, 6||7 2.62 m; Puzzle4Closed 4.92 +
  2.62 m; hollow Puzzle0Closed 2.40 m; falls cairn Puzzle5Closed 15.21 m;
  grove Puzzle1Closed 1.68 + 1.31 m, Puzzle0Closed 2.45 + 0.17 m; peaks
  lift shelf Puzzle1Closed 5.29 + 4.88 + 3.73 + 0.83 + 0.67 m and measure
  bridge coplanar 9.97 mm ×353; cove Puzzle0Closed rows; falls Puzzle3/4
  coplanar 10/4 mm.
- Storysong curtain fold `velvet || velvet_shadow` 0.68 m (pre-existing).
- Guards not finished: hub_clarity, hit_miss, zone_flow, first_guide,
  loading_splash; full suite from start.
