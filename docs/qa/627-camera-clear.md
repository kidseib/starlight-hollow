# 627 — chase camera under three overhead places

Branch `627-camera-clear` off `626-gl-fallback` (`760ec28`). Engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe`. `godot/VERSION` unchanged.

## 1. The three places

All three are in the Meadow hub (`game.world` = MeadowWorld `@Node3D@78`,
`island.id` = `meadow`). World coordinates in metres; heights are world y.
The chase camera is the 491 boom: head = feet + 1.45, offset (side 0.85,
height 1.8, behind 4.0), pitch orbit clamped to ±0.9, sphere r 0.22 on layers
1 (play) and 128 (camera occluders), settled arm 4.47 m at pitch 0, ground
clamp +0.35.

| place | object | measured geometry |
|---|---|---|
| 1. lowered bridge gate (Meadow, pond bridge far bank) | `@Node3D@78/PondBridgeRead/StaticBatch0..6` (7 batches, 4836 tris) and `@Node3D@78/BridgeArchLantern/StaticBatch0..1` (60 and 576 tris, the hanging lantern incl. its globe) | gate ground y ≈ −1.63; beam box centre (−17.44, 2.07, 1.95) size (5.05, 0.34, 4.14) → y 1.90..2.24; banner box centre (−17.44, 1.37, 1.95) size (3.49, 1.15, 2.81) → y 0.795..1.945, bottom 2.43 m above the gate ground; lantern globe centre (−17.42, 0.59, 1.92) size (0.89, 0.96, 0.91) → y 0.115..1.065, bottom 1.78 m above the gate ground. Camera at pitch 0 is y 1.62 (3.25 m over ground, 0.55 m over the globe top); at pitch +0.35 the boom drops into the globe band (measured hits on the globe 0.04..0.27 m from the camera). |
| 2. market lane banner + hanging lantern | `@Node3D@78/MarketLanternSpire/MarketLanternSpire`, 2068 tris, box centre (4.60, 3.98, −1.40) size (2.66, 9.40, 2.68) → y −0.72..8.68 | spire axis (4.60, −1.40); the spire has no play collider (the known `qa_372` red), so the child can stand inside its 2.66 m footprint. Canopy/lanterns/strips/pennants are MultiMeshInstance3D and are not in this pool. |
| 3. Cove arch path (arch cuts the sign) | `@Node3D@1477/@Node3D@1595/island-arch/IslandArch`, 3040 tris, box centre (−29.00, 1.09, 2.23) size (1.65, 5.66, 5.42) → z −0.48..4.94 | portal at (−29, −1.42, 2.23), yaw 1.6475, sign shifted −4.6 m in x; arch legs at z ≈ 0.19 and z ≈ 4.27; the leg bases have no play collider, so the child can stand inside them. |

Method: `godot/tools/qa/qa_627_camera_clear.gd` (new). For each place it
takes the object's own mesh triangles (the pool listed above), walks the
`Ground` terrain mesh on a 0.4 m grid in a 5 m radius around the place, keeps
the spots where a 0.32 × 1.4 m capsule (layer 1) fits, and for 16 yaws × 7
pitches (0, ±0.35, ±0.70, ±0.90) settles the chase camera with the same
sphere cast, ground clamp and height as `explorer.gd`. Three measures per
pose:

- **inside** — settled camera within 0.05 m of the object and 6-ray parity
  ≥ 5 odd crossings (inside the mesh).
- **behind** — the segment camera → head crosses the object's triangles
  (hit at 0.02 m .. arm − 0.05 m), i.e. the object sits between the camera
  and the child.
- **head contact** — the head is within 0.24 m of the object (the start
  sphere of the cast overlaps it).

## 2. What was measured before the fix (626 rule)

Probe run on the 626 rule (no start-sphere test, 2 of the gate's 9 meshes
occluded): `D627` lines, 129 s.

| place | spots | poses | inside | behind (spots) | behind, head contact | behind, no occluder on the mesh |
|---|---|---|---|---|---|---|
| bridge gate | 304 | 34048 | 0 | **205** (21) | 170 (4 spots) | **35** (4 spots) |
| market lane | 458 | 51296 | 0 | **244** (5) | 244 (5 spots) | 0 |
| Cove arch | 489 | 54768 | 0 | **676** (15) | 676 (15 spots) | 0 |

Head-contact poses in total: bridge 448 (4 spots), market 560 (5 spots), arch
1680 (15 spots).

**Place 1 — bridge gate.** Two causes, both measured.
- *Missing occluders (35 poses).* Only `PondBridgeRead/StaticBatch0` (1248
  tris) and `StaticBatch6` (60 tris) had a layer-128 camera occluder; the
  other 7 of 9 meshes had none: `PondBridgeRead/StaticBatch1` (696 tris),
  `StaticBatch2` (2448), `StaticBatch3` (168), `StaticBatch4` (180),
  `StaticBatch5` (36), `BridgeArchLantern/StaticBatch0` (60, cord),
  `StaticBatch1` (576, globe). Samples: `spot=(−18.65, −1.60, 1.95)`,
  camera y 0.27, the lantern globe 0.04 m from the camera on the line to
  the head; `spot=(−20.24, −1.95, 5.55) yaw=1.96 pitch=0.90 cam=(−18.63,
  −1.62, 4.15) arm=2.69`, `PondBridgeRead/StaticBatch2` 0.06 m from the
  camera; `spot=(−17.45, −1.40, 0.35) pitch=−0.70`,
  `PondBridgeRead/StaticBatch1` hit 0.17 m from the camera.
- *Head contact (170 poses, 4 spots).* Feet (−15.45, −1.40, 0.35) and
  (−15.05, −1.40, 0.35) beside the right gate post (−15.37, 0.31);
  (−19.45, −1.90, 3.95) beside the left post (−19.51, 3.62);
  (−15.45, −1.35, −0.05). The gate's only play collider is the deck, so
  the child can stand with the head inside the 0.24 m contact band of a post. The concave
  sphere cast started in contact and reported no hit, the arm stayed at
  the full 4.47 m, and the post stood between camera and child: e.g.
  `spot=(−19.44, −1.86, 3.95) yaw=3.14 pitch=−0.35 cam=(−20.29, 2.65,
  0.81) arm=4.47`, `StaticBatch0` hit 3.70 m from the camera, 0.77 m
  from the head.

**Place 2 — market lane.** Only the spire mesh is in this place, and it
already had an occluder. All 244 behind poses are head contact: the 5 spots
are the child standing inside the spire footprint — feet (4.60, −1.40),
(4.20, −1.40), (4.60, −1.00), (4.60, −1.80), (5.00, −1.40) at ground
y ≈ −0.55..−0.60. The spire has no play collider; the head is inside the 0.24 m
contact band of the spire mesh, the cast starts in contact, reports no hit and leaves
the arm at 4.47 m with the spire wall between camera and child: e.g.
`spot=(4.20, −0.55, −1.40) yaw=0.00 pitch=−0.90 cam=(5.05, 5.15, −0.32)
arm=4.47`, `hit=MarketLanternSpire at=0.22`; the first hits at the five
spots lie 0.03..0.22 m from the camera.

**Place 3 — Cove arch.** Same single cause: the arch already had an
occluder; all 676 behind poses are head contact at 15 spots — the leg bases
at z ∈ {−0.17, 0.25, 0.65} and z ∈ {3.85, 4.25, 4.65}, x ∈ {−29.40,
−29.00, −28.60}, ground y ≈ −1.30..−1.40. Head inside the 0.24 m contact
band of the arch mesh, cast starts in contact, no hit, arm up to 4.47 m: e.g. `spot=(−29.00,
−1.30, 0.25) yaw=0 pitch=0`, arm 4.47 m, arch hit 0.08 m from the camera.

So the camera did clip in all three places: never *inside* a mesh (0 inside
poses), but **1125 poses at 41 spots had the object between the camera and
the child**, either because the mesh had no occluder (35) or because the
child's head was against / inside the mesh so the cast gave up (1090).

## 3. What changed

Two small edits, both in the direction "pull in when something is between the
camera and the child":

1. `godot/player/explorer.gd`, `_update_chase_camera` (+12/−4): before the
   arm cast, the same 0.22 m sphere is tested at the head with
   `intersect_shape` (layers 1 | 128). If it already overlaps something, the
   safe fraction is 0 for that tick and the camera takes the existing 489
   fully-blocked path: it sits in the head, the body hides, the look holds.
   Otherwise the existing `cast_motion` runs unchanged. No constant changed:
   `CAM_DISTANCE` 4.0, `CAM_HEIGHT` 1.8, `CAM_SIDE` 0.85,
   `CHASE_ORBIT_LIMIT` 0.9, the look, the ease (18 / 30) and mouse/pad
   sensitivity are untouched. In the open the head sphere overlaps nothing,
   so the code takes exactly the old path.
2. `godot/world/adventure/island_runtime.gd`, `_add_camera_occluders_541`
   (+19): in the Meadow block, every visible opaque `StaticBatch*` under
   `PondBridgeRead/` and `BridgeArchLantern/` now gets a layer-128 camera
   occluder (the 541 `attach_camera_occluder`). Those are the lowered gate,
   its banner, the hanging lantern (globe and cord) and the rest of the
   bridge read. The lantern globe (0.89 × 0.96 × 0.91 m) is under the 541
   1.2 m pool rule, so it is attached here by prefix. The market spire and
   the Cove arch already had occluders; they are not changed.

Nothing else: no play collider added anywhere, no mesh, material, MultiMesh
or batch touched, no game look changed.

## 4. What the probe shows after the fix

Same probe, same pools, same grid, run on this branch after the two edits
(129 s):

| place | spots | poses | arm pulled in (blocked) | inside | behind | head-contact poses, max arm | occluded pool meshes |
|---|---|---|---|---|---|---|---|
| bridge gate | 304 | 34048 | 17709 (was 15067) | 0 | **0** (was 205) | 448, 0.00 m | 9 of 9 (was 2 of 9) |
| market lane | 458 | 51296 | 17666 (was 17055) | 0 | **0** (was 244) | 560, 0.00 m | 1 of 1 |
| Cove arch | 489 | 54768 | 22265 (was 20746) | 0 | **0** (was 676) | 1680, 0.00 m | 1 of 1 |

Pass/fail lines printed by the probe (`QA qa_627_camera_clear: 4 check(s),
0 failure(s)`):

```
PASS: 627 bridge_gate: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=448, 34048 poses at 304 spots)
PASS: 627 market_lane: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=560, 51296 poses at 458 spots)
PASS: 627 cove_arch: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=1680, 54768 poses at 489 spots)
```

How to read it:
- Where the child's head is against or inside the object (448 + 560 + 1680
  poses: the gate posts, the spire footprint, the arch leg bases — places
  where the child can stand because those meshes have no play collider), the
  camera now stays at the child's head: max arm 0.00 m over all 2688
  head-contact poses. The body hides (the 489 rule).
- Everywhere else in the three 5 m circles the boom stops on the gate's
  opaque batches, the spire or the arch (occluded pool: 9 of 9, 1 of 1,
  1 of 1), and no pose has the object between camera and head.
- `eye_inside=0`: no pose has the camera within 0.05 m of the mesh surface.

## 5. Stills

`docs/qa/627/camera/`, 6 PNGs, 1024×576 D3D12 window, from
`godot/tools/qa/qa_627_stills.gd` (`--before` / `--after`). The script puts
the child at the feet, yaw and pitch listed, lets the branch's camera settle
0.7 s (`--after`), or sets the camera to the 626 rule's pose for the same
feet, yaw and pitch and forces the body visible (`--before`); it prints a
`STILL627` line with the camera position, arm and body state for every shot.

| still | feet / yaw / pitch | before (626 rule) | after (627 rule) |
|---|---|---|---|
| `627-bridge-gate-before.png` / `-after.png` | (−19.45, −1.90, 3.95) / 2.75 / −0.35 | arm 4.47 m, camera (−19.04, 2.66, 0.72), body shown. The gate beam and banner fill the frame; the child is hidden behind the gate. This is the probe's before sample at spot (−19.44, −1.86, 3.95): `hit=PondBridgeRead/StaticBatch0 at=3.70`, 0.77 m from the head | camera at the head (−19.45, −0.40, 3.95), arm 0.00, body hidden. First-person view at the gate post with the meadow beyond it |
| `627-market-lane-before.png` / `-after.png` | (4.20, −0.55, −1.40) / 0.0 / −0.90 | arm 4.47 m, camera (5.05, 5.15, −0.32), body shown. Looking down through the spire's timber roof and lantern; the child is hidden under the spire | camera at the head (4.20, 0.90, −1.40), arm 0.00, body hidden. First-person from the spire footprint along the lane |
| `627-cove-arch-before.png` / `-after.png` | (−29.40, −1.25, −0.15) / 0.0 / 0.0 | arm 0.57 m (safe 0.127), camera (−29.29, 0.40, 0.36), body shown. The arch leg fills the frame; the child's head is at the bottom edge, 0.06 m behind the arch wall. This is the probe's before sample at spot (−29.40, −1.28, −0.17): `hit=IslandArch at=0.51` | camera at the head (−29.40, 0.17, −0.15), arm 0.00, body hidden. First-person from the leg base looking at the lane |

Seen in the six pictures: the three before shots show the camera outside the
object with the object in the way (bridge gate, spire, arch leg); the three
after shots show the camera at the child's eye with the body hidden. In
`627-cove-arch-after.png` the arch leg base renders its bare interior faces
around the first-person view (the child stands where the leg has no play
collider, see §7).

## 6. Smoke

Logs under %TEMP%/627smoke/ and %TEMP%/627boot/, windowed scenarios via
`godot/tools/qa/windows/qa.ps1 -Godot <console> -Out <dir> -Scenario <script>`.

| check | result | reds |
|---|---|---|
| `qa_541_cam_occluders` | `QA qa_541_cam_occluders: 11 check(s), 0 failure(s), 148 s`, runner `ok`, exit 0 | none (`G541 meadow inside_poses=0, head_inside=6, head_touch=5`) |
| `qa_327_reach` | `QA qa_327_reach: 128 check(s), 0 failure(s), 233 s`, runner `ok`, exit 0 (run alone) | none on the clean run. Two earlier runs while this machine was loaded (probe, stills and the other chat's runs in parallel) gave 128/4 and 128/2: all failing items were `type=hold` finds with the gameplay fields identical to the passing line (`taken=true, hold_frames=49, hidden=true`) except `hud=''` — the prompt text was not in the HUD at sample time. **New, not seen at 626**; this branch touches no HUD, prompt or walk code. Not diagnosed |
| `qa_356_cove_check` | `QA qa_356_cove_check: 90 check(s), 1 failure(s)`, exit 1 | 1 red, **HEAD**: `ERROR: FAIL: CoveJetty adds no collision body` (same red recorded at HEAD in docs/qa/589, 590, 592, 595, 601, 611, 616, 618, 620, 622; this branch touches no CoveJetty code) |
| plain D3D12 windowed boot, `--qa-build-170`, Dummy audio, fresh data root | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0`, 0 `ERROR` lines in the boot log | none |

Import dirt from the runner was restored before the commit (see the commit's
file list: only the two game files, the two QA scripts and this record plus
its six stills).

## 7. Not proven

- **No one has played it by hand.** Every number here comes from the probe,
  the stills script or the smoke runs.
- **Not measured on the ROG Ally.** All runs were on this desktop with the
  console build of the engine.
- The probe is an analytic model of `_update_chase_camera` (settled pose per
  spot, yaw and pitch on a 0.4 m grid, 16 yaws × 7 pitches), not the live
  camera on every frame. It does not model the easing (pull in at once, ease
  back at 18/s), the body-hide hysteresis (`CAM_MIN_BODY` ±0.15), the landing
  dip or pad bob, and it does not test the look response.
- Where the child's head is against or inside decor that has no play collider
  (5 spots at the spire footprint, 15 at the arch leg bases, 4 at the gate
  posts) the camera now sits at the child's own eye. The eye, and so the
  camera, is then literally inside that mesh's hull; the leg's interior faces
  show around the view (`627-cove-arch-after.png`). Removing that needs play
  colliders on the spire, the arch legs and the gate posts — a gameplay
  change, not made here (the spire's missing collider is the known
  `qa_372` red).
- No `qa_372` run in this piece (its one collider red is known at HEAD; the
  spire's occluder is unchanged and no collider was added to the spire).
- The open-field camera was not re-timed with a feel probe (`qa_489` and
  friends); the change adds one `intersect_shape` per third-person tick and
  in the open the head sphere overlaps nothing, so the path is the old one,
  but that is an argument, not a measurement.
- The before-fix probe numbers are from the same probe run just before the two
  edits (no start-sphere test, 2 of 9 gate meshes occluded), not from a fresh
  `626-gl-fallback` checkout.
- Neighbouring decor that is not in the place pools was not measured: the
  market hanging MultiMesh lanterns, strips, pennants and the stall banners
  (`StaticBatch_0_0_17..21`), the arch's title board and label, and other
  props within the three 5 m circles.
- The before stills are the 626 rule's camera pose computed by the stills
  script on this branch, not screenshots of a 626 build.
- The `qa_327_reach` flake under load (§6) is recorded, not diagnosed.

## 8. What is needed from you

- Merge: `627-camera-clear` is off `626-gl-fallback`, not pushed, not merged.
- Decision: give the market spire footprint, the Cove arch leg bases and the
  gate posts play colliders so the child cannot stand inside them? Without
  them the camera is now at the child's eye there (first-person inside the
  decor mesh), which is safe but shows the interior faces from inside.
- A by-hand play test of the three places (look around under the bridge gate,
  inside the spire footprint, at the arch leg base) and a run on the Ally.

## 9. 627b — play colliders for the spire, the arch legs and the gate posts

Answer to §8: yes. One commit on `627-camera-clear` off `4ea962a`, not pushed,
not merged; `godot/VERSION` untouched. No path, route, portal, pickup or art
data changed; no check or tolerance edited.

### 9.1 What each thing got

Each footprint got one new `StaticBody3D` child: layer 1 (the layer the child
already walks against), mask 0, one `CylinderShape3D`, one `CollisionShape3D`,
no script. Measured in the built hub by `godot/tools/qa/qa_627b_gaps.gd`
(`G627B_COLLIDER` lines):

| thing | node (parent) | shape | world centre | bottom..top | visible base it matches |
|---|---|---|---|---|---|
| market lantern spire | `SpireFoot` (`MarketLanternSpire`) | cylinder r 0.480, h 0.460 | (4.600, −0.351, −1.400) | −0.581..−0.121 (ground to +0.46) | octagon planter drum: bottom ring (24 verts) r 0.550 at 0.14 below ground, top ring r 0.500 at 0.46 above; flat faces 0.508 at the bottom ring to 0.462 at the top, 0.497 at the ground |
| Cove arch leg bases (2) | `ArchLegFootL`, `ArchLegFootR` (each arch node; 6 arches in the hub, 12 bodies) | cylinder r 0.540, h 0.600 | (−28.847, −1.223, 4.224) and (−29.153, −1.223, 0.236), arch origin at (−29, −1.42285, 2.23) | −1.523..−0.923 (0.22 below the ground at the legs to 0.38 above) | 10-gon leg base drum at arch-local x = ±2.00, z = 0: corners r 0.668, flat faces 0.540, from 0.02 below to 0.28 above the arch origin; the narrower 10-gon ring above it (corners 0.532) to 0.48 and the leaning shaft above stay inside the cylinder's footprint |
| far bridge gate posts (2) | `GatePostFootL`, `GatePostFootR` (`PondBridgeRead`) | cylinder r 0.400, h 0.400 | (−19.507, −1.622, 3.611), (−15.368, −1.192, 0.299) | foot to foot + 0.40 | the stone base column r 0.40, h 0.40 (`Scenery.column(body, 0.40, 0.40, …)`); the post above it is r 0.22, h 4.35 |
| near-bank threshold posts (2) | `ThresholdPostFootL`, `ThresholdPostFootR` (`BridgeThreshold347`) | cylinder r 0.180, h 0.420 | (−10.570, −1.194, 14.459), (−6.743, −0.999, 11.397) | foot to foot + 0.42 | the stone foot r 0.18, h 0.42; the timber post above it is r 0.105, h 3.30 |

The brief said "three gate posts". The bridge set piece has four posts a child
can walk into: two far gate posts and two near-bank threshold posts; all four
got a collider. In the hub the probe counts 17 new bodies: 1 spire + 12 arch
legs (6 arches × 2) + 2 gate + 2 threshold.

Against the meshes (child capsule r 0.330, h 1.500, diameter 0.660, read from
the Explorer's `CapsuleShape3D`):

- Spire: 0 spire vertices inside the cylinder in its own height span; the
  child stops 0.810 m from the spire axis; the nearest visible spire vertex
  above the collider is 0.215 m from the axis → clearance 0.595 m.
- Cove arch legs: in the leg zone of the arch mesh the visible hull flats are
  0.572 m (L) and 0.553 m (R) from the leg axis, corners 0.887 / 0.929 m; the
  collider (0.540 m) stays inside that footprint.
- Gate and threshold posts: the collider radius and height are the base column
  / stone foot the code already builds; the post above each base is narrower.

### 9.2 Measured gaps (metres)

Worn path in the hub (`MeadowRouteLure` → `WornPath`, the Grove route):
1 lure, 18 discs, width 1.368..1.869 m (half 0.684..0.935 m). The measure
against the route is the `MeadowWorld.PATHS` centreline (line the probe names);
the gap beyond the path edge uses the worn path's widest half (0.935 m).

| collider | surface to nearest PATHS centreline | gap beyond the worn-path edge | free width between the two colliders (axes) | child stop, axis to child centre |
|---|---|---|---|---|
| spire `SpireFoot` | 2.787 (line4[1], centreline 3.267) | 1.852 | — (one collider) | 0.810 |
| Cove arch leg L / R | 1.460 each (line7[5], centreline 2.000) | 0.526 each | **2.920** (axes 4.000) | 0.870 |
| far gate post L (−19.51, 3.61) | 1.805 (line3[3], centreline 2.205) | 0.871 | **4.502** (axes 5.302) | 0.730 |
| far gate post R (−15.37, 0.30) | 2.664 (line3[3], centreline 3.064) | 1.730 | (same pair) | 0.730 |
| threshold post L (−10.57, 14.46) | 2.270 (line3[1], centreline 2.450) | 1.335 | **4.541** (axes 4.901) | 0.510 |
| threshold post R (−6.74, 11.40) | 2.272 (line3[1], centreline 2.452) | 1.337 | (same pair) | 0.510 |

Other lines: the spire is 3.137 m from the built lane centreline surface
(lane 3.617 m, `lane[0-1]`); the gate midpoint is 0.430 m from its path line,
the threshold midpoint 0.001 m; the bridge from the threshold midpoint to the
gate midpoint is 14.054 m. The child diameter is 0.660 m, so the arch pass
leaves 1.130 m either side, the gate 1.921 m either side, the threshold
1.940 m either side.

Real input walks (hold W, steer with `_aim_at`, one sample per physics frame;
`qa_627b_gaps.gd`, 20 checks, 0 failures):

| walk | start → end | samples | nearest new collider surface |
|---|---|---|---|
| up the bowed lane (qa_372's `WALK_WP`) | (6.97, −0.56, 1.37) → (7.10, −0.84, 10.56), reached the canopy end | 93 | 3.160 (spire); lane worst 0.633 m |
| near bank → far gate along the bridge line | (−7.05, −1.06, 14.94) → (−16.79, −1.63, 2.77): through the threshold (13.016 m past its plane), over the deck, stops 1.038 m short of the gate midpoint against the pre-existing `PondRim20` (`CylinderShape3D` at (−17.65, −1.27, 2.25)) | 900 | 2.245 |
| far gate → near bank, back the other way | 1.2 m past the gate (−18.17, −1.47, 1.03) → through the gate posts, over the deck, through the threshold to the near midpoint (−8.88, −1.39, 12.62), reached | 145 | 1.558 |
| along the arch path, through the Cove arch opening | (−25.53, −1.42, 1.97) → (−29.80, −1.30, 2.29): 0.806 m beyond the arch plane, closest approach to the arch mid axis 0.001 m | 41 | 1.454 |

No new collider blocks the worn path or traps the child: every gap is
positive (smallest: 0.526 m beyond the worn-path edge at the arch legs) and
every walk stays at least 1.454 m from the new collider surfaces. The portal
did not fire on the arch walk (island stayed meadow); travel itself is not
judged here.

### 9.3 Probe after 627b

`qa_627_camera_clear.gd`, same probe, pools and grid, headless (`QA
qa_627_camera_clear: 4 check(s), 0 failure(s), 109 s`):

| place | spots | poses | arm pulled in (blocked) | inside | behind | head-contact poses, max arm | occluded pool meshes |
|---|---|---|---|---|---|---|---|
| bridge gate | 291 (was 304) | 32592 | 16372 (627: 17709) | 0 | **0** | **0** (was 448) | 9 of 9 |
| market lane | 447 (was 458) | 50064 | 16742 (627: 17666) | 0 | **0** | **0** (was 560) | 1 of 1 |
| Cove arch | 457 (was 489) | 51184 | 19340 (627: 22265) | 0 | **0** | **0** (was 1680) | 1 of 1 |

```
PASS: 627 bridge_gate: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=0, 32592 poses at 291 spots)
PASS: 627 market_lane: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=0, 50064 poses at 447 spots)
PASS: 627 cove_arch: camera never inside or behind the object (behind=0, cam_inside=0, eye_inside=0, head_contact_collapsed=0, 51184 poses at 457 spots)
```

The head-contact poses of §4 are gone because the spots that produced them
are no longer walkable: the probe's 0.4 m grid lost 13 spots at the gate,
11 at the market lane and 32 at the arch (the footprints of the new
colliders). Every remaining pose has the boom stopped outside the object, 0
behind, 0 inside, 0 eye_inside.

### 9.4 Stills (viewed at full size 1024×576 and at 2× crops)

`--after` re-run at the same three poses and feet (`qa_627_stills.gd`), files
overwritten; one extra `--after`-only shot added for the arch leg base, since
the 627 arch pose now overlaps the new collider.

| still | feet / yaw / pitch | `STILL627` line | seen |
|---|---|---|---|
| `627-bridge-gate-after.png` | (−19.45, −1.90, 3.95) / 2.75 / −0.35 | feet (−19.386, −1.914, 4.332), arm 0.08, body hidden | the teleport point overlaps the left gate post's base collider; physics pushes the child out to 0.73 m from the post axis. The camera sits at the child's eye (the boom is blocked behind); the frame shows the pond and the lily pads, the timber post at the left edge — no bare post or beam interior |
| `627-market-lane-after.png` | (4.20, −0.55, −1.40) / 0.0 / −0.90 | feet (3.789, −0.549, −1.400), arm 3.91, body shown | feet on the stop boundary, 0.810 m from the spire axis; third-person view from 3.91 m: the child on the grass at the planter edge and the spire standing solid above — the view down through the roof is gone |
| `627-cove-arch-after.png` | (−29.40, −1.25, −0.15) / 0.0 / 0.0 | feet (−29.40, −0.9025, −0.15), arm 0.00, body hidden | the pose is 0.46 m from the leg axis, inside the 0.54 m collider; physics resolves the overlap upward, so the child stands on the collider top (0.02 m above it, ≈0.40 m above the ground at the legs), camera at the eye, facing −z: open meadow and the next arch (Letterleaf Grove board) 16 m ahead. No interior faces; the leg is behind the eye and not in this frame |
| `627-cove-arch-stop-after.png` (new, `--after` only) | (−29.62, −1.25, −0.50) / −2.57 / 0.0 | feet (−29.62, −1.264, −0.50), arm 4.34, body shown | the child on the ground at the left leg base, 0.87 m from the leg axis; chase camera 4.34 m behind: the arch (brick leg, stone base, swirl) and the meadow render as solid exterior, the pond and market to the left — no interior faces |

The 626-rule `-before` stills are unchanged.
### 9.5 Smoke

Logs under %TEMP%/627b/smoke/ and %TEMP%/627b/boot/, windowed scenarios via
`godot/tools/qa/windows/qa.ps1 -Godot <console> -Out <dir> -Scenario <script>`.

| check | result | reds |
|---|---|---|
| `qa_372_market_check` | `QA qa_372_market_check: 94 check(s), 1 failure(s), 16 s`, exit 1 | 1 red, **HEAD red, still red**: `MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script` (see below) |
| `qa_327_reach` | run 1: `QA qa_327_reach: 128 check(s), 2 failure(s), 283 s`, exit 1. Retry: aborted after 2 of 126 items (exit 1, 0 failure lines, log ends at item 2 — not a pass, not counted). Run 3 (clean): `QA qa_327_reach: 128 check(s), 0 failure(s), 238 s`, runner `ok`, exit 0. | run 1: one item plus its summary — `find-market-stall` (kind=find, type=hold): the prompt and the hud show `'✦  Hold to look'`, the walk is identical to the passing 626 run (`%TEMP%/626smoke/qa_327_reach.log`: same start (10, −1, 13), start_gap 4.00, walk_frames 19, prompt_frame 19, final_gap 1.88, taken after 51 frames = 0.87 s), but the 180-frame hold (3.00 s) never took (`taken=false, interact=0.00, pop_rise=0.000, hidden=false`). The new colliders did not move this item (same walk numbers). Not a `hud=''` failure: the hud text is present. No collider red. Run 3 (clean, nothing else running): `QA qa_327_reach: 128 check(s), 0 failure(s), 238 s`, runner `ok`, exit 0; `find-market-stall` taken after 48 frames (0.80 s) with the same walk numbers (walk_frames 19, prompt_frame 19, final_gap 1.88). The 626 pass took it after 51 frames. So run 1 is a hold-input flake on that item, not a collider effect. |
| `qa_356_cove_check` | `QA qa_356_cove_check: 90 check(s), 1 failure(s), 28 s`, exit 1 | 1 red, **HEAD**: `CoveJetty adds no collision body` (same red as §6, docs/qa/589..620); no new red from the arch leg colliders |
| `qa_541_cam_occluders` | `QA qa_541_cam_occluders: 11 check(s), 0 failure(s), 165 s`, exit 0 | none; every zone `inside_poses=0` (`G541 meadow inside_poses=0 inside_spots=0 head_inside=6 head_touch=2`, cove `head_inside=0 head_touch=17`, words `pockets=6` as printed) |
| `qa_623d_pickups` | `QA qa_623d_pickups: 1 check(s), 0 failure(s), 16 s`, exit 0 | none |
| plain D3D12 windowed boot, `--qa-build-170`, Dummy audio, fresh data root | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0`, adapter AMD Radeon Graphics | none |

`qa_372` red, exactly: the check counts every `CollisionShape3D` under
`MarketLanternSpire` and requires 0 (`bodies == 0 and areas == 0 and zaps == 0
and lights == 0 and scripts == 0`). It printed `AUD372_NEW MarketLanternSpire
bodies=2 …`. At HEAD the count was already 1 — the 541 `CameraOccluder`
`StaticBody` on the spire's opaque mesh — so this red was never "the spire has
no play collider"; the requested `SpireFoot` makes it 2. It stays red while
the spire node carries any body: the check does not look at the layer, and the
541 occluder must stay (it is what stops the boom on the spire when the child
stands beside it, §3). Nothing in `qa_372` was edited. The other 93 checks
pass, including `AUD372_SPIRE_COL inside=0 nearest=0.0050(SpireFoot:
CylinderShape3D)` (no spire vertex inside any collider box; nearest 0.005 m,
the new collider) and the lane walk (`solid_inside=0`, `spire_low_min=3.092`).

### 9.6 Not proven

- **No hand play, not on the ROG Ally.** Every number is from the gap probe,
  the 627 probe and the smoke runs above.
- The 627 probe is the analytic settled-pose model (§7), not the live camera on
  every frame; the easing, body-hide hysteresis and look response are not
  modelled.
- The `_add_portal` change gives the same two leg colliders to every arch in
  every zone (6 arches in the hub, 12 bodies; the arch GLB is the same). Only
  the Cove arch pair in the hub was measured by the gap probe; the other five
  hub arches and the island arches were not measured for gaps or walked.
- The gaps are measured against the hub's `PATHS` centrelines and the hub's
  worn path (the Grove route); the built bowed lane only gave the spire's
  centreline distance. Other routes in the hub were not measured.
- The near-bank → far-gate straight walk stops 1.038 m short of the gate
  midpoint against the pre-existing `PondRim20` collider; the far → near walk
  crosses the gate, the deck and the threshold. Whether a child walking from
  the near bank is stopped by that pond rim was not changed or diagnosed here.
- The portal did not fire on the arch walk; travel was not judged here.
- `qa_372` red: the check itself was not changed, so the known red stays and
  is reported as HEAD red in this piece's smoke table.
- `qa_327_reach`: run 1 and the aborted retry are reported above, not cleaned up;
  run 3 passed 128/0. The `hud=''` failures on a loaded machine (§6) were not
  re-run or diagnosed here and no code was changed for them. Reading: a
  timing race in the probe's HUD-text sample (loaded runs differ only in
  `hud=''`, the clean run is 128/0 with the same gameplay fields), not a
  gameplay bug. Unproven.

## 10. 627c — qa_372's spire body check re-pinned, qa_327's HUD text read fixed

Two commits on `627-camera-clear`, from `76bec42`; not pushed, not merged;
`godot/VERSION` untouched. Only two QA probes and this record changed; no
gameplay file was touched.

### 10.1 `qa_372_market_check`: the spire body check

Commit `1217936` ("627c: re-pin qa_372's spire body check to the two bodies
the spire has today").

- Old wording: `MarketLanternSpire adds no collider, Area3D, ZapTarget, light
  or script`. It counted every `CollisionShape3D` under the spire and
  demanded 0.
- Why it could never pass again: piece 372 wrote it when the spire had no
  body. Piece 541 put the camera occluder there and 627b the play footprint.
- Old count at HEAD `76bec42`: `AUD372_NEW MarketLanternSpire bodies=2`
  (SpireFoot on layer 1 + CameraOccluder on layer 128) → red: 94 checks,
  1 failure. Before 627b the count was already 1 (the occluder).
- New wording: `MarketLanternSpire has exactly two bodies: one play footprint
  on layer 1 (cylinder r 0.480, h 0.460, base on the ground) and one camera
  occluder on layer 128, and no other body, Area3D, ZapTarget, light or
  script`.
- What it tests: shapes == 2 and bodies == 2; one `StaticBody3D` on layer 1,
  mask 0, no script, `CylinderShape3D` with radius 0.480 ± 0.0005 and height
  0.460 ± 0.0005, axis up (up_dot ≥ 0.9999), centre on the spire's own axis
  (≤ 0.005 m) with its base on the spire's ground (bottom within 0.005 m of
  the spire origin y); one `StaticBody3D` on layer 128, mask 0, no script,
  not a cylinder; no shape on any other layer; no Area3D, ZapTarget, light or
  script. `MarketSpiceJars` keeps the old wording.
- New count (measured in the run): `AUD372_SPIRE_BODIES shapes=2 bodies=2
  layer1_shapes=1 layer128_shapes=1 other_layer_shapes=0
  play=[SpireFoot CylinderShape3D r=0.480 h=0.460 centre=4.600,-0.351,-1.400
  bottom_gap=0.0000 axis_xy=0.0000 up_dot=1.0000] cam=[CameraOccluder
  ConcavePolygonShape3D] areas=0 zaps=0 lights=0 scripts=0`.
- Run: `QA qa_372_market_check: 94 check(s), 0 failure(s), 16 s`, runner ok,
  exit 0.
- The 93 other checks are unchanged, including `AUD372_SPIRE_COL inside=0
  nearest=0.0050(SpireFoot:CylinderShape3D)` and the lane walk.
### 10.2 `qa_327_reach`: the HUD text read (second commit)

What the 627 smoke showed on a loaded machine: three runs failed only on hold
finds that read `hud=''` while the world prompt showed `'✦  Hold to look'`
and every other field matched a passing item (`taken=true flag=true
pop_rise=0.400 hidden=true hold_frames 48-50`): run 1 failed 3 items
(`find-market-stall`, `find-words-shade`, `find-peaks-cairn`), run 2 failed 1
(`find-words-shade`), the clean run 3 failed none. The probe read
`game.hud.prompt_text` on the same physics frame the world prompt first
appeared, and the HUD text still trailed it under load. `prompt_ok` then
failed on an empty `hud_prompt`.

Change, in `godot/tools/qa/qa_327_reach.gd` only:
- `_walk_to_find` stores the old at-prompt read in `hud_first` (logged, not
  used), and after the walk stops reads the HUD text through
  `_read_hud_prompt`.
- The already-at-prompt ledge find (`find-falls-wind`) reads through the same
  helper.
- `_read_hud_prompt`: reads `game.hud.prompt_text` on each physics frame and
  returns it once it is non-empty and the same on 3 consecutive frames
  (`HUD_TEXT_STABLE_FRAMES`), cap 40 frames (`HUD_TEXT_WAIT_FRAMES`).
- The bar is unchanged: `prompt_ok` still needs a non-empty prompt and a
  non-empty HUD text; no gameplay field, check or bar changed.
- New log lines: `REACH327_HUD_READ at_prompt=… first=… text=… waited=…
  frames stable=3` per walked hold find, and `REACH327_HUD reads=…
  trailed_at_prompt=… waited_frames=… stable=3 cap=40` before the summary.

Proof: two `qa_327_reach` windowed runs started at the same time on the same
machine, so each loaded the other.

| run | result | time | hold finds: HUD read | `at_prompt` | `hud` in the item lines | `find-market-stall` |
|---|---|---|---|---|---|---|
| A | `QA qa_327_reach: 128 check(s), 0 failure(s)`, runner ok, exit 0 | 319 s | `reads=6 trailed_at_prompt=0 waited_frames=18`, 3 frames each | `'✦  Hold to look'` on all 6 | 6 hold finds `hud='✦  Hold to look'` (the other 120 item lines are 96 walk-in pickups + 24 elevated pickups, `hud=''` by design) | prompt `'✦  Hold to look'`, hud `'✦  Hold to look'`, hold 49 frames (0.80 s), taken |
| B | `QA qa_327_reach: 128 check(s), 0 failure(s)`, runner ok, exit 0 | 289 s | `reads=6 trailed_at_prompt=1 waited_frames=18`, 3 frames each | `''` on 1 (`find-cove-pool`), `'✦  Hold to look'` on the other 5 | same: 6 hold finds `hud='✦  Hold to look'` | prompt `'✦  Hold to look'`, hud `'✦  Hold to look'`, hold 49 frames (0.80 s), taken |

Run B caught the race once: `REACH327_HUD_READ at_prompt='' first='✦  Hold to
look' text='✦  Hold to look' waited=3 frames stable=3` for `find-cove-pool`.
The old code would have stored `hud=''` for that item and failed it; the
helper read the settled text after 3 frames. In run A the HUD text was
already there on the prompt frame for all 6 finds.

### 10.3 Not proven

- **No hand play, not on the ROG Ally.** The two loaded runs are the only
  stress proof: the race showed once in them, and the fix held; a slower
  machine, or a HUD text that takes longer than 40 frames, is not covered.
- The game was not changed, so the HUD text timing in play is unchanged; only
  the probe waits for it.
- The 627b run 1 of `qa_327_reach` failed differently: `taken=false` after a
  180-frame hold with prompt and hud shown. That symptom was not touched or
  diagnosed here, and run 3 of 627b plus both loaded runs above took every
  find.
- The `qa_372` re-pin was checked against the one built state (HEAD plus
  627b); it was not tested against a deliberately wrong collider.
