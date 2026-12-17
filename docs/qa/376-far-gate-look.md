# 376 — Far gate look pass

Date: 17 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `5d567b2` (clean), version `godot-alpha.11.67`.  
Earlier records: `docs/qa/374-pond-look.md`, `docs/qa/375-audit.md`,
`docs/qa/372-market-look.md`, `docs/qa/373-audit.md`, `docs/qa/370-meadow-look.md`.
No version bump, export, seal, art-style ceiling, fog, exposure or pin moved.
No pickup, find, story, save, input, movement, portal, collider, path or existing
Far gate node was moved or changed. `godot/tests/art_style_smoke.gd` and
`godot/world/render_style.gd` were not touched. `run_suite.sh` was not changed;
no suite entry was added.

## Verdicts

| Item | Result |
| --- | --- |
| New landmark | **Not added.** After inspecting the Far gate in game and runtime, the existing gate already reads strongly as a storybook gateway: two pale stone posts at 2.45 m either side with warm orb heads, a 4.25 m stone beam, a 4.40 × 1.15 m ochre banner with cream band, a crest mast with amber/red flags and streamers, a crest orb with halo and finial, a hanging warm lantern, `BridgeArchLight` and a warm ground pool, plus the `BRIDGE_LAMP` beacon and the five pale far-bank slabs. Adding a second gateway would compete with it. |
| One Far-gate-only family | **In.** `FarGateWaystars`: 10 small storybook star-topped way-marker posts on the shoulders of the far-bank path beyond the gate, one MultiMesh from its own RNG seed `0x3761` (yaw first, then Y scale 0.94–1.06), one single-surface vertex-colour model built by `tools/blender/build_far_gate_waystar.py`: one draw. Fixed spots (x, z, scale): `(-18.45, -1.96)` 1.00, `(-21.83, 0.45)` 0.96, `(-19.11, -2.97)` 1.04, `(-22.59, -0.48)` 1.00, `(-19.85, -3.92)` 1.00, `(-23.35, -1.42)` 1.03, `(-20.59, -4.86)` 1.05, `(-24.00, -2.42)` 0.97, `(-21.28, -5.84)` 0.95, `(-24.66, -3.43)` 0.98. Origin y = `height_at(x, z) - 0.015`. Mesh 520 triangles, 1,020 exported vertices, 1 surface, 1 colour layer, local bounds x -0.270..0.270, y -0.060..1.647, z -0.270..0.270, foot radius 0.270 m, 1.647 m tall (1.707 m full extent). No collider, Area3D, light, script, shadow or ZapTarget. |
| Shared dress / duplicated signature | **Left alone.** No shared Meadow or Pond dress was removed or edited; all existing MultiMeshes keep identical full transform hashes (windowed dump). No shared signature was proven duplicated for the Far gate. |
| Look measure before/after | Seven fixed stands, 32×18 metric; before = clean extract of `5d567b2` under `/tmp/376/old`, after = this tree. Mean within ±0.013 there (+0.013 far, +0.008 through, +0.004 side-far; near-bank within ±0.002), structure +0.002 far, +0.014 through, +0.006 side-far (+0.001 at arrival/approach, -0.001 mid, 0 side-pond), colours +17 at `far` (86→103), +15 at `through` (61→76), +7 at `side-far` (87→94), +1 at approach/mid, 0 at arrival/side-pond (near-bank colour counts drift ±1 run to run; the 377 audit run read far 85→101, through 61→76, side-far 88→94, arrival 105→106, approach 121→121, mid 114→114, side-pond 152→151). Stills opened: all 7 after PNGs at full 1152×648 and all 7 before PNGs (1152×648 on disk; viewed downscaled 960 wide, before `far` also full size). `far` shows both rows of five waystars framing the path back to the gate; `through` shows all 10 framing the onward path to the ZoneLantern/portal stones; `side-far` shows the left-hand row of five plus **four** right-row waystars (two just behind-left of the child, one just right of the child, one at the right edge partly behind foliage; only the middle right-row waystar is hidden behind the child) plus the ZoneLantern/portal (corrected by the 377 audit; the earlier text said one right-shoulder waystar). From arrival, approach, mid and side-pond I could not distinguish the waystars in the stills; the existing gate reads as before at every near-bank stand and the waystars block 0 of 16 gate target points at both arrival and approach. |
| Clearances | Real `MeadowWorld.PATHS`: all 10,200 waystar vertices ≥ **1.494 m** (nearest on `line3[4]` at i1 vertex (-21.60, -1.51, 0.33)), 0 under 1.25 m; 0–3 m walking band: 9,960 vertices ≥ **1.508 m**, 0 under. Gateway corridor (2.15 m wide, half-width 1.075 m; along-axis range −8.0..+2.6 m from the far gate arch point, i.e. 8 m beyond the gate line to 2.6 m on the bridge side, just short of the deck far end): nearest across **1.403 m** over 8,385 vertices in range, 0 inside. Gate post foot centres: nearest 2D **3.116 m** (post base radius 0.40 m). Existing colliders: 230 scanned (231 total incl terrain; 26 of the 230 are layer-0 hidden hub shapes), **0 vertices inside**, nearest **1.081 m** from the `FunPickup35` box (i2; the pickup box bobs in y, so the nearest distance follows its phase — 1.081–1.101 m over three 377 audit runs, 0 inside every run). Ground contact: bottom vertex gap **-0.0894..-0.0619 m** (sunk, no float), origin height error 0.00000 m. |
| Cost before/after | Paired 6 old + 6 new warm Low 1080p runs (150 frames/sample, interleaved, one discarded warm-up per tree): new minus old **+0.953 ms** approach, CI95 **[-0.603, +2.510]**, 80% floor 2.114, 4/6 slower; **-0.010 ms** through, CI95 **[-1.046, +1.026]**, floor 1.407, 4/6 slower. 12/12 valid, 0 retries, uncapped. 45 fps floor held on all 24 stand means (12 runs × 2 stands; lowest 45.1 fps, new approach pair 2); 75 fps aim 0/6 approach both trees, 2/6 through both trees. Authored net **+5,200 triangles**, **+1 draw** (10 × 520; the MultiMesh adds 1 draw / 520 renderer primitives in the baseline frame, with background-object variance of +144 old / +544 new prims in some samples). |
| Clean-tree suite | See end of this file. |
| Other zones / pins / ceilings / version | Untouched: the only runtime change is `_build_far_read_376()` in `godot/world/meadow_world.gd`, called at the end of `MeadowWorld._ready()` after `_build_pond_read_374()`. Version remains `godot-alpha.11.67`. |

## 1. What changed

- `tools/blender/build_far_gate_waystar.py` (new, Blender 4.5.3, primitives plus
  one extruded star prism, 9,548 bytes, SHA-256
  `2ee2ce4a1d20a21027753071ae9bfbe821ecd64d41cc57f52931a07b092c99f1`)
  builds `godot/assets/models/far-gate-waystar.glb`:
  - 520 triangles, 1,020 exported vertices, 1 surface, 1 colour layer, 45,268
    bytes, SHA-256
    `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`.
    Measured bounds x -0.270..0.270, y -0.060..1.647, z -0.270..0.270. An
    octagonal pale stone foot (base radius 0.27 m, bottom 0.06 m below origin)
    with slate band and upper pale step; slim pale tapered shaft with teal band
    and gold collar; slate neck; gold eight-point star head (outer radius
    0.25 m, inner 0.13 m, 0.075 m thick) with cream disc, teal boss, warm
    centre bead and four small point beads; two short ribbon tails on the
    front (teal and ochre, matching the gate banner) with gold tips; gold orb
    finial. No light, lantern, collider or arch is built.
  - Rebuild proof: two clean rebuilds of the committed builder on this host
    (Blender 4.5.3, 17 Dec 2026) produced byte-identical GLBs (same SHA-256
    `65102875...3f`, 45,268 bytes, 520 triangles; `cmp` clean). No cross-host
    byte-identity is claimed.
- Runtime in `godot/world/meadow_world.gd`: `_build_far_read_376()` holds the
  fixed 10-spot list above, one shared vertex-colour material (`roughness
  0.88`, `metallic_specular 0.10`, rim 0.10, rim_tint 0.40), `cast_shadow`
  off, seed `0x3761`, draw order **yaw first (`randf() * TAU`), then Y scale
  (`randf_range(0.94, 1.06)`)**, origin `height_at(x, z) - 0.015`. Prints
  `FAR_READ_376 waystars=10 seed=0x3761`. No collider, Area3D, light, script,
  shadow or ZapTarget is created.
- Builder docstring, `godot/ASSET_CREDITS.md` and `docs/licence-audit.md` carry
  the new rows (source, author, licence, link, edits, size, tris, sha256,
  builder sha256).
- Probes (all new, all call `_complete()`, none added to `run_suite.sh`):
  `godot/tools/qa/qa_376_far_check.gd`, `qa_376_far_views.gd`,
  `qa_376_far_cycle.gd`, `qa_376_dump.gd`, analyzer
  `godot/tools/qa/376/analyze_pairs.cjs`.

### Placement changes made before the final measurements (not hidden)

The first design pass used 14 spots (seven pairs). The first check measured a
waystar vertex **0.963 m** across the gate axis inside the 2.15 m gateway
corridor (half-width 1.075 m), on the first right-shoulder post. The family was
reduced from 14 to 10 (five pairs, more airy and less filler-like) and the
right-shoulder posts were set further outboard; the final 10-spot list above was
then fixed and every number in this record was measured on it. No landmark
placement or scale exists to move; no waystar spot was moved after the final
measurements.

## 2. Checks (`qa_376_far_check.gd`, windowed 1280×720, 44 checks / 0 errors)

Log: `godot/build/qa/376-far-check/qa_376_far_check.log`.

- **Nodes/material**: `FarGateWaystars` = 1 MultiMeshInstance3D, 10 instances,
  1 surface, vertex colours (1,020 entries), shared StandardMaterial3D
  vertex-colour material (albedo white, roughness 0.88, specular 0.10, rim
  0.10/0.40), shadow off, 0 child nodes, 0 colliders, 0 Area3D, 0 ZapTarget,
  0 lights, 0 script.
- **Mesh**: 1,020 exported vertices, 520 triangles, local bounds
  (-0.2700, -0.0600, -0.2700)..(0.2700, 1.6470, 0.2700), foot radius 0.2700,
  bottom -0.0600, top 1.6470.
- **Seed reproduction**: seed `0x3761`, order yaw then Y scale = **10/10**
  transforms reproduced, worst basis/origin error **0.000000**; reverse order
  (Y scale then yaw) = **0/10**, closest error **0.7212**; wrong seed `0x3762`
  with correct order = **0/10**, closest error **0.2013**. 10/10 fixed spots
  and scales matched; closest instance centres **1.193 m** (i5–i7).
- **Ground**: bottom vertex world y minus `height_at` = **-0.0894..-0.0619 m**
  across all 10 feet (no float, sunk into the sloping bank); origin error vs
  `height_at - 0.015` max **0.00000 m**.
- **Real PATHS / walking band**: against the 8 real `MeadowWorld.PATHS`
  polylines, all 10,200 vertices: nearest **1.4940 m**, on `line3[4]` at i1
  vertex (-21.60, -1.51, 0.33), **0 under 1.25 m**; band vertices (0–3 m above
  origin): 9,960 vertices, nearest **1.5080 m**, 0 under 1.25 m.
- **Gateway corridor**: 8,385 vertices in the range (along-axis coordinate
  relative to the far gate arch point −8.0 m to +2.6 m: 8 m beyond the gate
  line to 2.6 m on the bridge side, just short of the deck far end; all 10,200
  waystar vertices lie 3.037–8.564 m beyond the gate line), nearest across
  **1.403 m** (margin 0.328 m outside the 1.075 m half-width), **0 inside**;
  gate post foot centres nearest 2D **3.116 m** (post base radius 0.40 m).
- **Colliders**: 230 non-terrain collider shapes scanned (231 total incl
  terrain; 26 of the 230 are layer-0 hidden hub shapes); exact
  OBB/cylinder/sphere/capsule test, **0 vertices inside**, nearest **1.081 m**
  from the `FunPickup35` box (i2). The pickup box idles in y, so the nearest
  distance follows its phase: the 377 audit measured 1.081, 1.084 and 1.101 m
  in three runs, 0 inside every run.
- **Named pieces**: 40 pickups, 3 pads, 3 pots, 2 puffs, 2 finds, 6 portals,
  4 stalls, 2 path lanterns. Clearances: pad bed **18.722 m** (i8); pickup 2D
  horizontal footprint edge **1.316 m** to `FunPickup35` base (y -0.32), 3D
  nearest vertex **1.789 m** to pickup35; finds **34.511 m** (`MarketFoundDrop`);
  portals **13.132 m**; `ZoneLantern` box **2.390 m**; `BridgeLantern` box
  **4.378 m**; `SqueakPuff0` box **1.489 m**; bridge lamp **4.565 m** (2D to
  point minus footprint); PathLantern5/6 **4.221 m** (2D, minus 0.12 post
  radius); nearest hub piece **1.930 m** (puff).
- **Existing gate unchanged**: present `BridgeCrestOrb`, `BridgeGateBeam`,
  `BridgeArchLantern`, `BridgeArchLight`, `BridgeThreshold347`, `BridgeLantern`,
  `ZoneLantern`; bridge threshold group 22 pieces, bridge arch group 44 pieces;
  crest orb at (-17.4375, 5.567325, 1.9549) and beam at (-17.4375, 2.617325,
  1.9549) unchanged; deck collider 8.2 × 0.18 × 3.36 at the bridge centre
  unchanged.
- **Framing / gate read**: real chase camera at arrival (child (-5.5, 16.872),
  cam (-2.329, 2.293, 19.474)) and approach (child (-7.625, 14.217), cam
  (-4.438, 2.023, 16.839)), 1280×720. Both: all 10,200/10,200 waystar vertices
  and 10/10 instances are inside the frustum, with the waystar screen rect at
  arrival [612.5..700.3] × [161.8..202.6] px and at approach [602.9..702.0] ×
  [167.9..214.0] px; **16/16 gate targets in frame** (left/right post heads and
  bases, beam centre/ends, banner centre/ends, crest orb, crest flags left/right,
  arch lantern, threshold left/right) and **0/16 blocked** by waystar
  triangles at each stand.
- **Scope counts**: world children **494** (374 tree 493 + `FarGateWaystars`),
  MultiMeshes **14** (13 + 1), colliders **231** (unchanged), pickups 40,
  pads 3, pots 3, puffs 2, finds 2, portals 6, stalls 4.

## 3. Look measure (32×18 structure / colour metric)

Seven fixed stands in `qa_376_far_views.gd`, 1152×648, HUD hidden. Before =
clean extract of `5d567b2` at `/tmp/376/old` (own `--headless --import`), after
= this tree. Logs `godot/build/qa/376-views-before/qa_376_far_views.log` and
`godot/build/qa/376-views/qa_376_far_views.log`; 7 stills written in each.
`bridge_arch=44`, `threshold=22` on both trees; old log prints
`FarGateWaystars missing=true`, after `instances=10`.

| Stand (child / eye) | Tree | mean | structure | colours | near | draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival (-5.5, 16.87) | old | 0.536 | 0.136 | 105 | 0.393 | 352 / 759,827 |
| arrival | new | 0.536 | 0.137 | 105 | 0.392 | 353 / 760,347 |
| approach (-7.63, 14.22) | old | 0.529 | 0.118 | 121 | 0.689 | 310 / 751,181 |
| approach | new | 0.529 | 0.119 | 122 | 0.689 | 311 / 751,701 |
| mid (deck crown) | old | 0.546 | 0.118 | 116 | 0.651 | 157 / 604,065 |
| mid | new | 0.546 | 0.117 | 117 | 0.651 | 158 / 604,585 |
| far (6.5 m beyond gate, look back) | old | 0.508 | 0.081 | 86 | 0.268 | 957 / 1,222,917 |
| far | new | 0.521 | 0.083 | 103 | 0.268 | 958 / 1,223,437 |
| through (4.2 m beyond gate, path 3) | old | 0.425 | 0.082 | 61 | 0.340 | 94 / 580,724 |
| through | new | 0.433 | 0.096 | 76 | 0.340 | 95 / 581,244 |
| side-pond (eye -20.8, 1.48, 10.6) | old | 0.508 | 0.125 | 152 | 0.339 | 747 / 1,005,901 |
| side-pond | new | 0.508 | 0.125 | 152 | 0.339 | 748 / 1,006,421 |
| side-far (eye -21.5, 2.29, 5.5) | old | 0.513 | 0.092 | 87 | 0.467 | 200 / 613,927 |
| side-far | new | 0.517 | 0.098 | 94 | 0.467 | 203 / 614,991 |

In this logged run every stand read the one waystar MultiMesh draw (+1 draw / +520 prims) except
side-far, which read +3 draws / +1,064 prims; the extra +2 draws / +544 prims match a
background object entering the frustum (the same kind of still-to-still
variance recorded for the 374 mid stand), not the waystar mesh, which is one
draw / 520 primitives. **377 audit note:** the frame counter is not stable
run to run at these stands — the audit's own old/new stills read +1 draw /
+520 prims at arrival, approach, mid, far and side-pond, but `through` read
+0 draws / +376 prims and `side-far` +0 draws / +376 prims (the old tree
carried a background draw in that run); the authored +1 draw / 520 prims is
unchanged.

### Stills opened

I opened all seven **after** PNGs at full 1152×648 and all seven **before**
stills (downscaled to 960 wide; before `far` also at full size). What reads:

- **arrival** — before and after: on path 4 by the pond, the bridge crosses
  ahead with threshold posts/flags and railings; the far gate's banner, beam,
  crest flags/orb and amber lantern column read above the bridge; pond lilies
  are left; a large orange star prop and a pale teal/gold-trimmed pillar sit
  in the right foreground (existing hub work, identical in both stills). I
  could not distinguish any waystar from this stand; they fall in a small
  screen rect behind the bridge/gate line and the metric is essentially
  unchanged (mean 0.536 both, structure +0.001, colours 105 both). The gate
  is not hidden: all 16 gate targets stay in frame and 0 rays are blocked.
- **approach** — before and after: at the threshold mouth, the gate reads
  clearly: two pale posts with warm orb heads, beam, ochre banner with cream
  band, crest mast with amber/red flags and streamers, orb with halo, hanging
  warm lantern under the beam; pond lilies left; the path and threshold posts
  frame the way. Waystars are not distinguishable in the still (colours +1,
  structure +0.001, mean same; 16/16 gate targets in frame, 0 blocked).
- **mid** — before and after: from the deck crown the gate fills the centre:
  banner, beam, pale posts and lamp orbs, warm lantern, crest flags and
  streamers at the top; pond with golden lilies left, far-bank foliage right.
  Waystars are not distinguishable here (structure -0.001, colours +1, mean
  same).
- **far** (6.5 m beyond the gate, looking back at the crest) — before: the gate
  posts with lamp orbs, beam, ochre banner with cream band, hanging lantern,
  crest orb with halo and finial, red/amber flags and streamers, Star Tree
  behind left, pond and lilies right, pavilion left; the path foreground is
  empty. After: **both rows of five** star-topped waystars line the shoulders
  of the path in the fore- and mid-ground, their pale shafts, slate/teal/gold
  bands, gold eight-point stars and teal/ochre ribbon tails clearly reading;
  the gate stays fully readable in the centre (all posts, banner, lantern,
  crest orb/halo/flags visible) with the waystar rows flanking rather than
  covering it.
- **through** (4.2 m beyond the gate on path 3, looking down the path) —
  before: the child walks the plain brown path between grass and flowers toward
  the existing lantern post, grey portal standing stones and orange
  `ZoneLantern` tower; no path-side markers. After: **all 10 waystars** read,
  five on each side of the path, in two lines leading the eye past the child
  to the portal stones and zone lantern; their stars catch the light and the
  ochre ribbons pick up the gate banner's amber. The child's walking band is
  clear between them.
- **side-pond** (free camera over the pond, looking at the bridge) — before and
  after: green rocks foreground, teal pond with many golden moon-lilies, the
  bridge with red chevrons, Star Tree behind, Sun Gate and market spire trim
  right; no change I can distinguish from this stand (mean 0.508, structure
  0.125, colours 152, near 0.339 both; +1 draw / +520 prims).
- **side-far** (free camera on the far-bank side, looking along the path) —
  before: child on the path between grass, grey portal stones and orange
  `ZoneLantern` tower left, pine trees, the Star Tree spires right; no
  path-side markers. After: five star-topped waystars recede along the left
  edge of the path, and **four** right-row waystars are visible too — two just
  behind-left of the child, one just right of the child, and one at the right
  edge partly behind foreground foliage (only the middle right-row waystar is
  hidden behind the child; 9 of the 10 are visible); the nearby pale gate post
  and its lamp halo fill the right foreground and cut most of the gate out of
  this frame; the portal stones, zone lantern and path remain clear.
  (Metrics: mean 0.513→0.517, structure 0.092→0.098, colours 87→94; 377
  audit run: 0.513→0.516, 0.092→0.098, 88→94.) **Corrected by the 377
  audit:** the earlier text claimed only one right-shoulder waystar here.

The waystar rows read as a deliberate storybook avenue on the far bank, in the
same pale stone/slate/teal/gold family with the gate's ochre accent, without
becoming a second gate or crowding the walkway.

## 4. State dump (`qa_376_dump.gd`, windowed, old vs new)

Old = clean extract of `5d567b2` at `/tmp/376/old` with own `--headless
--import`; new = this tree. Logs:

- old: `/tmp/376/old/godot/build/qa/376-dump-old/qa_376_dump.log`, copy at
  `godot/build/qa/376-dump-old/qa_376_dump.log`
- new: `godot/build/qa/376-dump-new/qa_376_dump.log`

Diff of the `AUD376` lines: **26 lines total**, of which one addition is the
`FarGateWaystars` child line and one is its MultiMesh line.

- Meadow world children **493 → 494**, hash `94a40da0827be353` →
  `e107148efeb7f399`; the only child line added is
  `FarGateWaystars|MultiMeshInstance3D|0`.
- MultiMeshes **13 → 14**, hash `8514506c57426cdd` → `c5729e59ac100f3d`; the
  only new MultiMesh is `FarGateWaystars` (`inst=10`,
  origins hash `c483aba6bb3da0ba`, full transform hash `ef48bfd9b80f6efa`).
  All 13 existing MultiMeshes keep identical full transform hashes, including
  the four swaying market hang families (frozen at t=0).
- Colliders **231 both**, shapes/parents/owners unchanged except one idle-bob
  box line at (-1.456, 25.626) vs (-1.455, 25.626) (1 mm in X; hash
  `668d530b0700f437` → `ab34a60a0700f437`); Areas 0 both.
- Pickups hash `fa5dd4af3021c94e` (40) identical; portals
  `b3d19569a213654c` (6) identical; named finds `94184cbe9ffe8a53` (4)
  identical; story hash `bfbc5745f1bbcd88` and `landmark=<null>` identical.
- Every other zone identical old vs new: cove 41 children
  `b7e2be46cafb197d` / layers `12772d84a61f48a9`; falls 53
  `6e11ec775eca4c51` / `290489bcbb1fce25`; grove 39 `9e45fe60f47e625c` /
  `3b9e1e607eb0dac3` / pickups `40:05351789103b3adc`; hollow 26
  `869c4c1955c92692` / `d815ec1c49c9c6d5`; peaks 33 `f0d11de71e01ab3b` /
  `0b8249f4d02053a1`; words 39 `3f77aaefc653a172` / `7038b2ec0274ca7d` /
  pickups `40:d98910d543d90041`.

## 5. Cost: Far gate frame time before/after (paired probe)

Probe `qa_376_far_cycle.gd` (same file in both trees; not a suite entry; calls
`_complete()`). Analyzer `godot/tools/qa/376/analyze_pairs.cjs`; full analysis
copy `godot/build/qa/376-far/analysis.txt`. Logs
`godot/build/qa/376-cycle/old-1..6.log`, `new-1..6.log`.

Protocol: old = clean extract of `5d567b2` under `/tmp/376/old`; new = this
tree. One fresh windowed process per run, Meadow hub (boot zone), Low preset,
1920×1080, HUD hidden, third-person chase camera at two stands: **approach**
(on path 4, 8.6 m before the bridge centre, aiming at the far gate) and
**through** (on the far-bank path 4.2 m beyond the gate, aiming 8 m down path
3 where the waystars stand). 150 frames per sample after one discarded warm-up
sample per stand, `Engine.max_fps = 0`, vsync disabled, re-asserted before each
sample. Order interleaved with one discarded warm-up run per tree: old-1, new-1,
new-2, old-2, old-3, new-3, new-4, old-4, old-5, new-5, new-6, old-6 (run
windowed directly with the same arguments as `qa.ps1`: `--path`, `--audio-driver
Dummy`, `--resolution 1280x720`, `--qa-no-focus-pause`, `--script`, `-- out`).
**12/12 valid, 0 retries, focused true, refresh 120, vsync 0, max_fps 0,
capped false.**

Host state: `qa_361_vsync_diag.gd` ran first at 07:57:54–07:58:26 UTC, Low,
1920×1080, 180 frames/state (`godot/build/qa/376-vsync/qa_361_vsync_diag.log`,
exit 0): default **115.88 fps** (8.629 ms), off windowed 111.76 (8.948),
reassert 112.08 (8.922), borderless fullscreen 119.73 (8.352), exclusive
125.21 (7.987), 1280×720 189.09 (5.288), vsync on 116.10 (8.613), off again
117.05 (8.543); host CPU 11–31%. The host was **uncapped**, not in the 60.5 Hz
cap. Paired runs started 07:58:51 UTC and finished shortly after 08:04 UTC;
`host_load_text` across all cycle samples read **2–41%** CPU. Cache printed
once per run (`AUD376_CYCLE_CACHE cold=false`): `user_shader_cache_files=279`
both; `imported_files=2154` old extract, `18112` new workspace (accumulated).

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| approach | old | 58.22 (53.0–66.9) | 17.305 (14.95–18.86) | 17.33–22.31 | 30.42 | 309–310 / 757,171–757,179 |
| approach | new | 55.72 (45.1–66.9) | 18.258 (14.95–22.15) | 17.54–26.65 | 31.62 | 310–311 / 757,691–758,091 |
| through | old | 68.07 (58.5–79.3) | 14.858 (12.60–17.08) | 15.36–21.54 | 24.90 | 93–94 / 582,040–582,184 |
| through | new | 68.08 (58.1–78.8) | 14.848 (12.68–17.22) | 15.20–19.75 | 24.73 | 94–96 / 582,560–583,104 |

Frames over 22 ms (of 900 per sample): approach old 34 / new 153 (95 of the 153
are in new pair 2); through old 18 / new 12.

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| approach | +0.890, +3.290, +1.340, +1.480, −0.510, −0.770 | **+0.953** | 1.483 | [−0.603, +2.510] | 2.114 | 4/6 |
| through | +0.490, −1.750, +1.050, +0.550, +0.010, −0.410 | **−0.010** | 0.987 | [−1.046, +1.026] | 1.407 | 4/6 |

**What the cost is.** Authored triangle ledger: 10 waystars × 520 triangles =
**+5,200 triangles**, **+1 draw** (one MultiMesh). Renderer primitives in the
baseline frame are +520 (e.g. old through 582,040 → new 582,560; old approach
757,171 → new 757,691), with +1 draw; occasional samples carry a small
background-object variance of +144 prims/1 draw (old) or +544 prims/2 draws
(new), matching the still-to-still pattern seen in the 374 mid stand, not the
waystar mesh.

**Is the cost real?** Both paired means are below their 80% floor and both 95%
CIs include zero. Approach: 4/6 slower and positive mean +0.953 ms, driven by
new pair 2 (45.1 fps / 22.15 ms, +3.290 ms, host CPU 41% before the sample);
excluding pair 2 the other five blocks average +0.486 ms. Through: mean is
−0.010 ms; pair 2 is −1.750 ms, the other five average +0.338 ms. Read the
result as "a sub-1 ms approach cost is possible but not resolved above this
session's noise; the 80% floor is not cleared and the CIs include zero". No
stand is near the 45 fps floor in mean.

**Floors and aim.** 45 fps floor (22.22 ms): **held on all 24 stand means**
(12 runs × 2 stands), lowest mean 45.1 fps (new approach pair 2; old minimum
53.0 fps, new through minimum 58.1 fps); `over22` totals approach old 34 /
new 153 of 900, through old 18 / new 12. 75 fps aim (13.33 ms): **not met** on
approach (old 0/6, new 0/6); met on 2/6 runs on both trees at through (old
79.3 and 76.4 fps; new 76.4 and 78.8 fps). The session sat at 45.1–79.3 fps;
the 75 aim cannot be claimed overall.

## 6. Not proven / not touched

- Not proven: that the waystars read to a child or are preferred over the plain
  far-bank path (needs a human look); that the +0.953 ms approach mean is a
  real cost (CI includes zero, below 80% floor, outlier-driven); byte-identical
  rebuild on other Blender builds/hosts (proven only on this host this run);
  soft shadows are off for the new geometry like the earlier look passes.
- Not touched: other zones, pickups (all 40), finds, story, saves, input,
  movement, portals, pads, lanterns, colliders, paths, light, scripts,
  fog/exposure/art-style pins, `run_suite.sh`, version, export/seal. Shared
  hub/pond dress is untouched. `art_style_smoke.gd`, `render_style.gd`,
  `run_suite.sh` and `VERSION` show no diff against `5d567b2`.

## 7. Protected files / probes

- `git diff --name-only 5d567b2 -- godot/tests/art_style_smoke.gd
  godot/world/render_style.gd godot/tools/qa/run_suite.sh godot/VERSION` is
  empty.
- `grep -n 376 godot/tools/qa/run_suite.sh` returns no match (exit 1).
- New probes call `_complete()` on their last path:
  `qa_376_far_check.gd`, `qa_376_far_views.gd`, `qa_376_far_cycle.gd`,
  `qa_376_dump.gd`. The analyzer is read-only.
- No guard or threshold was changed in any existing suite probe; no existing
  probe was edited.

## 8. Clean-tree suite

Ran the brief's exact command on the committed clean tree, commit
`3d3a641f2660d9645c36c88f00903388f2b1e5a4`:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/376-suite-clean
```

Suite summary (`godot/build/qa/376-suite-clean/suite-summary.txt`, copy at
`godot/build/qa/376-far/suite-summary.txt`):

```
suite run 2026-12-17 08:33:57 UTC
commit=3d3a641f2660d9645c36c88f00903388f2b1e5a4
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

76 logs, **3,461 PASS lines, 0 FAIL lines, exit 0, `tree=clean`, SUITE
PASSED** recounted from the logs. No suite entry was added by this piece; the
totals stay at the 76-entry, 3,461 PASS, 0 FAIL baseline. `git status --short`
was empty before and after the run. Version remains `godot-alpha.11.67`; no
export or seal was made. A docs-only checkpoint commit records this suite
result on top of `3d3a641`.

## 377 audit

Audited by piece 377; the full independent audit is in
`docs/qa/377-audit.md`. Own probe `godot/tools/qa/qa_377_far_frame.gd` and
offline still-diff helper `godot/tools/qa/qa_377_still_diff.gd`, committed
`c115214` together with the corrections in this record; suite run clean on
`c115214`: 76 entries, 3,461 PASS, 0 FAIL, exit 0, tree=clean. Own
measurements reproduce the asset (45,268 B `65102875…`, 520 tris, 1,020 verts,
1 surface, bounds x −0.270..0.270 y −0.060..1.647 z −0.270..0.270), builder
(9,548 B `2ee2ce4a…`, docstring truthful), two own clean rebuilds
**byte-identical** to the shipped GLB (`65102875…`, `cmp` clean), runtime (one
MultiMesh child `FarGateWaystars`, 10 instances, no collider/Area/light/
script/shadow, material vcol white 0.88/0.10/0.10/0.40, seed `0x3761` yaw-first
10/10, reverse 0/10, wrong seed 0/10, spots 10/10, gap −0.0894..−0.0619),
clearances (PATHS 1.4940 m 0/10,200 under 1.25, band 9,960 min 1.5080,
corridor 8,385 verts across 1.403 0 inside, waystar la −8.564..−3.037, gate
post feet 2D 3.116, 231 colliders / 230 scanned 0 inside nearest 1.0841
`FunPickup35` phase-dependent 1.081–1.101, 26 layer-0 conservative, engine
sphere 10/10, capsule 20 hits all pre-existing and 0 near waystars, pad
18.722, pickup 2D 1.316 / 3D 1.789, find 34.511, portal 13.132, `ZoneLantern`
2D 2.390 / 3D 2.458, `BridgeLantern` 4.378/4.379, puff 2D 1.489 / 3D 1.499,
spacing 1.193, arrival/approach 10,200/10,200 and 10/10 in frustum, 16/16
targets 0 blocked), dump (children 493→494, MultiMeshes 13→14
`FarGateWaystars` `c483aba6bb3da0ba` / `ef48bfd9b80f6efa`, 13 existing
MultiMeshes identical incl. four sway, colliders 231 both — own run one
existing idle-bob box line differs 1 mm, other zones identical; filtered state
diff 14 lines), views (own 22/0 both; own table far 0.508→0.521 / 0.082→0.084
/ 85→101, through 0.425→0.433 / 0.082→0.096 / 61→76, side-far 0.513→0.516 /
0.092→0.098 / 88→94; +1 draw/+520 prims at arrival/approach/mid/far/side-pond,
+0/+376 at through and side-far), check 44/0, suite on clean `c115214`,
credits/licence rows match the mesh (no credit edit needed).

**Corrections made in this record (docs only, commit `c115214`):** side-far
shows the left row of five plus **four** right-row waystars (9 of 10 visible;
only the middle right-row waystar is hidden behind the child); structure
sentence corrected to far +0.002 / through +0.014 / side-far +0.006; corridor
wording corrected to along-axis la −8.0..+2.6 from the arch point (2.6 m on
the bridge side, just short of the deck far end); per-stand draws/prims
qualified as the logged run with the audit's through/side-far +0/+376
background-variance note; near-bank colour counts marked as ±1 drift; "45 fps
floor held on all 12 means" corrected to 24 stand means; "before previews 960
wide" corrected to before PNGs 1152×648 on disk.

**Perf note:** own vsync diag at 08:39:46–08:40:51 UTC uncapped (default 94.29
fps, CPU 10–43%); 376's logs reanalyze byte-identically to
`376-far/analysis.txt` (12/12 valid, 0 retries, attempt 1 only; approach
+0.953 ms CI [−0.603,+2.510] floor 2.114 4/6, pair 2 +3.290, other five
+0.486; through −0.010 ms CI [−1.046,+1.026] floor 1.407; 45 floor min
45.1 fps on 24 stand means; 75 aim 0/6 approach, 2/6 through both). Own
paired 6+6 on this host ran on a slower host state (approach ~31 fps, through
~44 fps on both trees; 45 floor not met in own sessions, old tree also below
45) and gave approach +0.908 ms CI [−1.012,+2.828] floor 2.607 (pair 2 +3.820;
other five +0.326), through −0.002 ms CI [−1.397,+1.393] floor 1.894; retry
session approach +0.287 ms CI [−1.831,+2.405] (pair 1 +3.770; other five
−0.410), through −0.388 ms CI [−1.461,+0.685]. Cost still **not proven real**;
authored +5,200 tris / +1 draw confirmed (approach +1 draw/+520 prims 6/6 in
both own sessions; through carries background variance). **Docs note:** this
record had no 377 audit section; this section is added by the 377 checkpoint
commit on top of `c115214`.
