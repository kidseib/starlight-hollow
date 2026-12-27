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
