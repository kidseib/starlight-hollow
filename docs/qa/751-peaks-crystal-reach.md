# 751 — Pattern Peaks crystal moved clear of the scatter pine

- Branch `godot-development`, start HEAD `ede2695f195156e6a937b06d04539cf9497a4630`
  (= origin, clean tracked tree at start; the 34 pre-existing untracked junk files
  were left alone).
- No `VERSION` bump, no export, no build, no reseal, no Desktop change, no test
  bar or tolerance changed, no other zone touched.
- One product file changed: `godot/world/adventure/island_runtime.gd`, 1 line
  changed + 3 comment lines added (lines 3381–3386).

## 1. What blocked it (measured on the start tree)

Probe `docs/qa/751/scripts/probe_751.gd` on Pattern Peaks, windowed D3D12, AMD
Radeon Graphics, capture window 1422x800 (logical 1152x648), hour golden for the
mesh counts and green-noon ("noon") for the stills. Log
`docs/qa/751/logs/probe-751-before.log` (`19 check(s), 1 failure(s)`, the one
failure is the lane reach below; exit 1).

- The Peaks star crystal nearest `(-12.6, 5.6)` is cluster index 4 of
  `PeaksStarCrystals`: **`(-12.60, -0.46, 5.60)`, scale 1.35**.
- The blocking prop is a scatter tree: **`PineTree_4` at `(-11.29, -0.42, 5.88)`**,
  instance scale **1.155**, collider body `@StaticBody3D@3334`,
  cylinder **radius 0.393 m, height 3.926 m** (from `ScatterTrees_PineTree_4`
  and the `island_solid` body under `StorybookScenery`). It stands between the
  lane (east, `+X`) and the crystal, 1.34 m from the stone.
- Lane-side reach walk from `(-4.00, 5.60)` toward the crystal: **stopped at
  `(-10.55, 5.85)`, 2.06 m from the crystal centre, 440 stall frames in 500
  frames, not collected** (it hits the pine at 0.72 m = 0.393 + capsule 0.33).
- North, west and south approaches from 6.0 m away (starts `(-12.60, -0.40)`,
  `(-18.60, 5.60)`, `(-12.60, 11.60)`): **44 frames, 0 stall, collected**, end
  distance to the crystal centre **1.17 m** each (first within 1.6 m at 1.53 m,
  frame 42; stop at 1.32 m, 8 settle frames later 1.17 m).
- Peaks solids before: **186 `StaticBody3D`, 189 `CollisionShape3D`**; crystals 8;
  crystal bodies 0; dress bodies 0.

Probe rule used for every "reach" line: the child starts on the floor, faces the
crystal (third-person aim at the crystal's ground point + 1.0 m), holds injected
W for up to 500 physics frames. A walk is **collected** when the horizontal
distance to the crystal centre first becomes ≤ 1.6 m (the reach radius used by
the 708 audit). The probe then walks on to ≤ 1.35 m or stops on a stall, so the
stop distance can be compared with the old 1.43 / 1.51 / 1.35 m reaches. A
**stall frame** is a frame with < 0.002 m horizontal movement after frame 6 while
W is held. Distances are horizontal, XZ plane. "End" is measured 8 physics
frames after W is released.

## 2. What I changed and why the crystal, not the tree

Changed the crystal spot only, in `_add_peaks_read_364()`:

```gdscript
# 751: the (-12.6, 5.6) cluster moves 2.5 m to (-13.8, 3.4); the scatter pine
# at (-11.29, 5.88) stood between the lane and that stone and blocked the
# lane-side walk. Same scale, same flank; the tree, lane and colliders stay.
	[-13.8, 3.4, 1.35],     # was [-12.6, 5.6, 1.35]
```

The crystal moved **2.51 m** (1.2 m west, 2.2 m north) from
`(-12.60, -0.46, 5.60)` to **`(-13.80, -0.41, 3.40)`**, same scale 1.35, same
west flank, same 8-cluster Multimesh and material.

Why the crystal and not the tree:

1. It is a data move inside the existing spot table. No special case was added
   to the shared scatter-tree RNG in `storybook_scenery.gd`.
2. No collider moves: **0 bodies and 0 shapes changed** (Peaks stays 186 bodies /
   189 shapes; crystal bodies 0; dress bodies 0). A tree move would have moved
   one `island_solid` body and its cylinder.
3. The tree stays solid and unchanged, so the tree solidity stops are identical
   before and after.
4. **The lane width at the old crystal row z 5.60 stays exactly the same**:
   37.30 m (west 10.65 m at the same pine collider, east 26.65 m). Moving the
   tree would have removed the west limit of that row.
5. The new spot is clear of the scatter pine (2.23 m between the crystal's
   0.90 m footprint and the pine collider) and of the nearest drawn block: gap
   **1.18 m** to the dress boulder at `(-10.50, 2.00)` (radius 1.51 m), 1.18 =
   3.585 − 1.51 − 0.90. Approach-corridor clearance to the pine collider plus
   the child's 0.33 m capsule: lane 1.76 m, north 2.81 m, west 2.81 m,
   south 1.79 m.
6. Overlap check over all 18 core blocks (8 crystals, 8 boulders, 2 posts):
   **0 overlaps, min gap 0.46 m** at the same pair as 706
   (`PeaksDressBoulders@(-10.6,28.0) / Crystals@(-12.8,29.0)`). Ground check
   over all 285 dress + crystal instances: **0 floating > 0.30 m, 0 sunk
   < −1.20 m, worst +0.01 m, lowest −0.74 m**, same as 706.

The old crystal spot is left empty: no prop stands where the crystal was.

## 3. Measurements, before and after

Both runs: `run-751.sh before` and `run-751.sh after`, same probe and flags
(`--resolution 1280x720 --position 0,0 --rendering-driver d3d12`, window
1422x800). The "before" run was taken with `island_runtime.gd` reverted to
`ede2695`. Logs `docs/qa/751/logs/probe-751-{before,after}.log`
(before 19 checks / 1 expected failure, after 22 checks / 0 failures, both
summary lines `QA probe_751`).

### 3.1 Four-side reach probe

Before (crystal `(-12.60, 5.60)`) and after (crystal `(-13.80, 3.40)`):

| Side | Start (before → after) | Before: frames / stall / stop / end / collected | After: frames / stall / stop / end / collected |
| --- | --- | --- | --- |
| lane (east, from the lane) | `(-4.00, 5.60)` → `(-4.00, 3.40)` | 500 / **440** / – / **2.06 m** / **no** | **77 / 0 / 1.34 m / 1.19 m / yes** |
| north (−Z) | `(-12.60, -0.40)` → `(-13.80, -2.60)` | 44 / 0 / 1.32 m / 1.17 m / yes | 44 / 0 / 1.32 m / 1.17 m / yes |
| west (−X) | `(-18.60, 5.60)` → `(-19.80, 3.40)` | 44 / 0 / 1.32 m / 1.17 m / yes | 44 / 0 / 1.32 m / 1.17 m / yes |
| south (+Z) | `(-12.60, 11.60)` → `(-13.80, 9.40)` | 44 / 0 / 1.32 m / 1.17 m / yes | 44 / 0 / 1.32 m / 1.17 m / yes |

After lane walk end position `(-12.64, 3.63)`; first within 1.6 m at 1.56 m
(frame 75), stop 1.34 m at frame 77. North, west and south: first within 1.6 m
at 1.53 m (frame 42). All four sides collect with 0 stall after the change.
North, west and south end distances (1.17 m) are at or below the old
1.43 / 1.51 / 1.35 m marks, and 0 stall holds. The 440 stall frames before
match the 708 audit's lane-side stall count; the stop point is the same
`(-10.55, 5.85)`, 2.06 m from the stone.

Note: the crystal is scenery (no collider, no ZapTarget, no pickup in the
game). "Collected" here means the reach walk enters within 1.6 m of its centre;
no game pickup fires.

### 3.2 Tree solidity walks (tree unchanged, before = after)

Target: `PineTree_4` at `(-11.29, 5.88)`, collider radius 0.393 m, height
3.926 m, child capsule radius 0.33 m. Each walk starts 4.0 m from the trunk
centre, faces the trunk axis directly, holds W until 90 consecutive stall
frames (or 480 frames). Log lines `QA751 treewalk`.

| Side | Start | Frames | Stall frames | Stop distance to trunk axis | Min distance | Feet inside trunk? | Capsule gap |
| --- | --- | --- | --- | --- | --- | --- | --- |
| lane east (+X) | `(-7.29, 5.88)` | 121 | 90 | **0.729 m** | 0.729 m | **false** | +0.007 m |
| north (−Z) | `(-11.29, 1.88)` | 121 | 90 | **0.729 m** | 0.729 m | **false** | +0.006 m |
| south (+Z) | `(-11.29, 9.88)` | 121 | 90 | **0.730 m** | 0.730 m | **false** | +0.007 m |

The child is stopped at the trunk (0.729 m from the axis; 0.393 m trunk radius
+ 0.33 m child capsule = 0.723 m, so 0.006–0.007 m free) and never gets inside
it. Identical numbers before and after.

### 3.3 Lane walk and width

- Full lane walk, 9 waypoints from the arrival lane `(0, 31.2)` past the spire
  at `x 4`, through the crystal row `(0, 5.6)`, round the memory station at
  `x 4.5` to `(0, -20)`: **before 501 frames, 54.95 m, 0 stall, no stuck point;
  after 501 frames, 54.95 m, 0 stall, no stuck point**, identical leg table
  (`docs/qa/751/logs/probe-751-{before,after}.log`, `QA751 lanewalk`).
- Straight lane walk through the lane at the crystal row (start `z + 4`, end
  `z − 4`, lane centre `x 0`): at fixed row z 5.60 **73 frames, 8.03 m, 0 stall**
  before and after; after also at the new crystal row z 3.40: **73 frames,
  8.03 m, 0 stall**.
- Walk width at the crystal row (child-capsule sphere sweep, radius 0.33 m,
  layer 1, from lane centre `x 0` west and east):
  - fixed old row z 5.60 (same geometry before and after): **37.30 m**
    (west 10.65 m at the pine body `@StaticBody3D@3334`, east 26.65 m at
    `@StaticBody3D@3336`) — **same before and after**;
  - after, new crystal row z 3.40: **≥ 60.00 m** (no solid within 30 m on
    either side).
- Cross-lane walk at z 5.60 (`(-5.5, 5.6)` → `(5.6, 5.4)`): before and after
  **99 frames, 0 stall, crossed=true**; after at z 3.40 also **99 frames,
  0 stall, crossed=true**.

### 3.4 `qa_742_solid_props` and `qa_roll_stand` (focused checks on the changed tree)

`docs/qa/751/scripts/checks-751.sh`, summary
`docs/qa/751/logs/checks-751-summary.txt` (run 2027-01-02 08:11:48–08:19:00 UTC,
start HEAD `ede2695` + the one-file change).

- `qa_742_solid_props`, headless, `STARLIGHT_QA_742_STATE=after`: **exit 0,
  80 PASS, 0 FAIL, 168 s** (`logs/solid_props742.log`).
- `qa_roll_stand`, windowed 1280x720 D3D12, fresh data root: **exit 0, 116 PASS,
  0 FAIL, 169 s** (`logs/roll_stand.log`). Cost lines:
  - `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.52
    lit_frame_ms=17.08 after_mean_ms=16.68 p95_ms=17.08 max_ms=17.55
    over_22_2=0` — against the 16.67 / 16.66 / 16.69 ms reference: before
    −0.15 ms, lit +0.41 ms, after +0.02 ms; bar p95 ≤ 22.2 ms and 0 frames
    over 22.2 ms both pass.
  - `ROLL688 mesh draws=9 tris=1460 materials=3` (unchanged).
  - `COST688 view pairs=12 add_draws=8.92 add_prims=1523.2` (bar ≤ 10.5 / ≤ 2000).
  - `COST688 tick outside_mean_us=0.57 inside_mean_us=1.05`.

### 3.5 Focused smoke and `qa_445_look_cuts_3`

- `godot/tests/slice_smoke.gd`, headless: **exit 0, 20 PASS, 0 FAIL, 20 s**
  (`logs/focused-slice.log`, last line `Slice smoke: 0 failure(s)`).
- `godot/tools/qa/qa_445_look_cuts_3.gd`, headless: **exit 0, 28 PASS, 0 FAIL,
  17 s** (`logs/focused-look_cuts_3.log`; no Peaks check in it, it is the
  look-cut bar for Cove/Hollow).

### 3.6 Pins and draws against 11.130, same 1422x800 window

Run with `probe_731.gd` mode world (the same probe the 11.130 build's
`pack-world-746.log` used), windowed 1280x720 with `--position 0,0`, capture
window **1422x800** (logical 1152x648, Windows, Forward+ D3D12, AMD Radeon
Graphics), `logs/probe731-world.log` (`3 PASS, 0 FAIL`, exit 0, 29 s):

| Pin | 11.130 (746 world) | 751 (world) | Delta |
| --- | --- | --- | --- |
| bodies (Hollow, all `StaticBody3D`) | 199 | **199** | 0 |
| camera occluders | 122 | **122** | 0 |
| lights | 9 | **9** | 0 |
| shadow casters | 306 | **306** | 0 |
| casters breakdown | 277 / 6 / 6 / 17 | **277 / 6 / 6 / 17** | 0 |
| moon solids | 6 | **6** | 0 |
| dress batches | 3 | **3** | 0 |

Five-view draws (dress-on), 11.130 → 751: **hollow-arrival 374 → 374**,
**hollow-mid 161 → 161**, **hollow-observatory 214 → 214**,
**hollow-wishing 275 → 275**, **hollow-path 393 → 393**. Primitives also
identical: 324335 / 269444 / 289162 / 295932 / 361417. Nothing changed and
nothing could change: this probe measures Lantern Hollow, and the edit is one
crystal spot in Pattern Peaks; no body, shape, material, light or shadow caster
was added or removed, and the 8-crystal Multimesh stays one draw.

A second pins run with `qa_742_solid_props` mode pins (`logs/solid_props742-pins.log`,
same 1422x800 window) gives the same pins and draws 374 / 161 / 214 / **277** /
393; its wishing view reads +2 draws and its mid view +30 prims against the
731-world probe (both are counter samples; 746's own numbers came from the
731-world probe, which matches exactly here).

Peaks itself, before → after (`QA751 stats`, arrival view, golden):
nodes 328 → 328, surfaces 338 → 338, instances 4148 → 4148, triangles
318904 → 318904, materials 223 → 223, material keys 164 → 164, frame draws
323.0 → 323.0, frame primitives 266080 → 266080. Peaks counts: `PeaksDress`
277 (Snow 6, Shards 20, Boulders 8, Grass 211, Blooms 30, Posts 2), crystals 8,
crystal bodies 0, dress bodies 0, solids 186 bodies / 189 shapes before and
after. **Body delta 0, shape delta 0, draw delta 0, light delta 0, shadow
caster delta 0.**

### 3.7 Stills (noon = green-noon), in `docs/qa/751/`

All four are 1280x720, 8-bit RGB PNG, captured by the probe's own camera
(child on the floor, third-person aim at the crystal centre + 1.1 m, HUD
hidden):

| File | View |
| --- | --- |
| `751-before-crystal-lane-noon.png` | from the lane `(-4.0, 5.6)` toward the old crystal at `(-12.6, 5.6)` |
| `751-before-crystal-north-noon.png` | from the north `(-12.6, 0.6)` toward the old crystal |
| `751-after-crystal-lane-noon.png` | from the lane `(-4.0, 3.4)` toward the new crystal at `(-13.8, 3.4)` |
| `751-after-crystal-north-noon.png` | from the north `(-13.8, -1.6)` toward the new crystal |

I viewed all four (downscaled to 900 px). Before: the pink/lilac crystal is
partly behind the green pine from the lane; the pine stands just east of it.
After: the crystal is the same cluster at the same scale, now on the open snow
just north of the pine; from the lane it stands clear to the right of the pine
with no prop in front of it; from the north it stands centred with the pine to
its left and the pink shard cluster to its right. No overlap, no clipping into
the boulder or the pine, no lighting change. The look did not get worse in
these two views; a human look is still needed.

## 4. Full suite

**I skipped the full suite.** The change touches no scene structure: it moves
one of the 8 existing instances inside the `PeaksStarCrystals` Multimesh by
changing two numbers in the existing spot table (`_add_peaks_read_364()`). It adds
no node, no body, no shape, no material, no collision layer, no light, no shadow
caster and no draw call. The focused probes cover the changed behaviour: the
four-side reach probe, the three tree walks, the full lane walk, the width sweep,
`qa_742_solid_props` (80/0), `qa_roll_stand` (116/0, cost lines), `slice_smoke`
(20/0), `qa_445_look_cuts_3` (28/0), and the Hollow pins/draws probe (3/0).

## 5. Scope

| File | Change |
| --- | --- |
| `godot/world/adventure/island_runtime.gd` | `_add_peaks_read_364()`: spot `[-12.6, 5.6, 1.35]` → `[-13.8, 3.4, 1.35]` (line 3386) and 3 comment lines (3381–3383). `git diff --numstat`: 4 added, 1 removed. |
| `docs/qa/751-peaks-crystal-reach.md` | this record |
| `docs/qa/751/scripts/probe_751.gd` | probe (crystal/tree scan, reach, tree walks, lane walks, width, stills) |
| `docs/qa/751/scripts/run-751.sh` | before/after probe runner |
| `docs/qa/751/scripts/checks-751.sh` | focused checks runner |
| `docs/qa/751/logs/*` | probe before/after logs, 742, 742 pins, roll_stand, slice, 445, probe_731 world, summary |
| `docs/qa/751/751-{before,after}-crystal-{lane,north}-noon.png` | 4 stills |

No other product file, no test/probe bar, no `VERSION`, no export, no build, no
Desktop/stamp/zip, no other zone.

## 6. What is not proven

- No human or child looked at the stills or walked it. The look judgement is
  mine from the four downscaled stills.
- One machine, one GPU (AMD Radeon Graphics), D3D12 Forward+, one capture
  window (1422x800), Dummy audio, no controller or touch device.
- No exported build, no boot, no pack probe, no full suite (skipped, see §4).
- The reach probe's stop distance (1.17 m after release; 1.32–1.34 m at stop) is
  our own probe rule (collect at ≤ 1.6 m, walk on to ≤ 1.35 m or a stall); the
  708 audit's 1.43 / 1.51 / 1.35 m came from a different probe that was not in
  the repo. The lane block itself reproduces exactly (2.06 m, 440 stall frames).
- The crystal is scenery. No pickup, sound or score is attached to it, and
  "collected" only means the reach walk entered within 1.6 m.
- The old `qa_364_peaks_check.gd` / `qa_365_*.gd` / `qa_364_peaks_views.gd`
  probes still list the old spots (`[-12.6, 5.6, 0.95]`) and the retired crown;
  they were already stale after 706/444, are not in `run_suite.sh`, and were not
  edited.
- Draw counters vary by a few calls between probes and runs (see the
  `qa_742` pins-mode wishing view 277 vs the 731-world 275). The 731-world probe
  is the one 746 used and it matches 11.130 exactly.
