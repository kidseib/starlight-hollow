# Piece 750 - the Hollow third-person moon aim gate (11.130, no build)

- Branch `godot-development`. Before tree: `612a668` (`git archive 612a668 godot` extracted at `C:/Users/error/freebuff/build/750-before`, headless import exit 0, `logs/before-import.log`, 113 s). Before and after logs come from the same probe (`docs/qa/750/scripts/probe_750.gd`, copied from 737's) on the two trees (`docs/qa/750/scripts/run-750-probe.sh`), so before and after differ only by the product commit.
- Product commit: `a6b5c3e` - one product file: `godot/player/explorer.gd` (+47 / -7). No VERSION bump, no export, no build, no Desktop change, no other zone, no test bar or tolerance edited.
- Version at the commit: `godot-alpha.11.130` (unchanged).
- Result: third person aimed shots **153 / 161 -> 158 / 161**. Five of the eight blocked shots now fire (`lane_north/moon_lane_top`, `arc150/ring_orb4`, `arc150/ring_orb5`, `arc190/ring_orb2`, `arc190/ring_orb3`). **Three of the eight still do not fire** (`arc150/moon_west`, `arc170/ring_orb3`, `arc170/ring_orb4`). They are not blocked by a prop (section 2): they are third-person aim-reach limits of the chase camera. First person, the 737 camera rule, the stones, the walks and every other target are unchanged.

## 1. What blocked each of the 8 (measured on the before tree, merge off)

Probe mode `aim`: 23 moon-face / ring points x 7 stands (161 third-person probes), `_aim_shot_at` (the 647d third-person aim: child yaw and look_pitch that put the point under the reticle of the chase camera, full boom). The probe now also logs, per shot: the real reticle ray from the camera (`cam_ray`, mask 3), the ray from the child's head along the look (`head_ray`), the ray from her head along the reticle direction (`hf_vis`/`hf_hit`), the straight camera-to-point lines on mask 1 (solids) and mask 3 (`to_pt_m1`, `to_pt_m3`), the 737 visible-moon hit along the camera ray (`vis_moon`), the moon orb + ring orbs in the camera frame (`moon_on`), and the chase arm cause (`chase=desired, safe_cast, cast_hit, safe_stone, stone_hit`). Sources: `logs/before-aim-hf.log` (same probe as the after log), `logs/before-dbg.log` (target box AABB), `logs/before-aim-hf.log` `QA750 prop` lines.

Props (live tree): `MoonSolid0..5` axes (8.63,17.88) r 0.40, (12.65,18.41) r 0.46, (15.12,21.63) r 0.50, (14.59,25.65) r 0.44, (11.37,28.12) r 0.38, (7.35,27.59) r 0.42 (StoneShape r + FootShape r+0.14, 0.24 tall at the foot). `Hourglass` ZapTarget box centre (5.80, -0.39, 22.50), size (1.16, 1.90, 1.16) (x 5.22..6.38, y -1.34..0.56, z 21.92..23.08). `MoonBase` cylinder radius 2.565, y -1.59..-0.915. Moon target box centre (10.00, 1.65, 24.08), 6.21 m cube, x 6.895..13.105, y -1.455..4.755, z 20.975..27.185. The child's head is inside the box for all 8 (`eye_in_box=true`).

| # | stand (child x,z) | point | prop that took the shot (before) | distance / point | camera | why it did not fire |
|---|---|---|---|---|---|---|
| 1 | `lane_north` (10.00, 26.40) | `moon_lane_top` (10.00, 2.72, 24.20) | `MoonSolid4` **StoneShape** (axis 11.37, 28.12) | hit 2.26 m from the camera, 2.49 m from her head, at (11.30, 0.14, 28.49). The visible moon is on the same ray at 7.26 m; the aim point is at 7.43 m behind the stone (`to_pt_m1` = the stone, `pt_vis=false`) | (11.87, -0.98, 30.37), full boom 4.47 m, safe 1.000 | the reticle ray met the stone **behind her head** (between camera and child): `cam_raw_col` was the stone, not the moon box, and `cam_ray_empty` was false, so the inside-box gate never ran |
| 2 | `arc150` (7.40, 24.50) | `moon_west` (8.30, 1.51, 23.00) | `MoonSolid5` **StoneShape** (axis 7.35, 27.59): the 737 stone camera rule cuts the boom (the stone axis is 0.06 m off the arm line) | wanted spot (7.41, 0.60, 28.90) is reached only through the stone; `safe_stone=0.559` -> camera 2.50 m from her head | (7.40, 0.25, 26.96) | camera inside the box, reticle ray empty; the cut boom puts the reticle **7.3 deg off** the aim point (4.25 m, line clear: `to_pt_m1=none`, `pt_vis=true`); visible moon hit -1; the moon orb is 8/9 points in frame |
| 3 | `arc150` (7.40, 24.50) | `ring_orb4` (6.93, 0.04, 23.00) | `Hourglass` **ZapTarget box** (invisible collider, 1.16 m deep around a thin hourglass) | box hit 6.20 m from the camera, 2.49 m from her head, at (6.38, -1.19, 22.47); the visible ring orb 4 is on the same ray at **4.54 m** (nearer) | (8.75, 4.06, 24.74), full boom | the Hourglass box took the target (`current=Hourglass`, `hour-dawn` line) although the visible moon ring orb under the reticle is nearer |
| 4 | `arc150` (7.40, 24.50) | `ring_orb5` (9.24, -1.80, 23.00) | `MoonBase` cylinder (r 2.565, top y -0.915) | hit 5.76 m from the camera, 2.03 m from her head, at (8.97, -0.92, 23.43); the visible moon is on the same ray at 6.57 m behind the base | (7.43, 4.06, 25.87), full boom | the reticle was on the base (not a target); the aim point orb 5 at 6.78 m is behind the base (`pt_vis=false`) and 0.21 m below the observatory ground |
| 5 | `arc170` (7.05, 23.52) | `ring_orb3` (6.93, 2.99, 23.00) | **no prop** (`to_pt_m1=none`, `pt_vis=true`): the steep up-look clamps the orbit at 0.9 rad, the wanted camera (11.00, -2.18, 22.95) is under the slope and the 627 arm cast stops it | `safe_cast=0.262` -> camera 1.17 m from her head | (8.08, -0.57, 23.37) | reticle **16.4 deg off** the aim point (3.76 m); moon orb 0/9 in frame. Looking at orb 3 needs pitch 80.5 deg (look limit 75.6 deg; the 740 audit's un-aimable point) |
| 6 | `arc170` (7.05, 23.52) | `ring_orb4` (6.93, 0.04, 23.00) | **no prop**: the reticle passes just over orb 4 and hits the terrain `Walkable` | terrain hit 5.91 m from the camera, 1.63 m from her head, at (6.39, -1.63, 23.24); `to_pt_m1=none` (`pt_vis=true`, orb 4 at 4.16 m) | (7.45, 4.08, 22.21), full boom, orbit clamped -0.9 rad (camera 4.25 m above her head) | reticle **3.3 deg** (0.24 m at 4.16 m; orb sphere 0.162 m + 0.05) above orb 4: the lowest ring orb sits on the 75.6 deg look-pitch limit from the high camera; visible moon hit -1 |
| 7 | `arc190` (7.05, 22.48) | `ring_orb2` (9.24, 4.83, 23.00) | `Hourglass` **ZapTarget box** | box hit 1.04 m from the camera, 1.92 m from her head, at (5.22, -0.48, 22.94) - **between the camera and the child**; her look ray faces the visible moon at 2.20 m, her head along the reticle direction at 2.02 m | wanted (3.13, -2.14, 23.22) under the slope; `safe_cast=0.637` -> (4.55, -1.28, 22.95), 2.85 m | the reticle stopped on the Hourglass box behind her head, so `cam_ray_empty` was false and the inside gate never ran; the reticle is 2.4 deg off orb 2 at 7.70 m |
| 8 | `arc190` (7.05, 22.48) | `ring_orb3` (6.93, 2.99, 23.00) | `Hourglass` **ZapTarget box** | box hit 0.91 m from the camera, 1.88 m from her head, at (5.22, -0.49, 22.04) - between the camera and the child; her head along the reticle direction faces the visible moon at 2.27 m | wanted (3.22, -2.14, 21.36) under the slope; `safe_cast=0.605` -> (4.73, -1.22, 21.80), 2.66 m | reticle stopped on the Hourglass box behind her head; the reticle is 5.8 deg off orb 3 at 4.90 m |

Notes against the brief's wording (measured, not taken from 737):
- No `FootShape` collider was hit by any ray in the 8 (or in the 161): the stone hit in #1 is `MoonSolid4#StoneShape` (the visible pillar); the stone's `FootShape` (r + 0.14, 0.24 m tall) matches the visible foot band mesh (`MoonFoot0..5`, `QA750 prop` + 731 `piece` lines). The six stones are not what most of the 8 hit: one stone hit (#1), one stone boom cut (#2).
- The Hourglass that took #3, #7 and #8 is its **ZapTarget box** (1.16 m cube-let, 1.90 m tall); the visible hourglass stand is much thinner. In #3 the box is *behind* the visible moon ring orb (6.20 m vs 4.54 m); in #7 and #8 the box is between the camera and the child, not in the line to the moon.
- #4 is the `MoonBase` cylinder, #6 is the terrain, #5 has no prop at all.
- Target box probe (`before-dbg.log`): the target box AABB is (6.89, -1.46, 20.98) - (13.10, 4.75, 27.18), layer 2, scale 1.35. A point query at the away camera hits it, but a ray that **starts inside** it returns nothing (Godot `hit_from_inside` default false); that is why the inside-box gate exists and why the away 180 third-person shot does not hit the box.

## 2. What changed (one cause, the route taken and why)

Cause: the third-person in-box moon gate tested **which collider the reticle ray met first** (the moon box, or nothing + the camera forward on the visible moon). The chase camera sits behind and beside the child, its boom is cut by rules that must stay (the 737 stone rule, the 627 arm cast on slopes), and the reticle ray runs from the camera through things that are not in the child's line to the moon. So the gate lost the moon to a stone behind her head, to the Hourglass box behind the visible orb and between camera and child, to the MoonBase, to the ground, or to a 3-7 deg reticle drift from a cut boom. First person never had this: its 737 gate tests the **visible moon face along the shot's ray** (`_inside_visible_distance`, the moon orb sphere + the seven ring orbs, margin 0.05 m) and lets the moon win only when that visible surface is nearer than another target under the reticle.

Route taken: the **visible-face gate** (not the stone-collider route). Why: the measurements show the stones' colliders are not the cause for most of the 8 - the `FootShape` is visible geometry and was never hit, and moving the stones' StoneShape off the aim ray would fix #1 only, while #3, #4, #7 and #8 are the Hourglass **target box**, the MoonBase and the "hit behind her head = not blocked" logic. The brief's collider route ("the aim ray must pass a collider that is invisible to the eye") is matched in spirit to the Hourglass box, but the Hourglass box must stay a target for the Hourglass's own shots (738 audit: 5 of 5 first-person Hourglass shots fire the Hourglass); what was wrong is which one wins, not that the box exists. No stone was moved, no collider, layer or mask was changed, no camera rule or constant was touched.

Changes in `godot/player/explorer.gd` (commit `a6b5c3e`):
- `_physics_process`, the third-person inside-box gate (1383-1412): the gate no longer needs the reticle ray to be empty. It runs `_inside_zap_target()` (a point query at her head, the child's head is inside the box). The moon is taken when her head is inside its box and **the camera OR the ray from her head along the reticle direction faces the visible moon face** (`_faces_inside_target` or the new `_faces_inside_from_head`), and the shot is `target == null` (the reticle hit nothing, or only something that is not a ZapTarget - a stone, the MoonBase, the ground - or only something behind her head). If the reticle is on another ZapTarget box in front of her, that target keeps the shot unless the visible moon along the reticle ray is nearer than its hit point (`moon_d3 < cam distance to cam_hit_pos - 0.01`, the same rule and margin the 737 first-person branch uses, 1403-1406).
- `_inside_zap_target()` (2053-2070) and the new `_faces_inside_from_head()` (2085-2098): third person only; the ray from `global_position + (0, 1.45, 0)` along `-camera.global_basis.z` tested against the same 737 visible moon geometry (or the 20 deg cone for a landmark without the face metadata). Camera forward from the camera is still tested first, exactly as in 737; first person is untouched (the first-person branch at 1416-1434 is byte-unchanged).

Per-frame cost: `_inside_zap_target()` (one point query on layer 2 at the head) now runs once per third-person aim frame when the shot ray is not blocked, instead of only when the camera ray was empty; `_inside_visible_distance` runs at most once more per frame. Both are one physics query, not timed separately.

The 3 that still do not fire (after):
- `arc150/moon_west`: no prop in the line (`to_pt_m1=none`, `pt_vis=true`); the boom is cut to 0.559 (2.50 m) by the 737 stone rule because `MoonSolid5` is dead on the arm line. The reticle sits 7.3 deg off the aim point (a point on the orb's west limb) from both the camera and her head (`vis_moon=-1`, `hf_vis=-1`). The probe's pose was solved for the uncut 4.47 m boom. In play, turning the dot 7 deg onto the visible orb from the same stand meets the visible-face gate (the camera ray then hits the orb); not proven in play.
- `arc170/ring_orb3`: no prop in the line; looking at orb 3 from this stand needs pitch 80.5 deg (limit 75.6 deg; the same point 740 listed as un-aimable by hand in first person). In third person the probe's solver ends 16.4 deg off with the camera 1.17 m from her head after the slope cut, and the moon orb is 0/9 in the frame.
- `arc170/ring_orb4`: no prop in the line; with the full boom the camera sits 4.25 m above her head (orbit clamped -0.9 rad) and the reticle reaches 3.3 deg above the lowest ring orb (on the 75.6 deg look-pitch limit), hitting the ground 5.91 m out.

## 3. Checks (before = `612a668` tree, after = `a6b5c3e` tree)

### 3.1 Aim probe (`logs/before-aim-hf.log`, `logs/after-aim.log`, merge off, headless, 23 points x 7 stands)

| | before | after |
|---|---|---|
| First person, eye inside the box, aimed | 115 / 115 | **115 / 115** |
| First person outside the box, aimed | 46 / 46 | **46 / 46** |
| **Third person, aimed** | **153 / 161** | **158 / 161** |
| `lane_north` third-person moon-top shot | true | true |
| Away shots (third 180 x3, first 180/90 plus first+-90 at arc150/arc210: 15 lines) | 15 / 15 fired=false, cooldown 0.00 | **15 / 15 fired=false, cooldown 0.00** |
| Aimed controls (turn 0, 6 lines) | 6 / 6 fire `hollow-wonder-moon` | **6 / 6** |
| Probe checks | 26 PASS, 0 FAIL, exit 0 | **26 PASS, 0 FAIL, exit 0** |

Third person, all 161 (stand/point, before -> after; the 8 that differed are listed first, then the 153 that fired before and still fire; the probe log lists every one with stand, aim point, camera, fired, current, `cam_ray`, `vis_moon`, `moon_on`, `look_vis`, `hf_vis`, `chase`):

- Now fire (5): `lane_north/moon_lane_top` (was: `MoonSolid4` StoneShape 2.26 m), `arc150/ring_orb4` (was: Hourglass box 6.20 m, visible orb 4.54 m), `arc150/ring_orb5` (was: MoonBase 5.76 m), `arc190/ring_orb2` (was: Hourglass box 1.04 m behind head), `arc190/ring_orb3` (was: Hourglass box 0.91 m behind head).
- Still do not fire (3): `arc150/moon_west` (no prop; boom cut by `MoonSolid5`, reticle 7.3 deg off), `arc170/ring_orb3` (no prop; orbit clamp + slope cut, pitch 80.5 deg needed, reticle 16.4 deg off), `arc170/ring_orb4` (no prop; reticle 3.3 deg over orb 4 onto the ground, look-pitch limit).
- Fired before and after (153): every other stand/point of the 161. Per stand, third person fired: `lane_north` 22/23 -> **23/23**; `arc150` 20/23 -> **22/23**; `arc170` 21/23 -> 21/23; `arc190` 21/23 -> **23/23**; `arc210` 23/23 -> 23/23; `arc230` 23/23 -> 23/23; `far_outside` 23/23 -> 23/23. No stand or point that fired before fails after.

### 3.2 Camera sweep (108,864 samples) and the 16 walks (`logs/before-camscan.log`, `after-camscan.log`, `before-731-walks.log`, `after-731-walks.log`, merge off, headless)

| | before | after |
|---|---|---|
| camscan samples | 108,864 | 108,864 |
| camera inside a stone | 0 | **0** |
| stone between camera and child | 0 | **0** |
| stone between on reachable open ground | 0 | **0** |
| same with the old rule (reference) | 1 | 1 |
| camscan checks | 7 PASS, 0 FAIL, exit 0 | **7 PASS, 0 FAIL, exit 0** |
| 731 walks: `inside_foot_frames` | 0 on all 16 walks | **0 on all 16 walks** |
| `through_Moon0..5` | reached=false (all 6) | **reached=false (all 6)** |
| 731 walks checks | 3 PASS, 0 FAIL, exit 0 | **3 PASS, 0 FAIL, exit 0** |

Live camera stands (`logs/before-camera.log`, `after-camera.log`, 9 checks 0 failures each): `lane_north` cam (11.88, 0.71, 30.36), **4.47 m**, `cam_safe=1.000`, centre ray hits the moon target at 3.34 m; `arc150` 4.47 m, safe 1.000; `south_of_Moon3` 0.98 m, safe 0.219, stone between empty; `south_of_Moon0` 1.09 m, safe 0.243, stone between empty; eye push 0.000 m (direct and live). Identical before and after.

### 3.3 731 aim and walks (`logs/before-731-aim.log`, `after-731-aim.log`)

- 731 aim: **16 / 16 `wonder_fired=true`** on the before tree and on `a6b5c3e` (walked stand + arc150/170/190/210/230 + lane_north + far_outside, third and first person); 3 PASS, 0 FAIL, exit 0 both.
- 731 walks: 16 walks, all `inside_foot_frames=0`; `through_Moon0..5` and `northwest_diag_to_obs` / `northeast_diag_to_obs` stay unreached as before; the other 8 reach; 3 PASS, 0 FAIL, exit 0 both.

### 3.4 Focused smoke and `qa_445_look_cuts_3` (`logs/focused-slice.log`, `focused-look_cuts_3.log`, headless, after tree)

- Slice smoke: **20 PASS, 0 FAIL**, exit 0, `Slice smoke: 0 failure(s)`.
- `qa_445_look_cuts_3`: **28 checks, 0 failures**, exit 0; `QA445 hollow materials instances=195 keys=173` (unchanged).

### 3.5 Full suite (`godot/tools/qa/run_suite.sh` via `docs/qa/750/scripts/suite-750.sh`, clean tracked tree at `a6b5c3e`, full list, no -Fast)

Full list, no -Fast, clean tree at `a6b5c3e` (`git status --porcelain --untracked-files=no` empty before and after the run), run alone on the GPU. Source: `docs/qa/750/logs/suite-summary.txt`, `suite-start.txt`, `suite-start-utc.txt`, `suite-exit.txt`, per-entry logs in `docs/qa/750/suite/` (128 logs).

| Item | Value |
|---|---|
| Commit | `a6b5c3e787f43bf75442cdf980963e4bb570cb9f` (branch `godot-development`, version `godot-alpha.11.130`) |
| Tracked dirty before / after | 0 / 0 |
| Start / end (UTC) | 2027-01-02 06:47:50 / 07:44:09 |
| Wall time | **3379 s (56 min 19 s)** |
| Entries | **128** (128 logs written) |
| Pass lines | **5426** |
| Fail lines | **0** (the suite does not count the 2 expected `ERROR: FAIL` lines of its own crash fixture, `suite/guard_fixture.log`) |
| Exit code | **0** |
| Verdict | **SUITE PASSED** |

The summary line `tree=dirty` comes from the unrelated untracked files elsewhere in the worktree (`docs/qa/662`, `665`, `666`, `677`, `745`, `747`, `*.uid`); the suite's own start file records `tracked dirty before: 0`, `tracked dirty after: 0`. This is the first full-suite run on the committed fix: no entry failed, so the change caused no measured suite regression. It ran before the evidence commit (the record, logs, stills and suite logs are the next commit; no product file changes after it).

### 3.6 Seat frame time (3 runs, bar 16.67 / 16.66 / 16.69 ms, no ceiling raised; `docs/qa/750/scripts/cost-750.sh`, `logs/seat-1..3.log`, `seat-summary.txt`)

| Run | Exit | PASS / FAIL | `frames_seat` after mean | Bar | Delta | `over_22_2` | p95 / max ms | before mean |
|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 116 / 0 | 16.68 ms | 16.67 | +0.01 | **0** | 17.06 / 17.30 | 16.51 |
| 2 | 0 | 116 / 0 | 16.67 ms | 16.66 | +0.01 | **0** | 17.11 / 17.69 | 16.54 |
| 3 | 0 | 116 / 0 | 16.68 ms | 16.69 | -0.01 | **0** | 17.14 / 17.65 | 16.52 |

All three `before_mean_ms` 16.51-16.54, `before lit_frame_ms` 16.82 / 16.65 / 16.76; 3 runs at product commit `a6b5c3e`, tracked dirty 0, run alone on the GPU. Deltas are run noise (< 0.10 ms); no ceiling or bar was raised. Not a measurement of the added query cost.

### 3.7 Pins and draws against 11.130 (`probe_731.gd` mode world, windowed 1280x720 D3D12, merge on, `logs/before-731-world.log`, `after-731-world.log`; same capture window as 746: `image=1422x800 logical=1152x648`)

| | 11.130 numbers | before (612a668) | after (a6b5c3e) |
|---|---|---|---|
| bodies | 199 | 199 | **199** |
| camera occluders | 122 | 122 | **122** |
| lights | 9 | 9 | **9** |
| shadow casters | 306 (277 / 6 / 6 / 17) | 306 (277 / 6 / 6 / 17) | **306 (277 / 6 / 6 / 17)** |
| moon solids | 6 | 6 (layer 1, 12 shapes) | **6 (layer 1, 12 shapes)** |
| dress batches | 3 | 3 (dress bodies/lights/shadow 0/0/0) | **3 (0/0/0)** |
| draws arrival / mid / observatory / wishing / path (dress on) | 374 / 161 / 214 / 275 / 393 | 374 / 161 / 214 / 275 / 393 | **374 / 161 / 214 / 275 / 393** |
| draws dress off | 371 / 158 / 211 / 273 / 390 | same | **same** |
| tris dress on | 414701 / 465915 / 414701 / 465915 / 455923 | same | **same** |

No new mesh, material, light, shadow caster, body or shape: the commit adds no node and changes no resource; it is three code changes in `explorer.gd`. The node, surface, instance and material counts in every `QA731 stats` line are identical before and after.

### 3.8 Stills (`docs/qa/750/`, 16 PNG, 1422x800 RGB8, windowed, merge on, `logs/before-stills.log`, `after-stills.log`, 8/8 saved each, exit 0)

Pose stills (`3 PASS, 0 FAIL`, exit 0 each run). **The pictures do not show the change:** the before and after frames are the same pose and look the same (PNG size differs by 0 to 937 bytes out of about 600-760 kB, and `arc170-ring-orb4` is byte-identical), because the fix decides whether the shot fires (measured in 3.1), not what the frame draws. They are kept as the sight-line evidence for the poses named below; the aim log is the proof that a shot fires. `before` and `after` differ only by the product commit.

| Pair | What the picture shows |
|---|---|
| `750-{before,after}-lane-north-moon-lane-top-{day,noon}.png` | `lane_north` third person aimed at `moon_lane_top` (blocked shot that now fires): the child seen from behind, the `MoonSolid4` pillar in the centre foreground, the moon orb, ring and ring orbs behind it, the Hourglass stand to the left. Before the shot did not fire (the reticle ray hit the pillar); after it fires. |
| `750-{before,after}-arc190-ring-orb3-{day,noon}.png` | `arc190` third person aimed at `ring_orb3` (blocked shot that now fires): looking steeply up past the Hourglass (top and right of centre) at the moon orb and ring behind it. Before the reticle ray hit the Hourglass box between camera and child; after it fires. **Hourglass sight line still.** |
| `750-{before,after}-arc150-ring-orb4-hourglass-{day,noon}.png` | `arc150` third person aimed at `ring_orb4` (blocked shot that now fires): the high camera over the observatory, the child on the pad low in frame, the moon orb filling the right, the ring, the Hourglass stand and the path. Before the Hourglass box took the shot; after the moon fires. **Hourglass sight line still (second).** |
| `750-{before,after}-arc170-ring-orb4-{day,noon}.png` | `arc170` third person aimed at `ring_orb4` (one of the 3 that still do not fire): the camera above the child looking steeply down at the grass beside the Hourglass base ring; the reticle sits a hair above the lowest ring orb and lands on the ground. |

Viewed: the `lane-north-moon-lane-top` day pair, `arc190-ring-orb3` day, `arc150-ring-orb4-hourglass` day and `arc170-ring-orb4` day (after). The noon frames and the before frames of the other pairs were not opened (same pose, same render; only the hour light differs).

## 4. Scope

- Files: `godot/player/explorer.gd` only (+47 / -7, commit `a6b5c3e`): `_physics_process` 1383-1412, `_inside_zap_target()` 2053-2070, `_faces_inside_from_head()` 2085-2098.
- Not touched: `godot/VERSION`, any other zone, `island_runtime.gd`, `landmark_art.gd`, the stones, the Hourglass, the moon target box, the chase camera constants/rules, the 737 `_faces_inside_target` / `_inside_visible_distance` / `chase_camera_stone_fraction`, any test, bar, tolerance or probe of another piece (`probe_731.gd` byte-unchanged).
- Evidence added: `docs/qa/750/scripts/` (probe_750.gd, run-750-probe.sh, suite-750.sh, cost-750.sh, focused-750.sh), `docs/qa/750/logs/`, `docs/qa/750/*.png`, this record.

## 5. Not proven

- **The brief's "all 8 fire" is not met: 5 of 8 fire, third-person aimed 153/161 -> 158/161.** The 3 that still do not fire are measured as no-prop third-person aim-reach limits. No prop sits in the line for any of them (`to_pt_m1=none`, `pt_vis=true`):
  - `arc150/moon_west`: the reticle sits **7.3 deg off** the aim point (4.25 m, a point on the orb's west limb) from both the camera and her head (`vis_moon=-1`, `hf_vis=-1`), and the boom is cut to 0.559 (2.50 m) by the required 737 stone rule because `MoonSolid5` (axis 7.35, 27.59) is 0.06 m off the arm line. The probe pose was solved for the uncut 4.47 m boom. In play, turning the dot 7 deg onto the visible orb from the same stand should meet the visible-face gate; I did not test that.
  - `arc170/ring_orb3`: looking at orb 3 from this stand needs **pitch 80.5 deg against a 75.6 deg look limit** (the point 740 listed as un-aimable by hand in first person). In third person the orbit clamps at 0.9 rad, the slope cuts the arm (safe 0.262, camera 1.17 m from her head) and the probe solver ends 16.4 deg off; the moon orb is 0/9 in the frame.
  - `arc170/ring_orb4`: with the full boom the camera sits 4.25 m above her head (orbit clamped -0.9 rad) and the **reticle sits 3.3 deg above the lowest ring orb** (0.24 m at 4.16 m; the orb is on the 75.6 deg look-pitch limit) and lands on the **ground at 5.91 m** (1.63 m from her head, at (6.39, -1.63, 23.24)).
  I did not find a fix for these 3 that leaves the stones, the chase camera and the rules alone, so I stopped and reported rather than adding a patch on top.
- **The stills are pose frames and do not show the change.** Before and after frames show the same pose and the same picture (PNG size differs by 0-937 bytes, render noise); the fix decides whether the shot fires, not what the frame draws. The 5 newly firing shots are proven only by the aim log (`fired=true`, `hollow-wonder-moon` line, cooldown 7.93), not by any picture.
- **I viewed 5 of the 16 stills:** `lane-north-moon-lane-top` before day and after day (identical), `arc190-ring-orb3` after day, `arc150-ring-orb4-hourglass` after day, `arc170-ring-orb4` after day. The 8 noon frames and the other 3 before frames were not opened.
- **The aim probe ran merge off and headless** (737's probe condition). Third-person merge-on counts were not re-run (737's audit measured merge on at 146/161 where merge off read 153/161: more camera occluders pull the camera closer). The after tree's merge-on third-person number is not measured here; the windowed stills and world runs were merge on.
- **No manual play test** of the Hollow in third person. A third-person aimed-Hourglass shot from inside the moon box (it must stay on the Hourglass) was not probed; only the aimed moon shots (161-point probe, 731 aim 16/16) and the away shots (15/15 silent) were.
- Seat deltas (+0.01 / +0.01 / -0.01 ms) are within run noise; the added point query per third-person aim frame is not separately timed.
