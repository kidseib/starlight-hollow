# 753 — The nook gate top corner snag

Branch `godot-development`. Start HEAD = origin = `9f4a322`, tracked tree clean.

## Result in one paragraph

The snag is reproduced on `9f4a322`: in a 7-sample run (292.5 deg approach, 2.9 m
from the ring, 4-frame W hold then Space+W for 130 frames) 1 of 7 samples hangs,
and in a second run of the same probe on the same tree 2 of 7 hang. She hangs at
`(32.881, 0.818, -5.561)` for 69 frames (first stall frame 78), 0.555 m above the
ground, with `GateBody` (one box, ring-side face x 32.550, top y 1.971)
reporting `GateBody@(32.550, 1.968, -5.561) n(1.00, 0.00, 0.00)` on every slide
collision. A sphere query at her top-sphere centre `(32.881, 1.968, -5.561)`
with radius 0.41 (capsule 0.33 + shape margin 0.04 + box margin 0.04) hits
`StandRing` shapes #22, #23, #24 (`HoopBox13`, `HoopBox14`, `HoopBox15`) **and**
`GateBody#0`. So she is **pinched**: the closed gate's ring face (x 32.550) and
the unlit hoop's boxes (nearest corners x 33.08..33.26, y 1.968..2.248) are
0.53..0.71 m apart raw, and 0.66 m (capsule width) + 0.08 m of margins does not
fit. With W held east or west for 30 frames she stays at the hung point; with no
input she drops to the ground in 6 frames (`stuckpoint` line: y 0.817 -> 0.591,
0.546, 0.498, 0.444, 0.324, 0.283). It is a snag, not a trap.

**No product change was committed.** Three gate-collider experiments were run and
reverted: `margin = 0.0` changed nothing; raising the gate collider top to the
lintel (2.101) moved the hang to delay 8; pulling the gate's ring face back to
x 32.32 (0.21 m into the slab) removed the hang but broke the doorway seal (the
child slipped around the gate's north end and ran out, 7 of 7 approach samples).
Every gate-side option that keeps the art face at x 32.55 keeps the pinch, and
the only other lever is the hoop collider (`StandRing`), which this piece may not
move. See "Where I stopped".

## 1. How it was reproduced

Probe: `docs/qa/753/scripts/qa_753_probe.gd`, runner
`docs/qa/753/scripts/probe-753.sh <tag> <out_log> [reps] [mode]`, mode `scan` or
`walk`. Headless, engine `DEFAULT` (Godot Physics 3D), frame 60 Hz.
The probe loads the grove, finds the roll stand, prints the measured geometry
(`QA753 geo`), then:

- **walk mode**: 7 approach samples (`a293_d29_del4_0..6`): place the child at
  292.5 deg from the ring centre at 2.9 m, yaw toward the ring centre, W held for
  4 frames, then Space + W for 130 frames (jump released when velocity.y < 0),
  then 12 settle frames with no key. That is 146 frames per sample. It then
  runs the straight-on walks with the gate closed, the hung-point placement, and
  the walked-out tests with the gate opened (homed, gate sunk).
- **scan mode**: 20 cases: delays 0..12 at 3.0 m and distances 2.6, 2.7, 2.8,
  2.9, 3.1, 3.2, 3.3 m at delay 4, all at 292.5 deg.

Measured geometry on this tree (`QA753 geo`, `QA753 ring`, `QA753 body`):

- Ring `(34.000, 0.368, -5.000)`, nook `(31.400, 0.221, -5.000)`, nook yaw
  -1.5708.
- `GateBody` AABB `(32.290, 0.221, -6.010)-(32.550, 1.971, -3.990)`, layer 1
  (closed), one box: size `(OPEN_HALF*2+0.3, GATE_H, 0.26)` = `(2.02, 1.75, 0.26)`.
- Gate top corner used by the probe: `(32.550, 1.971, -5.560)`.
- Visible corner posts (no collider): A `(32.290, 0.221, -6.120)-(32.630, 2.171,
  -5.860)`, B `(32.290, 0.221, -4.140)-(32.630, 2.171, -3.880)`.
- `StandRing`: 57 shapes: 2 `PostShape`, 7 `BaseBox` (boxes 0..3 and 9..11),
  24 `HoopBox`, 24 `HoopBoxLit` (disabled). Base band opening:
  `open_from=108.1445 open_to=251.8555 open_deg=143.7110` (within 0.0001 deg of
  the recorded 108.1446 / 251.8554 / 143.7109; float32 trig).
- Child capsule: radius 0.33, height 1.5, core y node+0.31..node+1.15; her
  visible body AABB relative to the node: x -0.361..0.361, z -1.010..0.311
  (the -1.010 is an attached item; her width is about the capsule diameter).

A stall frame is counted when `above > 0.30 m`, the horizontal step < 1.5 mm and
|dy| < 1.5 mm. `elevated=true` means the run ends more than 0.30 m above the
ground. `min_corner_gap` is the distance from the capsule's core segment to the
gate top corner `(32.550, 1.971, -5.560)`, minus 0.33.

## 2. What she catches on

Logs: `docs/qa/753/logs/before-scan2.log` (scan, 20 cases), `before-walk-7.log`
and `after-walk-7b.log` (7-sample walks, same tree, the second one adds the
`QA753 ring` / `QA753 touch` prints), `after-scan.log` (scan again).

| Run (tree) | Cases | Hung | Hung cases and points | Body, shape, stall frames |
|---|---|---|---|---|
| `before-scan2.log` (9f4a322) | 20 | 2 | `a293_d2.9_del4` at `(32.881, 0.818, -5.561)` 0.555 m up; `a293_del9` at `(32.880, 1.661, -5.561)` 1.399 m up | `GateBody@(32.550, 1.968, -5.561) n(1.00, 0.00, 0.00)`, 69 frames (first 78) / `StandRing@(33.166, 2.248, -5.396) n(-0.87, 0.00, -0.50)`, 84 frames (first 68) |
| `before-walk-7.log` (9f4a322) | 7 x 2.9 m, delay 4 | 1 | sample 0 at `(32.881, 0.818, -5.561)`, 0.555 m up | `GateBody@(32.550, 1.968, -5.561) n(1.00, 0.00, 0.00)`, 69 frames (first 78) |
| `after-walk-7b.log` (9f4a322, same tree) | 7 x 2.9 m, delay 4 | 2 | samples 0 and 1 at `(32.881, 0.818, -5.561)` and `(32.881, 0.817, -5.562)` | `GateBody@(32.550, 1.968/-5.561) n(1.00, 0.00, 0.00)`, 69 frames each |
| `after-scan.log` (9f4a322, same tree) | 20 | 2 | `a293_del9` at `(32.880, 1.661, -5.561)`; `a293_d2.8_del4` at `(32.881, 0.817, -5.562)` | `StandRing@(33.166, 2.248, -5.396)`, 84 frames / `GateBody@(32.550, 1.967, -5.562)`, 69 frames |

So the corner itself is not a single fixed case: on the same tree the hug moves
between distance 2.8 and 2.9 m at delay 4 from run to run (same binary, same
inputs; the small timing sensitivity is the landing frame of the jump). Both
points are the same wedge: the child against the closed gate face at x 32.88
with her capsule's top at hoop height.

Evidence for the pinch (not a lone gate contact), `after-walk-7b.log`:

```
QA753 touch tag=after case=a293_d29_del4_0 sphere_r=0.410 at=(32.881,1.968,-5.561) n=5 [StandRing#24, StandRing#23, StandRing#22, GateBody#0, Explorer#0]
QA753 hunghold tag=after case=a293_d29_del4_0 dir=east pos=(32.881,0.818,-5.561) above=0.555 cols=[GateBody@(32.550,1.968,-5.561)...]
QA753 hunghold tag=after case=a293_d29_del4_0 dir=west pos=(32.881,0.818,-5.561) above=0.555 cols=[GateBody@(32.550,1.968,-5.561)...]
```

Shape index check: children of `StandRing` are `PostShape` x2 (#0, #1), `BaseBox`
0..3 (#2..#5), `BaseBox` 9..11 (#6..#8), `HoopBox` 0..23 (#9..#32),
`HoopBoxLit` 0..23 (#33..#56). #22, #23, #24 are `HoopBox13`, `HoopBox14`,
`HoopBox15` (195, 210, 225 deg, the south-west hoop), y 1.968..2.248, centre
radius 0.78, radial 0.64..0.92, outer corners at x 33.08..33.26 for z -5.85..-4.15.

Raw gap from the closed gate's ring face (x 32.550) to the nearest hoop corner
(x 33.080): 0.53 m. Capsule diameter 0.66 m plus 0.04 m shape margin on the
capsule and 0.04 m on each box = 0.74 m needed. At the hung point the top sphere
centre is at x 32.881, 1.968: the nearest `HoopBox14` corner `(33.261, 1.968,
-5.559)` is 0.380 m away, and 0.380 < 0.33 + 0.04 + 0.04 = 0.41, so it is in
contact. The other hang (`del9`, 1.661 m up) is the same pinch held by the hoop
corner (`StandRing@(33.166, 2.248, -5.396)`, `HoopBox13`) with her bottom sphere
on the gate's top corner.

Frames: `move_and_slide` returns 6 identical `GateBody` slide collisions per
frame, motion parallel to the horizontal normal (`vel` accumulates y only:
`(0, -0.479..-1.826, 0)` while the position stays `(32.881, 0.818, -5.561)`).

## 3. What was changed, and in which file and lines

**Nothing in the product.** `godot/world/roll_stand.gd` is at `9f4a322`
(tracked tree clean). Experiments, all reverted with
`git checkout -- godot/world/roll_stand.gd`:

| Test | Change (roll_stand.gd, GateBody) | Log | Result |
|---|---|---|---|
| t1 | `gbox.margin = 0.0` | `logs/t1-scan.log` | No change: 2 hung of 20, `del9` 84 frames and `d2.9_del4` 69 frames, same points |
| t2 | `gbox.size` height `GATE_H + 0.26` (collider top 2.101 = lintel underside) | `logs/t2-scan.log` | 1 hung of 20: the hang moved to `a293_del8` at `(32.881, 0.817, -5.561)`, 67 frames, `GateBody@(32.550, 1.967, -5.561)` |
| t3 | `gbox.size` z 0.06, `gcol.position = (0, 0, 0.13)` (ring face x 32.550 -> 32.320, 0.21 m inside the visible slab face 32.53) | `logs/t3-scan.log`, `logs/after-walk-7.log` | No hang in the 20-case scan, but the doorway leak: 7 of 7 approach samples and the scan distances 2.6..2.9 slipped around the gate's north end (`NookWalls@(32.525, 1.450, -4.000) n(0.38, -0.00, -0.92)`) and ended at `(30.2..30.4, 2.4..2.7)`, path 12.0..12.1 m; the gate straight-in stop moved from x 32.880 to x 32.653 |

Why no candidate works:

- The gate collider's ring face must stay flush with the side-wall faces
  (x 32.525/32.550) at its z ends (z -6.01..-5.86 and -4.14..-3.99), or the child
  slips into the step at the jambs and runs around the gate end (t3).
- With the face at 32.55 the capsule core sits at x 32.88; her top sphere (r 0.33,
  margin 0.04) is in contact with the `HoopBox` corners (x 33.08..33.26, y
  1.968..2.248) whenever the capsule's top is at hoop height (node y 0.55..0.82),
  so any gate that holds her at x 32.88 at those heights pinches her. Making the
  gate taller (t2) or margin-free (t1) does not remove the partner.
- Recessing the face removes the pinch but is 0.21 m behind the art, and the
  child's visible body (half width 0.361) would stand inside the gate slab; and
  it breaks the doorway seal.
- A recess only in the middle (between the visible posts) still puts the child's
  body into the slab (slab face 32.53, post inner faces z -5.86 / -4.14), and the
  measured model half width 0.361 > 0.23.

The remaining lever is the hoop collider (`StandRing`, the Grove roll stand's
unlit hoop boxes, not a nook solid), or the controller's slide behaviour. This
piece's rules say no other collider moves and no gameplay change.

## 4. The 7-sample table (walk, 292.5 deg, 2.9 m from the ring, delay 4)

All samples: 146 frames, `peak_above = 1.774 m`. Before = `9f4a322`
(`logs/before-walk-7.log`). After: **no fix was committed**, so the after tree is
the same `9f4a322`; a second run of the same probe on the same tree
(`logs/after-walk-7b.log`) is shown in the last column as the repeat.

| Sample | End (x, y, z) | Above ground | Path m | Stall frames | First stall | Min corner gap | Result | Repeat run end / stall |
|---|---|---|---|---|---|---|---|---|
| 0 | (32.881, 0.818, -5.561) | 0.555 | 3.479 | 69 | 78 | 0.0000 | HUNG | (32.881, 0.818, -5.561) / 69 |
| 1 | (32.880, 0.292, -5.144) | 0.021 | 3.896 | 0 | - | 0.0001 | normal | (32.881, 0.817, -5.562) / 69 HUNG |
| 2 | (32.880, 0.292, -5.144) | 0.021 | 3.895 | 0 | - | 0.0000 | normal | (32.880, 0.292, -5.144) / 0 |
| 3 | (32.880, 0.292, -5.144) | 0.021 | 3.901 | 0 | - | -0.0014 | normal | (32.880, 0.292, -5.144) / 0 |
| 4 | (32.880, 0.292, -5.144) | 0.021 | 3.901 | 0 | - | 0.0001 | normal | (32.880, 0.292, -5.144) / 0 |
| 5 | (32.880, 0.292, -5.144) | 0.021 | 3.897 | 0 | - | -0.0000 | normal | (32.880, 0.292, -5.144) / 0 |
| 6 | (32.880, 0.292, -5.144) | 0.021 | 3.900 | 0 | - | -0.0014 | normal | (32.880, 0.292, -5.144) / 0 |

Result: **1 of 7 hung before** (sample 0), **2 of 7 hung** in the repeat run on the
same unchanged tree (samples 0 and 1). The 6 normal samples (and 5 in the repeat)
land in front of the closed gate at `(32.880, 0.292, -5.144)`, 0.021 m above
ground, no stall. The normal samples' closest approach to the gate top corner is
0.000 m (the capsule touches the corner region at landing), and they still land
and stop without stalling. "After" does not exist because no fix was found; the
tree is unchanged.

## 5. Straight-on stop test (gate closed), before = after

From `logs/before-walk-7.log` (walk mode, W held 110 or 120 frames then 8 settle
frames; yaw due -x). Gaps: capsule front (x - 0.33) minus the gate collider face
x 32.550, minus the jamb collider face x 32.525 (side-wall ring face), minus the
visible post face x 32.630.

| Walk | Start (x, z) | End (x, y, z) | Gap to gate collider | Gap to jamb collider | Gap to visible post | Result |
|---|---|---|---|---|---|---|
| `post_straight` | (34.2, -5.99) into the corner post line | (32.855, 0.270, -6.171) | -0.025 | 0.000 | -0.105 | stopped, slid 0.18 m to the south jamb |
| `post_straight_b` | (34.2, -4.01) | (32.855, 0.315, -3.829) | -0.025 | 0.000 | -0.105 | stopped, slid to the north jamb |
| `frame_straight` | (34.2, -6.12) on the post centre line | (32.855, 0.270, -6.171) | -0.025 | 0.000 | -0.105 | stopped at the jamb, floor=true wall=true |
| `gate_axis` | (34.6, -5.00) on the door axis | (33.581, 0.318, -4.973) | 0.701 | 0.726 | 0.621 | stopped by the `StandRing` base ring on the axis, 0.419 m from the ring centre |
| `gate_clear` | (34.6, -4.55) through the ring opening, straight into the closed gate | (32.880, 0.301, -4.637) | 0.000 | 0.025 | -0.080 | stopped flush against the closed gate slab |
| `gate_corner` | (34.6, -5.56) at the gate corner z | (32.855, 0.270, -6.187) | -0.025 | 0.000 | -0.105 | stopped, slid to the south jamb |
| `gate_offset` | (34.6, -4.30) | (32.855, 0.316, -3.829) | -0.025 | 0.000 | -0.105 | stopped, slid to the north jamb |

So straight-on walks are stopped at the jamb collider face x 32.525 (capsule
centre 32.855) and at the closed gate collider face x 32.550 (capsule centre
32.880). Note, unchanged from `9f4a322`: the jamb collider face is 0.105 m behind
the visible post face (x 32.630), so the capsule front sits 0.105 m inside the
visible post when she stops there; and the gate slab's visible ring face is
x 32.53, so she stops with the capsule front 0.02 m in front of the slab.

Hung point with no input (`stuckpoint`): placed at `(32.881, 0.817, -5.56)`,
y after frames 0..11: 0.591, 0.546, 0.498, 0.444, 0.324, 0.283; end
`(32.881, 0.283, -5.562)`, floor=true. With W held east or west for 30 frames she
stays at the hung point (`before-scan2.log`, `after-walk-7b.log`).

Gate opened (homed, gate sunk), walking out from inside the nook: `out_centre`
(31.95, -5.00) ends at `(32.800, 0.292, -5.006)` (held by the stone's hold ring,
the stone is at the trough head); `out_half` (31.95, -5.60) ends at `(39.217,
0.400, -6.201)`; `out_inner_post` (-5.80) and `out_post_side` (-5.90) end at
`(39.365, 0.403, -6.202)`; `out_post2_side` (-4.10) and `out_post2_inner`
(-4.20) end at `(39.359, 0.453, -3.801)`. The opened doorway lets her out (gap to
the gate collider 6.34..6.72 m at the end).

In the rejected t3 tree the straight-in gate stop moved to (32.653, 0.294,
-4.637) (gap to the recessed face 0.003), and the jamb stops did not move.

## 6. Checks (on the unchanged tree `9f4a322`, tracked clean)

Commands: `docs/qa/753/scripts/checks-753.sh` and `docs/qa/753/scripts/pins-753.sh`;
logs in `docs/qa/753/checks/`.

| Check | Exit | PASS lines | FAIL lines | Time | Details |
|---|---|---|---|---|---|
| `qa_solid_props` (`solid_props742`, headless) | 0 | 80 | 0 | 168 s (script says 164 s) | `QA qa_742_solid_props: 80 check(s), 0 failure(s), 164 s`; hoop walk-ins stop at 1.170 / 1.185 / 1.170 / 1.193 m; trough corridor holds `["BallBody", "StandRing"]`; closed gate fills the doorway `["GateBody"]` |
| `qa_roll_stand` (windowed 1280x720 D3D12) | 0 | 116 | 0 | 181 s (script says 175 s) | `QA qa_roll_stand: 116 check(s), 0 failure(s), 175 s`; `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.52 lit_frame_ms=17.52 after_mean_ms=16.67 p95_ms=17.17 max_ms=17.52 over_22_2=0` |
| focused smoke `slice_smoke` (headless) | 0 | 20 | 0 | 21 s | |
| focused `qa_445_look_cuts_3` (headless) | 0 | 28 | 0 | 15 s | `QA445 hollow materials instances=195 keys=173` |

The roll stand frame time after is 16.67 ms (the 16.67 / 16.66 / 16.69 ms
reference range), p95 17.17 ms, max 17.52 ms, 0 frames over 22.2 ms.
The run was not a "changed" tree: `qa_solid_props` and `qa_roll_stand` are the
base-state numbers at `9f4a322`.

## 7. Pins and draws at window 1422x800

Windowed 1280x720 D3D12 (1422x800 capture window), `pins-753.sh`; logs
`checks/solid_props742-pins.log`, `checks/probe731-world.log`.

Pins (`QA742 pins state=after display=Windows`):

| Item | 11.130 numbers | Measured on `9f4a322` |
|---|---|---|
| Hollow bodies | 199 | 199 |
| Occluders | 122 | 122 |
| Lights | 9 | 9 |
| Shadow casters | 306 (277 / 6 / 6 / 17) | 306 = MeshInstance3D 277, MultiMeshInstance3D 6, CPUParticles3D 6, Sprite3D 17 |
| Moon solids | 6 | 6 |
| Dress batches | 3 | 3 (dress bodies 0, lights 0, shadow 0) |

Draws (five views, dress on, `probe_731` world tag 753, `QA731 stats`):

| View | 11.130 | Measured |
|---|---|---|
| hollow-arrival | 374 | 374 |
| hollow-mid | 161 | 161 |
| hollow-observatory | 214 | 214 |
| hollow-wishing | 275 | 275 |
| hollow-path | 393 | 393 |

No nook solid, no Grove solid and no art was changed, so these are the `9f4a322`
values. `qa_742_solid_props` pins mode also printed its `frame_draws` for the
five views (374 / 161 / 216 / 275 / 393); the 731 probe's 214 is the reference
number and matches.

## 8. Full suite

Runner `docs/qa/753/scripts/suite-753.sh` (same runner and full list as 750:
`godot/tools/qa/run_suite.sh`, no `-Fast`, no threshold touched), background
job, logs in `docs/qa/753/suite/logs/`, summary in
`docs/qa/753/suite/suite-summary.txt`.

- Start: 2027-01-02 11:51:40 UTC (from `suite-start-utc.txt`), end 12:47:24 UTC,
  wall 3344 s (55 min 44 s). Logs: 128.
- `suite-start.txt`: `head: 9f4a322...`, `version: godot-alpha.11.130`,
  `branch: godot-development`, `tracked dirty before: 0`.
- Summary: `entries=128`, `pass-lines=5426`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`.
- `guard_fixture` is the expected guarded crash fixture: its log holds the
  expected `FAIL` lines and the runner does not count them; the summary's
  `fail-lines=0` is the suite result.
- The summary line `commit=1b7c661 tree=dirty` is the checkpoint commit of this
  record made while the suite was running (the suite logs were staged then); the
  product tree did not change: `tracked dirty before: 0` at `9f4a322`, and the
  only files that differ after the run are `docs/qa/753/suite/*`.
- The suite ran on the unchanged tree (no collider change), so it confirms the
  base state at `9f4a322`.

## 9. What is not proven

- No fix: the 7-sample "after" column does not exist. The hang still happens on
  the tree at `9f4a322` (1 of 7 in one run, 2 of 7 in the next run, 2 of 20 in
  each of two scans).
- Why the same 7 samples hang in sample 0 in one run and samples 0 and 1 in the
  next is not explained. The probe was not changed between those runs in any way
  that touches physics (the repeat adds only read-only prints). Physics
  determinism is not proven.
- The pinch conclusion rests on: the reported `GateBody` contact at the hung
  point, the sphere query (radius 0.41) hitting `HoopBox13..15` and `GateBody`,
  the raw gap arithmetic, the `del9` hang held by `StandRing@(33.166, 2.248,
  -5.396)`, and t3 (moving the gate face away removes the hang). I did not test
  a hoop-side experiment (it is out of this piece's scope), e.g. disabling
  `HoopBox13..15` to show the hang disappears.
- The t3 rejection (leak around the gate's north end) and the body-in-slab
  reasoning are measured only at the probe points; no visual capture of the child
  against the closed gate was taken for the recessed variant.
- The tracked findings on the base state (the jamb collider face 0.105 m behind
  the visible post face) are unchanged from `9f4a322` and not fixed here.
- No hardware controller, touch, real player or Windows export test was run. The
  full suite ran in the background on the unchanged tree (see section 8).

## 10. Where I stopped

Stopped after the reproduction and after rejecting three gate-collider
experiments (t1, t2, t3, all reverted). The product tree is `9f4a322` unchanged;
what is committed is this record, the probe and its logs/checks.

Next step for the fix, with the numbers above:

- Either a hoop-side change in `godot/world/roll_stand.gd` (the unlit
  `HoopBox13..15`, SW sector, are the partner: their outer corners sit at
  x 33.08..33.26 inside the 0.41 m contact reach of a capsule flush against the
  gate at x 32.88). A pull-back of those hoop boxes' radial outer edge by about
  0.04..0.06 m, or a narrower radial size for the unlit hoop boxes below the lit
  size, would clear the 0.41 m reach (corner x >= 33.29) while leaving the lit
  hoop's collider (`HoopBoxLit`, disabled) and the base ring opening untouched.
  This needs the base ring opening angles (108.1446 / 251.8554 / 143.7109) and
  the `qa_roll_stand` hoop checks (`hoop_n/e/s/ne` stops, `grove_hoop` camscan,
  `hoop_jump_hole`, `hoop_run_jump_220`) re-measured, and it moves a Grove
  collider, so it needs its own piece.
- Or a controller-side fix in the child's `move_and_slide` settings for a
  wall+wall pinch (no gameplay change is allowed here, so it is not this piece).
