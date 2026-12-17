# 368 — Falls fix after audit 367

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `8583895` (clean), version `godot-alpha.11.67`.  
Record: `docs/qa/368-falls-fix.md`. Read first: `docs/qa/367-audit.md`,
`docs/qa/366-falls-look.md`. No version bump, export, seal or pin moved.

## Verdicts

| Item | Result |
| --- | --- |
| East trail overlap | **Fixed.** Every water/foam/spray vertex is ≥1.455 m from the bowed east trail centreline (was 992 within 1.25 m, nearest 0.002 m; 887 low cascade vertices within 1.25 m, nearest 0.005 m). Right pool stays a pool. |
| Wheel base | **Fixed.** 0 cascade vertices inside `WheelPlinth` (was 16); nearest water/foam vertex near the wheel frame is 0.217 m (was 0.023 m; needs 0.15 m). |
| West trail graze | **Fixed.** 0 cascade vertices within 1.25 m of the bowed west centreline (was 11, nearest 0.984 m); nearest low water/foam 1.510 m. |
| Plume spot | **Fixed.** West spot moved `(-12.8, 19.4)` → `(-12.0, 21.6)`. Every plume centre is ≥3.561 m from every bowed trail centre, every plume footprint edge is ≥2.674 m from every bowed trail centre (needs 1.25 m; new gap to the ribbon's outer feather edge 1.304 m), nearest shelf pad 3.046 m (needs 3.0 m; 1.6 m clear bed). |
| Last Drop | **Untouched and clearer.** At (3, 13.2): nearest any-height XZ 0.656 m (high moss at 9.335 m y), nearest low (≤2.5 m) 1.551 m, nearest ground (<0.15 m) 1.605 m (was 0.153/0.153/0.325 m). Secret definition unchanged. |
| Builder docstring | **Corrected** to the real measured geometry (bounds, corridor, both trail clearances, plume size). |
| Views probe node name | **Fixed** `FallsTallyCascade` → `FallsTwinCascade`; views 11 checks / 0 failures. |
| Look from five stands | **Unchanged read.** Twin waterfall-mill gateway still reads from all five stands; own old/new stills opened. |
| State dump old vs new | Only `FallsSprayPlumes` transform and collider jitter lines differ; 188 colliders, same shapes/owners; RNG, layers, other dress families, pickups, finds, story, portals and all other zones identical. |
| Perf | Host uncapped (`qa_361_vsync_diag` 109–124 fps). Paired 6+6 warm Low 1080p: arrival **+0.212 ms** CI [−1.114, +1.537], floor 1.800; gate **+0.603 ms** CI [−1.387, +2.594], floor 2.703; both below 80% floor, CIs include zero. 45 fps floor holds in every final run (min old 45.5 / new 46.2); 75 fps aim 0/6 all four sets. |
| Clean-tree suite | See "Clean-tree suite" at the end. |

## 1. What changed

- `tools/blender/build_falls_cascade.py` — 19,739 bytes, SHA-256
  `5e5fd32940ecbde7dc5b010d0564480793c89c477e5002acf1430677dc04df15`.
  New `depth_fit` (bakes a depth-only Blender Y scale/shift into mesh data),
  `new_objects`, `cliff(..., fit=None)` and parameterised `waterfall(...)`
  pool/heart/foam/spray/drop depths. Export mirrors author x; tag `"L"` lands
  on world `+x` / east trail side, tag `"R"` on world `-x` / west trail side.
  - East (tag `"L"`, world +x): cliff depth compressed and pulled north with
    `fit=(0.55, -1.2275)`; waterfall moved to `wx=-4.90, wz=-0.62` with
    `pool_x_scale=1.85, pool_z_off=0.30, pool_z_scale=0.78,
    heart_x_scale=1.25, heart_z_off=0.32, heart_z_scale=0.55,
    foam_z_off=0.35, foam_z_scale=0.80, spray_z_factor=0.40,
    drop_z_factor=0.50`.
  - West (tag `"R"`, world -x): cliff unfitted; waterfall at
    `wx=4.75, wz=1.25` with `pool_x_scale=1.50, pool_z_off=-0.35,
    pool_z_scale=0.98, heart_x_scale=1.15, heart_z_off=-0.32,
    heart_z_scale=0.65, foam_z_off=0.28, foam_z_scale=0.90,
    spray_z_factor=0.75`.
  - Docstring rewritten with the measured bounds, corridor, both bowed trail
    clearances, wheel-plinth fact and plume size (old claims `|x| < 3.6 m` open
    to 8 m and plume 1.5 × 1.4 m removed).
- `godot/assets/models/falls-twin-cascade.glb` — 167,212 bytes, 1,952 tris,
  3,854 verts, 1 surface, 1 vertex-colour layer, SHA-256
  `466c98307cae97bbde58e387544179596f6d2a3032b71fe242737bea61fdc4d0`.
  Bounds local x −11.347..11.297, y −0.350..11.625, z −3.647..3.047
  (22.644 × 11.975 × 6.693 m at scale 1.0; 20.83 × 11.02 × 6.16 m at 0.92;
  world AABB x −10.439..10.394, y −0.113..10.904, z 8.245..14.403). Same
  triangle and vertex counts as 366.
- `godot/assets/models/falls-spray-plume.glb` — 42,788 bytes, 454 tris,
  968 verts, SHA-256
  `aadac285be189d7ee9b9f1d3f7154fa60622bb5ca7f766e50804eb42e5780efd`.
  Geometry unchanged (bounds 1.694 × 1.565 × 1.669 m, exact max horizontal
  radius 0.887 m); the hash changed only because index order varies run to
  run on rebuild (same non-determinism 367 found; not a byte-identical
  rebuild, and 368 does not claim one).
- `godot/world/adventure/island_runtime.gd` — only the west plume spot in
  `_add_falls_read_366` changed, `[-12.8, 19.4, 1.00]` → `[-12.0, 21.6, 1.00]`,
  plus the comment above the spot list. Placement `(0, 0.2091, 11.6)` and
  scale 0.92 are unchanged. No new node, shadow, collider, light, script or
  ZapTarget. Falls zone, other zones, pickups, finds, story, saves, input,
  movement, ceilings and pins are not touched.
- `godot/tools/qa/qa_366_falls_views.gd` — node name fixed to
  `FallsTwinCascade`.
- `godot/tools/qa/qa_366_falls_check.gd` — upgraded from 46 to **56 checks**
  (11 added, 1 old check dropped; net +10): bowed routes rebuilt exactly as
  `IslandPaths.build` (same hash bow per route; 7 routes, east bow −1.016,
  west bow −1.094) and used for every trail check; new checks for east/west
  low cascade clearance, water/spray vs all bowed routes, plinth AABB vertex
  count, water/foam vs `Frame_*` wheel frame, Last Drop low/ground/any-height
  clearance and secret definition position, plume footprint edge and
  shelf-pad distance; arrival frame now uses the real highest vertex and real
  cliff-top vertices (`|x| > 3 m`) instead of nominal bounds. **369 audit
  correction:** one old check (corridor mid-air `|x| < 3.0 m`, 0.3–7.0 m) is
  no longer a `_check`; it is still computed and printed 0, and the 369 probe
  checks it 0. The plume centre threshold literal changed 1.4 → 1.25 because
  it now measures the real bowed centreline instead of straight segments, and
  a new footprint-edge ≥ 1.25 m check was added (stricter overall). Calls
  `_complete()`; not in `run_suite.sh`.
- `godot/tools/qa/qa_368_falls_detail.gd` — new non-suite close-look still
  probe (4 fixed close cameras: right pool/east trail edge high and low, west
  pool, wheel right base; 9 checks / 0 failures, 16 s); calls `_complete()`;
  `.uid` added. Not in `run_suite.sh`.
- Credits: `godot/ASSET_CREDITS.md` Falls section and `docs/licence-audit.md`
  Falls row updated with the 368 hashes, sizes, builder size/hash, new bounds,
  plume spot and measured clearances. The two wrong 366 claims (byte-identical
  rebuild; nominal shoulder points) were already corrected in
  `docs/qa/366-falls-look.md` by the 367 audit, so that record was not edited
  again.

## 2. Defect fixes, measured before and after

Same updated `qa_366_falls_check.gd` run windowed on the clean `8583895`
extract (old art/runtime) and the 368 tree:

| Measure | Before (`8583895`) | After (368) | Need |
| --- | ---: | ---: | --- |
| Water/foam/spray verts within 1.25 m of bowed east centre | 992, min 0.002 m | **0, min 1.455 m** | 1.25 m |
| Same, bowed west centre | 11, min 0.984 m | **0, min 1.510 m** | 1.25 m |
| Cascade verts (h ≤ 2.5 m) within 1.25 m of east / west centre | 887 (0.005 m) / 11 (0.984 m) | **0 (1.455 m) / 0 (1.510 m)** | 1.25 m |
| Water/spray verts (h ≤ 2.5 m) within 1.25 m of any of 7 bowed routes | 760, min 0.005 m | **0, min 1.455 m** | 1.25 m |
| Cascade verts inside `WheelPlinth` AABB | 16 | **0** | 0 |
| Nearest water/foam vert to wheel `Frame_*` (3D, 4 m filter) | 0.023 m | **0.217 m** | 0.15 m |
| Last Drop nearest low / ground XZ | 0.153 m / 0.325 m | **1.551 m / 1.605 m** | not touched |
| Plume centre to nearest bowed trail centre | 2.385 m at (−12.8, 19.4) | **3.561 m at (18.8, 12.8)** | 1.25 m |
| Plume footprint edge to nearest bowed trail centre | 1.498 m (2.385 − 0.8874; 0.168 m was the 367 gap to the ribbon's outer feather edge) | **2.674 m** (feather gap 1.304 m) | 1.25 m |
| Plume centre to nearest shelf pad | 3.046 m | **3.046 m** (`pad-shelf-north`) | 3.0 m |
| Check result | 56 checks, **8 failures** | **56 checks, 0 failures** | 0 |

Original 366 probe on old art was 46 checks / 0 failures; the updated probe adds
10 net checks (11 added, 1 old corridor mid-air check dropped as a `_check` but
still printed 0; 369 audit). The eight failures on the old tree are the seven
defect checks above plus the plume spot identity check (15/16 matched, because
the west spot moved).
Corridor check still passes: 0 vertices inside `|x| < 2.6 m` below 7.0 m and 0
inside `|x| < 3.0 m` in 0.3–7.0 m; min `|x|` below 7 m 3.176 m (was 2.806 m).
Pool position after fix: low water world x 3.30..6.54 on east and −6.10..−3.18
on west; low east water max z 12.02 (was spilling to east trail around z 13.6).
The high bridge, caps and moss still overhang the east lane horizontally at
7.64–9.36 m up (24 verts, ≥1.056 m horizontal; 369 audit); nothing below 7 m
crosses.

## 3. Checks and probes

- `qa_366_falls_check.gd`: windowed `godot/build/qa/368-falls-check/` —
  **56 checks, 0 failures, 14 s** (old extract:
  `/tmp/368/old/godot/build/qa/368-old-check/`, 56 checks, 8 failures, 14 s).
  Key log line: `AUD366_CLEARANCE water_east=0(1.455) water_west=0(1.510)
  low_east=0(1.455) low_west=0(1.510) low_water_all=0(1.455 (0,14)->(16,15))`.
- `qa_366_falls_views.gd`: old extract 11 checks / 0 failures, new tree
  **11 checks / 0 failures**, 21 s (log `godot/build/qa/368-falls-views/`).
  Node reads `FallsTwinCascade` class Node3D, `FallsSprayPlumes` instances 16,
  `FallsDress` draws 8 pieces 514.
- `qa_368_falls_detail.gd`: old extract 9 checks / 0 failures, new tree
  **9 checks / 0 failures**, 16 s; four 1152×648 stills written both times.
- `qa_366_falls_cycle.gd`: unchanged; 12 accepted samples per tree (one per
  stand per run), 0 retries in every final log; all checks pass.

## 4. Windowed dump old (`8583895` clean extract) vs new

Clean extract created with `git archive 8583895 godot` in temp and its own
`--headless --import`. Probes copied in; both dumps run windowed. Diff of all
`AUD366_*` lines: **only 2 lines differ** —

- `FallsTwinCascade` line identical in position/scale: `Node3D
  pos=0.0000,0.2091,11.6000 scale=0.9200,0.9200,0.9200` (the 369 dump also
  hashes the mesh and shows the mesh hash changed, as expected for the new
  GLB).
- `FallsSprayPlumes`: inst 16, origin hash `bb500ae9638f96f1` →
  `554d22c2638f96f1`, full hash `7964ed5bb039c52f` → `9be44ef4b039c52f`
  (the moved west spot).
- `AUD366_COLLIDERS`: count 188 both; shape + parent + owner multiset
  identical (diff verified after stripping `xz`); 6–7 XZ lines differ from
  animated-prop jitter (5–6 `falls-spouts` boxes and the Oddities boiler,
  0.001–0.049 m depending on animation phase; the 369 run saw 6 lines at
  0.001–0.002 m, same owners/shapes as 367 noted).
- Identical old/new: Falls `children=53`, scenery RNG
  `2702439616473644390`, layers 50, layer hash `290489bcbb1fce25`;
  `FallsDress` all 8 families + apron body + mill pool hashes; wheel, rotor,
  lip, ridge, steps, WindPerch, WindColumn, Trails, ZoneLantern, Ledge;
  definitions, story hash `810a671fd18774bf`, pickups count 0, find
  `(24.0000, 5.3710, 36.2000)`, named nodes; all six other zones
  (`AUD366_OTHER` lines identical).

## 5. Look: five stands and close looks, opened

All ten fixed-stand stills opened (old extract in
`godot/build/qa/368-falls-views-before/`, new in
`godot/build/qa/368-falls-views/`) plus the close-look pairs
(`godot/build/qa/368-falls-detail-before/` and `.../368-falls-detail/`).

- **Arrival (0, 30), gate (0, 21), far (0, −2), east (12, 4), west (−16, 6):**
  all five before and after stills read as the same twin waterfall-mill
  gateway framing the counting wheel. The new fix does not change the
  composition: metrics are within ±0.003 mean / ±0.002 structure / ±3 colours
  in the 369 rerun (368 run: arrival 0.606/0.155/124 → same; gate
  0.608/0.148/112 → 110; far 0.561/0.145/83 → 0.560/0.144/80; east
  0.552/0.169/103 → 0.553/0.170/103; west 0.589/0.123/91 → 0.590/0.124/89;
  369 run: east mean +0.003, far/west structure ±0.002). Renderer
  draws/prims are within ±2 draws / ±576 prims (369 run: far −2 draws /
  −576 prims, west +1 / +320).
- **Right pool / east trail edge close look (`368-pool-east`):** before, the
  white foam pile and teal pool spilled across the brown east trail onto the
  wooden stall base; after, the brown trail is continuous and clear, the
  platform edge is dry, and the right pool sits behind it as a smaller white
  foam mound with teal water at the cliff foot. **Reads as a pulled-in pool
  with a clear walking lane.**
- **Wheel right base close look (`368-wheel-base`):** before, the foam mound
  and teal puddle sat hard against the mill-stone step and wheel post; after,
  brown/green ground separates the mill-stone steps from the foam mound, which
  sits further east at the cliff foot. **Reads clear of the wheel.**
- **West pool close look (`368-pool-west`):** before, a teal lobe crossed the
  brown west trail; after, the pool edge sits west of the trail with green
  ground between. **Reads clear.**
- **Caveat:** the low `368-pool-east-low` close camera sits behind the stall
  posts and is not informative; the high `368-pool-east` shot carries the
  east-edge reading.

## 6. Perf

- Host check first: `qa_361_vsync_diag.gd` at 23:31–23:32 UTC was **uncapped**
  (default 112.00 fps, off windowed 109.13 fps, reassert 110.72, fullscreen
  borderless 122.28, exclusive 124.30, 1280×720 181.90, vsync on 114.89,
  final off windowed 117.22); host CPU 12–27%, so this was not the Radeon Chill
  60.5 Hz cap.
- Paired probe: `qa_366_falls_cycle.gd`, 6 old (clean `8583895` extract) vs 6
  new, interleaved old-then-new, warm cache (`cold=false`), Low 1080p window,
  vsync off, max_fps 0, 150 frames per sample, both stands. Logs in
  `godot/build/qa/368-falls/cycle/`; analysis in
  `godot/build/qa/368-falls/analysis.txt` via
  `godot/tools/qa/366/analyze_pairs.cjs`.
- Cache counts: old imported 2,148 files, new 17,784 imported files, user
  shader cache 279 both (same user dir); 0 retries, 12 valid focused samples
  per tree.
- **Honest note on host degradation:** late in the session the host slowed
  (over-22 ms frame counts rose to 25–135 in pairs 5–6) and the first new pair
  6 gate run fell to 40.1 fps (old pair 6 gate 45.1 fps), failing the 45 floor.
  Pair 6 was rerun interleaved old then new at 23:44–23:45 UTC (`old-6b.log`,
  `new-6b.log`): both passed the floor (old 48.9/45.5 fps, new 52.6/46.2 fps);
  those two rerun logs replace pair 6 in the final analysis. Pairs 1–5 are the
  original interleaved runs (pair 5 new gate 46.8 fps, arrival 55.4 fps). All
  final runs passed 45 fps; the noisy session also explains why absolute fps is
  lower than 367's quiet-host numbers.

| Stand | Old mean ms (fps range) | New mean ms (fps range) | New − old ms | 95% CI | 80% floor | New slower |
| --- | --- | --- | ---: | --- | ---: | ---: |
| arrival | 16.037 (48.9–69.7) | 16.248 (52.6–66.3) | **+0.212** | [−1.114, +1.537] | 1.800 | 4/6 |
| gate | 17.670 (45.5–61.5) | 18.273 (46.2–61.3) | **+0.603** | [−1.387, +2.594] | 2.703 | 3/6 |

- Both mean deltas are below their 80% floor and both CIs include zero; the
  noisy host also gave a pair with old slower than new; a real cost is not
  proven. 45 fps floor holds in every final run: arrival old min 48.9 / new
  52.6 fps; gate old min 45.5 / new 46.2 fps. 75 fps aim: **0/6 in all four
  sets** (not met on either tree at either stand in this slower session).
- Draws / renderer prims: arrival old `[818, 817] / 909871, 909487`, new
  `[818, 817] / 909871, 909487` (1-draw variance, same two values); gate 754
  draws / 908293 prims both trees. Host CPU logged 9–48% before/after per
  sample; static mem 382–383 MB.
- Authored geometry: cascade 1,952 tris (1 surface, 1 material) + spray plume
  454 tris per instance × 16 = 7,264 across instances = **9,216 authored tris**
  in the Falls read pass; vs pre-366 including the 276-tri kerb removal the
  net is **+8,940 tris**. Draws: cascade 1 + plume MultiMesh 1 − kerb 1 =
  **+1 net draw** (FallsDress 8 draws / 514 pieces; arrival renderer 817–818
  draws, gate 754).

## 7. What is not proven / needed from kidseib2

- Not proven: child/human playtest or motion review; Last Drop at dusk visually
  (only geometry clearance improved and secret definition unchanged); cold
  cache perf; 75 fps aim at gate (0/6 both trees in this session); CI.
- A human should look at the right pool from arrival/gate in motion and confirm
  the pulled-in pool still reads as a pool on the east side (the close still
  reads as a pool), and spot-check the Last Drop pickup at dusk.
- No action needed from kidseib2 on code/hash/licence; the repo records are
  updated. Next roadmap item is open.

## 8. Clean-tree suite

Run on the committed clean tree `2e84293` (docs/suite commit on top):
`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/368-falls-suite`
finished 00:12:37 UTC. `suite-summary.txt`: `commit=2e8429327bef52d047873de04e0de2eece68f452`,
`tree=clean`, `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
`verdict=SUITE PASSED`. Recount of logs: 76 `.log` files, 3,461 `^PASS`,
0 `^FAIL`. No probe was added to `run_suite.sh`; no version bump.

## 9. 369 audit

Independent audit in piece 369: see `docs/qa/369-audit.md` for own numbers,
verdicts and evidence. Corrections made in place above: plume footprint-edge
before value 0.168 m (feather) → 1.498 m (edge-to-centreline; new feather gap
1.304 m); check probe 11 added / 1 old corridor mid-air check dropped as a
`_check` (still printed 0; 369 probe checks it 0), plume centre threshold
1.4 → 1.25 on the real bowed centreline plus new footprint-edge ≥ 1.25 m
check, net +10; east overhang min horizontal 1.053 → 1.056 m; dump collider
jitter 6–7 XZ lines depending on animation phase; views spread ±0.003 mean /
±0.002 structure / ±3 colours and ±2 draws / ±576 prims; Last Drop high moss
y 9.335. 369 own quiet-session paired 6+6 gave −0.063 ms arrival CI [−0.438,
+0.311] and −0.063 ms gate CI [−0.401, +0.275] (both below floor, CIs include
zero; 75 aim arrival 6/6 both trees, gate 0/6 both); the 40.1 fps run is host
contention (old tree fell to 45.1 fps at the same time; rerun passed; 369 min
68.8 fps). 368 suite log verified (76 entries, 3,461 PASS, 0 FAIL, exit 0,
tree=clean).
