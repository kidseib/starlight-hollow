# 745 audit: the 744 Grove hoop base-ring fix

Read-only audit of piece 744 (re-audit of the 743 NO-GO). Date 2027-01-02.
Branch `godot-development`.

State audited: HEAD = origin = `a7e02c36fba60897d76ca54f2662342da6e49a24`
(product commit `260f5e3c`, record commit `a7e02c36`) on top of `13f9286`.
Tracked tree clean. `godot/VERSION` = `godot-alpha.11.129`, the same as `13f9286`.

Product diff `13f9286..HEAD` (only two files in `godot/`):
- `godot/world/roll_stand.gd` (+17 / -5): `BASE_BOX_OPEN := [4, 5, 6, 7, 8]`, a `skip`
  argument on `_ring_boxes`, comments.
- `godot/tools/qa/qa_742_solid_props.gd` (+98): the new checks (16-take-off east
  scan, inside escape, walk-in gap) and the pre-744 comparison switch.
Everything else in the range is `docs/qa/742-solid-props.md` and the `docs/qa/744/`
record (logs, scripts, six PNGs). No build script, export preset, `run_suite.sh`,
`.pck` or `.exe` is in the diff.

Method: every run below was made by me, in a clean clone of `godot-development`
at `a7e02c3` (`/c/Users/error/freebuff/build/745-clone`, imported headless, tracked
tree clean), not in the main tree. My probe scripts are in `docs/qa/745/scripts/`
and all logs in `docs/qa/745/logs/` (untracked, like the other audit logs); only
this document is committed. Two diagnostics and the pre-744 check used a temporary
one-line patch in the throwaway clone, restored and verified clean afterwards
(`git status --porcelain --untracked-files=no` = 0). Nothing in the main tree's
product or test code was changed.

## Verdict: GO

The 743 blocking defect is fixed. 744's numbers are accurate: I reproduced 80
checks / 0 failures, 3 inside of 16 take-offs (not 0), 2 of 8 escape directions
with best 8.945 m, no trapped state, the walk-in gaps, the pre-744 0 of 8 / 0.361 m,
and the full suite. My own wider search (196 cases plus 14 in the homed state, 50
flagged ends, 31 escape tests) found no enclosed end: every inside landing spot
walks or jumps out round the west post (2 of 8 directions, 400-frame hold also
leaves). The literal brief line "inside count must be 0" is not met; I accept the
deviation because inside = 0 and "keep the 2 posts solid" cannot both hold here,
and the safety goal (the child can always get out) is met and tested.

Non-blocking follow-ups (none blocks 744):
1. Wrong opening-angle figure, in three places: `docs/qa/742-solid-props.md` line
   346, `docs/qa/744-cage-fix.md` line 26, `godot/world/roll_stand.gd` lines
   162-163: "109.8 to 250.2 deg ... 140.4 deg". Measured inner corners of BaseBox3
   and BaseBox9: 108.14 and 251.86 deg, opening 143.72 deg. No behaviour effect.
2. A pre-existing snag on the top corner of the nook gate (`GateBody`, piece 688,
   untouched by 742/744, 1.25 m from the ring): one run in seven after 744, none
   in six before, ended resting on the gate corner (details in item 3). It is not
   an enclosure (frees along the gate). Record it for a later piece.
3. Optional record note: inside = 0 is reached only by deleting the west post
   collider (my diagnostic numbers in item 2).

## Item 1: the three required checks in a clean clone

Command (clean clone): `STARLIGHT_QA_742_STATE=after Godot --headless --audio-driver
Dummy --path <clone>/godot --script res://tools/qa/qa_742_solid_props.gd -- <out>`
Log: `docs/qa/745/logs/req.log`. Exit 0, **80 checks, 0 failures, 165 s**.

| Check | 744's claim | My run |
|---|---|---|
| East take-off scan, 16 cases | inside 3 of 16, trapped 0 | inside **3 of 16**, trapped 0 |
| Inside escape, 8 directions | 2 of 8, best 8.943 (NW/SW) | **2 of 8**: dir 3 (NW) 8.945 m, dir 5 (SW) 8.943 m |
| Walk-in gap N / S / E / NE | 1.170/0.000, 1.185/0.015, 1.170/0.000, 1.193/0.023 | same: 1.170/0.000, 1.185/0.015, 1.170/0.000, 1.193/0.023 |
| Pre-744 (`13f9286` roll_stand.gd) | 0 of 8 escape, best 0.361 | 0 of 8, best 0.361, trapped = true |

Do the numbers match 744's claim? Yes, all of them, with two small notes:
- The 3 inside landings are the 2.6 m, 2.7 m and 3.0 m-delay-4 runs; all end at
  `(33.60, 0.32, -5.00)`, flat 0.404 m from the ring axis (against the west post).
  The follow-ups (walk + jump) end at 12.686, 12.676, 12.685 m, out = true. The
  other 13: 2.0/2.2/2.4 m and 3.0 m delay 8/12/16 stop at 1.170/1.171 m; 2.5 m,
  2.8-3.6 m and delay 0 pass to 3.269/3.270 m.
- The brief quotes "best 8.943 m"; 8.943 is the SW direction, the maximum is
  8.945 m (NW). 744's own table gives both.
- Inside escape: the other six end at 0.350, 0.359, 0.350, 0.419 (west post),
  0.349, 0.360; end states inside = 6, trapped = false.
- Pre-744 run (`git checkout 13f9286 -- godot/world/roll_stand.gd` in the clone,
  restored): 80 checks, **2 failures** (the new inside-escape and no-trap checks,
  as expected), 162 s; inside 3 of 16 with follow-ups 0.361/0.361/0.362 all
  out = false, trapped = 3; escape 0 of 8 dirs (0.349..0.361), trapped = true.

## Item 2: is inside = 3 safe, or must inside be 0?

Measured geometry (my probe, mode `geom`, log `geom.log`, 15 checks 0 failures):
- `StandRing` has 57 shapes: 2 posts, 7 base boxes (BaseBox 0, 1, 2, 3, 9, 10, 11;
  4..8 absent), 24 hoop, 24 lit hoop; layer 1, mask 0, in `camera_ignored_solids`;
  unlit 33 enabled / 24 disabled, lit 33 / 24, 33 / 24 behind.
- Posts: 0.06 x 1.48 x 0.06 m boxes at x = 33.22 and 34.78 (0.78 m from the axis),
  collider = visible mesh (0.0000 error).
- Base band: radial 0.68..0.84 m, collider top 0.559 m above ground. Opening
  between the inner corners of BaseBox3 and BaseBox9: 108.14..251.86 deg =
  **143.72 deg** on the west side.
- Hoop top: unlit 2.2479 world = 1.9390 above ground (0.309); lit 2.6615 =
  2.3526. Hoop bottom 1.659 above ground (head room under the hoop).

Evidence on the open question:
- **The 3 inside landings escape.** In the 16-case scan the inside ends get 2 of 8
  directions out (8.945 / 8.943 m), 400-frame hold out. In my wider search (item
  3) every inside end I could produce escaped the same way: 9 placed inside
  positions (centre + 8 at r = 0.30 m), 6 walks in from the west through the
  opening, 2 standing jumps at the ring edge, 3 centre drops, the 0.404 landing:
  each has dirs_out = 2 (NW and SW, round the west post), best 4.08..8.55 m, and
  hold_out = true. Straight west is the only blocked axis (0.419 m: the 0.06 m
  post); north, east and south are blocked by base boxes (0.349..0.360 m).
- **Removing all 12 base boxes does not give inside = 0.** Diagnostic (clone
  patch `BASE_BOX_OPEN := [0..11]`, restored; log `diag_allboxes.log`): 80 checks,
  7 failures, 160 s. Walk-ins from north, south and NE now pass under the hoop
  (stops 0.025 / 0.025 / 0.090 m from the axis, through = true); east still stops
  at 1.140 m (east post). East scan still inside **3** of 16 (0.404, 2.6/2.7/delay
  4); inside escape 6 of 8, best 9.380. This confirms 744's statement.
- **Removing the west post collider does give inside = 0.** Diagnostic (clone
  patch of the post loop `for side: float in [-1.0, 1.0]` to `[1.0]`, 7 base
  boxes kept, restored; log `diag_nowpost.log`): 80 checks, **0 failures**, 154 s.
  East scan inside **0 of 16**: the 2.6/2.7/delay 4 runs now end on open ground
  at `(32.90, 0.30, -5.00)`, flat 1.100 m (out through the opening). Walk-ins
  N/S/E/NE unchanged (1.170 / 1.185 / 1.170 / 1.193, still PASS). Escape 3 of 8,
  best 8.945. Cost: the visible west post becomes walk-through (the brief says
  keep both posts solid); a walk from the west doorway with the gate open ends
  1.671 m from the axis instead of 1.200 m (`extra_nowpost.log`).
- So the brief's two lines conflict: "inside count must be 0" and "keep the 2
  posts solid". 744 kept both posts solid and accepted 3 inside landings that
  all escape.

**Decision: 3 inside take-offs that all escape is safe for a child; inside need
not be 0.** In parent terms: "If your child jumps into the hoop's base ring, she
cannot get trapped there. The ring is open on its west side for 143.7 degrees,
more than a third of the circle. From every inside landing spot we could produce
(196 jump, walk and drop cases) she can walk or jump out round the west stone
post in one step; 31 escape tests held nobody. Pushing straight at the post does
nothing, but stepping left or right walks out. Before this fix she could not get
out in any of 8 directions (best 0.361 m) and stayed inside. Making the inside
count 0 would mean deleting the west post's collider, so she could walk through
the stone post; that breaks 'keep both posts solid', so the post stays and the 3
landings that all escape are accepted."

## Item 3: wider trap search

Probe `docs/qa/745/scripts/qa_745_audit.gd`, mode `trap` (headless, clean clone,
wall 1332 s, exit 0). Log `trap.log`. Each case ends with a full escape attempt:
8 directions x 100 frames W + jump; if that frees her the case passes; the
summary also reports the 400-frame held-input run in each of the 8 directions
(`hold_out`). `ENCLOSED = false` means at least one direction or held run
brought her clear of the ring and to the ground.

196 cases (+ 14 in the homed/lit state), **flagged 50, escape tests 31, enclosed 0**:
- 16 angles (every 22.5 deg) x 4 jump distances (2.5/2.6/2.7/3.0 m) + 3.0 m at
  delays 4/8/12 = 112 run-jumps.
- From the west through the opening: 9 angles (110..250 deg) x 2 distances x
  walk and jump = 36.
- Standing jumps: centre + 8 positions at 1.20 m facing the ring = 9.
- Drops: ring centre 1/2/3 m up (3); hoop band 8 angles; trough rails 18
  (x 33.17/34.83, z -4.3/-5.0/-5.7, 0.25/1.5/2.7 m up); west post top (1) = 30.
- Placed inside: centre + 8 at r = 0.30 m = 9.
- Homed/lit (ball seated): 4 angles x 3 distances run-jumps + 2 drops on the
  ball = 14; flagged 0.

Results:
- 24 ends inside the footprint: 3 east grid landings, 6 west walks in, 2
  standing jumps from the ring edge, 1 standing jump at the centre, 3 centre
  drops, 9 placed inside. Every one: dirs_out = 2, hold_out = true, best
  4.079..8.454 m.
- 26 elevated ends, all escape: 8 drops on the hoop top (dirs_out 8, best
  11.7..11.9 m); 7 trough-rail drops that land on the hoop or gate top (dirs_out
  8); 1 drop on the west post top (dirs_out 8); 9 run-jumps landing on the nook
  gate top at 1.656 m above ground (7 from the north + 2 west jumps; dirs_out 8);
  1 wedged on the gate corner (below).
- One unusual case: `grid_a293_d30_del4` (run-jump from 292.5 deg, 3.0 m,
  delay 4) ended at `(32.88, 0.82, -5.56)`, 0.555 m above ground, resting on the
  top corner of the nook gate (`GateBody` top 1.971 at x 32.55). In the 8 x
  100-frame W + jump attempts she stayed frozen in all 8; in 400-frame holds she
  stayed in 6 of 8 (dirs 0..5) and ran free in dirs 6 (-z along the gate) and 7
  (+x, -z) to 29.6 and 48.3 m. ENCLOSED = false. Diagnostic (`qa_745_diag.gd`,
  `diag.log`): contact at `(32.55, 1.97, -5.56)` on `GateBody`; vertical speed
  accumulates (-8.98) while position is frozen; holding W along -z frees her to
  ground in 30 frames, W east/west stays wedged. Repeats of this exact case
  (`qa_745_extra.gd`, `extra.log`, `extra_pre.log`): after 744 6 of 6 landed
  normally on ground at `(32.880, 0.292, -5.144)` (flat 1.129); pre-744 6 of 6
  landed on ground at `(32.880, 0.287, -5.401)` (flat 1.189). It is an
  intermittent snag (1 of 7 after 744, 0 of 6 before) on the pre-existing gate
  collider, not a ring enclosure and not a closed pocket. Follow-up 2.
- Homed/lit: 0 flagged; the seated ball + lit ring changes nothing for a child
  jumping or dropping at the ring.

## Item 4: the 742 doc corrections

Verified true against my measurements (`docs/qa/742-solid-props.md`):
- The false "running jump stopped at 1.170" line is gone; sections 3 and 4 now
  say 2.2 m only. My 2.6/2.7/3.0 m runs pass to 3.269/3.270, so they are not
  stopped. PASS.
- Hoop top 1.939 m (lit 2.353 m): measured 1.9390 and 2.3526. PASS.
- 313 aim lines = 307 aim + 6 control: my own run of `probe_737.gd` in the
  clean clone (mode aim, state after; `aim737_745.log`) gives 26 checks, 0
  failures, 230 s; 322 aim-state lines (307 fired, 15 not fired) and 313
  `fired=true` = 307 + 6 `QA737 away ... turn=0` controls; its `QA737` lines are
  identical to `docs/qa/742/logs/aim737_after.log` (0 diff). 744's aim log
  differs from the 742 log in 1 of 322 aim-state lines (one extra ambient entry
  in the `lines=[...]` list). PASS.
- West bar: in the clean clone I patched `island_runtime.gd` line 4226
  (`if i == WEST_BAR:` to `if false and i == WEST_BAR:`), restored. Patched:
  `qa_wind_lift` 25 checks, **2 failures** ("third: the release counts once
  (38)", "first: the release counts once (7)"), end_y 6.69 / 6.57,
  on_perch = true both, 23 s (`wind_westbar.log`). Unpatched: 25 checks, 0
  failures, end_y 6.64, on_perch = true, 17 s (`wind_open.log`). PASS.
- Pass-through props (my sweep on the 744 tree, 5 checks 0 failures, 44 s,
  `sweep.log`): pass through Hourglass (ends 9.878 m beyond), LooseStone (0.095),
  3 wishing lanterns (0.168/0.168/0.158), honey sculpt (0.155), path lantern
  (0.128); Grove trough rails (end x 47.31), start end stop (z 6.2 -> 0.35),
  nook pedestal (end 30.73, 0.67 past centre). Blocked: MoonSolid0 0.870,
  MoonSolid2 0.969, seat/kerb 0.456, Friend1 1.126, Curio0 0.732, nook back
  wall 1.599. Matches the doc list. PASS.
- No placed stand exists in the Peaks, Words or Cove areas (searched).

Still wrong: only the opening-angle figure - `docs/qa/742-solid-props.md` line
346, `docs/qa/744-cage-fix.md` line 26, `godot/world/roll_stand.gd` lines 162-163
say 109.8 to 250.2 deg at the inner corners (140.4 deg). Measured 108.14 to
251.86 deg (143.72 deg). Follow-up 1.

Missing: nothing from the 743 must-fix list. Optional additions: the item 2
numbers (inside = 0 only without the west post collider) and the gate-corner
snag in item 3.

## Item 5: the stills

Six PNGs exist in `docs/qa/744/` (1280x720): `hoop_before/after.png`,
`perch_before/after.png`, `seat_before/after.png`. I viewed all six: the hoop,
both posts, the base ring, the trough, the ball and the nook are the same in the
hoop pair; the perch pair and the seat pair differ only in ambient animation
frames (glow/insects). My numeric diff (`qa_745_stilldiff.gd`, `still.log`):
- hoop: changed > 13/255 = **2513 px (0.273 %)**, > 1/255 = 8543 (0.927 %),
  mean_abs 0.00071, max 231/255. **Confirms 744's claim.**
- perch: 6482 px (0.703 %), mean 0.00214, max 228.
- seat: 1405 px (0.152 %), mean 0.00057, max 218.

## Item 6: the full suite, VERSION, build/export

Suite run in my own fresh clone `/c/Users/error/freebuff/build/745-suite-clone`
(`git clone --shared` of the main repo at `a7e02c3`, branch `godot-development`;
imported headless; `git status --porcelain --untracked-files=no` = 0 before the
import, before the suite and after it), with `godot/tools/qa/run_suite.sh` and a
fresh log directory (`godot/build/qa/745-suite`, 128 log files). Logs:
`docs/qa/745/logs/suite-*` (console, summary, clone, start/end UTC, exit, wall,
status). Start 2027-01-02 02:12:15 UTC, end 03:06:45 UTC.

- entries = **128**
- pass-lines = **5426**
- fail-lines = **0**
- exit code = **0**, verdict SUITE PASSED
- wall seconds = **3158** (52 min 38 s)

Against 744's claim of 128 / 5426 / 0 / 3337 s: the counts match exactly. My wall
time is 3158 s, 179 s less than 744's 3337 s (machine load), same order.

**Confirmation for the 746 record:** the 128 / 5426 / 0 / 3337 s figure in 744 is
confirmed by count (my own run: 128 entries, 5426 pass-lines, 0 fail-lines, exit
0) with my own wall time 3158 s. The 737 aim probe and the 738 camscan probe are
not in `run_suite.sh`; they were run separately in this audit, 26/0 (aim) and 5/0
(camscan).

Inside that suite:
- `solid_props742.log`: 80 checks, 0 failures, 162 s; inside 3 of 16, escape
  2 of 8, best 8.945 (`suite-solid_props742.log`).
- `roll_stand.log`: `QA qa_roll_stand: 116 check(s), 0 failure(s), 155 s`
  (`suite-roll_stand.log`). Matches 744's 116 / 0.
- `wind_lift.log`: `QA qa_wind_lift: 25 check(s), 0 failure(s), 15 s` (744:
  25 / 0).
- The 737 aim probe and the 738 camscan are **not** entries in `run_suite.sh`
  (no 737/738 line in the list, and no suite log holds a QA737/QA738 line). The
  suite does not cover them. I ran both myself in the clean clone instead
  (headless, as 744 did):
  - 737 aim (`probe_737.gd`, mode `aim`, state `after`; `aim737_745.log`):
    `QA qa_737_probe: 26 check(s), 0 failure(s), 230 s`, exit 0; 322 aim-state
    lines (307 fired, 15 not fired), 313 `fired=true` = 307 + 6 `away ... turn=0`
    controls; all `QA737` lines identical to the 742 log (0 diff). Matches 744's
    26 / 0 and 307 + 15.
  - 738 camscan (`probe_738.gd`, mode `camscan`, state `after`;
    `camscan738_745.log`): `QA qa_738_probe: 5 check(s), 0 failure(s), 172 s`,
    exit 0; `total=108864 after: cam_inside=0 stone_between=0
    reachable_between=0 reachable_low_between=0 cam_sphere_touch=4861
    cam_within_5cm_of_surface=246 cam_min_clear=0.003 cam_mean_clear=3.730`;
    `pullin_where_old_cam_clear=585`; `cut_sum=319.00 cut_max=1.349`; all
    `QA738` lines identical to 744's log (0 diff). Matches 744 and the 742
    totals (108864, 0, 0, 585, 319.00 / 1.349).

VERSION: `godot-alpha.11.129` at `13f9286` and at HEAD - not bumped. The diff
touches no export preset, build script, `run_suite.sh`, `.pck` or `.exe`; the
newest artifacts in the main tree are from Dec 31 14:11 (before 744) - nothing
was built or exported for 744.

## Item 7: the pins and HEAD = origin

- HEAD = origin = `a7e02c36fba60897d76ca54f2662342da6e49a24`; tracked tree 0
  changes; only untracked audit docs.
- Pins, my own windowed run (`probe_731.gd` from `docs/qa/731/scripts/`, copy in
  the clone, `STARLIGHT_QA_731_STATE=after`, 1280x720, 22 s, `pins.log`):
  bodies_all = 199, camera_occ = 122, lights = 9, shadow_casters = 306
  (MeshInstance3D 277, MultiMeshInstance3D 6, CPUParticles3D 6, Sprite3D 17),
  moon_solids = 6 (MoonSolid0..5), dress_batches = 3 (dress bodies/lights/shadow
  0). Equal to 742/744.
- Draws: arrival 374, mid 161, observatory 214, path 393 = equal. Wishing
  dress-on read 278.3 (6-frame average; 363 nodes / 377 surfaces / 4438 instances
  / 466491 tris) and dress-off 275.0, against 275.0/273.0 (361/375/4436/465915)
  in 742/743/744. 743's clean run had the same +2 nodes on the path view
  (350/364/4425/456499), so this is the known +-2 ambient capture variation, not
  a pin move: the product diff changes collision shapes only and adds no node.

## Summary of 744's other numbers checked

- `qa_742_solid_props`: 80 / 0, 165 s (mine, clean clone) - matches.
- `qa_roll_stand`: 116 / 0, 155 s - inside my suite run - matches.
- `qa_wind_lift`: 25 / 0, 17 s (mine, unpatched) and 15 s in the suite - matches.
- 737 aim: 26 / 0, 322 aim-state lines (307 + 15), 313 fired = 307 + 6 control -
  mine, clean clone - matches.
- 738 camscan: 5 / 0, totals equal to 742 (108864 / 0 / 0 / 585 / 319.00 /
  1.349) - mine, clean clone - matches.
- Pins: equal (item 7, with the wishing average note).
- Stills: 2513 px / 0.273 %, mean_abs 0.00071 - confirmed.
- Suite: 128 / 5426 / 0, exit 0, 3158 s (744: 3337 s) - counts match, wall time
  differs by 179 s.
