# 366 — Falls zone look pass

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `60b1e09` (clean), version `godot-alpha.11.67`.  
Earlier records: `docs/qa/346-world-read.md` (rank: Grove, Cove, Words, Falls,
**Peaks**; Falls: misty teal air, pale slabs, counting wheel read as a working
falls, dress a little busy beside the path), `docs/qa/351-zone-read.md`,
`docs/qa/362-words-look.md`, `docs/qa/364-peaks-look.md`,
`docs/qa/165-falls-look.md`, `docs/qa/171-falls-look-2.md`,
`docs/qa/184-falls.md`.
No version bump, export, seal, art-style ceiling, fog, exposure or pin moved.
No pickup, find, story, save, input, movement, trail, portal, collider or RNG
draw order changed. Existing Falls positions, the wind-shell find at (24,
36.2), reachability and all other zone dumps are identical.
`godot/tests/art_style_smoke.gd` was not touched.

## Verdicts

| Item | Result |
| --- | --- |
| One aimable landmark on the walking line | **In.** `falls-twin-cascade.glb`: a tall twin waterfall gateway at `(0, ground, 11.6)` = `(0, 0.2091, 11.6)`, scale 0.92, measured 20.83 m wide × 11.02 m tall × 6.25 m deep (top 10.695 m above ground). Two faceted slate-teal cliffs with pale mill-stone ledges, moss caps and gold/cream tally diamonds; a high stone bridge with a brass trough and pale water crest; two white-teal water ribbons falling into foam pools with spray lumps and droplets. The centre stays open below the bridge for the trail south from the wheel (0 cascade vertices inside |x| < 2.6 m below 7.0 m). From the arrival camera the nominal crest point unprojects to (650.8, 102.0) of 1152×648 and nominal shoulders at ±width/2, crest − 2.4 m to (446.2, 165.4) and (894.6, 141.2); the actual highest vertex unprojects to (649.7, 102.2) and the actual cliff tops to (515.1, 128.5) and (814.4, 110.3) (367 audit). |
| One Falls-only prop/surface family | **In.** `FallsSprayPlumes`: 16 faceted white-cyan spray plumes rising from a wet slate ring and teal puddle, one vertex-colour mesh (454 tris, 1.694 m wide × 1.565 m tall × 1.669 m deep) in one MultiMesh, placed from its own RNG seed `0x3661`; no collider, light, script, shadow or ZapTarget. |
| One duplicated signature removed | **Gone.** `FallsDressKerb`: the 23 pale cream cube kerb instances (the shared edge-block family Grove, Words and Peaks used; 276 authored triangles) are no longer built; both kerb RNG loops are kept so every later Falls dress piece keeps its exact place and tint. `FallsDress` now keeps 8 MultiMesh families (514 pieces) plus the apron body and mill pool (9 draws / 537 pieces before). |
| Look measure before/after | Structure up at all five stands (+0.004 arrival, +0.019 gate, +0.012 far, +0.014 east, +0.005 west; 367 audit: +0.004, +0.019, +0.010, +0.016, +0.004); colours up at all five (+11, +20, +5, +3, +5; 367 audit: +12, +18, +3, +2, +5); mean down 0.014–0.035 because dark slate cliffs and pools replace pale sky. Stills opened: the twin waterfall gateway frames the counting wheel and reads at a glance from arrival, gate, far, east and west; the old pale cube kerb line is gone and the path reads clean. |
| Cost before/after | Paired 6 + 6 warm Low 1080p runs on the same probe: new minus old **+1.067 ms** arrival [95% CI −0.567, +2.700], **+0.983 ms** gate [−0.140, +2.106]; 4/6 pairs slower at both stands; both means below their 80% floor (2.218 arrival, 1.525 gate) and both CIs include zero. 45 fps floor held in all 12 runs (min 55.1 fps new gate); 75 fps aim **not met** on either tree at either stand (0/6 all four sets). Draws +1 arrival / +2 gate (754, one run 755); renderer primitives +2,130 arrival / +2,406 gate. Authored net +8,940 tris, +1 draw. |
| Clean-tree suite | See "Clean-tree suite" at the end. |
| Other zones / pins / ceilings / version | Untouched: only the Falls blocks of `island_runtime.gd` changed, plus new art, builder, probes, credits, licence row and records. |

## 1. What changed

- `godot/assets/models/falls-twin-cascade.glb` — new GLB built from our own
  `tools/blender/build_falls_cascade.py` (Blender 4.5.3, primitives only),
  1,952 triangles, 1 surface, 1 vertex-colour layer, 167,212 bytes, SHA-256
  `9ffa04eb93b1d72b9eed1d3c4f06b0a1631e747b1533595d56a4e3b90b9453fa`;
  builder SHA-256
  `17a4981a01cefea6ba18b7629ede6b8e9c63fa2da0ff4eb7016e499e518fb139`
  (15,956 bytes). Measured bounds x −11.347..11.297, y −0.350..11.625,
  z −3.647..3.150 (22.644 m wide × 11.975 m tall × 6.797 m deep at scale 1.0);
  at scale 0.92: 20.83 × 11.02 × 6.25 m, top 10.695 m above the ground. Front
  faces +z, origin at ground centre. **367 audit correction:** a rebuild with
  the committed builder gives the same 3,854 vertices (position, colour,
  normal, UV) in the same order and the same 1,952-triangle set, but the
  exported index order varies run to run (two 367 runs gave `22dd6cd7…` and
  `717dac7c…` for this GLB, `eb89c877…` and `fd72f1d8…` for the plume, same
  byte sizes); neither GLB rebuilds byte for byte. The hashes above are the
  shipped files.
- `godot/assets/models/falls-spray-plume.glb` — new GLB built by the same
  builder: one faceted spray plume (white, pale cyan and foam-blue spikes) on a
  wet slate ring and teal puddle, 454 triangles, 1 surface, 1 vertex-colour
  layer, 42,788 bytes, SHA-256
  `40a9b6e265b5be7c783c0fe9a1c66095a67df40ebd0cfbf3d1e7acee8db5c334`.
  Measured bounds x −0.867..0.827, y −0.020..1.545, z −0.829..0.840
  (1.694 m wide × 1.565 m tall × 1.669 m deep).
- `godot/world/adventure/island_runtime.gd` (`FALLS_CASCADE_SCALE := 0.92`,
  `_add_falls_read_366`, called from the Falls block of `_ready()` after
  `_add_perch_dress`): cascade at `(0, _ground_at(0, 11.6), 11.6)` =
  `(0, 0.2091, 11.6)`, scale 0.92, rotation 0, one shared vertex-colour
  material (white albedo, vertex colour as albedo, roughness 0.88, rim 0.10),
  `cast_shadow` off. `FallsSprayPlumes` is one MultiMesh of 16 plumes at
  `[-12.8,19.4,1.00], [12.4,10.2,0.95], [-11.8,8.6,0.95], [11.6,6.4,0.90],
  [-15.6,21.6,0.95], [18.8,12.8,1.00], [5.8,17.4,0.90], [-6.8,22.4,0.95],
  [10.4,31.6,0.90], [-8.2,31.2,0.95], [-16.2,29.4,0.95], [14.8,33.0,0.90],
  [-13.2,2.6,1.00], [5.2,-17.8,0.90], [-13.8,-15.6,0.95], [27.6,8.2,0.95]`
  (x, z, scale) from its own RNG seed `0x3661`.
  Prints `FALLS_READ_366 cascade=true scale=0.92 plumes=16 kerb_removed=23`.
- Duplicated signature removed in `_add_falls_dress`: `FallsDressKerb` (23 pale
  cream cube instances, `BoxMesh` 1.0 × 0.82 × 0.9, 276 authored triangles) is
  no longer built; both RNG loops still run every draw (kerb stones along the
  worn way and bank stones), so `FallsDress` keeps its 8 MultiMesh families
  (`Grass` 374, `Bushes` 11, `Boulders` 13, `Flowers` 38, `WindRing` 13,
  `WindPosts` 6, `PathApron` 54, `FrameShrubs` 5 = 514 pieces), the apron body
  and the mill pool. The print changed to
  `FALLS_DRESS ... kerb=0 kerb_removed=23 ...`.
- Untouched: the counting wheel `FallsWheel` landmark at `(0, 0.2195, 14)`,
  its rotor, its six named collision bodies (`WheelDisc`, `WheelGantryL`,
  `WheelGantryR`, `WheelPierL`, `WheelPierR`, `WheelPlinth`) plus the existing
  auto-named body, its ray target and wonder line
  `["landmark-falls", "This wheel once counted every drop of the falls. Listen to it turn."]`,
  the stone lip and three mill-stone posts (`FallsEdge`), the worn flag apron
  and its body, the grass ridge and foot, WindPerch at (14, 24), the bounce
  pads `pad-shelf-south` (7, 24) and `pad-shelf-north` (7, 20.2) with their
  1.6 m beds, the 3.19 m shelf, the wind column, the mill pool, the sluice, the
  rim wall, the wind-shell find at (24, 36.2), the puff log at (−27.0, 3.0),
  every station, puzzle, secret, friend, portal, pickup, lantern, sparkle and
  walk line.
- Credits: `godot/ASSET_CREDITS.md` new section "Project-generated Falls read
  pass (piece 366)"; `docs/licence-audit.md` new row after the Peaks row with
  author, licence URL, byte sizes, triangle counts, GLB and builder SHA-256.
- Probes (not suite entries; every probe calls `_complete()` on its last line):
  `godot/tools/qa/qa_366_falls_views.gd`, `qa_366_falls_check.gd`,
  `qa_366_falls_cycle.gd`, `qa_366_dump.gd`; analyzer
  `godot/tools/qa/366/analyze_pairs.cjs`. `run_suite.sh` was not changed.

### Corrections made before commit (not hidden)

- The first plume list had `(-9.6, -2.8)` (0.57 m from the trail to the
  −22, −22 station) and `(12.2, 29.6)` (inside a tree's cylinder collider at
  (12.563, 30.213)). `qa_366_falls_check.gd` caught both; the spots moved to
  `(-13.2, 2.6)` and `(10.4, 31.6)`
  (0 collider hits on 32 probes).
- The first cascade GLB had its left pool shifted toward the centre (inner
  edge |x| 1.70 m at ground in the trail corridor). The builder now sets each
  pool outward under its own fall; the rebuilt GLB has 0 vertices inside
  |x| < 2.6 m below 7.0 m and 0 in the mid-air corridor. The 366 run reported
  comparing two rebuilt GLBs byte for byte (`SAME_CASCADE`, `SAME_PLUME`); the
  367 audit rebuilt twice and found identical vertices and triangle sets but
  different index order and hashes each run, so byte-for-byte reproduction
  does not hold (see 367 audit).
- Nothing was reverted in this pass.

## 2. Look measure (32×18 structure / colour metric)

Same metric as the earlier zone look passes: a 32×18 grid of sampled points
over the saved 1152×648 still — **mean** luminance, **structure** (spread of
those points), **colours** (distinct 4-bit colours), **near** (near-band share).

### Five fixed stands (`godot/tools/qa/qa_366_falls_views.gd`, `AUD366_*`)

Run windowed before the art on `60b1e09`
(`godot/build/qa/366-before-falls-views/`) and after on the same stands
(`godot/build/qa/366-after-falls-views/`); both 11 checks / 0 failures. Copy of
the logs under `godot/build/qa/366-falls/views-before.log` and
`views-after.log`.

| Stand | Before mean / structure / colours / near | After mean / structure / colours / near | Δ structure | Δ colours |
| --- | --- | --- | ---: | ---: |
| arrival (0, 30) | 0.620 / 0.151 / 110 / 0.562 | 0.606 / 0.155 / 121 / 0.562 | +0.004 | +11 |
| gate (0, 21) | 0.637 / 0.130 / 92 / 0.793 | 0.609 / 0.149 / 112 / 0.793 | +0.019 | +20 |
| far (0, −2) | 0.596 / 0.133 / 77 / 0.491 | 0.561 / 0.145 / 82 / 0.491 | +0.012 | +5 |
| east (12, 4) | 0.584 / 0.155 / 98 / 0.486 | 0.551 / 0.169 / 101 / 0.486 | +0.014 | +3 |
| west (−16, 6) | 0.605 / 0.118 / 84 / 0.534 | 0.590 / 0.123 / 89 / 0.534 | +0.005 | +5 |

Renderer counts at the same stands (`AUD366_STILL`): arrival 817 draws /
905,355 prims → 818 / 907,485; gate 742 / 901,345 → 744 / 903,751; far 566 /
827,288 → 567 / 829,418; east 456 / 798,515 → 458 / 800,645; west 720 /
883,469 → 721 / 885,599. `AUD366_DRESS` draws/pieces: 9 / 537 → 8 / 514.

Reading the numbers: structure rises at every stand, most at the gate
(+0.019) where the valley frame fills with the two cliffs, bridge and water
ribbons; colours rise at every stand, most at the gate (+20) from slate teal,
cyan water, foam white, moss, mill stone and gold accents. Mean falls by
0.014–0.035 because the dark slate cliffs and pools replace pale sky. Near
band is unchanged at every stand, so the new art is a bigger readable
silhouette and not added clutter under the child's feet.

### Stills opened (same stands, before and after)

I opened all five before stills (`godot/build/qa/366-before-falls-views/`) and
all five after stills (`godot/build/qa/366-after-falls-views/`).

- **Arrival (0, 30):** before, the counting wheel sits small on a flat green
  field under a large empty grey sky, with pale apron slabs and cream kerb
  blocks. After, the twin waterfall gateway fills the middle distance: two
  dark slate-teal cliffs, cyan-white ribbons falling on both sides, a stone
  bridge with brass trough and pale crest above the wheel, gold tally diamonds
  on both faces, and the counting wheel still centred in front. The old cream
  kerb line is gone; the white-cyan spray plumes read as small splashes at the
  flanks. **Reads as a waterfall mill at a glance.**
- **Gate (0, 21):** the twin falls dominate the frame, the wheel and its timber
  frame stand under the open bridge, the counting station is left, the wind
  ring right, and a spray plume rises in the right foreground. Strong, simple
  silhouette with clear height. **Reads.**
- **Far (0, −2):** looking back north, the twin cliffs frame the counting
  wheel and the Sunbeam Meadow sign under the open bridge, with the portal
  sparkles and trees visible through the opening; the crest and trough sit
  above. **Reads.**
- **East (12, 4):** the right cliff and bridge shoulder fill the centre, a
  water ribbon and the wheel show through the opening, and two spray plumes
  stand in the foreground on their teal puddles. **Reads.**
- **West (−16, 6):** the tall right cliff rises behind the child with its cyan
  ribbon and the bridge edge; three spray plumes sit in the foreground field.
  Before was open green field with the tiny wheel far away. **Reads.**
- **Spray-plume family note:** the plumes are faceted white-cyan fans on a dark
  slate ring and teal puddle, distinct by colour and shape from the Peaks'
  pink/lilac star crystals and the Peaks' cyan star clusters (which grow from
  snow collars). They are largest in the west/east foreground and small along
  the arrival path. They add no collision and none sits on the worn way, apron
  or a trail.

## 3. Checks (`godot/tools/qa/qa_366_falls_check.gd`, not a suite entry)

Run windowed in `godot/build/qa/366-falls-check/`: **46 checks, 0 failures,
13 s**, calls `_complete()`; log copied to
`godot/build/qa/366-falls/qa_366_falls_check.log`.

- New nodes exist: `FallsTwinCascade` (Node3D) and `FallsSprayPlumes`
  (MultiMeshInstance3D, 16 instances).
- Cascade: one mesh node, one surface, vertex colours present, runtime
  material, positioned at ground `(0, 0.2091, 11.6)`, scaled 0.92, measured
  20.83 m wide × 11.02 m tall × 6.25 m deep, origin at its ground (0.0000 m).
- Spray plumes: one surface, vertex colours present, measured 1.69 m wide ×
  1.57 m tall, all 16 instances stand at their fixed spots and scales;
  per-instance colours off (vertex colours used).
- `FallsDressKerb` is gone; `FallsDress` keeps 8 MultiMesh families (514
  pieces, 10 children incl. apron body and mill pool) and no kerb.
- Both new nodes add 0 colliders, 0 ZapTargets, 0 lights, 0 scripts; both new
  geometry nodes have `cast_shadow` off.
- Wheel untouched: landmark at (0, 14), `FallsWheel` present with rotor, all
  six named collision bodies owned by the landmark (plus the existing
  auto-named body), ray target present and wonder line identical; zone keeps 5
  stations, 6 puzzle entries, 4 secrets, 3 friends, 1 portal; wind-shell find at
  (24.000, 36.200); island keeps 188 colliders.
- Corridor: 0 cascade vertices inside |x| < 2.6 m below 7.0 m (nearest
  |x| 0.013 m is the high bridge and crest), 0 in the mid-air corridor |x| <
  3.0 m between 0.3 and 7.0 m up; the south trail corridor stays clear under
  the bridge. **367 audit correction:** the right plunge pool/foam/spray
  overlaps the east trail (0, 14) → (16, 15) (887 low vertices within 1.25 m
  of the bowed centreline, min 0.007 m, max penetration 1.243 m), the west
  trail is grazed by 11 ground-level left-pool vertices (min 0.985 m), and
  the right foam vertex (3.1363, 0.5034, 12.7994) is 0.0234 m from the wheel
  `Frame_Mill_stone` with 16 cascade vertices inside the `WheelPlinth`
  collision box; reported, not fixed (see `docs/qa/367-audit.md`).
- Plumes: nearest to any beat, find, secret, pad or spawn 3.05 m
  (`pad-shelf-north`, needs 2.0); nearest to a straight trail segment 3.03 m
  at (5.8, 17.4) (needs 1.4); against the actual bowed trail centreline the
  nearest centre is 2.385 m at (−12.8, 19.4) (367 audit), leaving 0.168 m to
  the ribbon's outer feather edge; all clear of the arrival way and apron; 32 sphere
  probes (radius 0.40 m at 0.4 and 1.0 m) 0 collider hits (only the terrain
  `Walkable_col` reports, ignored).
- Arrival frame: at the real chase camera (cam (1, 0, 34), 1152×648), crest
  unprojects to (650.8, 102.0), shoulders to (446.2, 165.4) and (894.6,
  141.2); these are nominal points. The 367 audit measured the actual highest
  vertex at (649.7, 102.2) and the actual cliff tops at (515.1, 128.5) and
  (814.4, 110.3); all are inside the frustum and the frame with margin.
- Real input: holding W from (0, 30) walks the child toward the wheel and up
  the worn steps z 30.00 → 25.95 (4.1 m) with no new obstruction.

### State dump (`godot/tools/qa/qa_366_dump.gd`, windowed, not a suite entry)

Both dumps were run WINDOWED (headless reads MultiMesh transforms back as
identity): old tree = clean extract of `60b1e09` under the temp folder
(`git archive 60b1e09 godot`) with its own `--headless --import`; new tree =
this working tree. Logs `godot/build/qa/366-falls/dump-old.log` and
`dump-new.log`; the `AUD366` diff is `dump-diff.txt` (50 lines).

- Falls direct children 51 → 53 (`FallsTwinCascade`, `FallsSprayPlumes`
  added); child hash changes only because of those two; `FallsDress` children
  11 → 10 (`FallsDressKerb` removed, 23 instances); the other eight dress
  MultiMeshes (`Grass` 374, `Bushes` 11, `Boulders` 13, `Flowers` 38,
  `WindRing` 13, `WindPosts` 6, `PathApron` 54, `FrameShrubs` 5) have
  identical full transform and tint hashes; the apron body and mill pool are
  identical.
- Falls scenery RNG state `2702439616473644390` identical; scenery layer count
  (50) and hash `290489bcbb1fce25` identical.
- Colliders: 188 on both trees, same shapes, parents, owners and 181 identical
  XZ lines. Seven lines differ only by small XZ jitter from time-animated
  props: six `falls-spouts` moving stones (0.003–0.049 m in the 367 audit;
  five spout lines also differed by 0.001 m between two 367 runs of the OLD
  tree) and the Oddities boiler (`@Node3D@4114`, box 1.12×1.12×0.86 at about
  (1.76, 27.13)) whose idle wobble shifts XZ by 0.008 m (367 audit). The collider hash therefore
  reads `987ca79e7b30eb2b` old vs `93116c7f7b30eb2b` new, with the same count
  and same 181 static lines.
- Landmark: same position `(0, 0.2195, 14)`, `FallsWheel` 11 meshes, rotor,
  same bodies, target and wonder line. Definitions: 5 stations, 6 puzzle
  entries, 4 secrets, 3 friends, 1 portal, hashes identical; story hash
  `810a671fd18774bf` identical; pickups none identical; find
  `(24.0000, 5.3710, 36.2000)` identical; named find/secret nodes count 5 hash
  `3cd2b33a2b4a5981` identical.
- Every other zone identical old vs new: cove children 41, rng
  −2905092805382076337, child_hash `b7e2be46cafb197d`, layers
  `12772d84a61f48a9`; grove 39, 3496584422768266163, `9e45fe60f47e625c`,
  layers `3b9e1e607eb0dac3`, pickups `40:05351789103b3adc`; hollow 26,
  7254021588329108805, `869c4c1955c92692`, `d815ec1c49c9c6d5`; meadow 21,
  `f5d6fedf16c7961e`, pickups `40:fa5dd4af3021c94e`; peaks 33,
  1439757779517835236, `f0d11de71e01ab3b`, layers `0b8249f4d02053a1`; words
  39, −5881320315561459617, `3f77aaefc653a172`, `7038b2ec0274ca7d`, pickups
  `40:d98910d543d90041`. Full log diff outside `AUD366` is only timing/memory
  noise.

## 4. Cost: Falls frame time before/after (paired probe)

Probe: `godot/tools/qa/qa_366_falls_cycle.gd` (same file, identical SHA-256,
copied into the old extract; not a suite entry; calls `_complete()`).
Analyzer: `godot/tools/qa/366/analyze_pairs.cjs`.

Protocol: old tree = clean extract of `60b1e09` under the temp folder
(`git archive 60b1e09 godot`) with its own `--headless --import`; new tree =
this working tree. One fresh windowed process per run, Low preset, 1920×1080,
HUD hidden, Falls at its own hour (`mist`), third-person chase camera at two
stands on the arrival walking line (`arrival` child at (0, 30), `gate` at
(0, 21), both aiming at `stage_base + 3.4` at (0, 14) — the wheel and twin
cascade), 150 frames per sample after a discarded warm-up sample,
`Engine.max_fps = 0` and vsync disabled re-asserted before each sample. Order
interleaved, with one discarded warm-up run per tree first: old-1, new-1,
new-2, old-2, old-3, new-3, new-4, old-4, old-5, new-5, new-6, old-6. A sample
is valid only if uncapped, `vsync=0`, `max_fps=0`, 150 frames recorded; the
60.5 Hz cap signature is the 361-documented one (fps 60.0–61.0, ms
16.20–17.00, max ≤ 18.0 ms) and is retried in the same slot up to 6 attempts.
**0 retries were needed; all 12 runs valid (24 samples) focused `true`,
refresh 120 Hz, vsync 0, max_fps 0.**

Host state: `qa_361_vsync_diag.gd` at 21:04 UTC (before the work) read a flat
60.55–60.57 fps / 16.51 ms in the Radeon Chill 60.5 Hz cap; the run was NOT
measured then. Re-checked at 21:23 UTC: default **112.01 fps** (8.928 ms),
vsync off windowed 109.59, reassert 110.93 — the host was uncapped, and the
paired runs started at 21:25:58 UTC. Samples ran 55.1–73.0 fps with p95
16.38–21.29 ms, not a flat 60.5 Hz limiter. Host CPU load 7–40% before/after
samples; process static memory 382–383 MB. Cache (printed once per run,
`AUD366_CYCLE_CACHE cold=false`): `user_shader_cache_files=279` on both trees
(same `user://` shader cache); `imported_files=2126` on the old extract (fresh
clean import of `60b1e09`) and `17706` on the workspace tree (accumulated
cache). Both trees were warm (one discarded warm-up run each).

### Results (6 pairs per stand; logs `godot/build/qa/366-falls/cycle-*.log`, analysis `analysis.txt`)

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 30) | old | 69.88 (66.4–73.0) | 14.327 (13.69–15.06) | 16.38–18.08 | 22.27 | 817 / 907,741 |
| arrival (0, 30) | new | 65.32 (56.6–70.7) | 15.393 (14.14–17.67) | 16.52–20.56 | 24.46 | 818 / 909,871 |
| gate (0, 21) | old | 62.12 (59.9–63.7) | 16.103 (15.70–16.69) | 17.50–19.33 | 25.61 | 752 / 905,887 |
| gate (0, 21) | new | 58.62 (55.1–61.5) | 17.087 (16.26–18.14) | 18.70–21.29 | 26.38 | 754–755 / 908,293–908,629 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +0.110, +3.980, +1.250, +1.230, −0.110, −0.060 | **+1.067** | 1.557 | [−0.567, +2.700] | 2.218 | 4/6 |
| gate | +2.090, +1.360, +2.280, +0.310, −0.120, −0.020 | **+0.983** | 1.070 | [−0.140, +2.106] | 1.525 | 4/6 |

**What the cost is.** Authored triangle ledger: cascade +1,952, spray plumes
16 × 454 = +7,264, pale cube kerb removed 23 × 12 = −276, net **+8,940
triangles** and **+1 draw** (cascade +1, plumes +1, kerb −1). The renderer's
`TOTAL_PRIMITIVES_IN_FRAME` counter reads **+2,130 arrival** (907,741 →
909,871), **+2,130 far**, **+2,130 east**, **+2,130 west** (the views probe)
and **+2,406 gate** (905,887 → 908,293; one new gate run read 908,629 and 755
draws, one extra culled draw). Those deltas match the counter's MultiMesh
convention, which counts a MultiMesh's mesh triangles once per draw and not
per instance: 1,952 + 454 − 276 = 2,130 where the old kerb was in view, and
1,952 + 454 = 2,406 at the gate (kerb off-frame). Draws +1 arrival (817 →
818) and +2 gate (752 → 754; kerb not drawn there).

**Is the cost real?** Both paired means are positive (new slower) in 4 of 6
pairs, but both 95% CIs include zero and both means lie below their 80% floor
(1.067 < 2.218; 0.983 < 1.525). The session was noisy and slower overall than
the 364 session (old gate 62.1 fps here vs 73.2 there; host load 7–40%). At
arrival pair 2 (new 56.6 fps) is a clear outlier (+3.98 ms); at the gate pair 1
(+2.09) and pair 3 (+2.28) dominate. Read the result as "about +1 ms is
possible but not resolved above this session's noise; the 80% floor is not
cleared and the CI includes zero". Neither stand puts Falls near the 45 fps
floor.

**Floors and aim.** 45 fps floor (22.22 ms): **held in all 12 runs**, lowest
mean 55.1 fps (new gate, pair 1); `over22` = 0–1 frames per 150 per arrival
sample (1 old + 6 new frames total over 6 + 6 samples) and 2–3 per gate sample
(12 old + 13 new); max 22.27–25.61 ms old, 22.97–26.38 ms new. 75 fps aim
(13.33 ms): **not met on either tree at either stand in this session** (old
0/6 arrival, 0/6 gate; new 0/6 both; best 73.0 old arrival, 70.7 new arrival).
The session sat at 55.1–73.0 fps, so the 75 aim cannot be claimed.

## 5. Not proven / not touched

- No child or human playtest, no audio listening.
- No CI run (Windows only, as for the earlier look passes).
- No cold-cache timing; both trees were warm.
- 75 fps aim not met on the new tree in this session (see above); the session
  was slower and noisier than 364's and could not resolve a ~1 ms difference
  at either stand.
- Independent audit of 366 was done in piece 367; see `docs/qa/367-audit.md`.
- Renderer primitive counts undercount MultiMesh instances; the authored
  triangle ledger (+8,940 net) is stated separately from the counter deltas.
- The collider hash differs between the two dumps because time-animated
  props (`falls-spouts` stones and the Oddities boiler) jitter in XZ; the
  count, shapes, owners and 181 static XZ lines are identical, and the same
  jitter occurs between two runs of the old tree.
- The "Last Drop" secret at (3, 13.2) appears only at dusk/night; at mist the
  right cascade pool rim sits 0.29 m from its XZ at ground level (367 audit:
  nearest vertex XZ 0.153 m at 0.291 m above ground; nearest ground-level
  vertex 0.325 m; 54 low vertices within 0.5 m XZ). It has no collider and
  stays reachable, and the secret was not moved.
- The landmark is an added gateway in front of the wheel from the south/far
  view; at the far stand the Sunbeam Meadow portal sign and sparkles show
  through the open bridge, and the trail south from the wheel passes under the
  bridge with 0 cascade vertices inside |x| < 2.6 m; the 367 audit found the
  right pool/foam overlapping the east trail to `falls-add` and touching the
  wheel base envelope (reported there, not fixed).
- No packed/exported build was made; version stays `godot-alpha.11.67`, the
  11.63 seal/zip is untouched.

## 6. Clean-tree suite

Ran the brief's exact command on the committed clean tree, commit
`1137c0c275d4bc143981ee8a4130041b7022c0d2`:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/366-falls-suite
```

Start 21:37 UTC, summary written 2026-12-16 21:58:23 UTC. Summary
(`godot/build/qa/366-falls-suite/suite-summary.txt`, copy at
`godot/build/qa/366-falls/suite-summary.txt`):

```
commit=1137c0c275d4bc143981ee8a4130041b7022c0d2
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

76 logs, **3,461 PASS lines, 0 FAIL lines, exit 0, `tree=clean`, SUITE
PASSED**. This piece added **no suite entry** (its four probes are non-suite
and all call `_complete()`), so the totals stay at the 76-entry, 3,461 PASS, 0
FAIL baseline. Key logs: `version_stamp` 0 failures (VERSION and project.godot agree on
`godot-alpha.11.67`), `third_person` 53/0, `reachability` 128/0,
`bridge_cross` 8/0, `ground_sites` 50/0, `art_style` 0 failures, `game_feel`
0 failures. `git status --short` was empty
before and after the run. Version remains `godot-alpha.11.67`; no export or
seal was made.
## 8. 367 audit

Independent audit in piece 367: see `docs/qa/367-audit.md` for own numbers,
verdicts and evidence. Corrections made in place above: rebuild is not
byte-identical (same vertices and triangle set, index order varies run to run);
arrival crest/shoulders are nominal points (actual top (649.7, 102.2), cliff
tops (515.1, 128.5) and (814.4, 110.3)); nearest actual bowed trail centre is
2.385 m at (−12.8, 19.4), not 3.03 m; collider jitter reaches 0.049 m and
old-vs-old2 had 5 spout lines at 0.001 m; Last Drop nearest vertex 0.153 m
(ground-level 0.325 m); builder docstring `|x| < 3.6 m` open to 8 m and plume
size are inaccurate (builder not edited; hash stands); defects reported, not
fixed: right pool/foam/spray overlaps the east trail (0, 14) → (16, 15) with
887 low vertices within 1.25 m (min 0.007 m, max penetration 1.243 m), right
FoamR vertex 0.0234 m from the wheel `Frame_Mill_stone` with 16 cascade
vertices inside the `WheelPlinth` collision box, west trail grazed by 11
ground-level left-pool vertices (min 0.985 m). `qa_366_falls_views.gd` prints
`FallsTallyCascade` instead of `FallsTwinCascade` (display only). Cost: 367
own paired 6 + 6 on the uncapped host gave +0.207 ms arrival CI [−0.329,
+0.743] and +0.132 ms gate CI [−0.101, +0.364] (both below floor, CIs include
zero); the 366 numbers reanalyze exactly from its logs; a ~1 ms cost is not
proven. The 366 suite log was verified (76 entries, 3,461 PASS, 0 FAIL, exit
0, tree=clean).

## 9. 368 fix

The 368 fix (`docs/qa/368-falls-fix.md`, audited in `docs/qa/369-audit.md`)
superseded the defect numbers above for the current tree: east trail 0 water/
foam/spray verts within 1.25 m of the bowed centre (min 1.455 m), west trail 0
(min 1.510 m), 0 cascade verts inside `WheelPlinth`, nearest water/foam to the
wheel frame 0.217 m, Last Drop nearest low 1.551 m / ground 1.605 m, west plume
spot moved to (−12.0, 21.6) (nearest bowed centre 3.561 m, footprint edge
2.674 m), right cliff top now unprojects to (808.8, 117.0), right pool low
water world x 3.30..6.54, z 10.59..12.02. The 366 numbers above remain the
366-art record.
