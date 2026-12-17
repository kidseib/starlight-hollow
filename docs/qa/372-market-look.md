# 372 — Market zone look pass

Date: 17 December 2026. Branch `godot-development`, start HEAD = origin
`70496a9`, version `godot-alpha.11.67` (no version bump, no export, no seal).
Scope: the Market square inside the Meadow hub (`MeadowWorld`), not a separate
island. No `market` zone exists in `game.catalog.zones`; the hub's
`hub.market` is Momo's Wisp Market shop (`MoonMarket` at `(11, -0.489, 10)`).

## What was made

- **Market Lantern Spire** — `godot/assets/models/market-lantern-spire.glb`,
  built by `tools/blender/build_market_lantern.py` (Blender 4.5.3, primitives
  only). 2,068 triangles, 1 surface, 1 vertex-colour layer, 177,844 bytes,
  SHA-256 `947afdde81f96d9a27185cd1035743d36d20eaeecf2b719b08eaa8d0bd1f3c59`.
  Local bounds x -1.331..1.331, y -0.140..9.255, z -1.342..1.342
  (2.663 × 9.395 × 2.685 m). Fixed runtime placement
  `(5.05, height_at(5.05, 0.25), 0.25)` = `(5.05, -0.5010, 0.25)`, scale 1.0,
  yaw 0. World AABB x 3.719..6.381, y -0.641..8.754, z -1.092..1.592; top
  9.255 m above the origin. Octagonal pale stone base (radius 0.55 m, bottom
  0.140 m below origin) with slate band and teal/gold diamonds; tapered pale
  stone shaft with slate rings, gold collars and diamond medallions; four-post
  teal lantern house on a slate frame holding one warm gold faceted lantern;
  three-band teal/cream/teal square pyramidal awning roof (eave half-width
  1.30 m) with gold corner beads and hanging cream drops; four teal banners
  with gold hems and cream dots; gold/cream/teal eight-ray star medallion
  above the roof. Front and back are the same. No arch or opening is built.
- **Market Spice Jars** — `godot/assets/models/market-spice-jar.glb`, same
  builder. 520 triangles, 1 surface, 1 vertex-colour layer, 41,904 bytes,
  SHA-256 `2fc251adfd8a8971103948c41769e8f11d0f2fe58e0941543ef9108d2459bdaf`.
  Mesh y -0.020..1.119 (1.119 m tall at scale 1.0), footprint radius 0.394 m,
  pale stone collar radius 0.36 m. Faceted teal jar with cream belly band,
  slate neck, gold lid and knob, gold star medallions front and back, cream
  tag with teal diamond, pale stone collar, two gold coins and a slate pebble.
  One Market-only MultiMesh `MarketSpiceJars`: 16 instances, seed `0x3721`
  (yaw then Y scale 0.92–1.08), fixed scales 0.60–0.66 (about 0.67–0.74 m
  tall), ground `height_at(x, z) - 0.02`. Authored triangles: 16 × 520 = 8,320;
  total new authored triangles 2,068 + 8,320 = **10,388**; new draws: **+2**
  (one spire mesh, one jar MultiMesh).
- **Runtime** — `godot/world/meadow_world.gd::_build_market_read_372()`, called
  at the end of `MeadowWorld._ready()` after `_build_meadow_read_370()`. One
  shared vertex-colour material (albedo white, vertex colour as albedo,
  roughness 0.88, metallic_specular 0.10, rim 0.10/0.40), `cast_shadow` off.
  Prints `MARKET_READ_372 spire=true at=(5.050,-0.501,0.250) scale=1.000 jars=16`.
  No collider, Area3D, light, script, shadow or ZapTarget is added. No existing
  node, pickup, find, portal, story trigger, pad, collider, light, script or
  path was moved or edited. Shared Market dress was left alone: no duplicated
  shared decoration signature was removed, and the four swaying MultiMeshes
  (`MarketHangingLanterns`, `MarketHangingFruit`, `MarketHangingStrips`,
  `MarketPennants`) were not edited.
- **Builder** — `tools/blender/build_market_lantern.py`, 17,365 bytes, SHA-256
  `6c6b46b61e1cbe2fc7861e85df2ec316463f764444e1ef33eda4de2a55beb7c2`. Its
  docstring describes the real geometry (no "arched" claim; it states that no
  arch or opening is built).
- **Rebuild honesty** — two consecutive rebuilds of the committed builder on
  this host (17 Dec 2026) produced the jar GLB byte for byte
  (`2fc251ad...bdaf`, 41,904 B, 520 tris) but the spire GLB differed in bytes
  and index order (`0dff17ba...0361` vs `947afdde...3c59`; both 177,844 B,
  2,068 tris, same bounds). No byte-identical claim is made for the spire; no
  cross-host byte-identity is claimed. The committed spire is
  `947afdde...3c59`.

## Check probe — `qa_372_market_check.gd`

Run windowed at 1280×720: **96 checks, 0 failures, 14 s** (log
`godot/build/qa/372-market-check/qa_372_market_check.log`).

### Spire shape, placement and ground

- 4,102 vertices, 2,068 triangles, 4,102 colour entries, one surface; runtime
  material set; `cast_shadow` off.
- Node `MarketLanternSpire` at `(5.0500, -0.5010, 0.2500)`, scale
  `(1,1,1)`, yaw `0.0000`, 1 child mesh. `height_at(5.05, 0.25) = -0.5010`,
  origin gap 0.0000.
- Base bottom ring: 24 vertices at local y -0.140; terrain gap
  **-0.1789..-0.1031 m**, mean -0.1387 m (base sinks into the slope, no float).

### Real paths, bowed lane and pillar clearance

- Real `MeadowWorld.PATHS` (8 routes): all-vertex minimum **0.7033 m**
  (`line5[0]`) is overhead roof/banner geometry. Walking band 0–3 m minimum
  **1.9703 m** (`line5[0]` at `(5.44,-0.64,0.64)`), 0 vertices under 1.25 m.
  Pillar/shaft band (within 0.62 m of the vertical axis, 0–4.85 m, 893
  vertices) minimum **1.9703 m**, 0 under 1.25 m. Lowest geometry within
  1.25 m of a real PATHS centreline is **4.130 m** above the base
  (`line5[0]` at `(6.120,3.629,1.085)`).
- Built bowed worked-earth lane (10 points): all-vertex minimum **0.5810 m**
  (`lane[0-1]`) is overhead. Walking band 0–3 m minimum **1.6701 m**
  (`lane[0-1]` at `(5.439,-0.641,0.639)`), 0 under 1.25 m. Pillar/shaft
  minimum **1.6701 m**, 0 under 1.25 m. Lowest geometry within 1.25 m of the
  lane centreline is **4.130 m** above the base (`lane[0-1]` at
  `(6.120,3.629,1.085)`). The spire has no opening; the nearest pillar/shaft
  vertex to the walk is 1.6701 m from the lane centreline.
- Colliders: 230 non-terrain collider boxes scanned (231 CollisionShape3D in
  the game including the terrain concave shape). **0 spire vertices inside any
  box**; nearest **1.3028 m** (`StallCollider:BoxShape3D`). Key boxes: Curio
  4.3485 m, FunPickup2 7.0016 m.
- Pickups/finds/pads/hub pieces: nearest pickup probe point **7.661 m** is
  pickup2's orb base + 0.45 m (pickup2 is one of the 8 elevated pickups; its
  orb centre base is 7.794 m away and base + 0.88 m is 7.517 m), low-band
  horizontal 7.967 m; pad disc clear **11.784 m** beyond the 0.66 m radius
  (centre 12.444 m, pad0); find **13.993 m** (MarketFoundDrop) is the
  all-vertex horizontal distance (low-band horizontal 15.233 m, 3D to the find
  + 0.5 m 15.004 m); stone circle 26.206 m; dark lantern 16.446 m; market bell
  5.406 m; nearest stall centre 2.658 m (stall0); focal canopy 10.277 m;
  MoonMarket 10.888 m.
- New nodes: `MarketLanternSpire` and `MarketSpiceJars` each have 0 colliders,
  0 Area3D, 0 ZapTarget, 0 lights, 0 scripts, 1 geometry node, no shadow.

### Spice jars, seed and clearances

- Mesh: 936 vertices, footprint radius 0.394 m, height 1.119 m, bottom
  -0.020 m. MultiMesh 16 instances, one surface, vertex colours, runtime
  material, no shadow.
- **RNG seed test:** seed `0x3721` with yaw-then-Y-scale draw order reproduces
  **16/16** MultiMesh transforms (worst basis/origin error **0.000000**); the
  reverse Y-scale-then-yaw order reproduces **0/16** (closest error 1.2707).
- All 16 jars at their fixed spots and scales (16/16 matched).
- Real PATHS footprint edge minimum **1.775 m** (instance 4), 0 under 1.25 m.
  Bowed lane footprint edge minimum **3.390 m** (instance 0), 0 under 1.25 m.
- Pad bed: nearest gap **1.614 m** outside every 1.6 m bed (instance 13).
- Pickups: nearest footprint edge **1.351 m** (pickup 28). Finds: nearest
  **1.898 m** (instance 1). Colliders: nearest footprint gap **0.254 m**
  (instance 11), **0 collider hits**, **0 jar vertices inside any collider
  box**. Hub pieces: nearest **3.552 m** (bell).
- Ground: origin `height_at - 0.02` max error 0.0000 m; base bottom gap
  **-0.0332..-0.0320 m**.

### Arrival framing and occlusion

- Arrival stand on real PATH5 at `(15.0, -4.666667)` (child
  `(15.000,-0.940,-4.667)`), camera `(18.310,0.799,-7.654)` aiming at
  `(5.6, height_at(5.6,1.0)+5.2, 1.0)`.
- **4,102/4,102** spire vertices in the arrival frustum; screen rect
  x 612.3..726.6, y 48.2..344.7 of 1280×720 (cover 8.9% wide × 41.2% tall).
- Occlusion ray/triangle test against the spire mesh: **77 targets, 0 blocked,
  0 of 40 pickups blocked** from the PATH5 arrival camera. Targets include all
  40 pickups, 3 pads, 6 portals, both finds (`MeadowFoundStone`,
  `MarketFoundDrop`), dark lantern, stone circle, market bell, 4 stalls, focal
  canopy, MoonMarket, Sun Gate, Star Tree, all 10 lane points and 5 hub way
  points. From the hub arrival camera `(0,30)` (camera `(0.718,1.574,34.322)`):
  **77 targets, 0 blocked, 0 pickups blocked**.

### Real input walk

- Holding forward with steering walks the child up the bowed lane from
  `(6.95,1.35)` to the canopy end: start `(6.97,-0.56,1.37)`, end
  `(7.10,-0.84,10.56)`, 93 physics frames, reached end true.
- Measured against the real bowed lane polyline (not an x-range): worst
  sample distance **0.633 m** off the lane centreline (sample 56), threshold
  0.8 m. Real PATHS worst 6.641 m (the lane is off the hub PATHS). **0 solid
  collider box hits** (the child centre never enters a solid box; audit 373's
  engine capsule query also found 0/93 frames overlapping a solid collider,
  nearest exact capsule gap 0.046 m at `(7.44,1.82)`), 0 pickup-trigger
  samples. Nearest horizontal approach to the spire axis **2.217 m**; nearest
  approach to the spire's 0–3 m geometry **1.692 m** (threshold 1.25 m). End
  ground gap 0.022 m.
- Note (corrected by audit 373): the lane centreline is blocked for a 0.33 m
  child capsule by existing colliders at 32 of 111 sampled points along the
  lane: market **PropCollider** prop boxes on `lane[0-2]` (12 points, including
  the box at `(7.55, 2.35)`, xz 6.96..7.64 × 2.16..2.84 — a prop box, not
  stall0's counter, which is 0.78 m away), the blue pavilion **StallCollider**
  on `lane[4-7]` (27 points; the post near `(9.03, 6.68)` and the counter box
  `[8.91..9.16, 6.56..6.81]`), plus a second existing unnamed box on
  `lane[6-8]`. The child capsule never touches a solid collider while walking
  (0/93 frames). The worst 0.633 m offset at `(8.45, 6.73)` is the steering
  line itself: the check's waypoint `(8.38, 6.85)` is 0.70 m off the lane
  centreline and the child touches no collider there (nearest collider
  0.368 m). Of the 30 frames more than 0.35 m off the lane, 21 sit at lane
  points whose centre is blocked and 9 do not (up to 0.479 m off at
  `(8.31, 7.51)`). So the pinch is real and existing, most of the excess
  offset is steering around it, and the spire adds nothing to it.

## Clearance fixes found by the probes before commit (not hidden)

The spire origin `(5.05, height_at, 0.25)` and scale 1.0 were fixed in the
first runtime build and never moved. Geometry was not changed after the first
build; the builder docstring was corrected to the measured bounds. Fixes made
before the final measurements:

1. First jar spots `[3.5, 11.5]` and `[15.5, 2.8]` overlapped existing pickup
   boxes: `[3.5, 11.5]` put 276 jar vertices inside `FunPickup13`'s box
   (footprint gap -0.252 m), and `[15.5, 2.8]` sat on pickup 7
   `(15.575, 2.575)` (pickup clearance -0.458 m). Moved to `[11.5, 16.2]` and
   `[16.5, 5.8]`; final pickup clearance 1.351 m, 0 collider hits.
2. First jar scales 0.90–1.05 made 1.0–1.17 m jars that crowded the lane
   views; reduced to 0.60–0.66 (0.67–0.74 m tall) so the family reads as small
   accents.
3. The first RNG probe showed the runtime's chained expression drew Y scale
   before yaw (reverse order matched 16/16). The runtime now draws yaw first,
   then Y scale, explicitly; the probe proves yaw-first 16/16 and reverse 0/16.
4. The first probe's "shaft band" included hanging banners at 4.13 m above the
   base and failed 1.25 m against the lane. Banners are overhead, not pillars;
   the probe now measures the walking band (0–3 m), the pillar/shaft band
   (within 0.62 m of the axis, 0–4.85 m) and overhead height separately.
   Overhead lowest is 4.130 m above the base.
5. The first arrival aim used `height_at + 2.7` and cropped the spire top
   (3,388/4,102 vertices in frustum, screen y -93.8). The arrival aim was
   raised to `height_at + 5.2` at `(5.6, 1.0)`; final 4,102/4,102 in frustum,
   y 48.2..344.7.

## Views — `qa_372_market_views.gd`

Six fixed 1152×648 third-person stills, same stands on clean `70496a9` and the
new tree (log `godot/build/qa/372-market-views/qa_372_market_views.log`; old
stills copied to `godot/build/qa/372-market-views-before/`). Both runs passed
14 checks, 0 failures. All 6 before and all 6 after stills were opened.

| Stand | Child (x,z) | Before mean / structure / colours / near | After mean / structure / colours / near | Before draws / prims | After draws / prims |
|---|---|---|---|---|---|
| arrival | 15.0, -4.667 | 0.470 / 0.079 / 101 / 0.249 | 0.471 / 0.081 / 109 / 0.249 | 911 / 1,116,162 | 913 / 1,118,774 |
| gate | 7.55, 2.35 | 0.431 / 0.107 / 129 / 0.333 | 0.443 / 0.113 / 138 / 0.338 | 645 / 921,410 | 647 / 923,986 |
| mid | 9.05, 6.6 | 0.397 / 0.095 / 126 / 0.256 | 0.396 / 0.100 / 132 / 0.261 | 462 / 714,900 | 464 / 717,488 |
| east | 13.0, 4.2 | 0.464 / 0.106 / 116 / 0.312 | 0.462 / 0.113 / 126 / 0.316 | 754 / 1,067,382 | 756 / 1,069,970 |
| west | 2.9, 8.8 | 0.473 / 0.104 / 112 / 0.363 | 0.473 / 0.105 / 120 / 0.363 | 311 / 654,862 | 313 / 657,450 |
| hub | 1.1, 10.5 | 0.447 / 0.110 / 114 / 0.373 | 0.446 / 0.111 / 116 / 0.373 | 358 / 780,117 | 360 / 782,705 |

Every stand gains +2 draws (spire + jar MultiMesh). In these logged runs
prims rise by **+2,576..+2,612** (gate 921,410→923,986 = +2,576; arrival
+2,612; the other four +2,588); audit 373's repeat read +2,588 at all six.
Structure rises at arrival (+0.002), gate (+0.006), mid (+0.005), east
(+0.007), west (+0.001) and is flat at hub (-0.001); colours rise at all six
(+8/+9/+6/+10/+8/+2); mean and near stay within ±0.012. Audit 373's repeat
held the same direction (structure +0.002/+0.007/+0.005/+0.007/+0.001/+0.001,
colours +6/+7/+6/+9/+7/+3, mean within ±0.002, near within ±0.005); exact
deltas are session-specific.

### What reads from each stand (opened stills)

- **arrival** — the full spire reads clearly right of the market: pale shaft,
  teal lantern house, warm gold lantern, teal/cream/teal roof, gold star
  medallion against the sky, with the market stalls, blue pavilion, Sun Gate
  and Star Tree to its left. Small teal/cream jars sit in the grass on both
  sides of the approach. Before: the market read as stalls and bunting with no
  vertical landmark.
- **gate** (on the lane at `(7.55, 2.35)`) — the lane, bunting, stalls and
  blue pavilion read ahead; the spire is at the right edge and mostly out of
  frame (only a sliver of base/shaft shows). The jars are small accents left
  and right. This stand does **not** show the landmark as a whole.
- **mid** (inside the market at `(9.05, 6.6)` looking back) — the blue
  pavilion and stalls fill the foreground; the spire's lantern and star top
  read above/behind the stalls at upper centre-right, partly hidden by the
  canopy and Star Tree. Jars are small accents at the right edge.
- **east** (at `(13.0, 4.2)`) — stalls and the blue pavilion read left; the
  spire's gold lantern, teal roof and star read above the stalls at centre
  background. Jars are scattered small accents across the grass. This is the
  clearest side view of the landmark.
- **west** (at `(2.9, 8.8)`) — the Star Tree fills the left, stalls and red
  roof fill the centre/right. The spire's upper part is visible above the
  stall roofs at upper centre-left: pale shaft with teal/gold diamond
  medallions, four teal banners with gold hems and cream dots, and the teal
  roof underside at the top edge (the lantern house and star are cropped off
  the frame top). Jars are visible beside the stalls on both sides. (The
  earlier claim that the spire and jars were not visible here was wrong; the
  logged still shows both.)
- **hub** (at `(1.1, 10.5)`) — the Star Tree fills the left and the market
  stalls fill the right. The spire's pale shaft, diamond medallions, teal
  banners and teal roof underside are visible at the top edge/upper left,
  clipped by the frame top. Jars are visible beside the stalls. (The earlier
  claim that the spire and jars were not visible here was wrong.)

## Dump — `qa_372_dump.gd` (windowed, clean `70496a9` vs new)

Logs: `godot/build/qa/372-dump-old/qa_372_dump.log`,
`godot/build/qa/372-dump-new/qa_372_dump.log`. The probe freezes the four
shared sway MultiMeshes at their deterministic t=0 pose (swing 0, pennant
phase `i*0.55`) before dumping, so old and new compare without editing them.

- World children: **490 → 492**; the only two added lines are
  `MarketLanternSpire|Node3D|1` and `MarketSpiceJars|MultiMeshInstance3D|0`.
  All 490 existing children are identical.
- MultiMeshes: **11 → 12**; the only added line is `MarketSpiceJars`
  (`inst=16`, origin hash `9a736a579ffe8a53`, full hash `2142e64a2917abf3`).
  All 11 existing MultiMeshes — including `MarketHangingLanterns`,
  `MarketHangingFruit`, `MarketHangingStrips` and `MarketPennants` — have
  identical full-transform hashes old vs new.
- Colliders: 231 both; 230 of 231 lines identical. The one differing line is
  a pickup box at `xz=(-1.455,25.626)` vs `(-1.457,25.626)` (0.002 m idle
  bob), not a collider change. Areas: 0 both, identical hash.
- Pickups (40), portals (6), named finds (4), story hash, hub nodes
  (`star_tree_alpha8`, `MeadowWelcomeArch`, `MarketBell`, `MarketRead346`,
  `MarketFocal334`, `MeadowFoundStone`, `MarketFoundDrop`, `MeadowSunGate`,
  `MeadowSunDaisies`, the four sway MultiMeshes, `ReturnLantern`,
  `ZoneLantern`) are identical.
- All 6 other zones (`cove`, `falls`, `grove`, `hollow`, `peaks`, `words`)
  have identical child counts, RNG states, child hashes, layer hashes and
  pickup hashes.

## Performance — paired 6 old vs 6 new

### Host state and protocol

- `qa_361_vsync_diag.gd` run windowed 1920×1080, 180 frames per state, at
  03:52 UTC (3 checks, 0 failures, 69 s; log
  `godot/build/qa/372-vsync/qa_361_vsync_diag.log`): default vsync-on
  **75.26 fps** (13.288 ms), then vsync-off windowed 1920×1080 **60.39 fps**
  (16.558 ms), reassert **60.47 fps** (16.538 ms), fullscreen borderless
  **60.48 fps**, exclusive **60.47 fps**, 1280×720 **60.54 fps**, vsync-on
  **60.48 fps**, off again **60.47 fps**; refresh 120, focus true, host CPU
  29–52%. The diagnostic was in the **60.5 Hz cap** state (as in 371's Cove
  diagnostic). The paired hub runs below started at 03:54 UTC and were
  **uncapped**: all 12 runs / 24 stand samples valid, `capped=false`,
  `vsync=0`, `max_fps=0`, focused true, refresh 120, **0 retries**, fps
  48.5–69.2 (the same escape from the cap that 371 saw in its 03:04 hub
  runs).
- Paired 6 old (clean extract of `70496a9` at `/tmp/372/old/godot`) vs 6 new,
  interleaved old-1, new-1, ..., old-6, new-6; one fresh process per run;
  Low preset, 1920×1080 window, warm cache, 150 frames per sample, one
  discarded warm-up sample per stand, host CPU load logged before and after
  every sample (5–39% across all 24 readings). Logs:
  `godot/build/qa/372-cycle-old/run1..6.log`,
  `godot/build/qa/372-cycle-new/run1..6.log`; analysis
  `godot/build/qa/372-cycle-analysis.txt` from
  `godot/tools/qa/372/analyze_pairs.cjs`.
- Cache counts (`AUD372_CYCLE_CACHE cold=false`): old
  `imported_files=2146`, new `imported_files=17932`; `user_shader_cache_files=279`
  on both trees.

### Results (ms per frame, 150 frames; lower is faster)

| Stand | Tree | n | fps mean (range) | ms mean (range) | p95 range | max max | draws | prims |
|---|---|---|---|---|---|---|---|---|
| arrival | old | 6 | 60.80 (53.2–69.2) | 16.560 (14.45–18.81) | 17.43–22.08 | 24.55 | 911 | 1,121,722 |
| arrival | new | 6 | 61.23 (59.1–62.4) | 16.332 (16.01–16.93) | 17.83–20.69 | 23.92 | 913 | 1,124,310 |
| mid | old | 6 | 52.02 (48.5–56.8) | 19.273 (17.60–20.63) | 19.73–24.24 | 29.11 | 462 | 717,564 (one 717,580) |
| mid | new | 6 | 52.60 (51.4–53.6) | 19.008 (18.65–19.44) | 21.13–23.04 | 29.57 | 464 | 720,152 |

- **arrival paired:** new − old = **-0.228 ms**, SD 1.482, 95% CI
  [-1.783, +1.326], 80% floor 2.111, new slower in 2/6 pairs. Blocks:
  +1.910, -0.240, +0.410, -0.020, -2.590, -0.840 ms.
- **mid paired:** new − old = **-0.265 ms**, SD 1.129, 95% CI
  [-1.450, +0.920], 80% floor 1.609, new slower in 3/6 pairs. Blocks:
  +1.440, +0.070, -1.730, -0.880, -0.890, +0.400 ms.
- **45 fps floor:** held in every run. Lowest sample: old mid 48.5 fps
  (20.63 ms), new mid 51.4 fps (19.44 ms), old arrival 53.2 fps, new arrival
  59.1 fps. 0 of 24 samples under 45 fps.
- **75 fps aim:** **0/6** old and **0/6** new on both stands (best sample
  69.2 fps old arrival). The aim is not met on this host in either tree.
- **Draws/prims:** +2 draws at both stands (spire mesh + jar MultiMesh);
  +2,588 prims at both stands (2,068 spire triangles + one 520-triangle jar
  LOD visible in these views). Authored totals: +10,388 triangles, +2 draws.
- Both paired means are slightly negative (new faster) and both 95% CIs
  include zero; the spread is larger than the mean difference. The cost
  verdict is: no measurable slowdown shown at this sample size; the +2
  draws / +10,388 authored triangles are real.

## Suite

Full suite run through `godot/tools/qa/windows/qa.ps1 -Out build/qa/372-suite-clean`
on the committed clean tree `5e7adf993e25add1ae68854d6106ab1ba6459a34` at
04:48 UTC (log `godot/build/qa/372-suite-clean/suite-summary.txt`):

```
suite run 2026-12-17 04:48:03 UTC
commit=5e7adf993e25add1ae68854d6106ab1ba6459a34
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The earlier suite run at 04:26 UTC also passed (76 entries, 3,461 PASS, 0 FAIL,
exit 0) but recorded `tree=dirty` because `MISSION_STATE.md` was being edited
while it ran. That draft was reverted, and the clean re-run above is the
recorded suite. The suite run does not include the new 372 probes (they are
not in `run_suite.sh`); the 372 check, views, dump and cycle probes were run
separately as recorded above. `art_style_smoke.gd` and `run_suite.sh` were not
edited.

## Honest limits

- The spire rebuild is **not** byte-identical between two consecutive runs on
  this host (index order differs); the jar rebuild is byte-identical. No
  cross-host byte-identity is claimed.
- The arrival/gate/mid/east/west/hub stills are 1152×648 windowed captures on
  this host; no child or human read test was done. The west and hub stands do
  not show the spire; the gate stand shows only its edge.
- The real-input walk is steered along the clear side of the existing lane
  bed; the worst 0.633 m offset at `(8.45, 6.73)` comes from the steering
  waypoints (the waypoint there is 0.70 m off the lane) chosen to pass the
  blocked lane centre, not from a collider contact or from the spire. Existing
  props and pavilion colliders block the lane centre at 32 of 111 sampled lane
  points; the child capsule never overlaps a collider. The spire itself adds
  no collider.
- No version bump, export, seal, other zone, pickup, find, story, save, input,
  movement or perf bar was changed. `art_style_smoke.gd` and `run_suite.sh`
  were not edited. The new probes call `_complete()` and are not in
  `run_suite.sh`.
- The full suite was run on the committed clean tree; see the suite section
  and `MISSION_STATE.md`.

## 373 audit

Independent audit in `docs/qa/373-audit.md`. It reproduces the asset hashes,
mesh counts, bounds, node placement, ground gap, all clearances, the seed
test, arrival framing/occlusion, the six-stand stills, the dump and the
audited perf table. Own clean-temp rebuilds repeated: jar byte-identical both
times, spire `73881231…` (index order only) and shipped `947afdde…`.
Corrections made to this record: the pickup and find
clearance labels (the 7.661 m point is base + 0.45 m; 13.993 m is
all-vertex horizontal), the views prim range (+2,576..+2,612 in these logs,
not +2,588..+2,612), the west and hub prose (the spire shaft/banners and jars
are visible there; the logged stills show them), and the walk note (lane
centre blocked at 32/111 sampled points; no capsule contact; the 0.633 m
worst offset is the steering line at a 0.70 m waypoint; 9 of 30 frames over
0.35 m have a free lane centre). Verdicts and every measured number are in
`docs/qa/373-audit.md`.
