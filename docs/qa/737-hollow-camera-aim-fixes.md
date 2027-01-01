# Piece 737 - Hollow moon aim gate and chase camera stone sightline (11.128, no build)

- Date: 2027-01-01 (UTC).
- Repo: `C:\Users\error\freebuff\projects\StarlightHollow`, branch `godot-development`.
- Start HEAD: `5ca9952` (= `origin/godot-development`, 736 audit commit), tracked tree clean.
- Product commit: `e051f47` (3 files: `godot/player/explorer.gd`, `godot/world/adventure/island_runtime.gd`, `godot/world/adventure/landmark_art.gd`; +158 / -24).
- `godot/VERSION` = `godot-alpha.11.128`, unchanged. No preset, export, build, bar, pin or ceiling changed. No existing probe or check was edited.
- Scope: the two must-fixes from `docs/736-audit-735.md`, plus the four record low items in `docs/qa/735-hollow-read-fixes.md` (corrected in that file).
- Before tree: `git archive 5ca9952 godot` extracted at `C:/Users/error/freebuff/build/737-before` and imported headless (`logs/before-import.log`, rc 0). All "before" logs below were captured on that tree with the same probe and the same `--state before` switch (`docs/qa/737/scripts/run-737-probe.sh`), so before and after differ only by `e051f47`. The 737 aim, camera and camscan logs ran with merge **off** (`merge=off` in each header); the normal merge-on game numbers from the 738 audit are stated beside them in sections 2 and 3.

## 1. What changed and why

### 1a. First-person moon aim from inside the box (736 must-fix 1)

Old (735, `5ca9952`): `_faces_inside_target()` (`godot/player/explorer.gd` 2044-2048) tested the camera forward against the direction to the target box centre `(10.00, 1.65, 24.08)` with a 20 degree cone, and the first-person path only called `_inside_zap_target()` when no other target was under the reticle. The visible moon orb is at `(10.00, 1.46, 23.00)`, so the lower rim, sides and ring orbs were 20-43 degrees off the box-centre ray and did not fire; a lower ring orb in front of the Hourglass box lost to the Hourglass.

New (`e051f47`):
- `godot/world/adventure/landmark_art.gd` 442-453 (`_moon`): after building the moon orb and the seven ring orbs (`for i in 7`; 737's own log reads `ring_orbs=7`; 738's geom mode: 7 visible orbs, worst difference 0.0000 m), the moon landmark stores its real visible face as metadata: `wonder_face_centre = Vector3(0, 2.30, 0)`, `wonder_face_radius = 1.26` (the visible moon orb radius), and `wonder_face_orbs = [{at, radius}]` from the actual orb nodes (world position in landmark space, radius 0.12). Metadata is on the moon landmark, so the gate still finds the visible face when StaticBatch hides the source orb nodes (merge on in play). Only the moon kind is touched.
- `godot/player/explorer.gd` 390-397: `INSIDE_FACING_COS := 0.9396926` is kept only as the fallback cone when a landmark has no `wonder_face_*` metadata; `INSIDE_FACE_MARGIN := 0.05` is the visible-surface margin.
- `godot/player/explorer.gd` 2067-2123: `_faces_inside_target()` now returns `_inside_visible_distance(...) >= 0.0` when the metadata exists. `_inside_visible_distance()` transforms the moon sphere (radius `1.26 * scale + 0.05`) and every ring orb sphere (radius `0.12 * scale + 0.05`) into world space and takes the nearest ray hit along the camera forward; `_ray_sphere_distance()` returns the front-surface distance, or -1 when the ray misses or **starts inside** the sphere (so a third-person camera sitting inside the moon orb is not a view of the outside face).
- `godot/player/explorer.gd` 1397-1413: new first-person inside-box block. In first person, when the eye is inside the `inside_reachable` target and the forward ray faces the visible moon or a ring orb, the moon is taken even if another target is under the reticle, provided the visible moon/ring surface distance is nearer than `aim.get_collision_point()` (minus 0.01 m). A target in front of the visible moon still keeps the shot. The third-person `cam_ray_empty` path (1390-1396) is unchanged.
- `godot/player/explorer.gd` 2038-2057: `_inside_zap_target()` unchanged in behaviour (still a point query on mask 2, `inside_reachable` only) and still returns only when `_faces_inside_target()` is true.

### 1b. Chase camera in front of moon stones and sized stone solids (736 must-fix 2)

Old (735, `5ca9952`): the six `MoonSolid0..5` bodies were in `camera_ignored_solids` and excluded from both the chase arm cast and the eye push. With the full 4.47 m arm, a stone could sit between the camera and the child. Each `MoonSolid` also had one cylinder collider of radius `moon_radii[i] + 0.16` (and 6 cm taller than the mesh), so the `lane_north` third-person aim ray at the moon top hit the collar.

New (`e051f47`):
- `godot/world/adventure/island_runtime.gd` 750 (`_add_hollow_dress_727`, Hollow only; moon-stone block 771-825 at `e051f47`): each `MoonSolid` body now has two shapes: `StoneShape` (radius `moon_radii[i]`, height `h`, at `(0, -0.06, 0)`, matching the visible stone mesh) and `FootShape` (radius `moon_radii[i] + 0.14`, height `0.24`, at `(0, 0.12 - h * 0.5, 0)`, the foot band that still holds the feet). The body stays in `camera_ignored_solids`; still 6 bodies, now 12 shapes (declared below).
- `godot/player/explorer.gd` 2314-2316 and 2395-2418: `_update_chase_camera()` keeps the 735 arm cast with `_camera_exclude()` (so the arm stays long where 735 fixed it and beside stones), then calls `chase_camera_stone_fraction(cam_space, head, desired, cast_safe, _cam_sphere, [get_rid()])`: a ray from the head to the wanted camera (mask 1, child excluded) stopped on the near side of the first stone it hits, `(head.distance_to(hit) - sphere.radius) / full_len`, clamped to `cast_safe`. Stone bodies from `camera_ignored_solids` stop it; any other collider returns `cast_safe` (the first cast already handles it). The eye push (`_camera_exclude()`, 2420-2427) still ignores stones.
- `camera_ignored_solids` is empty in every other zone, so their arm cast and boom are unchanged.

## 2. Measurements - must-fix 1 (moon aim)

Probe: `docs/qa/737/scripts/probe_737.gd` mode `aim`, 26 checks, 23 aim points (moon centre, top, bottom, lane, east, west, south, north, ne, nw, se, sw, ring orb 0..6, target centre) from 5 first-person inside-box stands (`arc150`, `arc170`, `arc190`, `arc210`, `lane_north`) and 7 third-person stands. Logs: `docs/qa/737/logs/before-aim.log`, `after-aim.log` (headless, before tree vs `e051f47`; 226 s each).

| Aim case | before (`5ca9952`) | after (`e051f47`) |
|---|---|---|
| First person, eye inside the box, aimed at visible moon/ring | **35 / 115 fired** | **115 / 115 fired** (113 of 113 aimable by hand) |
| First person outside the box, aimed | 46 / 46 | 46 / 46 |
| Third person aimed (probe, merge off) | 149 / 161 | **153 / 161** |
| Third person aimed, merge on (normal game; 738 audit) | 140 / 161 | **146 / 161** |
| `lane_north` third-person moon-top shot | `lane_north_moon_top=false` | **`true`** |
| Probe checks | 26 checks, 2 failures (expected) | **26 checks, 0 failures** |

- The 115 inside-box aimed points include 2 (`arc170/ring_orb3`, `arc190/ring_orb3`) that a player cannot aim at: those aims need a pitch of 80.5°, above the 75.6° look limit. The 113 reachable points are all reachable by hand and all 113 fire (740 audit).
- Merge off is the probe condition for every 737 aim, camera and camscan log (`merge=off` in each log header). Merge on (normal game; 738 audit first-pass runs): first person unchanged 35/115 -> 115/115 and outside 46/46 -> 46/46; third person 140/161 -> 146/161 (21 -> 15 fails; the first-pass log reads `third_fired=140/161` before and `146/161` after, while the 738 audit text and the 739 brief wrote 138 - its own log says 140), because merged scenery adds camera-occluder bodies that pull the chase camera closer at more third-person stands. After is better than before in both worlds.
- First-person inside-box failures before: 80 of 115, including `moon_bottom`, `moon_east/west/se/sw`, `ring_orb0..6` on multiple stands; after: **0** (`aim_fail_first_inside state=after []`).
- Away shots (`after-aim.log`, 21 lines): 15 away lines. At `arc170`, `arc190` and `lane_north`: third-person `turn=180` plus first-person `turn=180` and `turn=90` (3 each, 9 lines). At `arc150` and `arc210`: first-person `turn=180`, `turn=90` and `turn=-90` (3 each, 6 lines); first-person `-90` exists only at `arc150` and `arc210`. **All 15 `fired=false`, `cooldown=0.00`**. The 6 aimed controls (`turn=0`) at the same stands all `fired=true`, `hollow-wonder-moon`. Before, all away lines also fired nothing (`0` away lines with `fired=true`); the difference is the aimed points.
- Third-person remaining 8 of 161 (`aim_fail_third state=after`): `lane_north/moon_lane_top`, `arc150/moon_west`, `arc150/ring_orb4`, `arc150/ring_orb5`, `arc170/ring_orb3`, `arc170/ring_orb4`, `arc190/ring_orb2`, `arc190/ring_orb3`. In 737's own `after-aim.log`, 7 of the 8 read `current=none` (the camera centre ray finds no target; the steep or awkward aim puts the reticle off the box); only `arc150/ring_orb4` is taken by the Hourglass (`hour-dawn`; visible ring orb surface 4.59 m, Hourglass box 6.20 m at third person, 738 audit). The 4.42 m / 5.41 m pair belongs to `lane_north/ring_orb4` **first person** (next bullet). These are not gate failures and are not changed by this piece. `lane_north/moon_top`, `lane_north/moon_nw`, `lane_north/ring_orb2` and `arc150/ring_orb3` moved from fail to fire.
- `lane_north/ring_orb4` (first person, inside box): before the Hourglass box took the shot (box front 5.41 m vs orb surface 4.42 m); after the nearer visible ring orb wins and the moon fires.
- 731 aim probe (byte-unchanged `probe_731.gd`, 16 approaches, third and first person): **16 of 16 `wonder_fired=true`** on the before tree and on `e051f47`, 3 checks 0 failures (`before-731-aim.log`, `after-731-aim.log`, 20-21 s). `lane_north` camera centre ray hits the moon target at 3.34 m in 737's own `before-camera.log` and `after-camera.log` (735's own after-aim.log reads `cam_dist=3.38` and 738's camera before and after logs read `centre_ray@3.38`). The old stone collar did not block that target-centre ray: it blocked the steep `moon_top` aim and the camera arm, which 737 fixes.

## 3. Measurements - must-fix 2 (chase camera and moon stones)

Probe mode `camscan` (`docs/qa/737/scripts/probe_737.gd` 574-660): the same sampled sweep as the 736 audit, every stone (6) x radius from stone axis (7: 3.0..6.0 m) x 12 angles x 9 pitches (0, +-0.3, +-0.5, +-0.7, +-0.9) x 24 yaws = **108,864 samples**, each settled chase rule with the probe's own stone-collider test on the visible stone mesh. Before tree vs `e051f47`, `before-camscan.log` / `after-camscan.log`; both ran with merge **off** (738 audit merge-on result below the table):

| Sweep quantity | before (`5ca9952`) | after (`e051f47`) |
|---|---|---|
| Samples | 108,864 | 108,864 |
| Camera inside a stone | 0 | **0** |
| **Stone between camera and child** | **3,210** (2.06% reachable/open 2,060; low camera 731) | **0** |
| Stone between on reachable open ground | 2,060 | **0** |
| Stone between with camera under 1 m | 731 | **0** |
| Same sweep with the old `dc12961` stone rule (reference) | 1 | 1 |
| `MoonSolid` shapes (6 bodies) | `0:1 1:1 2:1 3:1 4:1 5:1` | `0:2 1:2 2:2 3:2 4:2 5:2` |
| Probe checks | 11 checks, 6 failures (expected) | **7 checks, 0 failures** |

- Merge on (normal game; 738 audit, 737 rule, 108,864 samples): camera inside a stone **0**, stone between camera and child **0** (reachable 0, low 0), old exclude 1; the 735-rule reference on the after tree's smaller colliders reads 4,153 / 2,230 / 803 and is not a 737 claim.

Live bad stand from the 736 audit (`mode camscan` live sweep and `mode camera`), stand `(11.63, 17.88)`, yaw 30, pitch 0:
- Before: cam `(14.36, 1.92, 20.92)` (probe `camera` label `bad_stand` cam `(14.37, 1.92, 20.92)`), 4.47 m, `Moon1` between camera and child, `safe_new=1.000`.
- After: cam `(12.07, 0.41, 18.37)`, cam-to-head **0.71 m**, `cam_safe=0.160`, stone between empty, camera inside stone empty. The camera is on the near side of `Moon1` along the stone ray; the 735/731 body-hide rule (`CAM_MIN_BODY`, under 1.1 m) hides the child body as it did at 0.36 m under `dc12961` (old rule `safe_old=0.080`, 0.36 m).
- `mode camera` (`before-camera.log`, `after-camera.log`, merge off, 9 checks):
  - `lane_north` (10.0, 26.4) aimed at the moon target: before cam `(11.88, 0.71, 30.36)`, 4.47 m, `cam_safe=1.000`, `blocked=false`, centre ray hit the moon target at 3.34 m; after identical `(11.88, 0.71, 30.36)`, **4.47 m (full boom)**, `cam_safe=1.000`, `blocked=false`, **centre ray hits the moon target at 3.34 m**. The target-centre ray was not blocked by the old stone collar: 735's own after-aim.log reads `cam_dist=3.38` and 738's camera before and after logs read `centre_ray@3.38`. The collar blocked the steep `moon_top` aim and the camera arm; the `lane_north` third-person moon-top shot is restored (section 2).
  - `arc150`: unchanged 4.47 m, `cam_safe=1.000`, `blocked=false`, centre ray 3.51 m.
  - `south_of_Moon3` (boom previously passed behind Moon3 at 4.47 m): before cam `(15.44, 1.70, 28.20)`, 4.47 m, `stone_between=Moon3`; after cam `(14.78, 0.30, 25.08)`, **0.98 m**, `cam_safe=0.219`, `stone_between` empty (near-side stop).
  - `south_of_Moon0`: before cam `(9.48, 2.09, 20.40)`, 4.47 m, `stone_between=Moon0`; after cam `(8.84, 0.72, 17.37)`, **1.09 m**, `cam_safe=0.243`, `stone_between` empty.
  - Eye camera (`_camera_exclude` push): `eye_direct` and `eye_live` before and after push 0.000 m, camera never inside a stone; child stands at axis 0.86/0.89 m before, 0.73/0.74 m after. The 0.73/0.74 readings come from the probe spawning the child 0.68 m from the `Moon0` axis, inside the 0.54 m foot shape; a still CharacterBody was not pushed out, so it stayed overlapping the collar. Contact after is about 0.86 m (738's walk stops at 0.827 m; 737's after walk reads 0.85 m); no child can stand at 0.73 m. The push `0.000` m conclusion holds.
  - After: 9 checks, 0 failures. Before: 9 checks, 2 failures (expected).
- Feet still solid (`probe_731.gd` walks, 16 walks, 71 s): before and after **16/16 `inside_foot_frames=0`**, 0 failures. All 6 `through_Moon*` walks are still stopped by the stone (`reached=false`), `min_clear=0.02`, `holes=0`, `below=0`, `inside_foot_frames=0`; stone axis 0.85-0.97 m before, 0.86-0.94 m after (stone + foot shape stop the capsule before the stone).
- Low note (side effect, not a claim error; 738 audit): the stone rule casts the arm before the ground clamp (`target.y = max(target.y, ground + 0.35)`). In 700 of 108,864 samples (merge off) / 585 (merge on) the rule shortens the arm where the 735-rule camera would have been lifted above the stone by the clamp; every one of those raw arms crosses a visible stone body or foot rim. Cut mean 0.54 m, max 1.165 m (merge off) / 1.349 m (merge on). The final camera is never inside a stone and no stone lies between camera and child.

## 4. Declared cost and draw counts

- New colliders: **+6 shapes** (one `MoonSolid` body each keeps its single body and gains a second shape: 6 bodies, 6 -> 12 shapes), Hollow moon stones only. Bodies 198, camera occluders 122, lights 9, shadow casters 306, moon solids 6, dress batches 3, dress bodies/lights/shadow 0/0/0: **all unchanged** (`logs/before-731-world.log`, `after-731-world.log`, `after-731-world2.log`, windowed merge on).
- No new mesh, material, light or shadow caster. Only landmark metadata (three `set_meta` values on the moon landmark) and two new static functions plus metadata reads in `explorer.gd`.
- Draw calls (6-frame average, windowed, merge on): before and both after runs read **374 / 161 / 214 / 275 / 393** (arrival / mid / observatory / wishing / path), the 735 numbers. Tris `414701 / 465915 / 414701 / 465915 / 455923` with dress on, unchanged. One after run's dress-off wishing view read 360 nodes / 273.3 draws vs 358 / 273.0 (batching jitter in the dress-off view only; dress-on and all before counts identical).
- Per-frame extra work declared: one extra chase ray (`chase_camera_stone_fraction`) per chase frame; one extra point query (`_inside_zap_target`) per first-person frame when another target is under the reticle. Both are one physics query per frame, in the same order as the existing aim/chase queries; not separately timed.

## 5. Focused checks

- `focused-slice.log`: slice smoke `20 PASS, 0 FAIL`, `Slice smoke: 0 failure(s)`.
- `focused-look_cuts_3.log`: `qa_445_look_cuts_3` **28 checks, 0 failures**; `QA445 hollow materials instances=195 keys=173` (limit 300, unchanged).
- `after-stills.log`: 3 checks, 0 failures.

## 6. Full suite

Runner: `docs/qa/737/scripts/suite-737.sh` -> `godot/tools/qa/run_suite.sh` with `QA_LOG_DIR=docs/qa/737/suite`, full list (no `-Fast`), Godot 4.7.2 console, product commit `e051f47`, 2027-01-01 11:55:15 UTC to 12:48:09 UTC (52 min 54 s), on this tree.

- Summary (`docs/qa/737/logs/suite-summary.txt`, `suite/suite-summary.txt`): `commit=e051f4776f0ab1f3ef4a35aaf1ba52b1a9ec152e`, **entries=127, pass-lines=5346, fail-lines=0, exit=0, verdict=SUITE PASSED**. 127 logs in `docs/qa/737/suite/`.
- `tree=dirty` in the summary is only the tracked `docs/qa/735-hollow-read-fixes.md` correction (tracked dirty before and after: 1) plus the untracked `docs/qa/737/` evidence; no product file was dirty (`tracked dirty: 0` at the seat runs on the same commit).
- `suite/guard_fixture.log` holds the suite's own expected 2 `ERROR: FAIL` self-test lines; they are not counted in `fail-lines` (the summary's 0 fail-lines matches the 735 suite shape).
- `suite/roll_stand.log`: `qa_roll_stand` 116 checks, 0 failures, 164 s; `frames_seat` after_mean 16.68 ms, `over_22_2=0`.
- No existing probe or check was changed: the suite ran the same 127 entries and 5346 PASS lines as 735 (735: 127 / 5346 / 0 / exit 0).

## 7. Seat frame time (3 runs, bar 16.66 / 16.66 / 16.67 ms, no ceiling raised)

Runner: `docs/qa/737/scripts/cost-737.sh` -> `qa_roll_stand.gd` windowed 1280x720 D3D12, `--audio-driver Dummy --qa-no-focus-pause`, fresh data root and out dir per run, run alone on the GPU at product commit `e051f47` (`logs/seat-summary.txt`, `seat-1.log`, `seat-2.log`, `seat-3.log`). Bar 16.66 / 16.66 / 16.67 ms (from 735), no ceiling raised.

| Run | Exit | PASS / FAIL | `frames_seat` after mean | Bar | Delta | `over_22_2` | p95 / max ms |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 116 / 0 | 16.68 ms | 16.66 | +0.02 (run noise, <0.10) | **0** | 17.16 / 17.72 |
| 2 | 0 | 116 / 0 | 16.68 ms | 16.66 | +0.02 (run noise, <0.10) | **0** | 17.10 / 17.58 |
| 3 | 0 | 116 / 0 | 16.68 ms | 16.67 | +0.01 (run noise, <0.10) | **0** | 17.12 / 17.53 |

All three runs `before_mean_ms` 16.55 / 16.52 / 16.54, `vsync_off=1`, `ROLL688 mesh draws=9 tris=1460 materials=3`, `quit` exit 0. The deltas are run noise (the 736 audit's clean-clone seat read 16.68 / 16.68 / 16.67 and the suite's roll_stand gate read 16.74); no ceiling or bar was raised.

## 8. Stills (`docs/qa/737/before/`, `docs/qa/737/after/`, 1280x720 RGB8, 12 PNG)

Captured windowed with `probe_737.gd` mode `stills` (3 checks, 0 failures in `before-stills.log` and `after-stills.log`). All 12 were opened and viewed (900 px previews).

| Pair | What the picture shows |
|---|---|
| `737-*-moon-aim-inside-day.png`, `-noon.png` | First person inside the 6.21 m target box, eye `(10.00, -0.19, 26.40)`, aimed down at the moon lower rim. Before and after frames are visually identical (the frame is unchanged; the fix is whether the shot fires, measured in section 2: 115/115 after, 35/115 before). Day and noon pairs show the same pose. |
| `737-*-bad-camera-stand-day.png`, `-noon.png` | Live stand `(11.63, 17.88)`, yaw 30, pitch 0. Before: the camera is 4.47 m out and the `Moon1` stone pillar fills the centre foreground and hides most of the child behind it; the hat, a sliver of face and part of the coat with the star show to its left. After: the camera is on the near side of the stone (0.71 m); the stone is off to the far left edge and the open meadow and sign are visible. The child body is hidden by the existing under-1.1 m body-hide rule, the same state as the old `dc12961` rule at 0.36 m. Day and noon pairs show the same pose. |
| `737-*-lane-north-moon-shot-day.png`, `-noon.png` | `lane_north` third-person aimed at the moon top: child in front of the moon orb and ring, full boom. Before and after frames are visually identical because the camera was already at full boom after 735; the restored shot is the fire result (`lane_north_moon_top=true`, 3.34 m centre ray) measured in sections 2 and 3. Day and noon pairs show the same pose. |

## 9. Record corrections in `docs/qa/735-hollow-read-fixes.md`

The 736 audit's four record low items were corrected directly in `docs/qa/735-hollow-read-fixes.md` (with a correction note at the top):
1. Draw jitter: the false "before read 216 in 1 run" example is removed; the record now says all 3 kept before logs read 214/275, quotes the 736 audit's clean-clone run 372/121/214/275/392 as proof that draws are not stable at +-2 in every view, and keeps the conclusion (no new draw node or material, `HollowDressBatch*` stays 3).
2. Court-walk sentence: now states that the 731 walks `wish_court_from_path` / `wish_court_from_east` read 0 inside-foot frames but the 731 watch list is `Moon*`, `MoonFoot*`, `Flag*` only, no collider was added, and a child walking round the outer side of the ring can clip the 0.19 m seat and 0.51 m stem (open low item).
3. Line cites: `explorer.gd` lines 381-391, 2037, 2044-2048 at commit `e1b697e` (was 386-391, 2037, 2041-2048).
4. Baseline height: now says x/z `(11.88, 30.36)` matches the 732 audit baseline `(11.88, 30.38)` and 3.38 m; y is 0.71 in the 735 chase log and 0.60 in the 731 aim-log reading `(11.88, 0.60, 30.38)` (settle difference between the two probes).

## 10. What is not proven

- No human play session and no rendered Hollow frame time: the fixes are verified by the probes, walks, sweep, suite and seat runs above; no one played the moon shot or the camera through the stones in a live session, and the extra physics queries were not timed in a rendered frame.
- No gamepad, touch or handheld input was tested; audio driver is Dummy in the seat and suite runs.
- The camera sweep is 108,864 discrete samples (6 stones x 7 radii x 12 angles x 9 pitches x 24 yaws) on the probe's settle rule, not a continuous proof over every position, yaw and pitch; the live `bad_stand` is one live example, not a continuous sweep of the camera.
- In third person 8 of 161 aimed points still do not fire: 7 have no target under the camera centre ray (`current=none`) and 1 is taken by the Hourglass box (`arc150/ring_orb4`); these did not fire before either (section 2). The task's third-person requirement was the `lane_north` moon-top shot, which is restored.
- Draw counts show run-to-run jitter in the dress-off views and dynamic content (736 audit: 372/121/214/275/392 on the clean clone); the 737 before/after dress-on counts are identical, and the conclusion rests on node/surface/instance/material invariance and unchanged batch count, not on draw counts alone.
- The camera near-side stop on a stone hides the child body when the boom drops under 1.1 m (the existing `CAM_MIN_BODY` rule, same as the old `dc12961` behaviour); the child then has no visible third-person body until the camera eases back out, as before.
- No build or export was made.

## 11. Evidence

- Probe: `docs/qa/737/scripts/probe_737.gd` (modes `aim`, `camscan`, `camera`, `stills`, `geom`), runner `docs/qa/737/scripts/run-737-probe.sh`. `probe_731.gd` is byte-unchanged.
- Logs (`docs/qa/737/logs/`): `before-import.log`, `before-{aim,camera,camscan,stills}.log`, `after-{aim,camera,camscan,stills}.log`, `before-731-{aim,walks,world}.log`, `after-731-{aim,walks,world,world2}.log`, `focused-{slice,look_cuts_3}.log`, `seat-{1,2,3}.log`, `seat-summary.txt`, `suite-*`, `suite/`.
- Stills: `docs/qa/737/before/*.png`, `docs/qa/737/after/*.png` (12 files, 1280x720).
