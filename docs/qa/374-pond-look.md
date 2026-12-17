# 374 — Pond bridge look pass

Date: 17 December 2026. Branch `godot-development`, start HEAD = origin
`418988d`, version `godot-alpha.11.67` (no version bump, no export, no seal).
Art, probes, credits and this record are commit `6485b7a`; the suite section
and checkpoint are the follow-up docs commit. Scope: the Pond bridge inside
the Meadow hub (`MeadowWorld`).

## What was made

- **No new landmark was added.** The existing Pond bridge (piece 347/349,
  `godot/assets/models/meadow-pond-bridge.glb`, 7,704 triangles, SHA-256
  `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca`,
  builder `tools/blender/build_pond_bridge.py`) was left untouched. After
  inspecting the existing stills and the zone in the running game (see Views
  below), the bridge plus the existing near-bank threshold mouth (posts, rope
  flags, threshold slab), the lantern posts, the open balustrade and the far
  gate (banner, crest orb, halo, amber lantern tower) already read as the
  crossing landmark from arrival, approach, deck and side stands. Nothing was
  rebuilt, moved or scaled; no filler landmark was added.
- **One small Pond-only decoration family: `PondMoonLilies`.** A floating
  golden moon-lily, `godot/assets/models/pond-moon-lily.glb`, built by
  `tools/blender/build_pond_lily.py` (Blender 4.5.3, primitives only).
  1 surface, 1 vertex-colour layer, **980 triangles, 2,124 vertices,
  92,168 bytes**, SHA-256
  `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5`.
  Measured local bounds x -0.4989..0.4989, y 0.0000..0.4004, z
  -0.5007..0.4937 (0.998 m wide × 0.400 m tall × 0.994 m deep at scale 1.0);
  bbox half-extents 0.4989–0.5007 m (bbox corner radius 0.7068 m; outermost
  vertex radius 0.5323 m, the footprint radius the checks use); origin at the
  pad underside / water-surface plane. Geometry: 12-sided deep-teal lily pad
  radius 0.48 m, 0.05 m thick, lighter teal centre, 8 gold rim beads, 4 teal
  pad lobes; 8 broad cream/pale-gold outer petals tilted 0.56 rad with tip
  beads; 8 gold/deep-gold inner petals tilted 0.98 rad; teal/gold/warm/cream
  centre boss with 6 crown pins. No stem, base or arch is built. The builder
  docstring describes this geometry (about 0.40 m tall above the pad
  underside, pad radius 0.48 m).
- **Builder:** `tools/blender/build_pond_lily.py`, 9,266 bytes, SHA-256
  `1445219c98096ffa06136da8770dc7502e2234e9655e7f92ea4eb18c1e89d21a`.
- **Rebuild honesty:** clean rebuilds of the committed builder on this host
  (17 Dec 2026) are **not byte-identical**; different clean rebuilds gave
  different SHA-256 values (including `b0049930…`, `7005092e…`,
  `0042992b…`), and the shipped file `7f01334e…` itself was produced by a
  clean rebuild. Every observed build was 92,168 B, 2,124 vertices and 980
  triangles. Two rebuilds compared in detail had identical positions,
  normals, UVs and vertex colours, the same triangle multiset, and different
  triangle index order (52 and 68 index entries differed, first at index
  2364). No byte-identical claim is made, and no cross-host byte-identity is
  claimed. The committed GLB is `7f01334e…4cef8e5`.
- **Runtime:** `godot/world/meadow_world.gd::_build_pond_read_374()`, called at
  the end of `MeadowWorld._ready()` after `_build_market_read_372()`. It
  loads `pond-moon-lily.glb` and builds one MultiMesh `PondMoonLilies` with 14
  instances at fixed spots, using one shared vertex-colour material (`albedo`
  vertex colour, roughness 0.88, metallic_specular 0.10, rim 0.10/0.40) and
  `cast_shadow` off. It prints
  `POND_READ_374 lilies=14 seed=0x3741 water_top=-1.690`. No collider, Area3D,
  light, script, shadow or ZapTarget is added. No existing Pond node, bridge,
  pickup (including elevated/crouch-only), find, portal, story trigger, pad,
  collider, light, script or path was moved or edited. Shared Pond dress was
  left alone: no duplicated shared decoration signature was removed, and the
  four swaying hanging MultiMeshes were not edited (frozen windowed dump
  matches old).
- **Placement / water contact:** The family is a floating decoration on the
  pond water north-west of the bridge, **not on terrain**. Every instance
  origin is at y = `WATER_LEVEL + 0.03` = **-1.690** (the visible
  water mesh top; the water disc centre is -1.72 with height 0.06). All 14
  origins sit on that plane (max error 0.00000 m), all 14 are inside the pond
  water ellipse (max ellipse value 0.771 <= 0.90), and the pond bed is
  **0.298–0.832 m below** the origin (no lily touches the ground; the
  "ground contact on terrain" rule is replaced for this floating family by
  water-top contact plus this bed-depth check, stated plainly here). Fixed
  spots `[x, z, overall_scale]`:
  `[-18.7, 8.9, 0.96], [-19.6, 7.1, 0.98], [-17.8, 8.0, 1.04], [-16.9, 8.9, 0.94], [-17.8, 9.8, 1.02], [-19.6, 9.8, 1.10], [-16.0, 9.8, 1.12], [-16.9, 10.7, 0.96], [-15.1, 10.7, 1.08], [-17.8, 11.6, 1.00], [-16.0, 11.6, 0.92], [-14.2, 11.6, 1.04], [-16.9, 12.5, 0.96], [-15.1, 12.5, 1.02]`.
  The RNG draws **yaw first, then Y scale 0.92–1.08** (explicit two lines in
  the runtime), with overall scale applied before yaw and Y scale. Seed
  `0x3741`. Authored triangles: 14 × 980 = **13,720**; new draws: **+1**
  (one MultiMesh).

## Clearance fixes before final measurement (not hidden)

1. The first check run reported two failures. First, the terrain-gap check
   sign was inverted; the pond bed is below the water, and the check now
   requires the bed to be at least 0.15 m below every origin (measured
   0.298–0.832 m below). Second, spot 0 at `(-18.7, 6.2)` reached into the
   existing `BridgeLantern` ZapTarget box (the first probe reported 3,524
   vertex hits in that collider pass). Spot 0 was moved to `(-18.7, 8.9)` at
   scale 0.96 before any views, dump or perf measurement; after the move 0
   lily vertices are inside any collider and the nearest clearance to the
   `BridgeLantern` ZapTarget box is **0.596 m**. No spot or scale was changed
   after the final measurements below.
2. Probe corrections made before the final recorded run: the terrain-gap
   sign/test was fixed; collider tests use exact shape distances in each
   collider's local frame (true OBB, cylinder, sphere and capsule tests)
   instead of world-AABB approximations, because rotated boxes produced
   false positives; the bridge body bounds are taken from the bridge mesh's
   `get_aabb()` instead of a faulty manual expand; a dedicated 0–3 m walking
   band measure and dump-scope count checks were added. The earlier faulty
   "corridor_along_min" print (1e9 when no vertex was in the corridor's along
   range) was removed; the recorded bridge corridor check uses
   `corridor_bad=0` and nearest across **2.997 m**.

## Check probe — `qa_374_pond_check.gd`

Run windowed at 1280×720: **43 checks, 0 failures, 11 s** (log
`godot/build/qa/374-pond-check/qa_374_pond_check.log`). No guard or threshold
was changed; the thresholds are the pass rules (1.25 m path clearance, 0
vertices inside colliders, 0 pad bed intrusion, exact seed reproduction,
ellipse <= 0.90, bed depth >= 0.15 m).

### Existing Pond pieces unchanged

- `PondBridge` still has 7 surfaces and its authored bridge body bounds in its
  own frame are x -6.560..6.560, y -2.830..3.258, z -2.380..2.380
  (13.120 × 6.088 × 4.760 m local).
- The near-bank threshold mouth still has 22 pieces; the far gate still
  carries its crest orb and gate beam; the deck collider is unchanged
  (8.2 × 0.18 × 3.36 at the bridge centre).

### Lily mesh, material, seed and water

- `PondMoonLilies` exists under `game.world`, has 14 instances, 0 child
  nodes, no collider, Area3D, ZapTarget, light or script, and `cast_shadow`
  off. The GLB has 1 surface, 2,124 vertices, 980 triangles and matching
  per-vertex colours; the material reads vertex colours as albedo and matches
  the zone look-pass material (roughness 0.88, spec 0.10, rim 0.10/0.40).
  The pad underside is the origin plane (bottom local y 0.0000).
- All 14 instances match the 14 fixed spots and scales (14/14).
- **RNG seed test:** seed `0x3741` with the runtime's **yaw-then-Y-scale**
  draw order reproduces **14/14** MultiMesh transforms (worst basis/origin
  error **0.000000**); the reverse Y-scale-then-yaw order reproduces **0/14**
  (closest error 0.0855).
- Water top: `WATER_LEVEL + 0.03 = -1.690`; instance origin max error
  **0.00000 m**. Pond bed below origins: **0.298–0.832 m**. Pond ellipse max
  value **0.771** (limit 0.90).

### Real bowed paths and walking band

- Real `MeadowWorld.PATHS` (8 bowed routes, 3D polyline distance to the real
  bowed centreline, not straight segments): all-vertex minimum **2.9973 m**
  (`line3[2]`, instance 11 at `(-13.72, -1.34, 11.39)`), **0 of 29,736**
  vertices under 1.25 m.
- **Walking band (0–3 m above the pond water top):** all **29,736** lily
  vertices are in this band; minimum distance to the real bowed PATHS
  centreline **2.9973 m**, **0 under 1.25 m**. (No real-input walk is claimed
  or needed here: this pass adds no walking geometry. There is no "walk stays
  on the path" claim in this record.)
- Bridge body: nearest lily vertex to the authored bridge body bounds
  **0.617 m** (instance 11), **0 inside**. Bridge deck/ramp/parapet corridor
  (bridge local frame, along ±(RAMP_OUT + 0.6), across ±(DECK_HALF_WIDTH +
  0.5)): **0 vertices in the corridor**; nearest across **2.997 m** within
  the along range.
- Colliders: 230 non-terrain collider shapes scanned (231 total including the
  terrain shape). Using exact local-frame shape tests: **0 lily vertices
  inside any collider**; nearest **0.395 m** (`PondRim6:CylinderShape3D`,
  instance 13).
- Pad beds: nearest **16.784 m** outside every 1.6 m pad bed (instance 11).
- Pickups: nearest footprint edge **3.117 m** (pickup 31, `base_y=-0.58`).
  Finds: nearest **26.113 m** (`MarketFoundDrop`, instance 11). Portals:
  nearest **20.242 m**. Hub pieces / lanterns / lamp / bell / stalls / Sun
  Gate / MoonMarket: nearest **0.596 m** footprint gap (`bridge_lantern_zap_box`,
  the existing `BridgeLantern` ZapTarget box; nearest actual lily vertex to
  the box in 3D 0.668 m).
- Instance spacing: closest centres **1.273 m** (instances 2–3).

### Dump-scope counts measured in the check probe

`world_children=493` (clean `418988d` baseline 492 + the one `PondMoonLilies`
node), `multimeshes=13` (baseline 12 + 1), `colliders_total=231` (baseline
231, no collider added), pickups 40, pads 3, pots 3, puffs 2, finds 2,
portals 6, stalls 4 — all match the clean `418988d` dump.

### Arrival framing and occlusion

- Arrival stand: on path 4, 12 m before the bridge centre, at path point
  `(-5.5, 16.872)`, child `(-5.500, -0.927, 16.872)`, camera
  `(-2.329, 2.293, 19.474)`, aim `(-17.688, 0.768, 1.642)` at the far gate.
- **29,736 / 29,736** lily vertices in the arrival camera frustum, **14/14**
  instances; screen rect **x 449.2..566.6, y 215.0..271.4** of 1280×720.
- Occlusion ray/triangle test against the lily mesh: **70 targets, 0 blocked,
  0 of 40 pickups blocked**; bridge targets **9/9** inside the arrival camera
  frame (bridge deck near/centre/far, arch top, banner, threshold left/right,
  crest orb, gate beam). Targets include all 40 pickups, 3 pads, 6 portals,
  both finds, dark lantern, market bell, stone circle and all 8 path-4
  points.

## Views — `qa_374_pond_views.gd`

Six fixed 1152×648 third-person stills, same stands on the clean `418988d`
extract and on the new tree (after log
`godot/build/qa/374-views/qa_374_pond_views.log`, before log
`godot/build/qa/374-views-before/qa_374_pond_views.log`; old stills are copied
in `godot/build/qa/374-views-before/`). Both runs passed **20 checks,
0 failures** (old 15 s, new 16 s). All 6 before and all 6 after stills were
opened as full-frame previews.

| Stand | Child / eye | Before mean / structure / colours / near | After mean / structure / colours / near | Before draws / prims | After draws / prims |
|---|---|---|---|---|---|
| arrival | child (-6.0, -1.0, 17.0) | 0.535 / 0.136 / 107 / 0.394 | 0.537 / 0.138 / 105 / 0.392 | 351 / 758,847 | 352 / 759,827 |
| approach | child (-8.0, -1.0, 14.0) | 0.529 / 0.119 / 123 / 0.690 | 0.528 / 0.119 / 121 / 0.689 | 309 / 750,201 | 310 / 751,181 |
| mid | child (-13.0, -1.0, 8.0) | 0.546 / 0.108 / 105 / 0.651 | 0.547 / 0.119 / 116 / 0.651 | 156 / 603,085 | 157 / 604,065 |
| far | child (-22.0, -1.0, -3.0) | 0.507 / 0.081 / 85 / 0.268 | 0.507 / 0.081 / 85 / 0.268 | 956 / 1,221,937 | 957 / 1,222,917 |
| side | eye (-13.0, 1.0, 16.0) | 0.498 / 0.090 / 112 / 0.333 | 0.501 / 0.099 / 124 / 0.333 | 300 / 651,164 | 301 / 652,144 |
| side-pond | eye (-21.0, 1.0, 11.0) | 0.503 / 0.112 / 138 / 0.335 | 0.507 / 0.125 / 152 / 0.339 | 714 / 997,823 | 715 / 998,803 |

Every stand gains **+1 draw and +980 prims** (one MultiMesh draw; the logged
in-frame primitive counter rises by one 980-triangle lily mesh, while authored
triangles across the 14 instances are 13,720). Structure rises at arrival
(+0.002), mid (+0.011), side (+0.009) and side-pond (+0.013), and is flat at
approach (0.000) and far (0.000). Colours rise at mid (+11), side (+12) and
side-pond (+14), fall by 2 at arrival and approach, and are flat at far.
Mean and near stay within ±0.004.

### What reads from each stand (opened stills, before and after)

- **arrival** — The bridge mouth reads ahead on the path: tall threshold posts
  with rope and red/cream flags frame the deck, lit lantern posts flank it, and
  the far gate's banner, crest orb/halo and amber lantern tower rise behind.
  The child stands on the brown path with the signpost and pickups in the
  foreground. The pond is only a small blue sliver left of the bridge; the
  lily raft appears there as a small pale-gold cluster of blossoms on teal
  pads among the reeds, partly hidden by the existing green pads and reeds;
  from this distance it reads as a small gold patch rather than a strong
  flower display. Before and after, the bridge mouth and far gate are the
  landmark; no new landmark is needed.
- **approach** — The threshold posts, sagging rope and flags frame the bridge
  head-on; the open balustrade leads to the far gate crest. Turquoise water
  shows on both sides. On the left water the lily raft is partly screened by
  the green reeds and threshold posts, showing as a gold/teal patch with a few
  cream tips, not as a clear row. The bridge and far gate carry the view.
- **mid** — Standing on the deck crown, the gold moon-lilies on teal pads read
  clearly on the left water below the open balustrade: roughly a dozen or
  more star-like golden blossoms with cream tips over teal pads in the opened
  still (most of the 14 instances; some clipped by the frame edge). The red
  chevrons on the pale deck, the rail and the far gate crest
  stay clear. This is the strongest bridge-side read of the new family.
- **far** — From the far bank beyond the gate looking back at the crest: the
  banner, crest orb/halo, gate posts, Star Tree and foreground foliage
  dominate. The bridge deck is mostly hidden behind the gate structure and
  shrubs; the lily raft is visible in the gap to the right of the gate,
  between the gate post and the shrubs, as a small gold/cream patch on the
  pond water partly screened by foreground grass tufts (the same in the 374
  logged still). It is not a strong read from this stand.
- **side** — Near-bank side camera: the pale bridge crosses turquoise water
  with open balustrade, lantern posts and the far gate crest/amber tower
  behind. The lily raft reads clearly on the left water below the bridge as a
  cluster of golden star blossoms on teal pads with gold rim beads; it reads
  as a storybook water-garden accent without blocking the deck or rails.
- **side-pond** — Free camera over the pond water looking back at the bridge:
  the lily raft fills the foreground with many gold blossoms on teal pads;
  behind it the bridge deck with red chevrons, rail, lantern post, threshold
  post and far gate crest read clearly, with the Star Tree above. The raft is
  the clearest foreground read of the family and does not hide the bridge
  crossing.

## Dump — `qa_374_dump.gd` (windowed, clean `418988d` vs new)

Logs: `godot/build/qa/374-dump-old/qa_374_dump.log`,
`godot/build/qa/374-dump-new/qa_374_dump.log`. The probe freezes the shared
market sway at its deterministic t = 0 pose before dumping (old and new run
with the same probe). The 12 existing MultiMeshes are identical old vs new.

- World children: **492 → 493**; the only added line is
  `PondMoonLilies|MultiMeshInstance3D|0`. All 492 existing children are
  identical.
- MultiMeshes: **12 → 13**; the only added line is `PondMoonLilies`
  (`inst=14`, origin hash `1321442f69029b6c`, full hash `29c6161ec81ab214`).
  The four swaying hanging MultiMeshes and the other 8 existing MultiMeshes
  have identical hashes old vs new.
- Colliders: **231 both**; 230 of 231 `AUD374_COL` lines are identical. The
  one differing line is an existing collider at `xz=(-1.456,25.626)` vs
  `(-1.457,25.626)` (0.001 m rounding; same shape, size, parent and owner),
  not a collider change. Areas: 0 both, identical hash.
- Pickups (40, hash `fa5dd4af3021c94e`), portals (6, hash
  `b3d19569a213654c`), named finds (4, hash `94184cbe9ffe8a53`), story hash,
  definitions, all 22 hub nodes (`star_tree_alpha8`, `MeadowWelcomeArch`,
  `MarketBell`, `MeadowSunGate`, the bridge/threshold/crest/gate/pond nodes,
  `PondBridgeDeck`, `PondBridgeRead`, `PondBridge`, `PondRim*`, lanterns,
  etc.), both lantern nodes and the pickups/pads/pots/puffs/stalls bucket
  hashes are identical old vs new.
- All 6 other zones (`cove`, `falls`, `grove`, `hollow`, `peaks`, `words`)
  have identical child counts, RNG states, child hashes, layer hashes and
  pickup hashes.
- No existing Pond node was moved: the only world/MultiMesh additions are the
  single `PondMoonLilies` node and MultiMesh; the four swaying hanging
  MultiMeshes were not edited.

## Performance — paired 6 old vs 6 new

### Host state and protocol

- `qa_361_vsync_diag.gd` was run first, windowed 1920×1080, 180 frames per
  state, at 06:00 UTC (log `godot/build/qa/374-vsync/qa_361_vsync_diag.log`):
  default vsync-on **115.49 fps** (8.659 ms), vsync-off windowed 1920×1080
  **110.18 fps** (9.076 ms), reassert **113.08 fps** (8.844 ms), fullscreen
  borderless **123.74 fps** (8.082 ms), exclusive **124.70 fps** (8.020 ms),
  1280×720 **184.99 fps** (5.406 ms), vsync-on 1920×1080 **113.95 fps**
  (8.776 ms), off again **116.10 fps** (8.613 ms). Refresh 120 Hz, focus true,
  window mode 0, 1920×1080, host CPU 11–27%. The host was **uncapped** in this
  diagnostic; the 60.5 Hz Radeon Chill cap signature seen in earlier pieces
  did not appear here.
- Paired 6 old (clean extract of `418988d` at `/tmp/374/old/godot`) vs 6 new,
  interleaved by pair (old-1, new-1; new-2, old-2; old-3, new-3; new-4,
  old-4; old-5, new-5; new-6, old-6), one fresh process per run, Low preset,
  1920×1080 window, warm cache, 150 frames per sample, one discarded warm-up
  sample per stand, host CPU load logged before and after every sample
  (9–37% across all 48 readings). Probe: `qa_374_pond_cycle.gd` (two stands on
  the Pond bridge crossing, third-person chase camera aiming at the far gate:
  `approach` on path 4, 8.6 m before the bridge centre; `mid` standing on the
  deck crown). Logs: `godot/build/qa/374-cycle-old/run1..6.log`,
  `godot/build/qa/374-cycle-new/run1..6.log`; analysis
  `godot/build/qa/374-cycle-analysis.txt` from
  `godot/tools/qa/374/analyze_pairs.cjs`. Runs started 06:00:47 UTC and the
  last ended 06:09:34 UTC.
- All 12 runs / 24 stand samples valid, `capped=false`, `vsync=0`,
  `max_fps=0`, focused true, refresh 120, **0 retries**.
- Cache counts (`AUD374_CYCLE_CACHE cold=false`): old
  `imported_files=2150`, new `imported_files=18034`;
  `user_shader_cache_files=279` on both trees.

### Results (ms per frame, 150 frames; lower is faster)

| Stand | Tree | n | fps mean (range) | ms mean (range) | p95 range | max max | draws | prims |
|---|---|---|---|---|---|---|---|---|
| approach | old | 6 | 53.22 (50.2–55.4) | 18.813 (18.06–19.90) | 20.85–22.70 | 30.80 | 309 | 756,199 |
| approach | new | 6 | 51.80 (50.9–52.4) | 19.308 (19.07–19.66) | 21.68–23.47 | 30.12 | 310 | 757,179 |
| mid | old | 6 | 55.80 (54.2–57.2) | 17.925 (17.49–18.45) | 19.55–21.07 | 31.05 | 156 (one 157) | 603,651 (one 604,051) |
| mid | new | 6 | 56.25 (55.5–57.2) | 17.780 (17.48–18.02) | 19.82–20.78 | 30.05 | 157 (two 158) | 604,631 (two 605,031) |

- **approach paired:** new − old = **+0.495 ms**, SD 0.536, 95% CI
  [-0.067, +1.057], 80% floor 0.764, new slower in **5/6** pairs. Blocks:
  +0.960, +0.400, +0.410, +1.250, +0.190, -0.240 ms.
- **mid paired:** new − old = **-0.145 ms**, SD 0.264, 95% CI
  [-0.422, +0.132], 80% floor 0.376, new slower in **2/6** pairs. Blocks:
  -0.080, -0.210, -0.220, +0.090, +0.140, -0.590 ms.
- **45 fps floor:** held in every run. Lowest sample: old approach 50.2 fps
  (19.90 ms), new approach 50.9 fps (19.66 ms), old mid 54.2 fps (18.45 ms),
  new mid 55.5 fps (18.02 ms). 0 of 24 samples under 45 fps.
- **75 fps aim:** **0/6** old and **0/6** new on both stands (best sample
  57.2 fps, old and new mid). The aim is not met on this host in either tree.
- **Draws/prims:** **+1 draw** at both stands; **+980 prims** at both stands in
  every pair (mid runs carry an unrelated +400 background variance in both
  trees: old runs 1–5 603,651 vs run 6 604,051; new runs 1–4 604,631 vs runs
  5–6 605,031; new − old is +980 in every pair). Authored totals: 14 × 980 =
  **13,720 triangles**, **+1 draw** (one MultiMesh).
- **Cost verdict:** the +1 draw and +980 in-frame primitives (13,720 authored
  triangles) are real measured changes. Whether they cost frame time is **not
  proven real** at this sample size: the approach mean is +0.495 ms with 5/6
  pairs slower, but its 95% CI includes zero (-0.067..+1.057) and the mean is
  below the 80% paired floor (0.764 ms); mid is -0.145 ms with a CI including
  zero. The approach direction suggests a small possible cost; no zero-cost
  claim is made, and no speedup is claimed.

## Suite

Full suite run through `godot/tools/qa/windows/qa.ps1 -Out build/qa/374-suite-clean`
on the committed clean tree `6485b7ada790c4b06a15db010d96d6dbbb518181` at
06:34 UTC (log `godot/build/qa/374-suite-clean/suite-summary.txt`):

```
suite run 2026-12-17 06:34:38 UTC
commit=6485b7ada790c4b06a15db010d96d6dbbb518181
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The 76 logs recount 3,461 `^PASS` lines and 0 `^FAIL` lines; exit 0; the
worktree was clean when the suite started and was not edited while it ran.
The suite does not include the new 374 probes (they are not in `run_suite.sh`);
the 374 check (43/0), views (20/0 both trees), dump, cycle paired runs and
`qa_361_vsync_diag.gd` were run separately as recorded above.
`art_style_smoke.gd`, `render_style.gd` and `run_suite.sh` were not edited.

## Honest limits

- The moon-lily GLB rebuild is **not byte-identical** between clean rebuilds
  on this host (triangle index order differs); no byte-identical or
  cross-host identity is claimed. The shipped file is `7f01334e…`.
- The lilies float on the pond water, not on terrain; base ground contact is
  replaced by water-top contact (origin error 0.00000 m), pond-ellipse
  containment (max 0.771) and pond-bed depth (0.298–0.832 m below).
- No child or human playtest was done. No real-input walk was performed or
  claimed for this pass; no walking geometry was added or moved. The 1.25 m
  path clearance is measured against the real bowed `MeadowWorld.PATHS`
  polylines for every lily vertex (all 29,736 vertices are in the 0–3 m
  walking band).
- From the arrival, approach and far stills the new family reads as a small
  gold patch or fleck (visible in the far gap right of the gate); it reads
  strongly from mid, side and side-pond. The record states this rather than
  claiming it reads everywhere.
- The in-frame primitive counter rises by 980 per stand for the new MultiMesh
  (the same behaviour recorded for the Market jars in 372); authored
  triangles across all 14 instances are 13,720.
- No version bump, export, seal, other zone, pickup, find, story, save, input,
  movement or perf bar was changed. `art_style_smoke.gd`, `render_style.gd`
  and `run_suite.sh` were not edited. The new probes call `_complete()` and
  are not in `run_suite.sh`.
- The full suite is run on the committed clean tree; see the suite section
  and `MISSION_STATE.md`.

## 375 audit

Independent audit: `docs/qa/375-audit.md` (piece 375, start HEAD `c18b74f`,
version `godot-alpha.11.67`, own probe `godot/tools/qa/qa_375_pond_frame.gd`,
commit `acba030` with the corrections below; docs/checkpoint commit on top).
Own measurements confirmed the GLB/builder hashes, 980 triangles, 2,124
vertices, 1 surface, bounds, seed `0x3741` yaw-first (own basis-column
extraction 14/14, reverse and wrong seed 0/14), water/ellipse/bed, real PATHS
minimum 2.9973 m (0 of 29,736 under 1.25), collider clearances (0 inside,
nearest 0.3953 m PondRim6; engine sphere cross-check 14/14; 26 of the 230
scanned shapes are layer-0 hidden hub objects), bridge body 0.617 m AABB
(1.1783 m to the actual bridge mesh), 0 corridor vertices, pad 16.784,
pickup 3.117, find 26.113, portal 20.242, arrival framing 29,736/29,736 and
14/14 in frustum, 70 targets 0 blocked, scope counts, dump (children
492→493, MultiMeshes 12→13 `PondMoonLilies` `1321442f69029b6c` /
`29c6161ec81ab214`, 12 existing MultiMeshes including the four sway ones
identical, colliders 231 both — own run one existing idle-bob box line
differs 0.002 m, 374's 0.001 m, other zones identical), views (own 20/0
both), check 43/0, suite on clean `acba030` (76 entries, 3,461 PASS, 0 FAIL,
exit 0, tree=clean) and credits/licence. **Rebuild note:** own two clean
rebuilds gave `2bebbb2b4a166986e7c6041a7545f8e68e026c3911d623bb1d7de9ca09c27c50`
and `298832710fccae3d927c3fabe6f6d5b6975035b2496bfe44661fcb046575755f`
(neither the shipped `7f01334e…`), identical positions/normals/UVs/colours
and triangle multiset, index order only differs (70/66/104 entries, first at
2364). **Corrections made here and in `godot/ASSET_CREDITS.md`:** bbox
half-extents vs outermost vertex radius 0.5323 m / bbox corner 0.7068 m;
BridgeLantern 0.596 m is a 2D footprint gap (3D vertex-to-box 0.668 m);
arrival lily cluster (not "fleck"); mid about a dozen or more blossoms (not
eight to ten); far raft is visible in the gap right of the gate between the
post and shrubs as a small gold/cream patch behind grass tufts (not "not
distinguishable / occluded"), same in the 374 logged still. **Perf note:**
own 06:37 UTC vsync diag saw the 60.5 Hz cap in all 8 states (it cleared by
06:59); own paired 6+6 (12 valid, 0 retries, uncapped) gave approach
+0.698 ms (CI [−1.229,+2.626], floor 2.617, dominated by a +4.43 outlier;
other five −0.048) and mid −1.045 ms (CI [−2.039,−0.051], floor 1.349,
pair-1-driven; other five −0.686), 45 floor failed in pair 1 mid (old 39.7 /
new 44.7 fps), 75 aim 0/6; cost still **not proven real**; 374's logs
reanalyze byte-identically. **Docs note:** `HANDOFF.md` had no 374 entry;
the 375 checkpoint adds one.
