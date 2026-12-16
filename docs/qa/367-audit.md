# 367 — Independent audit of the 366 Falls zone look pass

Date: 16 December 2026
Branch: `godot-development`
Start HEAD = origin: `e66490a` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/366-falls-look.md` and the changes in `60b1e09..e66490a`
(`1137c0c` art/probes/record, `e66490a` suite line).
Own probes: `godot/tools/qa/qa_367_frame.gd`, `qa_367_detail.gd`,
`qa_367_dump.gd` (all non-suite, each calls `_complete()` on its last line).
Own old tree: clean extract of `60b1e09` (`git archive 60b1e09 godot`) in the
temp folder with its own `--headless --import` (2,126 imported files).
No art, runtime, collider, pickup, find, pin, ceiling, fog, exposure, export or
seal was changed. No version bump.

## Verdicts

| Item | Verdict |
| --- | --- |
| 1. Landmark `FallsTwinCascade` | **PASS WITH CORRECTION** — asset, hashes, size, placement, foot, no shadow/collider/light/script/ZapTarget and arrival read verified; rebuild is **not** byte-identical; 366 shoulder pixels are nominal; measured defects: right pool/foam overlaps the east trail and touches the wheel plinth box (reported, not fixed). |
| 2. Spray plumes `FallsSprayPlumes` | **PASS WITH CORRECTION** — GLB, 16 instances, seed `0x3661`, spacing to beats/pads, no collider/light/script verified; nearest actual (bowed) trail centre is 2.385 m, not 3.03 m (the 366 check used straight segments); that plume stands 0.17 m from the ribbon's outer feather edge. |
| 3. Kerb removal and nothing else moved | **PASS WITH NOTE** — windowed old/old2/new dumps: only the expected Falls lines changed; 23 kerb cubes gone, 8 dress families and all other nodes/hashes identical; 188 colliders, same shapes/owners, 181 identical XZ lines, 7 jitter lines (max 0.049 m); my old-vs-old2 had 5 jitter lines, not 3. |
| 4. Look | **PASS WITH CORRECTION** — own views within ±0.002 / ±2 colours of 366; all ten stills opened; arrival, gate and far read as a twin waterfall-mill gateway, kerb line gone, no obvious float/clip at the five mist stands; shoulder numbers and trail/clearance wording corrected. |
| 5. Cost | **PASS WITH NOTE** — my own paired 6+6 (host uncapped): arrival +0.207 ms CI [−0.329, +0.743], gate +0.132 ms CI [−0.101, +0.364], both below the 80% floor; 366's +1.067/+0.983 from its slower session not reproduced; a ~1 ms cost is not proven. |
| 6. Checks, probes and suite | **PASS** — check 46/0, views 11/0, own probes 2/0 each; 366 probes call `_complete()` and are not in `run_suite.sh`; own clean-tree suite on `e51bc91`: 76 entries / 3,461 PASS / 0 FAIL / exit 0 / `tree=clean`; 366 suite log verified; views probe name typo noted. |

## 1. Landmark

### Asset and builder

- `godot/assets/models/falls-twin-cascade.glb`: 167,212 bytes, SHA-256
  `9ffa04eb93b1d72b9eed1d3c4f06b0a1631e747b1533595d56a4e3b90b9453fa`
  (matches 366). Parsed GLB: 1 mesh, 1 primitive, 3,854 vertices, **1,952
  triangles**, 1 material `FallsTwinCascadeVertex`, attributes
  POSITION/NORMAL/TEXCOORD_0/COLOR_0. Bounds x −11.3466..11.2973, y
  −0.3500..11.6250, z −3.6466..3.1500 (22.6439 × 11.9750 × 6.7966 m at scale
  1.0). 366's figures are correct.
- `tools/blender/build_falls_cascade.py`: 15,956 bytes, SHA-256
  `17a4981a01cefea6ba18b7629ede6b8e9c63fa2da0ff4eb7016e499e518fb139`
  (matches 366 and the licence row).
- **Rebuild correction.** Two rebuilds with the committed builder (Blender
  4.5.3, temp copy so the tracked GLBs were not overwritten) gave
  `22dd6cd7…` and `717dac7c…` for the cascade (same 167,212 bytes) and
  `eb89c877…` and `fd72f1d8…` for the plume (same 42,788 bytes). Comparison:
  all 3,854 cascade vertices (position, colour, normal, UV; 968 for the plume)
  are identical and in the same order, and the triangle set (by vertex
  positions) is identical (1,952 / 454 triangles, 0 diffs), but **index order
  differs from run to run** (540–1,044 differing index rows). Neither GLB
  rebuilds byte for byte. 366's "byte for byte" claim and the credits' sentence
  are corrected.
- Builder docstring note (file not edited, to keep its recorded hash): it says
  the centre stays open `|x| < 3.6 m, ground to about 8 m`; measured 223
  vertices lie inside `|x| < 3.6 m` below 8.0 m above the origin, the open
  width below 7.0 m is `|x| < 2.806 m` at ground level and 3.342 m in the
  0.3–7.0 m band, and the bridge underside (|x| < 1.5 m, z near 11.6) starts
  8.979 m above the origin. It also calls the plume "about 1.5 m tall and
  1.4 m wide"; measured 1.565 × 1.694 m.

### Runtime facts (windowed, own probe)

- `FallsTwinCascade` Node3D, parent `@Node3D@2441`, one mesh child, 1 surface,
  1,952 tris, vertex colours, material override, `cast_shadow` off, 0
  scripts/colliders/ZapTargets/lights. Position `(0.0000, 0.2091, 11.6000)`,
  rotation 0, scale `0.92, 0.92, 0.92`.
- `_ground_at(0, 11.6)` = `_terrain_height` = `_dress_ground` = `0.2091`, so
  foot = `0.0000`.
- Real vertex AABB (3,854 verts): min `(-10.4389, -0.1129, 8.2451)`, max
  `(10.3935, 10.9041, 14.4980)`, size **20.8324 × 11.0170 × 6.2529 m**, top
  **10.6950 m** above the origin/ground. 366's 20.83 × 11.02 × 6.25 and 10.695
  are measured, not nominal.
- Ground contact: terrain over the footprint ranges 0.195–0.394 m (origin at
  0.2091; left cliff 0.266, right cliff 0.200, pools 0.240 / 0.212). Bottom
  band (h < 0.02 m, 510 verts): gap −0.479..+0.008 m, 0 verts above 0.12 m,
  204 below −0.12 m; lowest 8 vertices all sink 0.31–0.48 m. **No float or
  gap.** No clipping at legible play distance in the stills.

### What it does to the walking line and neighbours

Own probe (`qa_367_frame.gd`, 2 checks / 0 failures, 36 s) and detail probe
(`qa_367_detail.gd`, 2 checks / 0 failures, 17 s):

- Corridor: 0 vertices with `|x| < 2.6 m` below 7.0 m above the origin; 0 with
  `|x| < 3.0 m` between 0.3 and 7.0 m. Min `|x|` is 2.806 m (a ground-level
  pool vertex at y 0.246), 3.342 m in 0.3–7.0 m. Bridge underside over the
  centre is 8.979 m above the origin.
- Pads and clear beds: cascade min XZ to `pad-shelf-south` (7.0, 24.0)
  **9.800 m**, to `pad-shelf-north` (7.0, 20.2) **6.015 m**, to `pad-trail`
  (9.2, 28.4) **14.238 m**; **0** vertices within 1.6 m of any pad. Shelf
  (4.2, 24.0) 9.510 m, wind pad (11, 24) 9.921 m, WindPerch (14, 24)
  10.744 m, zone lantern (0, 0.370, 36) 21.989 m, spawn (0, 32) 18.080 m,
  wind-shell find (24, 5.371, 36.2) 26.284 m, puff log (−27, 3.0) 18.474 m,
  stations/puzzles/friends/secrets min 5.921 m (`falls-add`). Pickups: none in
  Falls (0). Lip `FallsEdge` nearest 9.103 m, ridge 11.180 m, ridge foot
  12.543 m, steps mesh 8.673 m.
- Wheel: landmark `(0, 0.2195, 14)`, scale 1.35, `FallsWheel` 11 meshes
  (45,116 verts), rotor, 7 bodies (`WheelDisc`, `WheelGantryL/R`, `WheelPierL/R`,
  `WheelPlinth`, auto), ZapTarget and wonder line identical. Cascade min XZ to
  the wheel centre is **1.604 m** (the high bridge/crest at 9.86 m world y) and
  **2.829 m** for geometry below 3.0 m. From the arrival camera (cam
  `(0.85, 2.238, 34.367)`, 1152×648, wheel centre screen `(646.4, 287.4)`) only
  **192 of 45,116** wheel vertices (0.4%) are occluded by cascade triangles:
  the counting wheel stays clearly visible, centred under the bridge.
- **Defect found (reported, not fixed): east trail overlap.** The cascade's
  right plunge pool/foam/spray overlaps the worn trail route
  `(0, 14) → (16, 15)` (the trail to station `falls-add`): **887 low vertices
  (h ≤ 2.5 m) lie within 1.25 m of the bowed centreline and 821 within 0.88 m**,
  min centreline distance **0.007 m** at `(3.588, 1.037, 13.578)` (0.83 m
  above the origin), max penetration 1.243 m, heights up to 2.291 m above the
  origin. This is the right waterfall foot, not the arrival or south trail.
- **Defect found (reported, not fixed): wheel base near-touch.** The right
  plunge FoamR vertex at `(3.1363, 0.5034, 12.7994)` is **0.0234 m** from the
  wheel `Frame_Mill_stone` vertex `(3.1252, 0.4832, 12.7951)`, and **16**
  cascade vertices lie inside the `WheelPlinth` collision AABB
  `(-3.172, 0.220, 13.203)..(3.172, 0.679, 15.228)`. No collider is added and
  the wheel still works; visually the foam meets the mill-stone base.
- **Grazes:** the west trail `(0, 14) → (-17, 17)` has 11 ground-level left
  pool vertices within 1.25 m of its centreline (min 0.985 m, max penetration
  0.265 m, heights 0.04–0.28 m). The south-sub trail `(0, 14) → (-22, -22)`
  has 15 buried foot vertices within 1.25 m (heights −0.32..−0.07 m, under
  ground). Arrival trail `(0, 32) → (0, 14)` min 2.808 m, south-more
  `(0, 14) → (-2, -8)` 2.365 m, south-order `(0, 14) → (22, -20)` 1.386 m,
  portal route 18.080 m; all clear.
- Last Drop secret at `(3, 0.212, 13.2)` (dusk/night only): nearest cascade
  vertex XZ **0.153 m** at `(2.992, 0.503, 13.353)` (0.291 m above ground);
  nearest ground-level (h < 0.15 m) vertex 0.325 m; 54 low vertices within
  0.5 m XZ. No collider, secret not moved; its dusk visibility was not
  re-probed (same limit as 366).
- Walk tests (real W input): arrival `(0, 30)` walks z 30.00 → 25.95 (4.05 m);
  starting south of the bridge at `(0, 8.0)` walks to z 12.87, crossing under
  the bridge (z > 11.6) with no obstruction, then meets the wheel area.
- Arrival frame: actual highest vertex `(0.027, 10.904, 11.596)` unprojects to
  `(649.7, 102.2)`; 366 check's nominal crest `(0, y + 11.625×0.92, 11.6)` is
  `(650.8, 102.0)` (delta −1.1, +0.2 px). Actual highest cliff vertices
  (`|x| > 3 m`): `(-6.792, 10.237, 11.252)` → `(515.1, 128.5)` and
  `(7.328, 10.237, 10.968)` → `(814.4, 110.3)`. 366's shoulders `(446.2, 165.4)`
  and `(894.6, 141.2)` are **nominal points** at `±width/2, crest − 2.4 m`, not
  mesh vertices (deltas +68.8, −36.9 and −80.2, −30.9 px). Corrected in the
  366 record. Both actual cliff tops are in frame and frustum.

## 2. Spray plumes

- `falls-spray-plume.glb`: 42,788 bytes, SHA-256
  `40a9b6e265b5be7c783c0fe9a1c66095a67df40ebd0cfbf3d1e7acee8db5c334`
  (matches). Parsed: 1 primitive, 968 vertices, **454 triangles**, material
  `FallsSprayPlumeVertex`, COLOR_0 present; bounds x −0.8667..0.8272, y
  −0.0200..1.5450, z −0.8287..0.8400 (1.6939 × 1.5650 × 1.6687 m). 366's
  bounds are correct.
- `FallsSprayPlumes` MultiMeshInstance3D, 16 instances, one 454-tri mesh
  (7,264 authored tris across instances), vertex colours, `use_colors=false`,
  material override, `cast_shadow` off, 0 scripts/colliders/ZapTargets/lights.
  Windowed dump: instance origin hash `125a9db40df66821`, full hash
  `074ba77659d509ef`; all 16 origins/scales match the 16 fixed spots
  (x, z, scale; e.g. `i=0 (-12.80, 0.3914, 19.40) scale 1.00,1.04,1.00`,
  `i=6 (5.80, 0.1985, 17.40) scale 0.90,0.93,0.90`).
- Own seed `0x3661`: reproducing the runtime call order (`randf_range(0.94,
  1.06)` for Y scale drawn **before** `randf()` for yaw) matches **16/16**
  transforms with max error 0.00000. (The opposite order matches 0/16.)
- Ground contact: plume base gap −0.0408..−0.0373 m (sits into terrain, no
  gap).
- Spacing: nearest beat/pad centre-to-centre **3.046 m** at (5.8, 17.4) to
  `pad-shelf-north` (7.0, 20.2) — matches 366's 3.05 m. Next: `pad-trail`
  3.418 m at (10.4, 31.6), `falls-add` 3.561 m at (18.8, 12.8), `Friend0`
  3.985 m at (−8.2, 31.2), `falls-count` 4.808 m. Cascade footprint nearest
  2.260 m at (12.4, 10.2) and 2.403 m at (−11.8, 8.6), both outside the
  plume's 0.85 m radius; clear.
- **Correction: trail distance.** The 366 check measures to straight segments
  and reports 3.03 m at (5.8, 17.4). Against the **actual bowed trail
  centrelines** (`IslandPaths` bow formula, 7 routes), the nearest plume centre
  is **2.385 m** at `(-12.8, 19.4)` to the route `(0, 14) → (-17, 17)`; the
  ribbon half-width is 1.25 ± 0.12 m and the plume's max horizontal radius is
  0.847 m, leaving **0.168 m** to the outer feather edge (using 1.37 m) or
  about 0.6 m to the visible 0.92-alpha lane. Next nearest centres: 3.561 m
  (18.8, 12.8), 3.831 m (12.4, 10.2), 3.954 m (5.8, 17.4), 4.019 m
  (−13.2, 2.6), 4.556 m (−13.8, −15.6). Corrected in the 366 record and
  credits.
- Collision probes: 32 unfiltered spheres (radius 0.40 m at 0.4 and 1.0 m,
  mask 1): **11 hits, all `Walkable_col` terrain at h 0.4; 0 non-terrain.**
  Matches 366's "0 collider hits (only the terrain reports)".

## 3. Kerb removal and nothing else moved

Own windowed dumps (`qa_367_dump.gd`): new tree, old clean extract run twice
(old, old2). Logs in `godot/build/qa/367-audit/` (dump-old.log, dump-old2.log,
dump-new.log, dump-diff.txt).

- Falls direct children **51 → 53**; only `FallsTwinCascade` (Node3D, 1 child)
  and `FallsSprayPlumes` (MultiMeshInstance3D, 16 inst) are added. Falls child
  hash changes for those two and for `FallsDress` 11 → 10 children only.
- `FallsDressKerb` present old (`inst=23`, origin hash `949419ce6ef36200`, full
  hash `2c4d89f99be6f98e`, BoxMesh 24 verts / 36 indices = 12 tris per box,
  276 authored tris), **absent** new; `kerbs=0`. The other 8 MultiMesh families
  have **identical origin, full-transform, tint and mesh hashes** old vs new:
  `FallsDressGrass` 374, `FallsDressBushes` 11, `FallsDressBoulders` 13,
  `FallsDressFlowers` 38, `FallsWindRing` 13, `FallsWindPosts` 6,
  `FallsPathApron` 54, `FallsFrameShrubs` 5 = **514 pieces**; `FallsDress`
  children 10 (8 batches + apron body StaticBody with 54 box shapes + mill pool
  mesh; mesh hash identical old/new). 9 draws / 537 → 8 / 514 verified in own
  views log.
- Falls scenery: `rng=2702439616473644390`, layers 50, layer hash
  `290489bcbb1fce25` identical old/new/all; other zones all identical:
  cove 41 / rng −2905092805382076337 / `b7e2be46cafb197d` / layers
  `12772d84a61f48a9`; grove 39 / `3496584422768266163` / `9e45fe60f47e625c` /
  `3b9e1e607eb0dac3` / pickups 40:`05351789103b3adc`; hollow 26 /
  `7254021588329108805` / `869c4c1955c92692` / `d815ec1c49c9c6d5`; meadow 21 /
  `f5d6fedf16c7961e` / pickups 40:`fa5dd4af3021c94e`; peaks 33 /
  `1439757779517835236` / `f0d11de71e01ab3b` / `0b8249f4d02053a1`; words 39 /
  `−5881320315561459617` / `3f77aaefc653a172` / `7038b2ec0274ca7d` / pickups
  40:`d98910d543d90041`. Non-collider diff old vs new has no other-zone line.
- Untouched nodes (identical hashes old vs new): `FallsWheel` (11 meshes,
  `Frame_Mill_oak/stone/Brass_fittings/Sawn_paddle/Wet_iron/River_moss/Lamp_glass`,
  `Rotor_Brass_fittings/Mill_oak/Sawn_paddle/Wet_iron`), `WheelRotor`,
  `FallsEdge` 10 instances, `FallsRidge` 12, `FallsRidgeFoot` 10,
  `FallsStepsMesh` 6, `WindPerch` + `WindPerchBody`, `WindColumn` (animated
  swirl sub-meshes vary between runs, including two old runs), `Trails`,
  `ZoneLantern` at `(0, 0.3703, 36)` (17 children), `Ledge` at
  `(4.2, 0.2905, 24)` top 3.19052. Pads: `pad-shelf-north`
  `(7.0, 0.2211, 20.2)`, `pad-shelf-south` `(7.0, 0.2619, 24.0)`, `pad-trail`
  `(9.2, 0.3277, 28.4)`; wind at `(11.0, 0.2428, 24.0)`.
- Definitions full hashes, story hash `810a671fd18774bf`, pickups count 0,
  find `(24.0000, 5.3710, 36.2000)`, named count 5 hash
  `3cd2b33a2b4a5981` identical old/new (matches 366).
- Colliders: **188** on all three dumps; shape + parent + owner multiset
  identical; 181 static XZ lines identical. Old vs new: **7 lines differ**, all
  XZ jitter on animated props — 6 `falls-spouts` boxes 1.38×1.04×1.10
  (`(19.520,-10.120)→(19.528,-10.094)`, `(19.989,-8.596)→(19.976,-8.639)`,
  `(20.397,-7.271)→(20.392,-7.287)`, `(20.898,-5.641)→(20.912,-5.595)`,
  `(21.437,-3.890)→(21.438,-3.887)`, `(21.872,-2.476)→(21.857,-2.523)`;
  **0.003–0.049 m**) and the auto Oddities boiler box 1.12×1.12×0.86
  (`(1.756,27.133)→(1.763,27.136)`, 0.008 m). Old vs old2: **5** spout lines
  differ by 0.001 m (366's own old-vs-old2 had 3 lines; the count varies with
  animation phase and the jitter range in my run reaches 0.049 m, not 0.02 m).
  Corrected wording in the 366 record.
- Pins/ceilings/fog/exposure: `godot/tests/art_style_smoke.gd` and
  `content.json` are unchanged in `60b1e09..e66490a`; only the Falls blocks of
  `island_runtime.gd` changed under `godot/world` (93+/8−). `art_style` passes
  44/0 in the suite.

## 4. Look measure and stills

Own windowed runs of `qa_366_falls_views.gd` (same file as 366): old clean
extract of `60b1e09` and new tree (`godot/build/qa/367-views-new/`); both 11
checks / 0 failures, 20 s.

| Stand | Own old mean / str / colours / near | Own new mean / str / colours / near | Δstr | Δcolours | 366 new (mean/str/col/near) |
| --- | --- | --- | ---: | ---: | --- |
| arrival | 0.619 / 0.151 / 109 / 0.562 | 0.606 / 0.155 / 121 / 0.562 | +0.004 | +12 | 0.606/0.155/121/0.562 |
| gate | 0.637 / 0.130 / 94 / 0.793 | 0.609 / 0.149 / 112 / 0.793 | +0.019 | +18 | 0.609/0.149/112/0.793 |
| far | 0.596 / 0.135 / 79 / 0.491 | 0.561 / 0.145 / 82 / 0.491 | +0.010 | +3 | 0.561/0.145/82/0.491 |
| east | 0.584 / 0.154 / 98 / 0.486 | 0.552 / 0.170 / 100 / 0.486 | +0.016 | +2 | 0.551/0.169/101/0.486 |
| west | 0.605 / 0.119 / 84 / 0.534 | 0.589 / 0.123 / 89 / 0.534 | +0.004 | +5 | 0.590/0.123/89/0.534 |

Own old values differ from 366's by ≤0.002 structure/mean and ±2 colours;
new values match within ±0.001 and ±1 colour (render variance). 366's table is
accurate; my deltas are +12/+18/+3/+2/+5 colours, +0.004/+0.019/+0.010/+0.016/
+0.004 structure, mean −0.013/−0.028/−0.035/−0.032/−0.016. `AUD366_DRESS
draws=9 pieces=537` old → `8 / 514` new. Renderer counts: arrival
817/905,355 → 818/907,485; gate 743/901,345 → 744/903,751; far 567/827,624 →
567/829,418; east 457/798,515 → 458/800,645; west 720/883,469 → 721/885,599
(within the 1-draw variance 366 noted; far old 743 vs 742).

I opened all ten downscaled stills myself (old and new at all five stands):

- **Arrival:** old = flat green field, counting wheel small, dense pale cream
  kerb blocks lining the path; new = the twin slate-teal cliffs with cyan
  water ribbons, high stone bridge with pale crest and gold tally diamonds
  frame the counting wheel, which stays centred and readable; the pale kerb
  block line is gone and the path/apron reads clean. **Reads as a waterfall
  mill.**
- **Gate:** old = wheel and timber frame on open field; new = the twin falls
  dominate, bridge and ribbons fill the frame, the wheel stands under the open
  bridge, a white-cyan spray plume sits foreground right on its slate ring.
  **Reads strongly.**
- **Far:** old = open field with the Sunbeam Meadow sign and wheel in the
  distance; new = two tall dark cliffs rise in front of/around the sign, the
  bridge spans above, the portal sparkles and sign remain visible through the
  opening, spray plumes appear at both flanks. **Reads.**
- **East:** old = open field, wheel and sign; new = foreground dark cliff fills
  the centre-left, bridge and ribbon at right, the wheel's timber frame and
  disc show through the gap between the cliffs, two plumes in the foreground
  left. The wheel is partly framed/hidden by the near cliff, not fully blocked.
  **Reads.**
- **West:** old = open green field with tiny wheel far away; new = tall dark
  cliff and cyan ribbon rise right of the child with the bridge edge, a large
  plume foreground left and smaller plumes mid/right. The wheel is hidden
  behind the cliff from this stand (366 did not claim it visible here).
  **Reads as a landmark edge.**
- Plumes read as white-cyan faceted splash fans on dark slate rings with teal
  puddles, distinct from grass, flowers and the Peaks crystals. No obvious
  floating, clipping, misplacement or broken silhouette at the five mist
  stands. The measured right-pool/east-trail overlap, wheel-base 0.023 m
  near-touch and Last Drop proximity are not obvious at these five stands but
  are real at the wheel/plume level; reported, not fixed.
- **Probe note:** `qa_366_falls_views.gd` prints `AUD366_READ` for
  `"FallsTallyCascade"` (a wrong name); the real node is `FallsTwinCascade`, so
  only the plume line prints. No check fails; reported, not edited.

## 5. Cost

Own host check first: `qa_361_vsync_diag.gd` at 22:11 UTC was **in the 60.5 Hz
cap** (all states 60.54–60.58 fps / 16.51 ms), so no timing was measured then.
Re-checked at 22:23 UTC: **uncapped** — default **111.30 fps** (8.985 ms),
vsync off windowed 109.42, reassert 111.21, other states 108.27–182.20 fps.
Paired runs then started after 22:23 UTC.

Protocol: same `qa_366_falls_cycle.gd` (SHA-256
`08a430a3c8954fd16d0a936b04c922894907ab31cb1db5503137175430fd4c77`, copied
unchanged into the old extract), one fresh windowed process per run, Low preset,
1920×1080, HUD hidden, Falls at `mist`, stands arrival `(0, 30)` and gate
`(0, 21)` aiming at the wheel/cascade, 150 frames/sample after a discarded
warm-up sample, vsync disabled + `max_fps=0` re-asserted, order interleaved
(`old-1,new-1,new-2,old-2,old-3,new-3,new-4,old-4,old-5,new-5,new-6,old-6`)
with one discarded warm-up run per tree first. **0 retries; all 12 runs valid
(24 samples), focused=true, refresh 120 Hz, vsync 0, max_fps 0.**
Host CPU load 0–38% (one sample 38%, all others ≤15%), static memory 382–383
MB. Warm cache printed: `cold=false imported_files=2126
user_shader_cache_files=279` old, `imported_files=17716
user_shader_cache_files=279` new. Logs and `analysis.txt` copied to
`godot/build/qa/367-audit/cycle/`.

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival | old | 79.48 (68.4–82.5) | 12.637 (12.12–14.61) | 14.64–17.16 | 25.71 | 817 / 907,741 |
| arrival | new | 77.93 (72.4–79.9) | 12.843 (12.51–13.81) | 15.18–16.35 | 22.43 | 818 / 909,871 |
| gate | old | 72.27 (69.6–73.0) | 13.845 (13.71–14.37) | 15.95–16.92 | 25.94 | 752 / 905,887 |
| gate | new | 71.53 (71.1–71.9) | 13.977 (13.91–14.06) | 16.07–16.98 | 26.96 | 754 / 908,293 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +0.470, +0.220, +0.540, +0.280, −0.800, +0.530 | **+0.207** | 0.511 | [−0.329, +0.743] | 0.728 | 5/6 |
| gate | +0.230, +0.170, +0.170, +0.230, −0.310, +0.300 | **+0.132** | 0.222 | [−0.101, +0.364] | 0.316 | 5/6 |

- 366's own logs re-run through the analyzer give its exact table: arrival old
  69.88 / 14.327, new 65.32 / 15.393, +1.067 [−0.567, +2.700] floor 2.218 4/6;
  gate 62.12 / 16.103, new 58.62 / 17.087, +0.983 [−0.140, +2.106] floor 1.525
  4/6; 0 retries; 45 fps held all 12. Those numbers are correct for that
  session, which ran much slower (old gate 62.1 fps vs 72.3 here; old arrival
  69.9 vs 79.5 here).
- **Is a ~1 ms cost real?** Not proven. In this uncapped, faster session both
  means are small positive (+0.207 / +0.132 ms, 5/6 pairs slower each) but
  both are below their 80% floor and both 95% CIs include zero. At 95% a cost
  larger than about +0.74 ms arrival or +0.36 ms gate is ruled out in this
  state; 366's +1.07 / +0.98 ms is not reproduced. The authored change is the
  same in both sessions: **+8,940 triangles and +1 draw** (cascade 1,952 +
  plumes 16×454 = 7,264 − kerb 276). Renderer counter: +2,130 prims arrival
  (907,741 → 909,871 = 1,952 + 454 − 276), +2,406 prims gate (905,887 →
  908,293 = 1,952 + 454), draws +1 arrival (817 → 818) and +2 gate (752 → 754).
  The renderer counter counts a MultiMesh mesh once, not per instance.
- **Floors and aim.** 45 fps floor (22.22 ms): **held in all 12 runs**, lowest
  mean 68.4 fps (old arrival pair 5). Over-22 ms frames: 3 old + 2 new total at
  arrival, 12 old + 12 new at gate; max 22.43–26.96 ms. 75 fps aim: arrival
  **5/6 old** (min 68.4) and **5/6 new** (min 72.4), gate **0/6 old** and
  **0/6 new** (max 73.0 / 71.9). So the 75 aim is met at arrival in most runs
  on both trees here and never at the gate; it is host-dependent and remains
  unmet at the gate. No ceiling was raised and no bar moved.

## 6. Checks, probes and suite

- `qa_366_falls_check.gd` re-run windowed (`godot/build/qa/367-check/`):
  **46 checks / 0 failures, 14 s**, `AUD366_CHECK cam=(1.0, 2.0, 34.0)
  view=(1152.0, 648.0) top=(650.8, 102.0) left=(446.2, 165.4)
  right=(894.6, 141.2) cascade_bb=(20.83, 11.02, 6.25)`,
  `nearest=3.05(pad-shelf-north) trail=3.03 probes=32 colliders=188`.
  (Its top/left/right points are nominal, and its 3.03 m trail figure is
  straight-segment; see corrections.)
- `qa_366_falls_views.gd` re-run: 11/0, 20 s both trees (above).
- `qa_366_falls_cycle.gd` re-run: 12 valid runs + 2 warm-ups, 0 retries
  (above). Analyzer rerun reproduces 366's numbers.
- `qa_367_frame.gd` 2 checks / 0 failures, 36 s; `qa_367_detail.gd` 2/0, 17 s;
  `qa_367_dump.gd` 2/0, 32 s (new) and 0 failures on the old extract.
- Probe hygiene: all four 366 probes call `_complete()` on their last line
  (`qa_366_falls_check.gd` 1, `qa_366_falls_views.gd` 1, `qa_366_falls_cycle.gd`
  1, `qa_366_dump.gd` 1); none is listed in `godot/tools/qa/run_suite.sh`
  (grep 366/367 = no match). The views probe's `FallsTallyCascade` string is a
  wrong name (note above).
- 366's own suite log (`godot/build/qa/366-falls-suite/`, summary copied in
  `366-falls/suite-summary.txt`): 76 log files, 3,461 `^PASS`, 0 `^FAIL`,
  summary `commit=1137c0c… tree=clean entries=76 pass-lines=3461 fail-lines=0
  exit=0 verdict=SUITE PASSED`. Verified by own recount.

### Own clean-tree suite

Ran the brief's exact command on the committed clean tree of this audit,
commit `e51bc914fac73543640313f4796769e8137785de` (probes `c263fa7`, audit
record and corrections `e51bc91`):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/367-audit/suite-clean
```

First log 22:39:13 UTC, summary written 2026-12-16 23:00:38 UTC (~21.5 min).
Summary (`godot/build/qa/367-audit/suite-clean/suite-summary.txt`):

```
commit=e51bc914fac73543640313f4796769e8137785de
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount of the 76 logs: **76 entries, 3,461 `^PASS`, 0 `^FAIL`**; the only
`SCRIPT ERROR` is in the designed `guard_fixture.log`; `art_style` 44/0,
`third_person` 53/0, `reachability` 128/0, `bridge_cross` 8/0, `ground_sites`
50/0, `version_stamp` 9/0 (11.67), `game_feel` 43/0; no 366/367 probe log is
in the suite. `git status --short` was empty before and after the run. This
matches the 366 baseline (76 entries, 3,461 PASS, 0 FAIL, exit 0,
`tree=clean`). Result added in the follow-up docs-only commit; no suite entry
or runner file changed.

## 7. Corrections made to 366 record and credits

In `docs/qa/366-falls-look.md` and `godot/ASSET_CREDITS.md`:

1. Rebuild: 366 and credits claimed byte-for-byte rebuild. Corrected: rebuild
   preserves all vertices (position/colour/normal/UV) in the same order and
   the same triangle set, but index order varies run to run; not byte-identical
   (two runs each gave different hashes, same file sizes). Tracked hashes stand.
2. Arrival crest/shoulders: 366 gave nominal points `(650.8, 102.0)`,
   `(446.2, 165.4)`, `(894.6, 141.2)`. Corrected: actual highest vertex
   `(649.7, 102.2)`; actual cliff tops `(515.1, 128.5)` and `(814.4, 110.3)`;
   the 366 shoulder points are nominal `±width/2, crest − 2.4 m`.
3. Plume trail clearance: 366 and credits said nearest worn trail centre
   3.03 m at (5.8, 17.4). Corrected: 3.03 m is against straight segments; the
   actual bowed trail centreline is 2.385 m from the plume at (−12.8, 19.4)
   (0.17 m to the outer feather edge, ~0.6 m to the visible lane). Nearest
   beat/pad 3.05 m stands.
4. Trail/wheel clearance: 366's "the trail and wheel stay clear under the
   bridge" is true only for the centre corridor. Added measured defects:
   east trail to `falls-add` overlapped by right pool/foam/spray (887 low verts
   within 1.25 m, min 0.007 m, max penetration 1.243 m); west trail grazed (11
   ground-level verts within 1.25 m, min 0.985 m); right FoamR 0.0234 m from
   wheel `Frame_Mill_stone`, 16 cascade verts inside `WheelPlinth` box; Last
   Drop nearest 0.153 m any height / 0.325 m ground level, 54 low verts within
   0.5 m XZ. None is fixed (per brief); art and runtime unchanged.
5. Collider jitter: 366 said 0.001–0.02 m and "the same three lines" differ in
   old-vs-old2. Corrected to 0.003–0.049 m for the six spouts; my own
   old-vs-old2 had 5 spout lines differing by 0.001 m (phase-dependent).
6. Added note on builder docstring (`|x| < 3.6 m, ground to about 8 m` and
   plume "about 1.5 m tall and 1.4 m wide" are not measured values); builder
   file not edited so its SHA-256 stays as recorded.
7. Licence row 92 (`docs/licence-audit.md`) checked: sizes, tri counts, GLB
   and builder hashes accurate; no change needed.

## 8. Not proven / not done

- No child or human playtest, no audio listening.
- Last Drop secret at dusk/night not re-probed visually; measured only.
- East/west trail and wheel-base overlaps were not fixed (per brief: report
  only); whether they read as clipping while walking the east trail was not
  reviewed in motion.
- No GPU timer; cost is frame-time delta only. 75 fps aim remains unmet at the
  gate in this session; a ~1 ms cost is not proven or ruled out below the
  0.74/0.36 ms CI bounds.
- No cold cache, no CI run, no export or seal made; version stays
  `godot-alpha.11.67`.
- Headless MultiMesh reads identity; all MultiMesh evidence here is windowed.
