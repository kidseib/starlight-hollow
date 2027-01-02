# Piece 742: solid props (raised hoop, perch rail and vane, Hollow glow seats and stems)

Tree: `C:\Users\error\freebuff\projects\StarlightHollow`, branch `godot-development`.
Base HEAD = origin = `78c6d2f7c75b5399c30c5983362a15f5fe342032`.
Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe` (version `godot-alpha.11.129`).
VERSION is not bumped. Nothing was built or exported. No preset, pin, bar, threshold or
test value was loosened; one test's expected-collider list had to be extended (see "Test
edit").

Problem: a child walked straight through the Grove roll stand's raised hoop (with its two
posts and base ring), the Falls perch rail and vane pole, and Hollow's `GlowSeat0..5` /
`GlowStem0..5`.

**Piece 744 correction.** The 743 audit (`docs/qa/743-audit-742.md`) found that the 742
base-ring collision turned the Grove hoop into a cage (NO-GO). The wrong numbers and
wording in sections 2, 3, 4, 6, 7 and 11 are corrected here, and section 12 records the
744 fix with its measurements. The full 744 record is `docs/qa/744-cage-fix.md`.

## Commands (all logs in `docs/qa/742/logs/`)

Probe: `godot/tools/qa/qa_742_solid_props.gd` (snapshot in
`docs/qa/742/scripts/qa_742_solid_props.gd`). Modes: `walk` (headless, the suite entry),
`pins` and `stills` (windowed). Env: `STARLIGHT_QA_742_STATE=before|after`,
`STARLIGHT_QA_742_MODE=walk|pins|stills`.

```
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
# walk (suite entry)
STARLIGHT_QA_742_STATE=after "$G" --headless --audio-driver Dummy --path godot \
  --script res://tools/qa/qa_742_solid_props.gd -- <outdir>
# pins / stills (windowed)
STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_742_STATE=after STARLIGHT_QA_742_MODE=pins "$G" \
  --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot \
  --script res://tools/qa/qa_742_solid_props.gd -- <outdir>
STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_742_STATE=after STARLIGHT_QA_742_MODE=stills "$G" \
  --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot \
  --script res://tools/qa/qa_742_solid_props.gd -- C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/742
# pins + draws (the pinned tool, probe_731 mode world; copied in, run, removed)
cp docs/qa/731/scripts/probe_731.gd godot/tools/qa/qa_731_probe.gd
STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=after STARLIGHT_QA_731_TAG=742 "$G" \
  --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot \
  --script res://tools/qa/qa_731_probe.gd -- <outdir>
# 737 aim and 738 camscan on this tree
TREE_ROOT=$PWD bash docs/qa/737/scripts/run-737-probe.sh 737 after aim <log>
TREE_ROOT=$PWD bash docs/qa/738/scripts/run-738-probe.sh 738 after camscan <log>
# wind lift
"$G" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_wind_lift.gd
```

The "before" numbers were measured on the product files of HEAD (`git stash push --
godot/world/roll_stand.gd godot/world/adventure/island_runtime.gd
godot/tools/qa/qa_roll_stand.gd`, run, `git stash pop`; script
`docs/qa/742/scripts/run-before-742.sh`).

## 1. Before: the pass-through list (probe mode walk, state=before)

74 checks, 19 failures, 76 s (`logs/probe_before.log`). Every prop in the brief let the
child through; none of them already stopped her.

| Prop | Walk | Before result |
|---|---|---|
| Raised hoop (Grove roll stand, ring axis at (34.0, 0.368, -5.0), ground 0.309) | hoop_n (-z from z -3) | through: closest approach 0.025 m from ring axis, end (34.0, 0.33, -5.18) |
| | hoop_s (+z from z -7) | through: 0.025 m, end (34.0, 0.33, -4.82) |
| | hoop_e (-x from x 36) | through: 0.024 m, end (33.82, 0.32, -5.0) |
| | hoop_ne (diagonal) | through: 0.090 m, end (29.21, 0.08, -10.06) |
| | running jump from 2.2 m (hoop_run_jump_220) | passed through: end z -13.80 (ring z -5.0), far side |
| | dropped above the hoop band (hoop_land_unlit / hoop_land_lit) | fell through to y 0.35 / 0.36 (no landing) |
| Perch rail (cap top 6.642, rail line 1.74 m from cap centre, rail top 7.241) | rail_n / rail_s / rail_e | through and off the cap: walked 8.392 / 8.310 / 8.471 m and fell (end y 0.37 / 0.56 / 0.28) |
| | rail_ne (corner post and rails) | through: dx = dz 6.196 m, fell |
| | rail_w | open (walked 8.393 m, fell); see section 2: still open by design |
| Vane pole (axis (15.5, 25.5), r 0.045) | vane_w / vane_nw | through: closest approach 0.008 / 0.013 m to the pole axis, fell |
| Glow seats + stems (Hollow) | seat0..5_in (inward) | through: closest approach to the seat axis 0.017 / 0.021 / 0.017 / 0.019 / 0.055 / 0.080 m |
| | seat0..5_tan (along the ring) | through: 0.017 / 0.020 / 0.016 / 0.019 / 0.055 / 0.079 m |

Seat positions (measured): seat0 (7.300, 8.700), seat1 (5.592, 13.392), seat2 (-7.300,
8.700), seat3 (-5.592, 4.008), seat4 (3.650, 2.378), seat5 (6.860, 6.203).

## 2. What was added

All new shapes are on layer 1 (`collision_mask = 0`), shaped to the visible pieces.

**Grove roll stand, `godot/world/roll_stand.gd`** (the only body that already holds the
hoop is `BallBody`, which holds the rolling ball and its trough stone, not the ring): new
`StaticBody3D` **`StandRing`** parented to `ring_node` (so it moves with the ring), in
`camera_ignored_solids`:
- 2 post boxes `0.06 x (POST_TOP 1.70 - BASE_RING_Y 0.22) x 0.06` at `(±0.78, 0.96, 0)`.
- 12 base-ring boxes (`BASE_BOX_SEG`), radial 0.68..0.84, top at `BASE_COL_TOP = 0.50`.
  **744: 7 of 12 remain; boxes 4..8 (the west half) are removed, see section 12.**
  The visible base band top is 0.30; a collider ending at 0.30 was climbed on a diagonal
  approach (measured hover 0.190 m), so the collider runs to 0.50, where it meets the
  capsule's vertical side.
- 24 hoop boxes (`HoopBox`, `RING_BOX_SEG`), centre radius 0.78, radial 0.28, height 0.28
  at `RING_Y = 1.74`; and 24 lit boxes (`HoopBoxLit`, x1.22 about the ring origin at
  y 2.1228). `_apply_lit_look` enables one set and disables the other (`set_deferred`).
- Trimesh was rejected: the capsule penetrated and rested inside the round tube (measured
  resting y 2.09 against a tube top of 2.248).

**Falls wind perch, `godot/world/adventure/island_runtime.gd` `_add_perch_dress`**: new
`StaticBody3D` **`PerchRailBody`**, child of `wind_perch`, in `camera_ignored_solids`:
- 7 boxes reusing the exact visible `rail[i]` transforms (basis scale as size, origin as
  position; `HEIGHT = 6.40` local):
  - 4 posts at `(±1.74, 6.71, ±1.74)`, 0.12 x 0.62 x 0.12 (top 7.02 local = 7.241 world).
  - south bar `(0, 6.97, -1.74)` and north bar `(0, 6.97, 1.74)` (3.6 x 0.1 x 0.12).
  - east bar `(1.74, 6.97, 0)` (0.12 x 0.1 x 3.6).
  - **The west bar `rail[5]` `(-1.74, 6.97, 0)` has NO collider.** The wind column's ride
    (piece 162, `qa_wind_lift`) leaves the column at (11.0, 6.754, 23.98) with the
    capsule bottom at the origin (6.754) and the rail top at 7.241, i.e. the capsule
    crosses the west rail line (x 12.26) about 0.5 m below the rail top. With a solid
    west bar the glide-in is stopped at the rail face: measured `qa_wind_lift` 25 checks,
    2 failures (the two release-count checks), releases 38 (third) / 7 (first). The probe
    still reports `on_perch=true` at `end_y` 6.69 (third) / 6.57 (first), within 0.07 m of
    the 6.62 cap top (the probe's rule is `|y - perch_top| < 0.35`). A west-bar
    collider tall enough to stop a walking child on the cap (top above the standing
    capsule's bottom sphere centre, 6.642 + 0.33 = 6.97) is also hit by the glider's
    capsule (bottom 6.754 at exit), and the wind is the only way onto the perch. So the
    west bar stays visible decoration. `qa_wind_lift` with the west bar open is 25
    checks, 0 failures, 14 s, releases 1, end_y 6.64, `on_perch=true` (identical
    before/after).
- vane pole: cylinder r 0.045, h 1.85 at `vane.position + (0, 0.925, 0)` (world axis
  (15.5, 25.5)).
- The vane head above the pole (crossbar, arrow, fin, streamers) has NO collider: it sits
  at capsule-head height over the south-east corner of the cap where the child can stand
  under it; colliding it would shorten the chase boom there. Reported as not fixed.

**Hollow, `island_runtime.gd` `_add_hollow_dress_727`**: the Hollow dress group holds no
body of its own (`dress_bodies 0`), so a new `StaticBody3D` **`HollowOrbSolids742`** was
added to the island root (not in `camera_ignored_solids`; it stays below camera height):
- 6 seat cylinders r 0.16, h 0.05 at the visible seat centres (ground + 0.165).
- 6 stem cylinders r 0.035, h 0.51 at ground + 0.44.

**Body count**: Hollow bodies 198 -> **199** (the one new Hollow body; the Grove and Falls
bodies are on other islands and carry the same 198 convention: `bodies_all` is counted per
loaded island). Measured: pins before `bodies_all=198`, after `bodies_all=199`,
`orb_bodies=1 orb_shapes=12`; `camera_ignored_group=6` in both (738/740 probe views
unchanged).

**One test line changed**: `qa_roll_stand.gd`'s `_check_site_clear` expected list went
from `["BallBody"]` to `["BallBody", "StandRing"]`, it is still an exact list, and the
new body sits inside the corridor box. Nothing else in the test changed. `qa_roll_stand`:
116 checks, 0 failures, 149 s (`logs/roll_stand_after.log`).

**Suite entry**: `godot/tools/qa/run_suite.sh` line 54 `"solid_props742||tools/qa/qa_742_solid_props.gd"`,
127 -> 128 entries.

## 3. Walk numbers after (probe mode walk, state=after: 74 checks, 0 failures, 87 s)

| Prop | Walk | After (before) |
|---|---|---|
| Hoop | hoop_n | stopped at flat 1.170 m from ring axis (before through, 0.025) |
| | hoop_s | stopped 1.185 (0.025) |
| | hoop_e | stopped 1.170 (0.024) |
| | hoop_ne | stopped 1.193 (0.090) |
| | hoop_run_jump_220 | rise 1.750, blocked at 1.170, far_side=false (before passed to z -13.80); this one 2.2 m start only: the 16-case scan (section 4, section 12) shows a running jump is not stopped by the ring |
| | 744 east take-off scan (16 cases), inside escape, walk-in gap | section 12 |
| Past hoop | hoop_past_050 / _150 (2.6 m walk at 0.5 / 1.5 m lateral) | full: along 2.748 m, short 0.000, lateral 0.000, hover 0.001 / 0.001 |
| Perch rail | rail_n / rail_s / rail_e | stopped along 1.345 m, fell=false (before through 8.392 / 8.310 / 8.471, fell) |
| | rail_ne | stopped dx = dz 1.235 (before 6.196, fell) |
| | rail_w | open: along 8.393, fell (before 8.393) - not fixed, see section 2 |
| Vane | vane_w / vane_nw | rod_min 0.377 / 0.375 m from pole axis, fell=false (before 0.008 / 0.013, fell) |
| Past rail | rail_past_050 / _150 (1.70 m path at 0.5 / 1.5 m off the rail) | full: along 1.842, short 0.000, lateral 0.000, hover 0.000, cap_off <= 0.001 |
| Past vane | vane_past_050 / _150 (0.90 / 0.80 m path at 0.5 / 1.5 m) | full: along 1.048 / 0.935, short 0.000, lateral 0.000, hover 0.000 |
| Seats | seat0..5_in | blocked at axis_min 0.469 / 0.476 / 0.468 / 0.464 / 0.459 / 0.465 (before 0.017 / 0.021 / 0.017 / 0.019 / 0.055 / 0.080) |
| | seat0..5_tan | blocked at 0.439 / 0.442 / 0.471 / 0.464 / 0.459 / 0.453 (before 0.017 / 0.020 / 0.016 / 0.019 / 0.055 / 0.079) |
| Past seats | 12 walks (0.5 / 1.5 m, 2.20 m path each) | all full: short 0.000, lateral <= 0.017, hover <= 0.003 |
| Not stuck / not pushed up | all walks above | no short walk (short 0.000), hover max: hoop 0.001 m, cap 0.001 m, Hollow 0.009 m (raw y on the bowl slope up to 0.132 m, height over terrain 0.002 m) |

Hollow summary: `stop_min=0.439 hover_max=0.009`.

## 4. Hoop jump and landing

- `hoop_jump_hole`: standing jump in the hoop hole: rise 1.747, lands back flat 0.000
  (before 1.747, flat 0.000; the earlier 1.146 was the old probe holding Space).
- `hoop_run_jump_220`: one 2.2 m start: blocked at flat 1.170, rises 1.750. This single
  start is stopped at the base ring; it does not mean a running jump is stopped (next
  bullet).
- Real running-jump behaviour (743 audit, `docs/qa/743/logs/cage-743.log`; repeated in
  section 12): the 16-case east scan (11 take-offs 2.0..3.6 m, plus a 3.0 m start with a
  jump delay of 0/4/8/12/16 frames) gives: 2.0/2.2/2.4 m -> blocked at flat 1.170; 2.6 m,
  2.7 m and the 3.0 m delay-4 start -> **land inside the base ring at flat 0.349 m**;
  2.5 m, 2.8..3.6 m and the 3.0 m delay-0 start -> **clear the whole ring to the far
  side** (flat 3.269 m). So 3 of 16 land inside and 10 of 16 pass over the ring. Before
  742 the ring had no collider at all (the child walked and jumped through it). After
  742 a running jump could land inside the base ring and the child could not get out:
  8 walk+jump directions ended at flat 0.349..0.360 m and a 400-frame hold stayed at
  flat 0.349 m. The 744 fix is in section 12.
- Hole vs hoop: the jump's feet rise is 1.747..1.750 m; the unlit hoop top is 2.248 world
  = **1.939 m** above the ground at the ring (ground 0.309; lit 2.661 = **2.353 m**;
  2.248 and 2.661 are above the ring origin at y 0.368). So the child cannot jump up onto
  the hoop from the ground.
- Landing on the hoop is proven only by the drop test: `hoop_land_unlit` rests at y 2.27
  on the top (hoop_top 2.248, radial 0.780); `hoop_land_lit` rests at y 2.68 (lit top
  2.681, radial 0.952). Before: fell through (y 0.35 / 0.36). Not tested: the child
  cannot balance on the 0.55 m wide hoop top by walking (not reachable by jump).

## 5. Camera (738 rule)

742 probe sweep (chase camera, point query + ray per sample; `cam_inside_new` = camera
centre inside a new solid; `new_between` = new solid on the cam->child segment; `within
21cm` = camera sphere within 0.21 m of a new solid; `boom_short_by_rule` = the 737
stone/occluder rule shortened the boom; `arm_caught_without_rule` = the chase arm
(head->arm end) hit a new body but the arm ignores `camera_ignored_solids`):

| Zone | heads / samples | before | after |
|---|---|---|---|
| Grove hoop | 40 / 4480 | all 0 (no new body) | cam_inside 0, new_between 0, within21cm 216, boom_short_by_rule 216, explained_by_new 216, unexplained 0, arm_caught_without_rule 519, cut_sum 753.37 m, cut_max 4.132 m |
| Falls perch | 49 / 5488 | all 0 (no new body) | cam_inside 0, new_between 0, within21cm 90, boom_short_by_rule 95, explained_by_new 95, unexplained 0, arm_caught_without_rule 294, cut_sum 195.28 m, cut_max 4.468 m |
| Hollow seats | 144 / 16128 | cam_inside 0, new_between 0, within21cm 0, boom_short 4, by_moon_stone 4, unexplained 0, arm_caught 8 | cam_inside 0, new_between 0, within21cm 0, boom_short 4, explained_by_new 0, by_moon_stone 4, unexplained 0, arm_caught 8 |

The arm-caught counts in Grove and Falls are the new bodies being hit by the arm ray while
in `camera_ignored_solids`: the arm rule did not shorten on them (`boom_short_by_rule` is
the sightline rule only). First-person eye push (`explorer.camera_push`) over 5 mm: 0 on
24 (grove) + 25 (falls) + 48 (hollow) stands, max_push 0.0000.

738 camscan (probe_738 mode camscan, 108,864 samples around the six moon stones): before
and after lines are identical (0 differences):
- after: `cam_inside=0 stone_between=0 reachable_between=0 reachable_low_between=0
  cam_sphere_touch=4861 cam_within_5cm_of_surface=246 cam_min_clear=0.003
  cam_mean_clear=3.730`.
- before (735 rule): `cam_inside=0 stone_between=4009 reachable=2162 reachable_low=760
  cam_sphere_touch=699 cam_within_5cm_of_surface=136 cam_min_clear=0.000`;
  `pullin_where_old_cam_clear=585`, all attributed to `MoonSolid0..5` ray_body / foot_rim,
  none to the new Hollow orb body; `cut_sum=319.00 cut_max=1.349 m`.
- 5 checks, 0 failures, 170 s before / 176 s after (`logs/camscan738_before.log`,
  `logs/camscan738_after.log`).

## 6. Aim (737 probe mode aim)

322 `QA737 aim state=` lines, identical before and after (0 differences); 307 of them
`fired=true` and 15 not fired. The log has 313 lines with `fired=true`: the 307 aim-state
lines plus 6 `QA737 away ... turn=0 ... fired=true` control lines. 26 checks, 0
failures: before 227 s, after 226 s
(`logs/aim737_before.log`, `logs/aim737_after.log`).

## 7. Wind lift (qa_wind_lift)

With the west bar open (the shipped state): before and after identical, 25 checks, 0
failures, 14 s. (With a solid west bar: 25 checks, 2 failures, releases 38 / 7, and the
probe still ends `on_perch=true` at `end_y` 6.69 / 6.57, see section 2.) Third person: entered=true,
catches=1, peak=6.73 (cap 6.99), over_cap_frames=0, released at (11.0, 6.754, 23.98),
vy=1.25, to_perch=3.00, releases=1, end_y=6.64, `on_perch=true`. First person: peak=6.73,
released at (11.018, 6.754, 24.001), releases=1, end_y=6.64, `on_perch=true`.
(`logs/wind_lift_before.log`, `logs/wind_lift_after.log`.)

## 8. Pins and draws (windowed, 1280x720, 1422x800 image)

probe_731 mode world (`logs/world731_before.log`, `logs/world731_after.log`):

| Pin | before | after | 739/740 pin |
|---|---|---|---|
| bodies_all (Hollow) | 198 | 199 | 198 -> the one new Hollow body, `HollowOrbSolids742` |
| camera occluders | 122 | 122 | 122 |
| lights | 9 | 9 | 9 |
| shadow casters | 306 (Mesh 277, MultiMesh 6, Particles 6, Sprite 17) | 306 (same split) | 306 |
| moon solids | 6 | 6 | 6 |
| dress batches | 3 | 3 | 3 |
| dress bodies / lights / shadow | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| draws arrival / mid / observatory / wishing / path | 374 / 161 / 214 / 277 / 393.5 | 374 / 161 / 214 / 275 / 393 | 374 / 161 / 214 / 275 / 393 |

**One pin moved**: Hollow bodies 198 -> 199 for `HollowOrbSolids742`. The other pins and
all five draws equal the pins. This was the only way to stop the child walking through
the seats: the Hollow dress group holds no `StaticBody3D` (`dress_bodies 0`) and no
existing body covers the seat or stem positions. No pin value was pushed.

The after draws are the pins exactly: 374 / 161 / 214 / 275 / 393. Node, surface,
instance, triangle and material counts are equal before/after and equal to the 740 pack
log (328/342/4403/414701, 361/375/4436/465915, 328/342/4403/414701, 361/375/4436/465915,
348/362/4423/455923). The before wish/path re-measure (277 / 393.5) is the 6-frame
averaging jitter of the same probe.

742 probe mode pins (independent placement, same counts):
- before: `bodies_all=198 ... orb_bodies=0 camera_ignored_group=6`, draws 374 / 161 / 214 / 275 / 393.
- after: `bodies_all=199 ... orb_bodies=1 orb_shapes=12 camera_ignored_group=6`, draws 374 / 161 / 216 / 275 / 393 (observatory 216 vs 214: instant count, +-2 frames).

## 9. Stills (`docs/qa/742/`)

First-person eye views at low-tide (day), taken before (HEAD) and after:
- `hoop_before.png` / `hoop_after.png`: face-on from beyond the ring on the trough axis, 3.20 m from the ring axis; the raised hoop, its two posts, the base ring and the trough.
- `perch_before.png` / `perch_after.png`: the child on the cap looking at the north-east rail corner and the vane pole.
- `seat_before.png` / `seat_after.png`: Hollow `GlowSeat0` / `GlowStem0` from 1.60 m on the court side.

Look: no mesh, material or size change in the product edits (only `StaticBody3D` /
`CollisionShape3D` nodes). The before/after pairs show the same geometry; only animation
(wind rings, bee, flutter) moves between shots. The hoop's lit/unlit look is the same
code path as before (`_apply_lit_look` now also toggles the two box sets).

## 10. Full suite (clean clone)

Fresh clone of the pushed commit `39f5005e943053e8760538d54f7f5474ef0b6c7c`
(`git clone --shared --branch godot-development`, HEAD = origin = `39f5005e...`). The
first gate script died during its clone (a `--no-hardlinks` clone timed out and a `--local`
clone failed at checkout), so this run is the rerun from the clean clone of the same
commit. The clone was imported headless once (import exit 0). The import rewrote the
line endings of 1027 tracked `.import` files and generated 24 untracked files; the
tracked files were restored with `git checkout -- .` and the untracked files removed,
so the tree was clean before the suite started (`status=0 entries`). The suite ran
through `godot/tools/qa/run_suite.sh` with `GODOT=<console exe>` and
`QA_LOG_DIR=<clone-out>`, from 13:07:16 to 14:01:36 (the summary file stamps it
`2027-01-01 22:01:35 UTC`, commit `39f5005e943053e8760538d54f7f5474ef0b6c7c`).

Result (`logs/suite-summary.txt`, `logs/suite.log`, `logs/suite-run.log`):
- exit code **0**, verdict **SUITE PASSED**, `tree=clean`, `commit=39f5005e...`
- **entries=128** (the 127 existing entries plus the new `solid_props742` entry)
- **checks: pass-lines=5420, fail-lines=0** (128 `ok` entries, 0 `FAIL` lines)
- **wall time 3259 s (54 min 19 s)**
- `solid_props742`: 74 checks, 0 failures, 90 s (`logs/suite-solid_props742.log`);
  `wind_lift`, `roll_stand`, `collision_audit`: 0 failures.
- the clone tree was still clean after the suite (`status after suite: 0 entries`).

## 11. Not fixed, not proven

- **Perch rail west bar: still walk-through.** Left without a collider so the wind ride
  can land on the perch. With a solid west bar `qa_wind_lift` fails 2 of 25 checks (the
  release counts, 38 / 7) but still ends `on_perch=true` at `end_y` 6.69 (third) / 6.57
  (first), so "never lands" is wrong; the reason to leave it open is the failing probe.
  The child can still walk off the cap through the west bar.
- **Vane head not collided** (crossbar, arrow, fin, streamers above the pole): would
  collapse the chase camera at the south-east corner; the child can pass through the
  crossbar/streamers.
- The child cannot reach the top of the hoop by jumping (rise 1.750 vs 1.939 m; lit
  2.353 m); landing on the hoop is proven only by the drop test, not by walking or
  jumping onto it.
- **Other visibly solid props are still walk-through (pre-existing, known, not fixed,
  outside 742's scope).** Measured by the 743 audit (`docs/qa/743/logs/sweep-743.log`,
  `walk-743.log`): Hollow `Hourglass` (1.9 m tall, layer 2 only), `LooseStone`
  (1.47 m wide, layer 2 only), three wishing lanterns (up to 2.3 m tall, layer-0 bodies
  only), the honey sculpt, a path lantern (no body), the Grove trough rails and the start
  end stop, and the nook pedestal. None was given a collider by 742; none is fixed by
  742 or 744.
- **No placed stand in the Peaks, Words or Cove**: `roll_stands` is Grove 1, Falls 0,
  Peaks 0, Words 0, Cove 0 (the Peaks and Words entries in `content.json` have
  `placed: false`). The Grove is the only stand area, so no stand area exists in the
  other zones to walk into.
- Camera sweeps sample fixed stands and yaw/pitch grids (742 probe: 40 + 49 + 144 heads;
  738 camscan: 108,864 samples around the moon stones); a pull-in at an unsampled stand
  is not proven absent. The Grove/Falls `within 21 cm` pull-ins are the 737 sightline rule
  acting on the new bodies (explained, cut_sum above), not the arm.
- Frame time / performance with the new colliders was not measured (no cost run);
  probe and focused-run wall times are reported only as run times.

## 12. 744: the base-ring cage fix (743 audit must-fix 1)

Full record with logs, stills, pins and suite: `docs/qa/744-cage-fix.md`.

- **What changed.** `StandRing`'s base band no longer has all 12 boxes: boxes 4..8 are
  left out (`BASE_BOX_OPEN` in `godot/world/roll_stand.gd`), the west half toward the
  nook. The band is open from 108.14 to 251.86 deg at its inner corners (143.72 deg), with
  the west post standing free in it. The 2 posts and the 24+24 hoop boxes stay solid and
  unchanged. The visible base ring, posts and hoop are untouched (collision only, same
  look).
- **Why this fix.** Removing all 12 base boxes lets a ground walk pass under the hoop
  from the north, south and north-east (the hoop is 1.66 m above the ground, the capsule
  1.48 m), so the walk-in stop would be lost. Cutting the west half keeps every walk-in
  stopped and stops the most pass-throughs: 7 of 12 base boxes stay solid.
- **East take-off scan (same 16 cases as the audit).** 2.0/2.2/2.4 m -> 1.170; 2.5 m ->
  3.269; 2.6 m and 2.7 m -> 0.404 (inside the footprint, against the west post); 2.8..
  3.6 m -> 3.269/3.270; 3.0 m delay 0 -> 3.269, delay 4 -> 0.404, delay 8/12/16 ->
  1.170/1.171/1.171. **Inside count 3 of 16 by the audit's flat<0.58 measure, 0 trapped**:
  the 3 inside ends leave in a 140-frame walk+jump NW follow-up to flat 12.68 m. The 3
  cannot be made 0 while both posts and the hoop stay solid: the 2.6/2.7 jumps clear the
  hoop's top edge at 2.18 m and drop into the hole (measured with all 12 base boxes
  removed: end still flat 0.404 against the west post), and the west post sits on the
  straight-west escape line (stop 0.419 m). On the old 12-box ring the same check fails:
  3 inside, 3 trapped.
- **Inside escape (8 directions from the ring centre, 140 frames W + jump each).** End
  flat 0.350 / 0.359 / 0.350 / **8.945** / 0.419 / **8.943** / 0.349 / 0.360: directions
  3 (NW) and 5 (SW) walk and jump out past the west post to 8.94 m; the other six end
  against the base boxes or the west post. Not enclosed (2 of 8 escape). On the old
  12-box ring: 0 of 8 escape, best flat 0.361 m.
- **Walk-in (after 744):** north stop 1.170 m from the axis (gap 0.000 m to the 0.84 m
  visible base ring), south 1.185 (0.015), east 1.170 (0.000), north-east 1.193 (0.023).
- **Probe:** 80 checks, 0 failures, 164 s after (`logs/probe_after.log`); on the pre-744
  product tree 80 checks, 2 failures (`logs/probe_pre744.log`), the two new cage checks.
  The probe's suite entry is still `solid_props742`, now 80 checks.
- **Pins and draws** unchanged: 199 / 122 / 9 / 306 / 6 / 3, draws 374 / 161 / 214 /
  275 / 393; `qa_wind_lift` 25 checks 0 failures; 737 aim 26 checks 0 failures (322 aim
  lines, 307 fired=true; 321 of 322 lines byte-identical to 742, one extra ambient
  line), 738 camscan 5 checks 0 failures and every number equal to 742;
  stills `docs/qa/744/hoop_before.png` / `hoop_after.png` look the same (0.273 % of
  pixels differ by more than 13/255, animation only).
