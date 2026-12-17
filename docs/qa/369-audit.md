# 369 — Independent audit of the 368 Falls fix

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `ccf9789` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/368-falls-fix.md` and the changes in `8583895..ccf9789`
(`2e84293` art/probes/record, `ccf9789` suite line).
Own probes: `godot/tools/qa/qa_369_frame.gd`, `qa_369_detail.gd` (both
non-suite, each calls `_complete()` on its last line, committed `0b8337a`).
Own old tree: clean extract of `8583895` (`git archive 8583895 godot`) in the
temp folder with its own `--headless --import` (2,130 imported files).
Own GLB parser: `glbtool.js` (temp) parsed old, new and two rebuilt GLBs.
No art, runtime, collider, pickup, find, pin, ceiling, fog, exposure, export or
seal was changed. No version bump.

## Verdicts

| Item | Verdict |
| --- | --- |
| 1. East pool/foam/spray pulled north | **PASS** — water/foam/spray verts within 1.25 m of the bowed east centre 992 → 0 (min 0.002 → 1.455 m); low cascade verts 887 → 0 (min 0.005 → 1.455 m); low water/spray on all 7 bowed routes 760 → 0 (min 0.005 → 1.455 m); 0 low visible verts within 1.25 m of any route; 24 high bridge/cap verts overhang the east lane at world y 7.64–9.36 m, min horizontal 1.056 m (368 said ≥1.053 m). |
| 2. West trail | **PASS** — 11 → 0 grazes, nearest 0.984 → 1.510 m at (−4.375, 0.485, 14.004); low west water x −6.10..−3.18, z 11.53..14.00 (was x −6.39..−2.81, z 12.01..14.50). |
| 3. Wheel base | **PASS** — cascade verts inside `WheelPlinth` box 16 → 0 (water 16 → 0); all other 6 wheel bodies 0 both; nearest water/foam to wheel `Frame_*` 0.0234 → 0.2167 m (now west side: water (−3.3206, 0.5034, 12.6557) to `Frame_Mill_stone` (−3.1601, 0.4649, 12.7961)); next frame mesh 0.999 m; needs 0.15 m. |
| 4. Last Drop | **PASS** — secret definition at (3, 0.212, 13.2) unchanged; nearest any-height 0.153 → 0.656 m (high moss at world y 9.335); nearest low (h ≤ 2.5) 0.153 → 1.551 m; nearest ground (h < 0.15) 0.325 → 1.605 m; low verts within 0.5 m 54 → 0. |
| 5. Plume spot | **PASS WITH CORRECTION** — moved (−12.8, 19.4) → (−12.0, 21.6), instance 0 only (16/16 new list, 15/16 old list); seed `0x3661` 16/16 (Y-scale draw before yaw; yaw-first 0/16); nearest plume centre to bowed trail 2.385 → 3.561 m at (18.8, 12.8); footprint edge to centreline 1.498 → 2.674 m (368's before cell 0.168 m was the old gap to the ribbon's outer feather edge, not the same measure; new feather gap 1.304 m); nearest shelf pad 3.046 m at (5.8, 17.4) to `pad-shelf-north` (footprint-to-bed 0.648 m); nearest beat `falls-add` 3.561 m; nearest cascade 2.093 m (was 2.260); ground gap −0.0408..−0.0373 m; 32 sphere probes 12 hits all `Walkable_col` terrain, 0 non-terrain (was 11). |
| 6. Builder docstring and rebuild | **PASS** — every docstring number verified true (bounds, corridor, bridge underside 8.979 m, east 1.455 m / pool front z 12.023 / crest z 12.343, west 1.510 m, plinth 0, plume 1.694 × 1.565 × 1.669 m). Two own rebuilds differ in bytes from the shipped files and from each other (cascade `0b42a58c…`/`26511c48…`, plume `b24f03c2…`/`f0f9f559…`, same sizes 167,212/42,788 B); all vertices (POSITION/NORMAL/TEXCOORD_0/COLOR_0) identical in the same order and the same triangle set, index order differs (96–348 cascade tri rows, 72–186 plume tri rows). Not byte-identical; 368 does not claim one. |
| 7. Views probe node name | **PASS** — fixed to `FallsTwinCascade`; views 11/0 on both trees; log reads `FallsTwinCascade` Node3D and `FallsSprayPlumes` 16. |
| 8. Look | **PASS WITH NOTE** — own old/new stills opened at all five stands and four close looks; right pool still reads as a pool at the cliff foot with a clear brown trail and stall edge; wheel base clear; gateway still reads as the twin waterfall-mill from arrival, gate and far; east wheel still partly visible through the cliff gap; west wheel hidden behind the cliff; no obvious float or clip. Own old/new metrics differ by up to 0.003 mean (east), 0.002 structure (far/west), 3 colours (368 said ±0.001 / ±1 / ±3); renderer draws/prims differ by up to 2 draws / 576 prims (368 said ±1 / ±336). |
| 9. State dump old vs new | **PASS WITH NOTE** — only the cascade mesh hash, the moved plume spot and animated collider jitter differ; 188 colliders same shapes/parents/owners; 181 static XZ lines identical; my XZ diff has 6 lines (5 `falls-spouts` + Oddities boiler, 0.001–0.002 m; 368 saw 7 = 6 spouts + boiler; jitter count varies with animation phase); RNG, layers, dress, wheel, defs, story, pickups, finds, named nodes and all six other zones identical; protected files untouched. |
| 10. Perf | **PASS WITH NOTE** — host uncapped (113.21 fps default). Own paired 6+6 warm Low 1080p 150 f, 12 valid, 0 retries: arrival **−0.063 ms** CI [−0.438, +0.311] floor 0.508 (new slower 2/6); gate **−0.063 ms** CI [−0.401, +0.275] floor 0.459 (new slower 1/6). No cost shown; 95% rules out > +0.31 ms arrival / +0.28 ms gate. 368's logs reanalyze exactly to its +0.212 / +0.603 ms table. The 40.1 fps run is host contention (old tree also fell to 45.1 fps then; rerun passed; my quiet session min 68.8 fps on both trees). 75 aim: arrival 6/6 both trees here, gate 0/6 both. |
| 11. Checks and probes | **PASS WITH CORRECTION** — check probe 56/0 new, 56 checks / 8 failures old (plume spot identity 15/16 + 7 defect checks); views 11/0 both; close-look 9/0 both; cycle 12 valid; probes call `_complete()` and none is in `run_suite.sh`. Correction: one old check (corridor mid-air \|x\| < 3.0 m, 0.3–7.0 m) is no longer a `_check` (still computed and printed 0; my probe checks it 0); plume centre threshold literal 1.4 → 1.25 because it now measures the real bowed centreline, plus a new footprint-edge ≥ 1.25 m check; 11 checks added, 1 dropped, 46 → 56 (net +10). |
| 12. Suite | **PASS** — 368 suite log verified (76 logs, 3,461 PASS, 0 FAIL, `commit=2e84293… tree=clean entries=76 exit=0`); own clean-tree suite on `0b8337a`: 76 entries, 3,461 PASS, 0 FAIL, exit 0, `tree=clean`, `SUITE PASSED`. |

## 1. Assets, builder and rebuild

Own GLB parser (`glbtool.js`, temp) and `sha256sum`:

- `godot/assets/models/falls-twin-cascade.glb`: 167,212 bytes, SHA-256
  `466c98307cae97bbde58e387544179596f6d2a3032b71fe242737bea61fdc4d0`
  (matches 368). 1 mesh, 1 primitive, 3,854 vertices, **1,952 triangles**, 1
  material `FallsTwinCascadeVertex`, attributes POSITION/NORMAL/TEXCOORD_0/
  COLOR_0 (COLOR_0 5123 normalized). Bounds x −11.3466..11.2973, y
  −0.3500..11.6250, z −3.6466..3.0466 (22.6439 × 11.9750 × 6.6933 m at scale
  1.0). 368's bounds and counts are correct.
- `godot/assets/models/falls-spray-plume.glb`: 42,788 bytes, SHA-256
  `aadac285be189d7ee9b9f1d3f7154fa60622bb5ca7f766e50804eb42e5780efd`
  (matches 368). 968 vertices, **454 triangles**, material
  `FallsSprayPlumeVertex`; bounds x −0.8667..0.8272, y −0.0200..1.5450, z
  −0.8287..0.8400 (1.6939 × 1.5650 × 1.6687 m). Old vs new plume: POSITION,
  NORMAL, TEXCOORD_0 and COLOR_0 all identical (0 differing values); only index
  order differs (454 index entries, same 454-triangle set). Geometry unchanged.
- `tools/blender/build_falls_cascade.py`: 19,739 bytes, SHA-256
  `5e5fd32940ecbde7dc5b010d0564480793c89c477e5002acf1430677dc04df15`
  (matches 368 and the licence row).
- **Rebuild.** Two own rebuilds with the committed builder (Blender 4.5.3, temp
  copies so the tracked GLBs were not overwritten) gave cascade
  `0b42a58c9bbc40cee0ede9549bffc074832031ab359292dd237f4f7ca383d00d` and
  `26511c487d473cbcdad553e888ea008eac33708e42fedceb9a4543d0e2dfab0c`, plume
  `b24f03c2b35befbe278b9c3e98854b516f8450632a3d801afda84797c52415c0` and
  `f0f9f559b39c97676a1ac99e135f54e629b9c5412fa19bf654f8b7d99cb02880`.
  Same byte sizes (167,212 / 42,788). Against the shipped files and against each
  other: all vertices identical in the same order (cascade 11,562 position
  values, 11,562 normal, 7,708 UV, 15,416 colour; plume 2,904 / 2,904 / 1,936 /
  3,872), same triangle set (0 sorted-key diffs), index order differs (cascade
  96–348 of 1,952 tri rows, plume 72–186 of 454). Neither GLB rebuilds byte for
  byte; 368's note is honest.
- **Docstring.** All claims verified on the new mesh at scale 0.92 in Godot:
  bounds and 0.92 sizes; corridor 0 verts inside \|x\| < 2.6 m below 7.0 m and 0
  inside \|x\| < 3.0 m between 0.3 and 7.0 m; min \|x\| below 7.0 m **3.1766 m**;
  bridge underside over the centre **8.979 m** above the origin; east water/foam/
  spray min **1.455 m** from the bowed east centreline, low east water max z
  **12.023**, high crest water z **12.343**, every cascade vertex below 5 m
  ≥ **1.455 m**; only 24 verts at world y **7.64–9.36 m** overhang the east lane
  (min horizontal 1.056 m); west water/foam/spray min **1.510 m**; 0 verts inside
  the wheel plinth box; plume bounds 1.694 × 1.565 × 1.669 m. Docstring is true.

## 2. Runtime measurements (own probes, windowed)

Own probes read everything from the live runtime and the loaded GLB (no fixed
spot table), and work unchanged on the old extract. Logs:
`godot/build/qa/369-audit/frame-new/`, `frame-old/`, `detail-new/`,
`detail-old/`.

- **Nodes.** `FallsTwinCascade` Node3D, 1 mesh node, 1 surface, 1,952 tris,
  vertex colours, material override, `cast_shadow` off, 0 scripts/colliders/
  ZapTargets/lights. `FallsSprayPlumes` MultiMeshInstance3D, 16 instances, one
  454-tri mesh (7,264 across instances), vertex colours, `use_colors=false`,
  material override, `cast_shadow` off, 0 scripts/colliders/ZapTargets/lights.
  Authored 9,216 tris in the Falls read pass.
- **Placement and bounds.** Cascade at `(0, 0.2091, 11.6)`, rotation 0, scale
  `0.92, 0.92, 0.92` (unchanged old vs new); origin ground ray = terrain = dress
  = 0.2091, foot 0.0000. Real vertex AABB min `(-10.4389, -0.1129, 8.2451)`,
  max `(10.3935, 10.9041, 14.4029)`, size **20.8324 × 11.0170 × 6.1578 m**, top
  **10.6950 m** above origin. Old AABB max z 14.4980 (size 6.2529 m). Terrain
  over the footprint 0.195–0.394 m. Bottom band (h < 0.02 m, 510 verts) gap
  **−0.4794..+0.0141 m** (old +0.0080), 0 verts above 0.12 m, 204 below −0.12 m;
  no float or gap.
- **Palette classification.** Every vertex colour matches one of the 14 builder
  palette colours (linear values, max error 0.0104 from 16-bit quantization):
  water/foam/spray colours 2,066 verts, dry rock/stone/moss 1,788 verts (same
  counts old and new). Per-colour counts: `#36565d` 216, `#4c7276` 306,
  `#7a9c98` 66, `#8a8272` 336, `#e4d5b8` 144, `#4f7d52` 342, `#7fa868` 210,
  `#efd27a` 120, `#fff0cf` 48, `#2f8f9a` 310, `#5dbdd0` 454, `#a9e6ee` 162,
  `#eefcff` 948, `#c6eef5` 192.
- **Bowed trail centrelines.** Own mirror of `IslandPaths.build`/`_ribbon`
  (7 routes, east bow −1.016, west bow −1.094) validated against the actual
  `Trails` ribbon mesh: 158 centre samples, max distance to a ribbon vertex
  **0.0000 m**. All trail distances below are vertex-to-polyline XZ distances
  against these bowed centrelines.

### Defect fixes, before (8583895) → after (ccf9789)

| Measure | Before | After |
| --- | ---: | ---: |
| Water/foam/spray verts within 1.25 m of bowed east centre | 992, min 0.002 m | **0, min 1.455 m** at (4.922, 0.246, 12.023) |
| Water/foam/spray verts within 1.25 m of bowed west centre | 11, min 0.984 m | **0, min 1.510 m** at (−4.375, 0.485, 14.004) |
| Cascade verts (h ≤ 2.5 m) within 1.25 m of east / west centre | 887 (0.005 m) / 11 (0.984 m) | **0 (1.455 m) / 0 (1.510 m)** |
| Low water/spray (h ≤ 2.5 m) within 1.25 m of any of 7 bowed routes | 760, min 0.005 m | **0, min 1.455 m** on (0,14)→(16,15) |
| Low cascade verts visible above terrain within 1.25 m of any route | 753 east, 11 west | **0 on all 7 routes** |
| Cascade verts inside `WheelPlinth` AABB | 16 (16 water) | **0 (0 water)** |
| Nearest water/foam vert to wheel `Frame_*` (3D) | 0.0234 m (east, `Frame_Mill_stone`) | **0.2167 m** (west, `Frame_Mill_stone`) |
| Last Drop nearest any / low / ground XZ | 0.153 / 0.153 / 0.325 m | **0.656 / 1.551 / 1.605 m** |
| Last Drop low verts within 0.5 m | 54 | **0** |
| Plume centre to nearest bowed trail centre | 2.385 m at (−12.8, 19.4) | **3.561 m** at (18.8, 12.8) |
| Plume footprint edge to nearest bowed trail centre | 1.498 m (2.385 − 0.8874) | **2.674 m** (3.561 − 0.8874) |
| Plume footprint edge to ribbon outer feather edge (1.37 m) | 0.168 m | **1.304 m** |
| Plume centre to nearest shelf pad | 3.046 m | **3.046 m** (`pad-shelf-north`) |
| Check probe | 56 checks, 8 failures | **56 checks, 0 failures** |

- **East pool and lane.** Low east water world x **3.30..6.54**, z
  **10.59..12.02** (old x 2.81..6.39, z 12.01..14.50). Low west water x
  **−6.10..−3.18**, z **11.53..14.00** (old x −6.39..−2.81, z 12.01..14.50).
  East lane: 24 cascade verts within 1.25 m horizontally, all at h 7.43–9.15 m
  above origin (world y 7.64–9.36 m), min horizontal distance **1.056 m**
  (368 record says ≥1.053 m — 3 mm difference); 0 verts below 7 m within 1.25 m;
  below 5 m min 1.455 m. West lane: 0 verts within 1.25 m at any height.
- **Other routes (note).** South routes (0,14)→(−2,−8), (0,14)→(22,−20) and
  (0,14)→(−22,−22) pass under the high bridge: 141 / 174 / 186 verts within
  1.25 m horizontally, all at h 7.34–10.70 m above origin except buried base
  verts; 0 low verts visible above terrain within 1.25 m. Buried base vertices
  (below terrain, y −0.021) reach 1.202 m from (0,14)→(22,−20) and 0.535 m from
  (0,14)→(−22,−22) horizontally; they are underground and not visible. Arrival
  route (0,32)→(0,14) min any 1.604 m, low 3.294 m; (0,32)→(0,46) 18.521 m.
- **Wheel.** Landmark `(0, 0.2195, 14)`, `FallsWheel` 11 meshes, 7 bodies,
  ZapTarget and wonder line identical. `WheelPlinth` AABB
  `(-3.1725, 0.2195, 13.2035)..(3.1725, 0.6785, 15.2285)`: 0 cascade verts
  inside (old 16); the other six wheel bodies 0 both. Per-mesh nearest water:
  `Frame_Mill_stone` 0.2167 m, `Frame_Mill_oak` 0.9992, `Frame_River_moss`
  1.2362, `Frame_Sawn_paddle` 1.2751, `Frame_Brass_fittings` 1.4435,
  `Frame_Wet_iron` 2.0367, `Frame_Lamp_glass` 2.0644; rotors 1.94–2.06 m.
  Nearest cascade vertex to any wheel mesh is also 0.2167 m.
- **Last Drop.** `falls-lastdrop` at `(3.0, 0.212, 13.2)`, terrain 0.2123.
  Nearest any-height vertex `(2.742, 9.335, 12.596)` (high moss, h 9.126 above
  origin) 0.656 m; nearest low vertex `(3.729, 0.503, 11.831)` 1.551 m; nearest
  ground-level vertex `(3.921, 0.246, 11.886)` 1.605 m; 0 low verts within
  0.5 m (was 54).
- **Pads and beats.** Live pads: `pad-shelf-south` (7.0, 24.0) cascade min XZ
  **11.784 m**, `pad-shelf-north` (7.0, 20.2) **8.084 m**, `pad-trail`
  (9.2, 28.4) **16.522 m**; 0 cascade verts inside any 1.6 m bed (old
  9.800 / 6.015 / 14.238). Cascade nearest beats: Last Drop 0.656, wheel
  1.604, `falls-add` 6.679, `falls-count` 7.565, `falls-ledge-stone` 10.357,
  shelf 11.497, wind foot 12.189, perch 12.869. Find at
  `(24.0000, 5.3710, 36.2000)`; pickups 0.
- **Plumes.** 16 instances, mesh radius **0.8874 m**, `use_colors=false`,
  `cast_shadow` off, ground gap **−0.0408..−0.0373 m**. Seed `0x3661`: Y-scale
  draw before yaw matches **16/16** (max basis error 0.00000), yaw-first 0/16.
  Instance 0 moved `(-12.8, 19.4)` → `(-12.0, 21.6)` (origin y 0.3914 → 0.3878,
  same scale 1.00/1.04/1.00 and yaw −0.741); the other 15 spots unchanged
  (16/16 match the new list, 15/16 the old list). Nearest bowed trail centre
  **3.561 m** at (18.8, 12.8) on (0,14)→(16,15); next 3.831 (12.4, 10.2),
  3.954 (5.8, 17.4), 4.019 (−13.2, 2.6), 4.556 (−13.8, −15.6), 4.573
  (−15.6, 21.6). Nearest footprint edge to a centreline **2.674 m**. Nearest
  shelf pad **3.046 m** at (5.8, 17.4) to `pad-shelf-north` (footprint-to-bed
  0.648 m); `pad-shelf-south` 6.708 m. Nearest beat `station:falls-add`
  3.561 m. Nearest cascade vertex 2.093 m at (12.4, 10.2) (old 2.260). 32
  unfiltered sphere probes (radius 0.40 m at 0.4 and 1.0 m, mask 1): **12 hits,
  all `Walkable_col` terrain; 0 non-terrain** (old 11).
- **Arrival frame and wheel occlusion.** Arrival chase camera
  `(0.850, 2.238, 34.367)`, 1152×648. Actual highest vertex
  `(-0.052, 10.904, 11.584)` → `(649.7, 102.2)`; actual cliff tops
  `(-6.792, 10.237, 11.252)` → `(515.1, 128.5)` and
  `(7.328, 10.237, 10.123)` → `(808.8, 117.0)` (old right cliff
  `(7.328, 10.237, 10.968)` → `(814.4, 110.3)`). Wheel occlusion by cascade
  triangles from arrival: **0 of 45,116** wheel verts occluded (old 192,
  0.4%); wheel centre screen `(646.4, 287.4)` unchanged. No worse; better.
- **Walks.** Arrival forward: z 30.00 → 25.95 (4.05 m), same as old. Under the
  bridge from `(0, 8.0)`: ends `(0.00, 0.24, 12.87)`, crossed bridge true, same
  as old. East trail walk from `(3.0, 14.2)` toward `(8.0, 14.4)`: ends
  `(5.37, 0.24, 15.52)` (same old and new).
- **Dress and colliders.** `FallsDress` 10 children, 8 MultiMesh families, 514
  pieces, kerb 0 (`FallsDressKerb` absent); 188 colliders; landmark 7 bodies,
  target and wonder line identical.

## 3. Look: five stands and close looks

Own windowed runs of `qa_366_falls_views.gd` (old extract and new tree; both
11 checks / 0 failures, 21 s new / 41 s old) and `qa_368_falls_detail.gd` (both
9 checks / 0 failures, 15 s new / 31 s old). Logs and stills in
`godot/build/qa/369-audit/views-old/`, `views-new/`, `close-old/`,
`close-new/`.

| Stand | Old mean / str / colours / near | New mean / str / colours / near | Δmean | Δstr | Δcolours |
| --- | --- | --- | ---: | ---: | ---: |
| arrival | 0.606 / 0.156 / 124 / 0.562 | 0.606 / 0.155 / 125 / 0.562 | 0.000 | −0.001 | +1 |
| gate | 0.608 / 0.148 / 111 / 0.793 | 0.608 / 0.148 / 109 / 0.793 | 0.000 | 0.000 | −2 |
| far | 0.561 / 0.146 / 84 / 0.491 | 0.560 / 0.144 / 82 / 0.491 | −0.001 | −0.002 | −2 |
| east | 0.549 / 0.169 / 99 / 0.486 | 0.552 / 0.169 / 102 / 0.486 | +0.003 | 0.000 | +3 |
| west | 0.589 / 0.123 / 90 / 0.534 | 0.590 / 0.125 / 90 / 0.534 | +0.001 | +0.002 | 0 |

368's table values are within run-to-run variance of mine (≤ 0.003 mean,
≤ 4 colours). Renderer counts (`AUD366_STILL`): arrival 818 / 907,485 both;
gate 745 / 903,751 old → 744 / 903,751 new; far 569 / 829,994 → 567 / 829,418;
east 458 / 800,645 → 457 / 800,645; west 721 / 885,615 → 722 / 885,935. So
draws/prims differ by up to 2 draws / 576 prims in my run (368 said ±1 / ±336).
`AUD366_DRESS` 8 draws / 514 pieces both.

I opened all ten stand stills and all eight close-look stills myself:

- **Arrival:** old and new both read as the twin slate-teal waterfall gateway
  with the high stone bridge, gold tally diamonds and the counting wheel
  centred in front; the right pool is slightly smaller and tucked at the cliff
  foot in the new still. **Still reads as a waterfall mill.**
- **Gate:** both show the twin falls dominating the frame, the wheel under the
  open bridge and a spray plume foreground right; the right pool is smaller and
  sits at the cliff foot in the new still. **Still reads strongly.**
- **Far:** both show the twin cliffs framing the wheel and the Sunbeam Meadow
  sign under the open bridge, portal sparkles through the opening, plumes at
  the flanks; the right cliff is slightly shifted. **Still reads.**
- **East:** both show the near cliff centre-left, bridge and ribbon right, the
  wheel's timber frame and disc through the gap, plumes foreground left; the
  new right cliff is a little larger/shifted but the wheel is still visible
  through the gap. **Still reads.**
- **West:** both show the tall dark cliff and cyan ribbon right of the child
  with the bridge edge and plumes; the wheel is hidden behind the cliff in
  both. **Still reads as a landmark edge.**
- **Close look `368-pool-east` (high):** before, the white foam mound and teal
  pool spill across the brown east trail onto the stall/fence base; after, the
  brown trail and stall edge are continuous and clear, and the right pool sits
  behind them at the cliff foot as a smaller white foam mound with teal water.
  **Still reads as a pool, now with a clear walking lane.**
- **Close look `368-pool-east-low`:** both are mostly blocked by the stall
  posts; not informative (same caveat as 368).
- **Close look `368-pool-west`:** before, a teal lobe reaches the brown west
  trail; after, the pool sits west of the trail with green/brown ground
  between. **Reads clear.**
- **Close look `368-wheel-base`:** before, the foam mound sits hard against the
  mill-stone step and wheel post; after, brown/green ground separates the
  mill-stone steps from the foam mound, which sits further east at the cliff
  foot. **Reads clear of the wheel.**

## 4. Scope and state dump (windowed, old vs new)

Own windowed dumps (`qa_367_dump.gd`, unchanged from 367) on the old clean
extract and the new tree; logs in `godot/build/qa/369-audit/dump-old/`,
`dump-new/`, diff in `/tmp/369/dump-diff.txt` (copied to
`godot/build/qa/369-audit/dump-diff.txt`).

- Falls direct children 53 both; `FallsTwinCascade` position/scale/rotation
  identical `(0.0000, 0.2091, 11.6000)` / 0.92 / 0; its mesh hash changed
  (new GLB). `FallsSprayPlumes` origin hash `125a9db40df66821` →
  `234bf4b00df66821`, full hash `074ba77659d509ef` → `b5ea777259d509ef`;
  spot i=0 moved to `(-12.0, 0.3878, 21.6)`; the other 15 spots identical.
- `WindColumn` animated sub-mesh Y positions differ by 0.001–0.003 m between
  runs (same as 367 saw); all other Falls nodes identical: `FallsDress` 8
  families / 514 pieces, apron body, mill pool, `FallsWheel` 11 meshes, rotor,
  `FallsEdge`, `FallsRidge`, `FallsRidgeFoot`, `FallsStepsMesh`, `WindPerch`,
  `Trails`, `ZoneLantern`, `Ledge`.
- Scenery RNG `2702439616473644390`, layers 50, layer hash
  `290489bcbb1fce25` identical. Definitions (5 stations, 6 puzzles, 4 secrets,
  3 friends, 1 portal), story hash `810a671fd18774bf`, pickups 0, find
  `(24.0000, 5.3710, 36.2000)`, named nodes count 5 hash `3cd2b33a2b4a5981`
  identical. Other zones identical: cove 41 / `b7e2be46cafb197d` /
  `12772d84a61f48a9`; grove 39 / `9e45fe60f47e625c` / `3b9e1e607eb0dac3` /
  pickups `40:05351789103b3adc`; hollow 26 / `869c4c1955c92692` /
  `d815ec1c49c9c6d5`; meadow 21 / `f5d6fedf16c7961e` / pickups
  `40:fa5dd4af3021c94e`; peaks 33 / `f0d11de71e01ab3b` / `0b8249f4d02053a1`;
  words 39 / `3f77aaefc653a172` / `7038b2ec0274ca7d` / pickups
  `40:d98910d543d90041`.
- Colliders: 188 both; shape + parent + owner multiset identical (diff after
  stripping position = empty). 181 static XZ lines identical. XZ-only diff in
  my run: **6 lines** — 5 `falls-spouts` boxes and the Oddities boiler, all
  0.001–0.002 m (the 6th spout matched to 3 decimals this run; 367 saw all 6
  spouts at 0.003–0.049 m). 368's "7 XZ lines" is the same animated jitter at
  a different animation phase; the count varies run to run. My dump also shows
  Y jitter on 12 other animated colliders (LooseStone, paddles, friends) and
  the WindColumn, which 368's XZ-only dump did not print.
- Scope: `git diff --name-only 8583895 ccf9789` lists 13 files only (2 GLBs,
  builder, runtime spot list + comment, check/views/detail probes, credits,
  licence row, 368 record, MISSION_STATE, HANDOFF). `art_style_smoke.gd`,
  `content.json`, save, input and explorer files are unchanged; no new node,
  shadow, collider, light, script or ZapTarget; placement and scale unchanged.

## 5. Cost

Host check first: `qa_361_vsync_diag.gd` at 00:35 UTC was **uncapped** —
default **113.21 fps** (8.833 ms), off windowed 111.24, reassert 112.48,
borderless 123.95, exclusive 125.32, 1280×720 187.12, vsync on 115.75, again
117.35; host CPU 7–26%. Not the Radeon Chill 60.5 Hz cap.

Protocol: same `qa_366_falls_cycle.gd` (unchanged, copied into the old
extract), one fresh windowed process per run, Low preset, 1920×1080, HUD
hidden, Falls at `mist`, stands arrival `(0, 30)` and gate `(0, 21)` aiming at
the wheel/cascade, 150 frames per sample after a discarded warm-up sample,
vsync disabled + `max_fps=0` re-asserted, order interleaved
(`old-1,new-1,new-2,old-2,old-3,new-3,new-4,old-4,old-5,new-5,new-6,old-6`)
with one discarded warm-up run per tree first. **0 retries; all 12 runs valid
(24 samples), focused=true, refresh 120 Hz, vsync 0, max_fps 0.** Host CPU
1–23%, static memory 383 MB old / 384 MB new. Warm cache printed:
`cold=false imported_files=2130 user_shader_cache_files=279` old,
`imported_files=17820 user_shader_cache_files=279` new. Logs and
`analysis.txt` in `godot/build/qa/369-audit/cycle/` and
`godot/build/qa/369-audit/analysis.txt`.

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival | old | 78.87 (75.9–80.6) | 12.683 (12.40–13.18) | 14.97–15.84 | 24.05 | 818 / 909,871 |
| arrival | new | 79.28 (76.5–80.2) | 12.620 (12.47–13.08) | 14.75–15.78 | 23.43 | 818 / 909,871 |
| gate | old | 70.62 (69.6–71.3) | 14.162 (14.03–14.38) | 16.15–16.65 | 27.00 | 754 / 908,293 |
| gate | new | 70.95 (68.8–72.1) | 14.098 (13.86–14.53) | 16.19–16.93 | 26.46 | 754 / 908,293 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | −0.220, −0.070, −0.050, +0.490, +0.070, −0.600 | **−0.063** | 0.357 | [−0.438, +0.311] | 0.508 | 2/6 |
| gate | +0.500, −0.470, −0.010, −0.110, −0.240, −0.050 | **−0.063** | 0.322 | [−0.401, +0.275] | 0.459 | 1/6 |

- **Cost verdict.** In this quiet uncapped session both means are slightly
  negative (new faster by 0.06 ms), far below the 80% floor, and both CIs
  include zero. At 95% a cost larger than about +0.31 ms arrival or +0.28 ms
  gate is ruled out here. 368's own logs reanalyzed through the same analyzer
  give its exact table: arrival old 63.22 / 16.037, new 62.10 / 16.248,
  **+0.212** [−1.114, +1.537] floor 1.800 4/6; gate old 57.18 / 17.670, new
  55.55 / 18.273, **+0.603** [−1.387, +2.594] floor 2.703 3/6; 0 retries; 45
  floor held all 12; 75 aim 0/6 all four sets; old imported 2,148 / new 17,784.
  Those numbers are correct for that slower session. A real cost is not proven
  in either session.
- **The 40.1 fps run.** In 368's logs `new-6.log` gate is 40.1 fps (24.94 ms,
  135 over-22 frames) and `old-6.log` gate at the same time is 45.1 fps
  (22.16 ms, 85 over-22 frames); the rerun pair 6b (old then new) gave old
  48.9 / 45.5 fps and new 52.6 / 46.2 fps. The old tree also degraded at the
  same moment, and the rerun passed, so the 40.1 fps run is host contention,
  not a tree-specific cost. The 45 fps floor still depends on host state: in
  my quiet session the lowest mean was 68.8 fps (new gate), and every run
  passed with margin; in a contended session either tree can approach 45.
- **75 fps aim.** In my session arrival met 75 fps in **6/6 old** (min 75.9)
  and **6/6 new** (min 76.5); gate met it **0/6 old** (max 71.3) and **0/6
  new** (max 72.1). So the aim is met at arrival on both trees in a quiet
  session and is not met at the gate; it remains host-dependent.
- **Geometry ledger.** Authored 9,216 tris (cascade 1,952 + plume 454 × 16 =
  7,264); net +8,940 vs pre-366 including the 276-tri kerb removal; +1 net
  draw. Renderer counter: arrival 818 draws / 909,871 prims, gate 754 /
  908,293 prims, identical old and new in all 12 runs (the counter counts a
  MultiMesh mesh once, not per instance).

## 6. Checks, probes and suite

- `qa_366_falls_check.gd`: new tree **56 checks / 0 failures, 14 s**; old
  extract **56 checks / 8 failures, 14 s**. The eight old failures are the
  plume spot identity (15/16 matched) plus the seven defect checks (east
  water, west water, low east/west, low water all routes, plinth, wheel frame,
  Last Drop). Key new log line: `AUD366_CHECK_DONE plumes=16
  nearest=3.05(pad-shelf-north) trail=3.56 edge=2.67 pad=3.05 water_east=0(1.46)
  water_west=0(1.51) low_water=0(1.46) plinth=0 frame=0.217 ld_low=1.551
  probes=32 colliders=188 checks=56 errors=0`.
- **Check-probe correction.** 368 says "no check was weakened" and "adds 10
  checks". The old probe had 46 checks; the new one has 56: 11 checks added
  and **1 old check dropped** — the corridor mid-air check (`|x| < 3.0 m`
  between 0.3 and 7.0 m) is still computed and printed
  (`AUD366_CORRIDOR ... mid_air_under_3p0=0`) but is no longer a `_check`
  (my own probe checks it: 0 verts). The plume centre check changed its
  threshold literal from 1.4 to 1.25 because it now measures the real bowed
  centreline instead of straight segments, and a new footprint-edge ≥ 1.25 m
  check was added (stricter overall: old centre-to-bowed-centreline 2.385 m,
  new 3.561 m). Net +10 checks. The arrival frame check now uses real cliff
  tops (stricter) and adds a frame-margin check.
- `qa_366_falls_views.gd`: 11/0 old and new; node name fixed to
  `FallsTwinCascade` (log reads it).
- `qa_368_falls_detail.gd`: 9/0 old and new; four close stills each.
- `qa_366_falls_cycle.gd`: 12 valid runs + 2 warm-ups, 0 retries.
- Own probes: `qa_369_frame.gd` 2/0 (42 s new, 39 s old), `qa_369_detail.gd`
  2/0 (20 s new, 20 s old); both call `_complete()` on their last line and
  neither is in `run_suite.sh` (grep 369 = no match). All 366/367/368 probes
  also call `_complete()` and none is in `run_suite.sh`.
- 368's suite log (`godot/build/qa/368-falls-suite/`) verified: 76 `.log`
  files, 3,461 `^PASS`, 0 `^FAIL`, summary `commit=2e8429327bef52d047873de04e0de2eece68f452`,
  `tree=clean`, `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`.

### Own clean-tree suite

Started 00:44 UTC on the committed clean tree `0b8337a` (own probes commit;
`git status --short` empty) with the brief's command:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/369-audit/suite-clean
```

Summary written 2026-12-17 01:04:50 UTC
(`godot/build/qa/369-audit/suite-clean/suite-summary.txt`):

```
commit=301fa5a95c107b1bfb6f06fd9ef7a10368d6c181
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The summary commit is `301fa5a`, the docs-only commit (audit record, 368/366
records, MISSION_STATE, HANDOFF) made while the suite was running; the suite
started on clean `0b8337a` and `git diff --name-only 0b8337a 301fa5a` is those
5 docs files only (no code or probe change). Recount: **76 `.log` files,
3,461 `^PASS`, 0 `^FAIL`**, exit code 0; no 369 probe log in the suite. Key
logs: `version_stamp` 9/0 (`godot-alpha.11.67`), `art_style` 44/0, `game_feel`
43/0, `reachability` 128/0, `bridge_cross` 8/0, `ground_sites` 50/0,
`third_person` 53/0. No probe was added to `run_suite.sh`; no version bump,
export or seal.

## 7. Corrections made to the 368 record (and notes)

In `docs/qa/368-falls-fix.md`:

1. Plume footprint-edge row: before value corrected from `0.168 m (feather,
   367)` to **1.498 m** (2.385 − 0.8874 exact radius; 0.168 m was the old gap
   to the ribbon's outer feather edge using 1.37 m half-width and 0.847 m
   radius); after **2.674 m**; new feather gap **1.304 m**. Verdict row wording
   clarified: every plume footprint edge is ≥ 2.674 m from every bowed trail
   centreline (needs 1.25 m).
2. Check probe: "no check was weakened" / "adds 10 checks" corrected to: 11
   checks added, 1 old check (corridor mid-air `|x| < 3.0 m`, 0.3–7.0 m)
   dropped as a `_check` but still computed and printed 0 (369 probe checks it
   0); plume centre threshold literal 1.4 → 1.25 because the measured line is
   now the real bowed centreline, plus a new footprint-edge ≥ 1.25 m check;
   net +10 checks (46 → 56).
3. East overhang: minimum horizontal distance corrected from 1.053 m to
   **1.056 m** (24 verts, world y 7.64–9.36 m).
4. Dump collider jitter: "7 XZ lines differ" corrected to "6–7 XZ lines differ
   (5–6 `falls-spouts` boxes and the Oddities boiler, 0.001–0.049 m depending
   on animation phase; 369 run: 6 lines, 0.001–0.002 m)".
5. Views: "within ±0.001 mean / ±1 structure / ±3 colours" and "±1 draw /
   ±336 prims" corrected to the 369 measured spread: ±0.003 mean, ±0.002
   structure, ±3 colours; ±2 draws, ±576 prims (far −2 draws / −576 prims,
   west +1 / +320).
6. Last Drop any-height vertex world y 9.336 → 9.335 (rounding).
7. Added `## 9. 369 audit` pointer section with the above and the perf note.

In `docs/qa/366-falls-look.md`: added `## 9. 368 fix` note that the 368 fix
superseded the defect numbers for the current tree (east/west trail, plinth,
wheel frame, Last Drop, plume spot, right cliff top, right pool extents) and
points to `docs/qa/368-falls-fix.md` and this audit; the 366 numbers remain the
366-art record.

`godot/ASSET_CREDITS.md` and `docs/licence-audit.md` row 92: checked against
the measured hashes, sizes, bounds, clearances and rebuild note — accurate, no
change needed.

## 8. Not proven / not done

- No child or human playtest, no audio listening, no motion review of the east
  trail or wheel foam.
- Last Drop at dusk/night not re-probed visually; only geometry clearance
  measured and the secret definition verified unchanged.
- No GPU timer; cost is frame-time delta only. 75 fps aim remains unmet at the
  gate on both trees in this session.
- No cold cache, no CI run, no export or seal made; version stays
  `godot-alpha.11.67`.
- Headless MultiMesh reads identity; all MultiMesh evidence here is windowed.
