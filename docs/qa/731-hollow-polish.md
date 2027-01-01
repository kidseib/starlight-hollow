# Piece 731 - Lantern Hollow polish and record doc fixes

Date: 2027-01-01 (UTC). Branch `godot-development`. Start HEAD `2eaf33cf` = `origin/godot-development`
(piece 730 audit record). Product commit **`65079addb5c5b4b6c9db2536d97b5d07663fe7bb`** (Hollow only,
3 files: `godot/world/adventure/island_runtime.gd` +37/-3, `godot/player/explorer.gd` +58/-0,
`godot/world/zap_target.gd` +5). Docs commit: the commit that carries this record and the
Part B doc fixes (section 9).

This piece has two parts: four product fixes in Lantern Hollow (Part A) and record fixes in the
727 and 729 records (Part B). No `VERSION` change, no preset, build or bar change, no test or
script bar moved. Every other zone is byte-identical.

## 1. Part A - before numbers (clean `2eaf33c`)

Logs: `docs/qa/731/logs/before-{fixes,walks,aim,world,stills}.log`.
`before-fixes.log` was taken on a clean worktree clone at `2eaf33c`; `before-walks`, `before-aim`,
`before-world` and `before-stills` were taken on the main tree before any edit.

- Dress: 38 pieces in `HollowDress727`, `moon_solids=0`, dress group bodies 0, lights 0,
  shadow 0, 3 visible material instances shared with the court.
- Moon stones `Moon0..5`: bottom gap to ground **-0.058 .. -0.060 m** (sunk into the grass, no
  foot); `moonhit` at 0.12 m and 1.00 m above ground returned **none** for all six.
- Flags `Flag0..2`: 1.5 x 0.08 x 0.9 box, top **+0.085 m** above ground.
- Court `Glow0..5`: bottom **+0.280 m** above the grass (centre 0.40 m).
- Aim: target box 4.6 m, scale 1.35 (= 6.21 m, half-extent 3.105 m), layer 2, aim mask 3,
  reach 16.00 m. On the 8 stands x 2 views (third person, first person):
  - **Passed (6 of 16):** `walked_stand` third + first, `arc230` third + first, `far_outside`
    third + first (`wonder_fired=true`, line `hollow-wonder-moon`).
  - **Failed (10 of 16, eye inside the box):** `arc150`, `arc170`, `arc190`, `arc210` and
    `lane_north`, each third + first. Distances to target 2.32-3.66 m, all under the 3.105 m
    half-extent in the box frame.
  - Note: the 731 brief listed the passing angles as 150-210 and the north lane as working.
    On this tree it was the other way round: 150-210 (inner arc) and the north lane failed;
    230, the walk-in stand and far outside passed. The numbers above are measured.
- `far_outside` before: third person camera-centre distance 9.14 m, `aim_len` 5.36 m; first
  person `aim_len` 16.00 m.

Injected walks before (child feet capsule, 320-480 frames; `inside_foot_frames` counts frames
with a foot inside a watched piece, `min_foot` is the minimum foot clearance, negative = clip):

| walk | reached | `inside_foot_frames` | min foot / axis |
| --- | --- | --- | --- |
| `through_Moon0..5` | true (all 6) | 7 / 9 / 9 / 8 / 6 / 8 | min_foot -2.32 (Moon5 diag), min_axis 0.07 / 0.05 / 0.07 / 0.05 / 0.07 / 0.05 |
| `flag_centres_line` | true | **45** | Flag0 -0.065, Flag1 -0.065, Flag2 -0.069 |
| `flag_line_to_apron` | true | **23** | Flag1 -0.067, Flag2 -0.070 |
| `lane_to_first_flag` | true | **6** | Flag0 -0.064 |
| `obs_approach_probe` | true | **30** | Flag0 -0.065, Flag1 -0.065, Flag2 -0.068 |
| `arrival_lane_to_bell`, `lane_north_to_obs`, `wish_court_*` | true | 0 | - |
| `northwest_diag_to_obs` | false (apron) | 1 (Moon5) | -2.322, blocked before by the apron |
| `northeast_diag_to_obs` | false (apron) | 0 | - |

World before (`before-world.log`, Windows D3D12): `bodies_all=192`, `camera_occ=122`,
`lights=9`, `shadow_casters=306` (`MeshInstance3D` 277, `MultiMeshInstance3D` 6,
`CPUParticles3D` 6, `Sprite3D` 17), dress batches 3 (`HollowDressBatch0..2`), dress bodies 0.

## 2. Part A - what changed and why (decisions)

All in `godot/world/adventure/island_runtime.gd` (`_add_hollow_dress_727`, `_add_landmark`),
`godot/player/explorer.gd` and `godot/world/zap_target.gd`. Hollow only.

1. **Moon stones solid, with feet.** In `_add_hollow_dress_727`, for each moon stone:
   - a low 7-sided collar foot `MoonFoot0..5`, radius `moon_r + 0.14`, height 0.24 m, centre at
     ground + 0.12 m, in the same stone material, `cast_shadow` OFF. It merges into the
     existing base batch (`HollowDressBatch1`), so draws and materials do not change.
   - a `StaticBody3D` named `MoonSolid0..5` (layer 1, mask 0) with a `CylinderShape3D` radius
     `moon_r + 0.16` (0.54-0.66 m; the visible stone radius is 0.38-0.50 m), height = stone
     height (2.2-3.0 m), bottom on the ground. The six bodies sit in a new sibling group
     `HollowMoonSolids731` under the island, **not** inside `HollowDress727`, so the 727 dress
     count `bodies=0` stays true.
   - Decision: the stones stay where they are (off the walk lane already). The collider is a
     cylinder with 0.16 m margin so a child slides around the visible stone, not through it.
   - Declared cost: **+6 StaticBody3D (192 -> 198), +6 CollisionShape3D, +504 triangles in
     every Hollow view, +504 prims in 4 views and 0 in the wishing view.** Draws, nodes,
     surfaces, instances, materials, material keys, lights and shadow casters unchanged.
2. **Flags flush, not moved.** `Flag0..2` keep their position and yaw, now 2 cm thick
   (1.5 x 0.02 x 0.9) with centre at `_ground_at(f.x, f.y) - 0.006`, so the top sits
   **+0.004 m** above the ground at the centre (was +0.085 m). The flags follow the terrain:
   terrain minus top across each slab is Flag0 -0.005..-0.003, Flag1 -0.006..+0.002,
   Flag2 -0.010..+0.014 m (so at worst 1.0 cm proud and 1.4 cm buried over its length; the
   top at the centre stays at +0.4 cm). Decision: thin and sink, do not move. It keeps the
   flag path from the lane to the apron and the court composition, and it is one line cheaper
   than rerouting a walk lane.
3. **Court glow orbs raised, not dropped.** `Glow0..5` centre moves from ground + 0.40 m to
   ground + **0.80 m**: bottom **+0.680 m** above grass, **+0.540 m** above the kerb top
   (kerb top +0.14 m). Decision: every glow orb stands directly above a kerb stone
   (`Glow0` at `(7.30, 8.70)` = `Kerb0`, etc.), so dropping it onto the grass would put it
   inside the kerb mesh. Raised, it reads as a light hovering above the stone. No change to
   its material, size, count, lights (0) or shadow (0).
4. **Moon aim from inside the target box.** The box is **not** shrunk; reach stays 16.00 m,
   outside behaviour is unchanged. `ZapTarget` gains `var inside_reachable := false` (stock
   `false`; `_add_landmark` sets it only when `kind == "moon"`). In `explorer.gd`:
   - normal aim ray still runs first, unchanged;
   - if the normal ray finds no target and the target is `inside_reachable`, third person
     uses the unblocked camera-ray collider (`cam_raw_col`) or, when the raw camera ray is
     empty, a point query at the child's head; first person uses a point query at the camera
     eye. A point query inside the box returns the target body. Only the moon opts in, so no
     other target gains an inside hit.
   - no other behaviour changed: the outside ray, `aim_mask`, layer, reach and wonder line
     are untouched.

## 3. Part A - after numbers (this tree, `65079ad`)

Logs: `docs/qa/731/logs/after-{fixes,walks,aim,world,stills}.log`.

- Dress: **44 pieces** (38 + 6 `MoonFoot`), `moon_solids=6`, dress group bodies 0, lights 0,
  shadow 0, 3 visible material instances (unchanged).
- `MoonFoot0..5`: bottom gap **+0.002 / 0.000 / +0.001 / 0.000 / -0.000 / -0.000 m**,
  top **+0.240 .. +0.242 m**.
- `MoonSolid0..5`: radius 0.56 / 0.62 / 0.66 / 0.60 / 0.54 / 0.58 m, height 2.20 / 2.70 /
  3.00 / 2.60 / 2.20 / 2.40 m, bottom gap 0.000 m, layer 1 mask 0. `moonhit` at 0.12 m and
  1.00 m now hits `MoonSolidN<HollowMoonSolids731>` for all six; axis edge 0.58 / 0.64 /
  0.67 / 0.59 / 0.52 / 0.56 m.
- `Flag0..2`: size y 0.02, bottom gap -0.016, top **+0.004** (was +0.085).
- `Glow0..5`: bottom **+0.680** above ground (was +0.280), +0.540 above the kerb top.
- Flag spacing (measured `flagspace`): Flag2 centre `(5.50, 23.95)` is **1.45 m north** of the
  hourglass centre `(5.80, 22.50)`, **1.481 m centre to centre**; its nearest rotated slab
  edge is **0.923 m** from the hourglass centre. (The 728 audit and the brief said 1.45 m
  centre to centre; 1.45 m is the north offset, centre to centre is 1.48 m.)

Injected walks after:

| walk | reached | `inside_foot_frames` | min clearance |
| --- | --- | --- | --- |
| `through_Moon0..5` | false (all 6; slid around) | **0** (all 6) | min_axis 0.90 / 0.97 / 0.97 / 0.92 / 0.85 / 0.89; stone_clear +0.50 / +0.51 / +0.47 / +0.48 / +0.47 / +0.47; cap_clear +0.17 / +0.18 / +0.14 / +0.15 / +0.14 / +0.14 |
| `flag_centres_line` | true | **0** | min_foot +0.016 / +0.016 / +0.012 |
| `flag_line_to_apron` | true | **0** | min_foot +0.014 / +0.011 (Flag1 / Flag2) |
| `lane_to_first_flag` | true | **0** | min_foot +0.017 |
| `obs_approach_probe` | true | **0** | min_foot +0.016 / +0.016 / +0.013 |
| `arrival_lane_to_bell`, `lane_north_to_obs`, `wish_court_*` | true | 0 | clear |
| `northwest_diag_to_obs` | false (apron, same as before) | 0 | Moon5 min_h 0.36, MoonFoot5 0.18 |
| `northeast_diag_to_obs` | false (apron, same as before) | 0 | clear |

- The child no longer passes through any moon stone: every through-stone walk now ends off
  the straight line (slid round the collider) with 0 inside-foot frames and at least 0.47 m
  of stone clearance (0.14 m cap clearance). The feet cross the flags with 0 inside-foot
  frames and at least +1.1 cm clearance.

Aim after (16 of 16 probes fired, line `hollow-wonder-moon`):

- `arc150`, `arc170`, `arc190`, `arc210`, `lane_north` now fire in third and first person.
  Inside the box the normal ray still returns none; `current_target` is null, `in_reach` is
  the moon target, `wonder_fired=true`. Third person `aim_len` 0.01 / 1.73 / 1.75 / 1.74 /
  0.01 m; first person 16.00 m.
- `walked_stand` third (cam distance 4.51, aim_len 1.77), `arc230` third (4.06, 1.74),
  `far_outside` third (9.14, 5.36) and `far_outside_fp` (16.00): **identical to before**.
- `lane_north` third: the chase camera now sits at `(10.67, 0.11, 27.81)` with an 11.1 degree
  angle, because the new solid moon stones push the camera; the probe still fires.

World after (`after-world.log`, Windows D3D12):

| count | before | after | delta |
| --- | ---: | ---: | --- |
| `StaticBody3D` total | 192 | **198** | +6 `MoonSolid0..5` (declared) |
| camera occluders | 122 | 122 | 0 |
| lights | 9 | 9 | 0 |
| shadow casters | 306 | 306 | 0 |
| moon solids | 0 | 6 | +6 (declared) |
| dress batches | 3 | 3 | 0 |
| dress bodies / lights / shadow | 0 / 0 / 0 | 0 / 0 / 0 | 0 |

Hollow views (`dress-on`, day `low-tide`), before -> after:

| view | draws | tris | prims |
| --- | --- | --- | --- |
| hollow-arrival | 374.0 -> 374.0 | 413189 -> 413693 | 322823 -> 323327 |
| hollow-mid | 161.0 -> 161.0 | 464403 -> 464907 | 267932 -> 268436 |
| hollow-observatory | 214.0 -> 214.0 | 413189 -> 413693 | 287650 -> 288154 |
| hollow-wishing | 275.0 -> 275.0 | 464403 -> 464907 | 294924 -> 294924 |
| hollow-path | 393.0 -> 393.0 | 454411 -> 454915 | 359905 -> 360409 |

Nodes, surfaces, instances, materials, material keys and `frame_draws` are identical in all
five views. The dress-on minus dress-off draw difference holds in the ON counts only: the
dress-on draws are identical in all five views (374/161/214/275/393) and the dress batch
count stays 3, while the off-frame averages can jitter (the 732 audit read 210.2 vs 211.0 at
observatory from sampling noise). Only the declared +504 tris and prims of the six collar
feet changed.

## 4. Focused checks

- `tests/slice_smoke.gd`: exit 0, **20 PASS / 0 FAIL**, `Slice smoke: 0 failure(s)`.
  Log `docs/qa/731/logs/focused-slice.log`.
- `tools/qa/qa_445_look_cuts_3.gd`: exit 0, **28 PASS / 0 FAIL**. Hollow scatter stays at the
  pin floors: grass 3011, flowers 414/414, shrubs 9, rocks 18, mushrooms 7/7, petals 43,
  blossoms 3, fireflies 11; material instances 195; lights path 5 / lanterns 4 / bells 3.
  Log `docs/qa/731/logs/focused-look_cuts_3.log`.
- Collider and draw counts in Hollow views: section 3 table and `after-world.log`.

## 5. Stills (`docs/qa/731/{before,after}/`)

16 PNG, 1280x720 RGB 8-bit, day = `low-tide`, noon = `green-noon`, play distance, HUD hidden.
Each name is `731-<before|after>-fix<N>-<tag>-<day|noon>.png`. I viewed downscaled copies of
all 16 (640 px wide JPEG previews).

| fix | what the eye should notice |
| --- | --- |
| 1 moon stones | each tall purple stone now stands in a low wider stone collar on the grass instead of meeting the grass with a bare edge |
| 2 flags | the pale flag slabs down the lane now read as thin flush slabs, not as slightly proud blocks |
| 3 glow orbs | the orb over its kerb stone sits clearly higher, at about knee-to-waist height over the slab, not just above the grass |
| 4 aim | visually unchanged: the same dome, moon and target framing; the moon stones around it show their new collars. The fix is in the aim rule, not the picture |

Limits: these are scripted stills from the running game, not a playtest. Read the difference
between the before and after frame of the same tag and hour; the aim view is visually
unchanged apart from the stone collars.

## 6. Seat frame time - 3 runs

`docs/qa/731/scripts/cost-731.sh`, same command as `cost-730.sh`: `qa_roll_stand` (windowed
1280x720 D3D12), alone on the GPU, clean worktree clone at `65079ad` (version
`godot-alpha.11.127`, tracked dirty 0), fresh data root and out dir per run. No ceiling or
bar raised.

| run | `after_mean_ms` | against 16.66 / 16.66 / 16.67 | p95 | max | `over_22_2` | frames | PASS/FAIL | sec |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | **16.72** | +0.06 | 17.05 | 17.90 | 0 | 194 | 116 / 0 | 194 |
| 2 | **16.74** | +0.08 | 17.25 | 18.64 | 0 | 194 | 116 / 0 | 222 |
| 3 | **16.72** | +0.05 | 17.32 | 18.05 | 0 | 195 | 116 / 0 | 230 |

- Each run: exit 0, `ROLL688 mesh draws=9 tris=1460 materials=3`, `vsync_off=1`,
  `before_mean_ms` 16.54 / 16.60 / 16.57, `lit_frame_ms` 16.90 / 16.44 / 17.11.
- Against the 16.66 / 16.66 / 16.67 reference the three means are **+0.06 / +0.08 / +0.05 ms**
  (about 0.3-0.5 %). This is a little above the reference on all three runs, so it is not
  claimed as zero: the runs pass all 116 checks and `over_22_2=0`, and the difference is
  small, but it is not identical to the 730 runs (16.66 / 16.66 / 16.67). The 725 baseline
  was 16.68 / 16.68 / 16.67. The dress changes add 504 tris and 6 static bodies and no draw;
  this measurement cannot tell a real +0.06 ms from run-to-run desktop noise.
- Logs: `docs/qa/731/logs/seat-{1,2,3}.log`, `seat-summary.txt`.

## 7. What is proven and what is not

**Proven on this tree (my own runs):**

- Every changed piece measured before and after: moon stones solid with feet and colliders,
  flags flush with feet clear, glow orbs raised, moon zap fires from every probed stand in
  third and first person, outside aim unchanged.
- Hollow scatter stays at the 445 pin floors (`look_cuts_3` 28/0); smoke 20/0.
- Draw, collider, light, shadow and material counts in Hollow views as in section 3; only
  the declared +6 bodies, +504 tris and +504 prims (4 views) changed.
- 3 seat runs at 16.72 / 16.74 / 16.72 ms against 16.66 / 16.66 / 16.67 ms (see section 6).
- Full suite on the clean clone at `65079ad`: section 8.

**Not proven / not done:**

- No human play, no gamepad, no handheld (ROG Ally) test.
- No export, no build made; the Desktop and build folders were not touched.
- The aim fix is proved by the probe's simulated aim path and fired wonder line, not by a
  human hand on the mouse.
- The 729 pack probe (`docs/qa/729/scripts/probe_729_pack.gd`) was not re-run: it is a 729
  snapshot and asserts `bodies_all == 192`, which is 198 after 731. Its headless check label
  was corrected (Part B), no bar changed.
- No pixel-level play-distance judgement of the new feet, flags and orbs beyond the stills
  and the proxy numbers (gap, size, clearance).

## 8. Full suite on this tree

Run command: `GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
QA_LOG_DIR=<clone>/godot/build/qa/731-suite bash godot/tools/qa/run_suite.sh`, on a linked worktree
clone at `65079addb5c5b4b6c9db2536d97b5d07663fe7bb` (detached, version `godot-alpha.11.127`),
fresh `--import` (exit 0), no `--fast`.

- Ran **2027-01-01 01:56:11 UTC - 02:57:33 UTC** (61 min 22 s). Tracked tree clean before and
after (`suite-start.txt` / `suite-end.txt`: `tracked_status=[]` at the same commit). The 23
untracked `.uid` files written by `--import` stay untracked (the same kind of pre-existing
untracked `.uid` files the main tree carries), so the suite summary's `tree=dirty` line comes
from those untracked files only; no tracked file was modified.

```
suite run 2027-01-01 02:57:33 UTC
commit=65079addb5c5b4b6c9db2536d97b5d07663fe7bb
tree=dirty
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Console: **127 `ok` lines, 0 `FAIL`**, `SUITE PASSED`, `SUITE_EXIT=0`. Same entry count and
pass-line count as the 730 baseline (127 / 5346 / 0).
- `speech_gaps`: passed inside the suite (`12 check(s), 0 failure(s), 19 s`) - no flake, no
rerun needed. `look_cuts_3` ok. The pack `clear=4/4` check is not part of this suite.
- The suite's own `roll_stand` entry read `COST688 frames_seat frames=195 vsync_off=1
  before_mean_ms=16.57 lit_frame_ms=16.53 after_mean_ms=16.73 p95_ms=17.15 max_ms=18.19
  over_22_2=0`.
- Kept: `docs/qa/731/logs/suite-summary.txt`, `suite-console.txt` (the raw console; its first
  line is the shell profile's stray `p11-kit` message, as in 730), `suite-start.txt`,
  `suite-end.txt`, and all 127 entry logs plus the summary in `docs/qa/731/suite/`.
  The run folder inside the clone (`godot/build/qa/731-suite`) is not committed.

## 9. Part B - record docs fixed

Only record files were edited. No product code, test, pin or bar changed. Where a number could
not be supported, it was removed and replaced by what is known.

**727 (`docs/qa/727-hollow-open-up.md`, `docs/qa/727/logs/SHA256SUMS.txt`):**

- Intro script list: added `finalize-727.sh` (8 scripts, not 7).
- 436 history: stated that the 436 review (r46) is not in the tree, so its column and the 436
  reference in section 7 cannot be checked from the tree; what can be checked is the live
  column and the 727 column. No claim rewritten.
- "4 puzzles, 3 friends" -> "3 puzzles, 2 friends".
- Flag spacing: "passes 1.5 m north of the hourglass" -> Flag2 centre 1.45 m north of the
  hourglass centre `(5.80, 22.50)`, 1.48 m centre to centre, nearest rotated slab edge
  0.92 m from the hourglass centre.
- `merge_group` intermediate run: removed the unlogged "122 -> 125, 192 -> 195" numbers and
  said no kept log records that run; final counts 122 occluders and 192 `StaticBody3D`.
- Ground pass: stated that it excludes the 12 orbs by name (6 court `Glow` orbs, bottom
  0.28 m above grass at the time; 6 `GlowMoon` caps on stone tops 2.07-2.87 m), and that the
  26 counted dress meshes are aprons, moon stones, flags and kerbs.
- Focused set: replaced "identical except wall seconds" with: exit codes and PASS/FAIL columns
  identical; the logs differ in `look_cuts_3` scatter counts and material keys (172 -> 173),
  and `crown_density` `compile_ms` (4 vs 8).
- Suite start: "11:44 UTC" -> "11:44 PST (19:44 UTC)" (the log line itself stays
  `2026-12-31 20:36:53 UTC`).
- `logs/SHA256SUMS.txt`: stale hash for `finalize-727-status.txt` replaced with
  `26f0c8634c37907433d3e7a3bdf69436f1aff55d9ea645b07a307076e2869c95`; `sha256sum -c` now
  exit 0, 63 OK, 0 failed.
- 727 historical statements about the 727 state (dress non-solid, 38 pieces) were left as
  727 history; 731 changes are recorded here, not rewritten into the 727 record.

**729 (`docs/qa/729-build-11.127.md`, `docs/qa/729/BUILD-NOTES.md`,
`docs/qa/729/logs/seal-console.log`, `docs/qa/729/scripts/probe_729_pack.gd`):**

- Section 2 and BUILD-NOTES diff numbers: `+179 lines` / `+25/-13` -> `+176/-3` and
  `+15/-10` (`git diff --numstat 5a86779..6326d44 -- . ':(exclude)docs'`, 2 files, 191
  insertions, 13 deletions).
- Loading-order note: removed the unreproducible 184 / 114 / 299 claim; both orders read
  192 / 122 / 9 and 306 windowed (391 headless) at t0 and 4 s later and pass every windowed
  check.
- Headless shadow explanation completed: headless 391 = `MeshInstance3D` 334,
  `MultiMeshInstance3D` 6, `CPUParticles3D` 10, `Sprite3D` 41; windowed 306 = 277 / 6 / 6 /
  17. MultiMesh is 6 in both; the 85 extra are nodes the windowed run hides. The windowed
  check still keeps 306 exactly.
- `seal-console.log`: not refreshed, it shows the first seal run (`files=25
  bytes=208970811 sums=24`). Appended a clearly marked 731 note with the final totals (25
  files, 208,970,829 bytes, 24 sums, 24 OK both places, `diff -rq` 0); the record section 9
  now says the log is the first run and that the kept `docs/qa/729/logs/SHA256SUMS.txt` is
  the build-folder manifest (run `sha256sum -c` from the build folder, not `logs/`).
- Shipped-copy wording: "has no section 9" -> the pre-final draft (202 lines vs 249) has the
  section 9 heading with the placeholder line instead of sections 9-10.
- Stamp path: `build/StarlightHollow-11.127-2026-12-31` ->
  `C:\Users\error\freebuff\build\StarlightHollow-11.127-2026-12-31` (record section 4 and 9,
  BUILD-NOTES line 3).
- Probe label: "match 727 headless (bodies 192, occluders 122, lights 9)" ->
  "match 727 (bodies 192, occluders 122, lights 9; headless)". Wording only; probe not re-run.

## 10. Logs kept in `docs/qa/731/`

- `logs/before-{fixes,walks,aim,world,stills}.log`, `logs/after-{fixes,walks,aim,world,stills}.log`
- `logs/focused-slice.log`, `logs/focused-look_cuts_3.log`
- `logs/seat-{1,2,3}.log`, `logs/seat-summary.txt`
- `logs/suite-summary.txt`, `logs/suite-console.txt`, `logs/suite-start.txt`, `logs/suite-end.txt`, `suite/` (127 entry logs + summary)
- `scripts/probe_731.gd`, `scripts/cost-731.sh`
- Stills: `before/` 8 PNG, `after/` 8 PNG
