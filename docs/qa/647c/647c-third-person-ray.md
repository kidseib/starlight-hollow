# 647c — third-person shot ray starts at the child (ruling of 647b, implemented in the game)

Tree: main, branch `godot-development`, HEAD `ca65776` + this change in `godot/player/explorer.gd`.
No VERSION bump, no export, no build. **The full suite was not run** (the 75-minute cap holds one
suite of about 47 minutes); the next build is blocked on the full suite and the packed probe runs.

## 1. Ruling as given

- Third-person target ray starts at the character, not at the chase camera. Nothing between the camera
  and the child is a target. First person unchanged.
- Reticle stays honest; the visible reticle state does not change for targets in front of her.
- Do not touch probes, bars, opening fixes, `hud.gd`, camera feel, movement, timing, save, ending lines.

## 2. What changed (`godot/player/explorer.gd`, `_physics_process` target tick only)

Before (piece 491): `aim` was placed at the **camera**, its basis = the camera basis, length
`(head - camera).dot(cam_fwd) + AIM_PAST_HEAD + AIM_REACH`; `aim_blocked` compared the camera-ray hit
with the focus along the camera forward.

Now (third person only):
1. A space query casts the **reticle ray** from the camera along `cam_fwd` to the old far end
   (`reticle_end` = 16.45 m past the head on the camera line, mask 3, the player excluded).
2. If that ray hits something **in front of her head** (`(hit - head) . _look_dir() > 0`), the shot ray
   starts at the head and aims at that hit point (0.15 m past it so the surface is crossed from this
   angle too).
3. If the reticle ray hits nothing, or hits only behind her head (an orb behind her back), the shot ray
   runs from the head **parallel to the camera centre line**, same length (`|reticle_end - head|`).
4. `aim_blocked` now measures the focus and the hit along `_look_dir()` from the head.
First person branch: untouched (`aim` at the eye, camera basis, `AIM_REACH`).

Why not the literal `_look_dir()` ray from the head: tried first (logs in `logs/lookdir-attempt/`).
qa_third_person read third=0.92 / first=0.96 headless and windowed, but the chase camera aims at the
point 16 m along the look line, so the reticle line and the look line are up to 1.59 m apart at the
head (camera 0.85 m side, 1.8 m up, 4 m back; 1.58 m = head's distance from the camera-to-focus line).
With the literal look ray the reticle state changed for targets in front and four probes went red:
aim_491 13/41, audit574_a5 4/11, audit579_aim 1/21, audit585_assist 7/20 (25 failures). It also made a
target under the dot at 2-5 m miss the ray by about 1 m. That breaks item 2 of the ruling, so the ray
aims at what the reticle is on (item 2) from her head (item 1).

**Intended behaviour change:** a zap target between the camera and the child (behind her back) is no
longer a target and no longer turns the near-miss help off. It is not zapped. It also no longer shows
the "clear" reticle; with the reticle on it the state is that of the ray from her head (empty or
blocked).

## 3. Aim assist numbers (qa_third_person, same launch as the suite; `logs/`)

| launch | tree | third band | first band | AIM283 gap | checks |
|---|---|---|---|---|---|
| headless (suite launch) | before, bf82444 | 0.92 | 0.96 | 0.00000 | 54 / 0 |
| headless (suite launch) | a9e35ca (647b red) | 0.04 | 0.96 | 0.00000 | 54 / 2 |
| headless (suite launch) | **this change** | **0.92** | **0.96** | 0.18097 | 54 / 0 |
| windowed 1280x720 | before, bf82444 | 0.14 | 0.96 | 0.00000 | 56 / 2 |
| windowed 1280x720 | a9e35ca (647b red) | 0.14 | 0.96 | 0.00000 | 56 / 2 |
| windowed 1280x720 | **this change** | **0.92** | **0.96** | 0.17243 | 56 / 0 |

`logs/third_person-headless.log`, `logs/third_person-windowed.log`; earlier trees in
`docs/qa/647b/logs/`. The gap 0.17-0.18 rad is the camera-to-head offset at the steep-down look; the
probe bar is 0.50 rad.

## 4. Hand check (`scripts/hand_check_orb_lantern.gd`, headless, 6 checks / 0 failures)

Grove stand beside SqueakPuff1 (same spot as qa_third_person). FunPass orb `FunPickup26` at
(28.19, y, 13.21), 1.55 m behind her head (behind dot -1.55). A 0.4 m lantern target 10.4 m out on the
0.6 rad look line. Third person: the reticle is put on the lantern the way a player aims (yaw and pitch
nudged until the camera centre ray hits it; 4 steps, look_pitch 0.563, yaw 1.592).

- Third person: camera centre ray hits the lantern; `aim.get_collider()` = the lantern; one press:
  lantern zapped (1), orb behind zapped (0), orb still there. `logs/hand-orb-lantern-new.log`.
- First person: the same press zaps the lantern (2), orb 0. Unchanged.
- Earlier script version without the reticle step, run on the old code (`ca65776` explorer.gd, camera
  ray; `logs/hand-orb-lantern-old.log`): at that moment the orb's bob put its box 6 cm under the camera
  ray, so the camera ray hit nothing and the near-miss assist caught the lantern; the orb was not hit
  there. The old code's orb capture needed the camera ray to clip the orb, as in the 647b diag
  (`docs/qa/647b/logs/diag/`: camera ray hit FunPickup26 at 0.06 m offset, assist off, band 0.04).

## 5. Probes run (logs in `logs/`)

| probe | launch | result | note |
|---|---|---|---|
| qa_third_person | headless | 54 / 0 | third 0.92, first 0.96 |
| qa_third_person | windowed 1280x720 | 56 / 0 | third 0.92, first 0.96 |
| qa_491_3p_aim | windowed (opens 1920x1044) | 41 / 0 | piece 491 guard |
| qa_585_assist_line_of_sight | headless | 20 / 0 | |
| qa_574_a2_gone_target | windowed | 23 / 0 | |
| qa_534_whisk_clicks | headless | 59 / 0 | |
| qa_492_hit_miss_guard | headless | 36 / 0 | |
| moving_targets_smoke | headless | 0 failures | |
| qa_579_vines_pointer | windowed | 12 / 0 | |
| qa_574_a5_seed_aim_redirect | windowed | 11 / **3** | see below |
| qa_579_aim_quest_objects | windowed | 21 / **1** | see below |
| qa_581_book_named_click | windowed | 23 / **1** | see below |

- **audit574_a5 (3 failures)**: the probe puts its dummy clickable on the camera-to-seed line at 35 %
  from the camera, i.e. **between the camera and the child** (behind her back). The raw ray no longer
  hits it: `the raw aim ray hits the dummy clickable before the seed` (x2) and `the aim stays on the
  clickable under the reticle`. The named-target checks pass (the seed still wins the aim, pill
  unchanged). This is the intended change of the ruling.
- **audit579_aim (1 failure)**: `seed sky: the centre ray does not touch the seed (ray=@StaticBody3D@2495)`.
  Reticle 12 degrees above the seed in the sky: the reticle ray hits nothing, so the head ray runs
  parallel to it below the reticle line and touches the seed's box. Pill, named target, target, reticle
  state and the press (seed planted) all pass.
- **audit581_book (1 failure)**: `beside: the named rules pass while the centre ray misses the post
  (block='' ray=@StaticBody3D@3230)`. Reticle 0.95 m beside the page post: same cause, the parallel
  head ray touches the post. The other 22 checks pass (pill, named target, press opens the book, back,
  slab).

Both single failures are the head-origin shot ray touching a target the reticle is beside or above,
in open-space reticle cases; all outcome checks pass in both probes. Not fixed here: any further
change to the fallback direction is a design choice for the user.

## 6. qa_opening_loop at 1200x690 and 1280x720 (`scripts/probe-647c.sh`, dev tree, stills in `stills-1200/`, `stills-1280/`)

| run | checks | destinations | Honey hand-off | PAYOFF_FRAME |
|---|---|---|---|---|
| 1280x720 | 37 / 1 failure | Grove (348,85), Words (348,86), visible | next-want line, queue=0 | **127.34 ms**, 3 over [23.4, 127.3, 22.9] (first run, host spike) |
| 1280x720 re-run | 37 / 1 failure | Grove (348,85), Words (348,86), visible | next-want line, queue=0 | **23.63 ms**, 2 over [23.6, 23.3], samples=631 |
| 1200x690 | 37 / 1 failure | Grove (343,87), Words (344,88), visible | next-want line, queue=0 | **23.32 ms**, 2 over [23.3, 22.4], samples=631 |

Both sizes: destinations and Honey caption pass; the single failure is the payoff-frame check, red on
the dev tree before this change too (647: 1280 = 24.66 ms / 2 over; 11.114 packed EXE = 21.94 ms / 0
over). The 1280 number this turn is 23.63 ms after the 127.34 ms spike run; the verdict needs a
packed build. 1200x690 23.32 ms.

## 7. Not proven / open

- Full 125-entry suite: **not run** this turn (cap). Build blocked on it.
- The 1280x720 payoff frame: dev tree red as before (23.63 ms), packed build not run.
- Probe checks still red: audit574_a5 3 (intended change), audit579_aim 1 and audit581_book 1 (open-space
  fallback ray). No suite-wide run to see whether other probes read the raw third-person ray.
- The "before" contrast in the hand check at the settled camera: the orb box sat 6 cm under the old
  camera ray at that bob moment, so the old code caught the lantern by the assist; the orb capture is
  measured in the 647b diag instead (camera ray hit FunPickup26, assist off).
- No human play, no packed build, no export.
