# Piece 744: the Grove hoop cage fix (743 audit must-fix 1) and the 742 record corrections

Tree: `C:\Users\error\freebuff\projects\StarlightHollow`, branch `godot-development`.
Start HEAD = origin = `13f928684ce63852e7d960d4778915d5d28f7adc`.
Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe` (`godot-alpha.11.129`).
VERSION is not bumped. Nothing was built or exported. No pin moved. No preset, bar,
threshold or test value was loosened. The only product change is in
`godot/world/roll_stand.gd` (collision only, same look).

## 1. What was wrong (743 audit)

`StandRing` in `roll_stand.gd` (piece 742) had 12 base-ring boxes around the ring at
(34.0, 0.368, -5.0). The 743 audit (`docs/qa/743-audit-742.md`,
`docs/qa/743/logs/cage-743.log`) showed that this made the ring a cage: an east
run-jump at take-off 2.6 m, 2.7 m and 3.0 m with a 4-frame delay lands inside the base
ring at flat 0.349 m, and from inside no walk or jump gets out (8 directions and a
400-frame hold end at flat 0.349..0.360 m). 3 of 16 take-offs landed inside; 10 of 16
cleared the whole ring to the far side (flat 3.269 m).

## 2. The fix chosen

**Cut the west half of the base ring: `StandRing` keeps 7 of the 12 base boxes
(`BASE_BOX_OPEN = [4, 5, 6, 7, 8]`, indices 120..240 deg, toward the nook). The 2 post
boxes and the 24 + 24 hoop boxes stay solid and unchanged.**

- The base band is open from 108.14 to 251.86 deg at its inner corners (143.72 deg;
  measured in the 745 audit from the inner corners of BaseBox3 and BaseBox9); the
  west post stands free in the opening.
- Why not remove all 12 base boxes: the hoop is 1.66 m above the ground and the child
  capsule is 1.48 m high, so with no base band a ground walk from the north, south or
  north-east passes straight under the hoop between the posts (the east walk still
  meets the east post). The walk-in stop would be lost. Cutting the west half keeps
  every walk-in stopped and stops the most pass-throughs: 7 of 12 base boxes stay solid.
- Why not a narrow opening: the east run lands on the west side of the axis (flat
  0.40 m) and walks west; the west post sits on that line. The opening has to reach far
  enough round the post (boxes 4 and 8 removed) that the child can walk and jump out
  beside the post: measured escape 8.94 m from the axis (section 3).
- Look: no mesh, material, transform or size change; the visible base ring, posts and
  hoop are untouched. Only `CollisionShape3D` children change.
- The 743 audit nit (two shapes named `PostShape`) is untouched (harmless).

Changed files:

- `godot/world/roll_stand.gd`: `BASE_BOX_OPEN := [4, 5, 6, 7, 8]`; `_ring_boxes` takes an
  optional `skip` list; the base-band call passes `BASE_BOX_OPEN`; comments updated.
- `godot/tools/qa/qa_742_solid_props.gd` (still the suite entry `solid_props742`, now
  80 checks): three new 744 checks in `_grove742`:
  1. east take-off scan: the audit's 16 cases (11 distances 2.0..3.6 m with W + Space
     from frame 0, 5 cases from 3.0 m with a jump delay of 0/4/8/12/16 frames), 150
     frames W held + 12 settle frames. `inside` is the audit's `flat < 0.58 m` bar.
     Each inside end is then walked + jumped out (NW, 135 deg, 140 frames); the check
     passes only when no inside landing is trapped.
  2. inside escape: placed at the ring centre, walk + jump 140 frames in 8 directions;
     `enclosed_end` = still inside the footprint (flat < 0.58), `escaped` = outside
     (flat > 1.00, on the ground). The check passes only when at least one direction
     leaves and the best end is beyond the ring.
  3. walk-in gap: for the four existing walk-in walks, gap = stop distance - 0.84
     (visible base ring outer) - 0.33 (capsule radius); the check requires the stop at
     1.0..1.30 m from the axis.
- `docs/qa/742-solid-props.md`: the 743 must-fix 2 corrections (section 12 points here).
- Stills, logs and scripts under `docs/qa/744/`.

## 3. Measurements (all logs in `docs/qa/744/logs/`)

### 3.1 East take-off scan (16 cases, `logs/probe_after.log`)

| Case | End flat from axis | Inside (flat < 0.58) | Follow-up NW walk+jump |
|---|---|---|---|
| dist 2.0 / 2.2 / 2.4 m | 1.170 | false | - |
| dist 2.5 m | 3.269 | false | - |
| **dist 2.6 m** | **0.404** | **true** | end flat 12.686 m, out |
| **dist 2.7 m** | **0.404** | **true** | end flat 12.676 m, out |
| dist 2.8 / 3.0 / 3.2 / 3.4 / 3.6 m | 3.269 / 3.269 / 3.269 / 3.270 / 3.269 | false | - |
| 3.0 m, delay 0 | 3.269 | false | - |
| **3.0 m, delay 4** | **0.404** | **true** | end flat 12.685 m, out |
| 3.0 m, delay 8 / 12 / 16 | 1.170 / 1.171 / 1.171 | false | - |

- **Inside count: 3 of 16 by the audit's flat < 0.58 measure; 0 trapped.** The three
  inside ends are pressed against the west post (post face at 0.75 m, capsule 0.33 -> flat
  0.42; measured end 0.404). The 140-frame NW follow-up leaves the ring to flat 12.68 m.
  The probe check is "no run that ends inside the base ring is trapped" and passes.
- **Why the inside count is not 0 while the posts and the hoop stay solid:** the 2.6 /
  2.7 m jumps cross the hoop's top edge at node y 2.18 m, ride over the hoop band and
  drop into the hole at flat 0.40 m (the base ring is not what makes them land there).
  With **all 12 base boxes removed** the same 2.6 m run still ends at flat 0.404 against
  the west post (measured, `build/744-run/diag_all.log`), so the audit's option "remove
  the 12 base-ring boxes" does not give 0 either. The only way to make the straight-west
  run pass 0.58 m is to remove the **west post** collider; that would break "keep the 2
  posts solid" and leave the visible west post walk-through. The west post was kept
  solid; the bind is stated here for the record.
- On the pre-744 tree (12 base boxes) the same probe check fails as it must:
  3 inside, 3 trapped, follow-ups end at flat 0.361..0.362
  (`logs/probe_pre744.log`).

### 3.2 Inside escape (8 directions from the ring centre, 140 frames W + jump)

| Direction | End flat | Enclosed end (flat < 0.58) | Escaped |
|---|---|---|---|
| 0 (east) | 0.350 | yes | no |
| 1 (NE) | 0.359 | yes | no |
| 2 (north) | 0.350 | yes | no |
| **3 (NW)** | **8.945** | no | **yes** |
| 4 (west) | 0.419 (west post) | yes | no |
| **5 (SW)** | **8.943** | no | **yes** |
| 6 (south) | 0.349 | yes | no |
| 7 (SE) | 0.360 | yes | no |

**2 of 8 directions walk and jump out to 8.94 m; the child is not enclosed; no end state
is a closed pocket** (from the inside ends the NW/ SW directions leave). Pre-744:
0 of 8 escape, best flat 0.361 m, trapped = true (`logs/probe_pre744.log`).

### 3.3 Walk-in (so the hoop and posts still stop the child)

| Walk | Stop from ring axis | Gap to the 0.84 m visible base ring |
|---|---|---|
| north (`hoop_n`) | 1.170 m | 0.000 m |
| south (`hoop_s`) | 1.185 m | 0.015 m |
| east (`hoop_e`) | 1.170 m | 0.000 m |
| north-east (`hoop_ne`) | 1.193 m | 0.023 m |

Hover 0.001 m on all four; the child ends on the ground (0.000 / 0.001 m above it).
`hoop_run_jump_220` is unchanged (blocked at 1.170, rise 1.750); `hoop_jump_hole`,
`hoop_land_unlit` and `hoop_land_lit`, the walk-past rows (0.5 / 1.5 m), the Falls and
Hollow checks and the camera sweeps are all unchanged and pass
(`logs/probe_after.log`).

### 3.4 Focused probes

| Probe | Checks | Failures | Time | Log |
|---|---|---|---|---|
| `qa_742_solid_props` (headless, state=after) | 80 | 0 | 164 s | `logs/probe_after.log` |
| `qa_742_solid_props` (pre-744 product tree) | 80 | 2 (the two new cage checks) | 164 s | `logs/probe_pre744.log` |
| `qa_roll_stand` (windowed 1280x720) | 116 | 0 | 172 s | `logs/roll_stand_744.log` |
| `qa_wind_lift` (headless) | 25 | 0 | 14 s | `logs/wind_lift_744.log` |
| 737 aim (headless via `run-737-probe.sh 737 after aim`) | see section 4 | | | `logs/aim737_744.log` |
| 738 camscan (headless via `run-738-probe.sh 738 after camscan`) | see section 4 | | | `logs/camscan738_744.log` |

### 3.5 Pins and draws (windowed, 1280x720, 1422x800 image, `logs/world731_744.log`)

probe_731 mode world tag=744 state=after:

| Pin | 739/740 + 742 pins | 744 |
|---|---|---|
| bodies_all (Hollow) | 199 | 199 |
| camera occluders | 122 | 122 |
| lights | 9 | 9 |
| shadow casters | 306 (Mesh 277, MultiMesh 6, Particles 6, Sprite 17) | 306 (same split) |
| moon solids | 6 | 6 (MoonSolid0..5) |
| dress batches | 3 (`HollowDressBatch0..2`) | 3, dress bodies / lights / shadow 0 / 0 / 0 |
| draws arrival / mid / observatory / wishing / path | 374 / 161 / 214 / 275 / 393 | 374 / 161 / 214 / 275 / 393 |

All pins and draws equal the 742 pins. `StandRing` stayed in `camera_ignored_solids`
(no new body, layer 1, Grove only). Node, surface, instance and triangle counts equal
the 742 record (328/342/4403/414701, 361/375/4436/465915, 328/342/4403/414701,
361/375/4436/465915, 348/362/4423/455923). No pin moved.

### 3.6 Stills (`docs/qa/744/`)

`hoop_before.png` (pre-744 tree, 12 base boxes) and `hoop_after.png` (744), same
first-person eye view face-on from beyond the ring on the trough axis, low-tide day;
`perch_before/after.png` and `seat_before/after.png` also taken. Both hoop stills were
viewed: the hoop, its two posts, the base ring, the trough and the nook are the same.
Numeric diff (`logs/still_diff.log`, `scripts/still_diff.gd`): hoop 1280x720, pixels
changed by more than 13/255 = 2513 (0.273 %), mean absolute difference 0.00071, max
231/255; perch 6482 (0.703 %), seat 1405 (0.152 %). The changed pixels are the same
kind as the 742 pairs: animation (wind rings, bee, flutter, cloud drift). No mesh or
material changed.

## 4. 737 aim and 738 camscan on the 744 tree

- **737 aim** (`logs/aim737_744.log`, headless via `run-737-probe.sh 737 after aim`):
  26 checks, 0 failures, 236 s, exit 0. 322 `QA737 aim state=` lines, 307 `fired=true`
  and 15 not fired (the log also has 6 control lines with `fired=true`, 313 lines
total). 321 of the 322 aim-state lines are byte-identical to
  `docs/qa/742/logs/aim737_after.log`; the one difference is one extra
  `honey-something-under-the-ground...` ambient line in the `lines=[...]` list of
  `stand=far_outside point=moon_nw` (an ambient bark, not an aim result: `fired=true`,
  `moon_line=true`, `cooldown=7.93` and the `current=` node are equal).
- **738 camscan** (`logs/camscan738_744.log`, headless via `run-738-probe.sh 738 after
  camscan`): 5 checks, 0 failures, 243 s, exit 0. Every number equals the 742 after log:
  `total=108864 after: cam_inside=0 stone_between=0 reachable_between=0
  reachable_low_between=0 cam_sphere_touch=4861 cam_within_5cm_of_surface=246
  cam_min_clear=0.003 cam_mean_clear=3.730`; `pullin_where_old_cam_clear=585` only
  `ray_body:MoonSolid0..5` and `ray_foot_rim:Moon0..5`; `cut_sum=319.00 cut_max=1.349 m`.
  The 3 base boxes removed from `StandRing` did not change the moon-stone camera.

## 5. Full suite from a clean clone

`docs/qa/744/scripts/gate-744.sh`: fresh `git clone --shared` of the pushed commit
`260f5e3c7dc6e7f2509519f18ba2ce79f32fc371` into
`C:/Users/error/freebuff/build/744-suite-clone` (clone HEAD = expected HEAD; tracked tree
clean), imported headless once, tracked files restored (`git checkout -f -- .`), then
`godot/tools/qa/run_suite.sh` with `GODOT=<console exe>` and
`QA_LOG_DIR=<clone>/godot/build/qa/744-suite`.

Result (`logs/suite-summary.txt`, `logs/suite-console.log`, `logs/suite-status-*.txt`):
- exit code **0**, verdict **SUITE PASSED**, `tree=clean`,
  `commit=260f5e3c7dc6e7f2509519f18ba2ce79f32fc371`
- **entries=128** (128 `ok`, 0 `FAIL`), **pass-lines=5426, fail-lines=0** (the 742 run
  had 5420 pass lines; `solid_props742` grew from 74 to 80 checks, +6)
- **wall time 3337 s (55 min 37 s)**, 2027-01-01 23:59:51 UTC to 2027-01-02 00:57:31 UTC
- `solid_props742`: 80 checks, 0 failures, 164 s (`logs/suite-solid_props742.log`);
  `hoop_scan_e summary inside_landings=3 of 16 trapped=0 free_inside=3`;
  `hoop_escape summary escape_dirs=2 of 8 best_flat=8.945 end_states_inside=6
  trapped=false`.
- `roll_stand`: 116 checks, 0 failures, 162 s (`logs/suite-roll_stand.log`);
  `wind_lift`: 25 checks, 0 failures, 14 s (`logs/suite-wind_lift.log`).
- clone status before and after the suite: empty (tracked tree clean).

## 6. Not fixed / not proven

- The east take-off inside count is 3 of 16 by the audit's flat < 0.58 measure (not 0)
  while the west post stays solid; 0 are trapped (section 3.1). A count of 0 needs the
  west post collider removed (product decision not taken here).
- The other 742 "not fixed" items stand (Perch west bar walk-through, vane head not
  collided, hoop landing by drop only, pre-existing walk-through props listed in
  `docs/qa/742-solid-props.md` section 11).
- The take-off scan and escape test use the probe's synthetic key events in headless
  runs; no hand-played windowed session was made.
- Frame time / performance with the new colliders was not measured.

## 7. Known findings (745 audit, commit `9bbecb0`)

- **Decision on inside = 0: the 3 inside take-offs are accepted.** The 745 audit
  (`docs/qa/745-audit.md`, commit `9bbecb0`) confirmed the 16-case east scan: 3 ends
  inside the footprint (flat 0.404 m, against the west post), each escapes in 2 of 8
  directions (NW 8.945 m, SW 8.943 m) and the 400-frame hold also leaves; trapped 0.
  Inside = 0 would need the west post collider removed, which breaks the brief's
  "keep both posts solid": the 745 diagnostic with the west post collider removed
  reads inside 0 of 16 (the three runs end on ground at flat 1.100 m) while the
  visible west post becomes walk-through. So the 3 landings that all escape are
  accepted and the west post stays solid.
- **Nook gate corner snag (non-blocking, pre-existing).** In the 745 wider trap
  search (196 cases, 31 escape tests, 0 enclosed) 1 of 7 run-jump attempts after 744
  (run-jump from 292.5 deg, 3.0 m, delay 4) wedged on the top corner of the
  pre-existing nook gate at `(32.88, 0.82, -5.56)`, 0.555 m above ground; the gate
  collider (`GateBody`, piece 688) is not touched by 742/744 and is 1.25 m from the
  ring. She was freed by held input along the gate (2 of 8 held directions), and
  6 of 6 repeats after 744 and 6 of 6 before 744 landed normally on the ground
  (after: flat 1.129; before: flat 1.189). Never enclosed; recorded for a later
  piece.
