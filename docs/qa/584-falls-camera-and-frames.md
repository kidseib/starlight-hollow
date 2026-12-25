# Piece 584 — the Falls camera check, the fixed probe, the 11.98 frame numbers and the remaining sealed probes

25 December 2026. Branch `godot-development`, start HEAD `c6735a4` (583
record, tree clean and level with origin). Read first:
`docs/qa/583-build-11.98.md` and
`docs/qa/583/logs/probe-541-fail.log` /
`docs/qa/583/logs/probe-541-fail-stderr.log`.

No build, no Desktop change, no version stamp. `godot/VERSION` stays
`godot-alpha.11.75`; the Desktop 11.98 folder and ally zips were only read or
copied, never changed. No threshold or perf bar changed.

## 1. Verdict: the probe was fragile, not a game camera clip

**The Falls failure is a probe race on an animated decorative glow ring, not a
regression of the game camera.** The probe change is one file,
`godot/tools/qa/qa_541_cam_occluders.gd` (+14 lines). Game code is untouched.

### Evidence

1. **Diff `2653531..HEAD`** touches only `godot/player/explorer.gd` (the 581
   named-click redirect, 14 lines), `godot/ui/hud.gd`, `godot/tools/qa/run_suite.sh`,
   `qa_238_secrets.gd` (581 prompt rule) and the three 581 guards, plus docs.
   Nothing touches the camera, the Falls, `island-arch`, the occluders or
   `qa_541_cam_occluders.gd`. The 579 code (`a25e393..2653531`) also did not
   touch the camera or the arch; the probe file is unchanged since `b436b268`.
2. **The failing mesh is the arch's glow swirl ring.** In
   `godot/world/adventure/island_runtime.gd` `_add_portal` the portal children
   are the `island-arch` glb, two glow orbs, the swirl ring
   (`Scenery.ring(arch, 1.54, 0.075, ...)`, `@MeshInstance3D@7625`, 384
   triangles, TorusMesh, local height 0.15 m), the veil orb and the title.
   The failed mesh's kin list in the 583 log is exactly that child set
   (`["island-arch", "@MeshInstance3D@7623", "@MeshInstance3D@7624",
   "@MeshInstance3D@7625", "@MeshInstance3D@7626", "@Label3"...]`) and it
   had `no body` — no camera occluder. It has none because
   `_is_scenery_solid_541` rejects it on its local height (0.15 m < 0.25 m),
   while the probe tested its **world** AABB, which after the upright
   rotation is 3.08 m tall, so the probe put it in the "solid scenery" pool.
3. **The ring is animated.** `island_runtime.gd` `_process` runs
   `swirl.rotate_y(delta * 0.45)` every frame on every portal, and scales it
   up to 2.15x while a door opens (`open_pulse`). The probe reads the node
   transform once per sweep; which triangles sit where depends on the time the
   Falls sweep starts. In the 583 sealed run the settled camera at one pose
   (spot `(-0.25, 0.57, 41.75)`, cam `(0.59, 3.80, 45.71)`) was 0.033 m from
   the ring at that instant and the parity test counted it inside; on other
   runs the same scene has the ring at another angle and the pose is clear.
4. **The game camera never enters solid scenery at the Falls arch.** Every run
   below gives Falls `inside_poses=0` for the 109 solid scenery meshes; the
   stone arch glb keeps its layer-128 camera occluder (the probe now skips only
   the swirl ring mesh; 75,800 triangles are still swept — 109 meshes, from
   110 meshes / 76,184 triangles with the ring).

### Runs of `qa_541_cam_occluders` (windowed 1280x720 D3D12)

`qa_541_cam_occluders` is standalone (not in `run_suite.sh`). Command: main
toolchain 4.7.2 console EXE, `--path godot` (or the worktree), `--audio-driver
Dummy --resolution 1280x720 --qa-no-focus-pause --script
res://tools/qa/qa_541_cam_occluders.gd -- <out>`. Logs in `docs/qa/584/qa_541/`.

| tree | probe | run | checks / failures | exit | Falls line | log |
|---|---|---|---|---|---|---|
| HEAD `c6735a4` (11.98 code) | original (unfixed) | 1 | 11 / 0 | 0 | 110 meshes, 76,184 tris, inside 0 | `current-tree-run1-unfixed-probe.log` |
| HEAD `c6735a4` | original (unfixed) | 2 | 11 / 0 | 0 | 110 meshes, 76,184 tris, inside 0 | `current-tree-run2-unfixed-probe.log` |
| HEAD `c6735a4` | fixed | 3 | 11 / 0 | 0 | 109 meshes, 75,800 tris, inside 0 | `current-tree-run3-fixed-probe.log` |
| HEAD `c6735a4` | fixed | 4 | 11 / 0 | 0 | 109 meshes, 75,800 tris, inside 0 | `current-tree-run4-fixed-probe.log` |
| `2653531` (11.97-era code, worktree) | fixed | 1 | 11 / 0 | 0 | 109 meshes, 75,800 tris, inside 0 | `old-2653531-run1-fixed-probe.log` |
| `2653531` (worktree) | fixed | 2 | 11 / 0 | 0 | 109 meshes, 75,800 tris, inside 0 | `old-2653531-run2-fixed-probe.log` |
| Desktop 11.98 EXE (`--main-pack`) | fixed | 1 | 11 / 0 | 0 | 109 meshes, 75,800 tris, inside 0 | `docs/qa/584/probes/qa_541_cam_occluders-fixed-sealed.log` |
| 583 record (same Desktop EXE) | original (unfixed) | 1 | 11 / 1 | 1 | 110 meshes, 76,184 tris, inside 1 (swirl ring) | `docs/qa/583/logs/probe-541-fail*.log` |

The unfixed probe passed on the current tree twice in this piece and failed in
the 583 sealed run; the fixed probe passes on all three trees (current twice,
old twice, sealed once). The probe was already fragile; the 11.98 build did not
regress the camera. A new still was not made: the game cameras and art were not
at fault and the fix is in the probe only.

### The change (`godot/tools/qa/qa_541_cam_occluders.gd`)

- New `_animated_portal_glow(mi)`: true when the mesh is its parent's `swirl`
  meta mesh (the portal's animated glow ring).
- In `_sweep`, skip such a mesh before the opacity/size pool test. The stone
  arch glb, its orbs and all other scenery stay in the pool. No tolerance, no
  threshold, no zone, no other probe logic changed.

## 2. New finding from the remaining sealed probes — `qa_556_d33_small_solid` is RED

Running the 10 headless probes on the sealed Desktop 11.98 EXE found one red:
**`qa_556_d33_small_solid`: 20 checks, 6 failures, exit 1** (log
`docs/qa/584/probes/qa_556_d33_small_solid.log`, stderr
`...-stderr.log`). This is **a real 11.97 -> 11.98 regression in the game**, not
a probe race and not the Falls camera. It is not fixed in this piece; it is
recorded open for the next piece.

| tree / build | result | log |
|---|---|---|
| `a25e393` (11.97 code, worktree) | **20 / 0**, exit 0 | `docs/qa/584/qa_556_d33_on-a25e393-11.97.log` |
| `2653531` (579 code, worktree) | **20 / 6**, exit 1 | `docs/qa/584/qa_556_d33_on-2653531.log` |
| HEAD `c6735a4` (11.98 code) | **20 / 6**, exit 1 | `docs/qa/584/qa_556_d33_on-HEAD.log` |
| Desktop 11.98 EXE sealed | **20 / 6**, exit 1 | `docs/qa/584/probes/qa_556_d33_small_solid.log` |

The failing checks (all six on the Falls / Star Seed and Starberry cases):
seed 1.9 m cube "press plants nothing"; seed 1.0 m cube "press plants
nothing"; seed marked 1.4 m prop "named target resolves"; berry 1.9 m cube
"press takes nothing"; berry 1.0 m cube "named target does not resolve";
berry 1.0 m cube "press takes nothing". The named-target checks that still
worked print `named=false` for the unmarked cubes as before; the changed
behaviour is that a press through an unmarked 1.9 or 1.0 m cube now plants or
takes the target, and the marked-small-prop named case no longer resolves
(`seed marked1.4 ... named_is_seed=false`; in 11.97 it was `true`). The only
code difference between the passing and failing trees is the 579 aiming change
in `explorer.gd` (`a25e393..2653531`): the near-miss assist cone now runs even
when the centre ray is blocked (`if not target and aim_assist and not using_whisk
and pending_zap`: the `and not aim_blocked` condition was removed, and a
found target clears `aim_blocked`), and the named-redirect condition changed.
The probe's blockers sit on the camera-to-target line, so the child-centred
cone can still reach the target behind an unmarked cube. Fix belongs to an aim
piece that also re-runs the 579 guards; no threshold was touched here.

## 3. Frame rate of the 11.98 code at 1200x690 D3D12

Same method as 11.97 (`docs/qa/577-build-11.97.md` §8): scratch copies of the
sealed Desktop 11.98 folder at `C:\Users\error\freebuff\build\qa\584-run\<land>`
(Desktop untouched), **windowed D3D12 1200x690 at (0,0)**, fresh copy so
**`data/cache` absent at launch and present after**, dev profile
(`data/developer.enabled`) only for the console `report`, **60 Hz vsync**,
quiet desktop. Meadow: Play clicked on a new save -> Meadow arrival. Falls:
`falls-open.json` fixture as dev save slot 0, Play clicked -> Falls arrival at
(0.0, 0.381438, 32.0). `report` typed in the developer console every ~13-15 s.
Logs: `docs/qa/584/frame/meadow-reports.txt`, `falls-reports.txt`,
`meadow-console.txt`, `falls-console.txt`.

| land / pose | reports | span (local) | fps (all reports) | process ms | physics ms | draw calls | objects | cache before -> after | desktop load start -> end |
|---|---|---|---|---|---|---|---|---|---|
| Meadow (0, -0.749471, 30), yaw 0, pitch -5.1 | 11 | 19:18:19–19:22:32 (253 s window, 19:17:30–19:23:21) | **59.0–60.0** (2×59.0, 9×60.0) | 16.52–16.91 | 0.77–1.44 | 906–908 | 1249–1571 | absent -> present | 270 -> 276 procs, CPU 26% -> 44% |
| Falls (0, 0.381438, 32), yaw 0, pitch -5.1 | 11 | 19:24:59–19:29:13 (254 s window, 19:23:52–19:29:23) | **60.0** (11×60.0) | 16.41–16.67 | 0.74–1.21 | 544–547 | 806–1126 | absent -> present | 271 -> 275 procs, CPU 25% -> 28% |

Comparison with 11.97 (`docs/qa/577/frame/*-reports.txt`):

| land | 11.97 fps | 11.98 fps | 11.97 process ms | 11.98 process ms | 11.97 draws | 11.98 draws |
|---|---|---|---|---|---|---|
| Meadow | 59.0–60.0 | 59.0–60.0 | 16.51–16.93 | 16.52–16.91 | 902–904 | 906–908 |
| Falls | 59.0–60.0 | 60.0 | 16.42–17.27 | 16.41–16.67 | 544–547 | 544–547 |

**Floor 45 fps: met on both lands. Bar 75+: not measurable under 60 Hz vsync**
(the report caps at 60.0). No constant or repeatable spike: every sample is
59.0 or 60.0. Meadow draws are +4 over 11.97 (906–908 against 902–904; the 581
HUD text outline draws each string twice). `active=false` in all reports
because `report` opens the console. One machine's dev-console report at 1200x690
on the desktop, not a hardware benchmark.

## 4. Sealed probes on the Desktop 11.98 EXE

Same invocation as 583/577: toolchain 4.7.2 console host, `--main-pack
<Desktop 11.98>\StarlightHollow.exe --audio-driver Dummy --qa-no-focus-pause
--data-root=<fresh scratch> --script <work>/qa_X_packed.gd -- <out>`; headless
probes add `--headless`; windowed add `--windowed --rendering-driver d3d12
--resolution 1280x720 --position 0,0`. Probe copies are the current worktree
scripts with `extends "qa_base.gd"`. Logs: `docs/qa/584/probes/` (console
lines, headless/windowed logs); per-probe details stay in the scratch folder
until cleanup.

### Remaining probes run in this piece (22 runs: 11 windowed + 10 headless + fixed `qa_541`)

| probe | mode | checks | failures | exit | time | stderr |
|---|---|---|---|---|---|---|
| `qa_571_l1_cove_chest` | windowed | 11 | 0 | 0 | 12 s | 0 |
| `qa_571_l1_meadow_pills` | windowed | 17 | 0 | 0 | 19 s | 0 |
| `qa_571_l3_cut_speech` | windowed | 15 | 0 | 0 | 18 s | 0 |
| `qa_571_l4_block_wording` | windowed | 15 | 0 | 0 | 11 s | 0 |
| `qa_571_l5_seed_whisk_target` | windowed | 10 | 0 | 0 | 11 s | 0 |
| `qa_571_l6_bell_field` | windowed | 10 | 0 | 0 | 15 s | 0 |
| `qa_574_a2_gone_target` | windowed | 23 | 0 | 0 | 23 s | 0 |
| `qa_574_a3_chirp_replaces_chirp` | windowed | 14 | 0 | 0 | 19 s | 0 |
| `qa_574_a5_seed_aim_redirect` | windowed | 11 | 0 | 0 | 11 s | 0 |
| `qa_574_a6_hold_timebase` | windowed | 6 | 0 | 0 | 12 s | 0 |
| `qa_576_b3_chirp_cuts_clip_chain` | windowed | 14 | 0 | 0 | 16 s | 0 |
| `qa_541_cam_occluders` (fixed probe) | windowed | 11 | 0 | 0 | 81 s | 0 |
| `qa_568_o3_berry_line` | headless | 9 | 0 | 0 | 9 s | 0 |
| `qa_553_d29_star_seed` | headless | 19 | 0 | 0 | 6 s | 133 B |
| `qa_555_d30_named_front` | headless | 28 | 0 | 0 | 10 s | 133 B |
| `qa_555_d30_falls_berry` | headless | 23 | 0 | 0 | 11 s | 0 |
| `qa_555_d31_named_clear` | headless | 17 | 0 | 0 | 7 s | 0 |
| `qa_556_d32_back_turn` | headless | 41 | 0 | 0 | 53 s | 0 |
| **`qa_556_d33_small_solid`** | headless | **20** | **6** | **1** | 14 s | 2864 B |
| `qa_560_d34_cove_pill` | headless | 16 | 0 | 0 | 7 s | 133 B |
| `qa_560_d35_hourglass_hint` | headless | 20 | 0 | 0 | 16 s | 0 |
| `qa_560_d36_berry_caption` | headless | 18 | 0 | 0 | 11 s | 133 B |

The 133 B headless stderr strings are the known exit-time `WARNING: 6 ObjectDB
instances were leaked at exit` (exit 0, 0 failures). The 4 headless probes with
stderr 0 here had stderr 133 B in 11.97 and vice versa — same known cleanup
warning, not a failure.

### All 30 probes on 11.98, with a result for each

- From 583 (unchanged): 8 windowed probes passed (12, 9, 9, 9, 13, 24, 15, 11
  checks), `qa_571_l1_cove_chest` was interrupted with no result, and
  `qa_541_cam_occluders` failed 11/1 on the unfixed probe (false alarm, §1).
- From this piece: the 11 remaining windowed probes (above), the 10 headless
  probes (above), and the fixed `qa_541_cam_occluders` sealed re-run (11/0).
- **Totals for the 30 distinct probes on the sealed 11.98 build with the fixed
  `qa_541` probe: 470 checks, 6 failures. 29 probes pass, 1 fails**
  (`qa_556_d33_small_solid`, 20 checks / 6 failures, a real regression, §2).
  Every probe now has a result; none is still unrun.
- Note the `qa_571_l6_bell_field` and other previously flaky probes all passed
  in this run; no probe crashed.

## 5. Files, commits and state

- Changed (this piece only): `godot/tools/qa/qa_541_cam_occluders.gd` (skip the
  animated portal swirl ring) and this record plus `docs/qa/584/*` logs.
- Not touched: game code, tests, `godot/VERSION`, `godot/tools/qa/run_suite.sh`,
  any threshold or perf bar, the Desktop 11.98 folder, the ally zips.
- Committed and pushed on `godot-development`; HEAD = origin; tree clean.
- Deleted after the record: worktree `C:\Users\error\freebuff\build\qa\584\old`,
  frame scratch `C:\Users\error\freebuff\build\qa\584-run`, probe scratch
  `C:\Users\error\freebuff\build\qa\584\probes`, and the rest of
  `C:\Users\error\freebuff\build\qa\584` (scratch stays outside the repo; the
  logs kept are under `docs/qa/584/`).

## 6. Not proven

- **The new `qa_556_d33_small_solid` failure is not fixed.** It is a real
  11.98 aim regression from 579/581, proven red on the 11.98 EXE and on HEAD
  and `2653531`, green on `a25e393`. It needs a fix plus a re-run of the 579
  guards; none was made here.
- **The frame numbers are one machine's 60 Hz-vsync dev-console reports**, not
  a hardware benchmark; 75+ fps cannot be measured under vsync.
- **No new stills** were captured in this piece; the camera/art were not changed.
- **No hand walk, gamepad, touch or Ally hardware test; nothing heard by ear.**
- **`qa_541_cam_occluders` is still a 1.5 m sampled sweep** over 8 yaws and 3
  pitches with the probe's own pool rule, not an exhaustive proof over every
  camera position.
- **The GL fallback, boots, seal and export numbers are 583's**, not re-run
  here; the sealed probes ran against the already-delivered Desktop 11.98 EXE
  (EXE SHA-256 `4bc668ef...61bde23b`, unchanged).
