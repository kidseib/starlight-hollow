# 754 — Clear the pinch between the closed nook gate and the hoop above it

Branch `godot-development`. Start HEAD = origin = `40dd89d`, tracked tree clean,
product tree `9f4a322`. No VERSION bump, no export, no build, no Desktop change.

## Result in one paragraph

The pinch is cleared by shrinking the seven unlit hoop collider boxes that face
the closed nook gate: `HoopBox9..15` (135..225 deg, the west sector of the
`StandRing` hoop) keep their inner face on the art's inner radius (0.64 m) and
stop at radial 0.66 m on the outside instead of 0.92 m. The nearest unlit hoop
box to the core line of a capsule flush against the closed gate face (x 32.880)
moves from 0.200 m (`HoopBox12` at `(33.080, -5.114)`) to 0.453 m (`HoopBox11`
at `(33.333, -4.940)`). A capsule and its margins reach 0.38 m there
(0.33 + 0.04 box margin + safe margin; the measured 753 hang was at 0.380 m), so
the pinch is gone. The 20-case run-jump scan is 0 hangs in both after runs
(before: 2 hangs, 84 and 69 frames); the 7-sample approach is 7 of 7, 0 stall
frames, 3.889..3.903 m (before: 1 of 7 hung, 3.479 m). The straight-on stop
distances are unchanged (32.855 / 32.855 / 32.855 / 32.880), the door axis stop
is unchanged (33.581), the opened gate lets her out as before. Ring counts are
unchanged: base boxes 7, posts 2, hoop boxes 24 + 24, opening 108.1445 /
251.8555 / 143.7110 deg. Only the hoop collider boxes changed; no box was
removed, no art, prop, input, UI, controller or gate collider changed.

## 1. The cause in my own words

The closed gate is a box with its ring-side face at x 32.550 and its top at
y 1.971. The child capsule has radius 0.33, so standing against the closed gate
puts her core at x 32.880. The unlit hoop above is a ring of 24 small boxes at
radius 0.64..0.92 m from the ring centre (34.0, -5.0): at the west, its outer
corners reach x 33.08..33.269, only 0.200..0.389 m from that core line
(corrected after the 755 audit: 33.269 and 0.389, not 33.26 and 0.38). Godot
treats a capsule against a box corner as a contact up to 0.33 + 0.04 (box
margin), about 0.38 m; the 753 hang sat at exactly 0.380 m and its sphere query
with radius 0.41 hit `StandRing` #22..#24 (`HoopBox13..15`) and `GateBody`.
So the child, pressed against the gate and rising beside it, is held between
two flat contacts whose normals oppose each other (gate face +x, hoop corner
-x/-z): `move_and_slide` returns the same collision six times a frame and the
position freezes. Shrinking the gate's ring face back breaks the doorway seal
(753 test t3: she slipped around the gate's north end), and the gate must stay
flush with the side walls at x 32.525. So the hoop boxes near the gate are the
only lever that keeps the gate and the art.

## 2. The boxes changed, file and lines

File `godot/world/roll_stand.gd` (product tree `9f4a322` + this change):

- Lines 175-184 (corrected after the 755 audit: 175-184, not 176-184):
  comment on 175-182 and new constants:
  `const HOOP_GATE_BOXES := [9, 10, 11, 12, 13, 14, 15]` and
  `const HOOP_GATE_OUTER := 0.66`.
- Lines 494-500 (corrected after the 755 audit: 494-500, not 493-500),
  right after `_ring_boxes(ring_body, "HoopBox", ...)` on line 493:
  for each `gi` in `HOOP_GATE_BOXES`, the existing box's radial size becomes
  `HOOP_GATE_OUTER - hoop_inner` = 0.66 - 0.64 = 0.02 m (radial; height 0.28 m
  and tangential length 0.2287 m unchanged) and its centre radius moves from
  `hoop_centre_r` (0.78) to `(hoop_inner + HOOP_GATE_OUTER) * 0.5` = 0.65,
  at the same angle `TAU * gi / RING_BOX_SEG`. Its node, name and order are
  unchanged.

Not changed: the other 17 `HoopBox` (0..8, 16..23), all 24 `HoopBoxLit` (the lit
hoop, 1.22x), the 2 `PostShape`, the 7 `BaseBox`, `GateBody`, `NookWalls`,
`BallBody`, every visual mesh, the ring constants (`RING_R` 0.92, `RING_TUBE`
0.28, `RING_Y` 1.74).

Before / after of the gap (probe line `QA754 hoopline`):

| Tree | Nearest unlit hoop box to the flush core line x 32.880, z -5.99..-4.01 | Distance |
|---|---|---|
| `9f4a322` | `HoopBox12` at `(33.080, -5.114)` (outer radius 0.92) | 0.2000 m |
| 754 | `HoopBox11` at `(33.333, -4.940)` (outer radius 0.66) | 0.4529 m |

Corner arithmetic at `HOOP_GATE_OUTER` 0.66 (tangential half 0.1144): box 11
(165 deg) corner x = 34 - 0.966 * 0.66 - 0.2588 * 0.1144 = 33.333;
box 12 (180 deg) corner x = 34 - 0.66 = 33.34; box 10 (150 deg) corner
x = 33.371; box 9 / 15 (135 / 225 deg) corner x = 33.453. The nearest point to
the flush core line is 0.453 m, which is 0.073 m more than the 0.38 m contact
reach. Boxes 8 and 16 (120 / 240 deg, untouched) are at 0.561 m from that line.

## 3. Run-jump scan, 20 cases x 2 (292.5 deg, delays 0..12 at 3.0 m, distances
2.6..3.3 m at delay 4)

Probe `docs/qa/754/scripts/qa_754_probe.gd`, runner
`docs/qa/754/scripts/probe-754.sh <tag> <log> 0 scan` (same probe as 753, with
the new `QA754 hoopline` line). Stall frames = frames with `above > 0.30 m`,
horizontal step < 1.5 mm and |dy| < 1.5 mm. `elevated` = run ends > 0.30 m above
ground.

| Case | Before hang frames (`before-scan.log`) | Before end | After run 1 (`after-scan-1.log`) | After run 2 (`after-scan-2.log`) |
|---|---|---|---|---|
| a293_del0 | 0 | (32.881, 0.292, -5.145) | 0 | 0 |
| a293_del1 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del2 | 0 | (32.880, 0.292, -5.143) | 0 | 0 |
| a293_del3 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del5 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del6 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del7 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_del8 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| **a293_del9** | **84 (first 68)** | (32.880, 1.661, -5.561) HUNG, 1.399 m up | **0** (32.880, 0.292, -5.144) | **0** |
| a293_del10 | 0 | (30.741, 0.230, -4.332) inside nook | 0 (32.880, 0.292, -5.144) at the gate | 0 |
| a293_del11 | 1 (single frame, first 56) | (30.730, 0.229, -4.332) inside nook | 0 (30.134, 0.260, 3.155) ground north of nook | 0 |
| a293_del12 | 0 | (30.730, 0.230, -4.332) inside nook | 0 (29.886, 0.253, 3.790) ground north of nook | 0 |
| a293_d2.6_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_d2.7_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_d2.8_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| **a293_d2.9_del4** | **69 (first 78)** | (32.881, 0.818, -5.561) HUNG, 0.555 m up | **0** (32.880, 0.292, -5.144) | **0** |
| a293_d3.1_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_d3.2_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |
| a293_d3.3_del4 | 0 | (32.880, 0.292, -5.144) | 0 | 0 |

Hangs: before 2 of 20; after 0 of 20 in run 1 and 0 of 20 in run 2. No
`elevated=true` case in either after run.

Observed side change, delays 10..12 (the run-jump apex is 1.786..1.790 m above
ground, the gate top is 1.75 m above ground, so a jump can still clear the gate
top): on `9f4a322` the full-radius hoop's outer face pushed the rising child
west over the gate and all three landed inside the nook (path 6.56..6.59 m);
after the trim `del10` stops at the closed gate in front (path 4.02 m) and
`del11`, `del12` slide along the gate and run to the ground north of the nook
(path 12.8 / 13.5 m, ends `(30.134, 0.260, 3.155)` and `(29.886, 0.253, 3.790)`).
None hangs; all end on the ground. The gate collider did not change. See "What
is not proven".

## 4. The 7-sample approach table (292.5 deg, 2.9 m from the ring, delay 4)

Walk mode, 146 frames per sample (W 4 frames, Space + W 130 frames, 12 settle),
peak above ground 1.774 m in every sample. Before = `logs/before-walk-7.log`
(stashed product tree); after = `logs/after-walk-7.log` (754 tree). `min corner
gap` = distance from the capsule core segment to the gate top corner
`(32.550, 1.971, -5.560)` minus 0.33.

| Sample | Before path m | Before end / stall | Before corner gap | After path m | After end / stall | After corner gap |
|---|---|---|---|---|---|---|
| 0 | 3.479 | (32.881, 0.818, -5.561) / **69 HUNG**, first 78 | 0.0000 | 3.902 | (32.881, 0.292, -5.145) / 0 | 0.0385 |
| 1 | 3.896 | (32.880, 0.292, -5.144) / 0 | 0.0001 | 3.889 | (32.880, 0.292, -5.144) / 0 | 0.0384 |
| 2 | 3.895 | (32.880, 0.292, -5.144) / 0 | 0.0000 | 3.900 | (32.880, 0.292, -5.144) / 0 | 0.0385 |
| 3 | 3.901 | (32.880, 0.292, -5.144) / 0 | -0.0014 | 3.897 | (32.880, 0.292, -5.144) / 0 | 0.0385 |
| 4 | 3.901 | (32.880, 0.292, -5.144) / 0 | 0.0001 | 3.903 | (32.880, 0.292, -5.144) / 0 | 0.0384 |
| 5 | 3.897 | (32.880, 0.292, -5.144) / 0 | -0.0000 | 3.900 | (32.880, 0.292, -5.144) / 0 | 0.0385 |
| 6 | 3.900 | (32.880, 0.292, -5.144) / 0 | -0.0013 | 3.899 | (32.880, 0.292, -5.144) / 0 | 0.0385 |

Corrected after the 755 audit: sample 6 before corner gap is -0.0013 (the log's
`min_corner_gap`; -0.0014 was its `min_edge_gap`).

Before: 1 of 7 hung (sample 0). After: 7 of 7 pass, 0 stall frames each, paths
3.889..3.903 m (the normal samples' 3.895..3.901 m), all end at the closed gate
`(32.880, 0.292, -5.144)`, 0.021 m above ground; closest approach to the gate top
corner 0.0384..0.0385 m (before the hang the core reached the corner, 0.0000).

## 5. Straight-on stop test and opened gate, before = after

From `logs/before-walk-7.log` and `logs/after-walk-7.log` (identical to 753's
`9f4a322` numbers); W held 110 or 120 frames, then 8 settle frames; yaw due -x.
Gaps: capsule front (x - 0.33) minus gate collider face x 32.550, minus jamb
collider face x 32.525, minus visible post face x 32.630.

| Walk | Start (x, z) | Before end | After end | Gap gate / jamb / post (after) |
|---|---|---|---|---|
| `post_straight` | (34.2, -5.99) | (32.855, 0.270, -6.171) | (32.855, 0.270, -6.171) | -0.025 / 0.000 / -0.105 |
| `post_straight_b` | (34.2, -4.01) | (32.855, 0.315, -3.829) | (32.855, 0.315, -3.829) | -0.025 / 0.000 / -0.105 |
| `frame_straight` | (34.2, -6.12) | (32.855, 0.270, -6.171) | (32.855, 0.270, -6.171) | -0.025 / 0.000 / -0.105 |
| `gate_axis` | (34.6, -5.00) | (33.581, 0.318, -4.973) | (33.581, 0.318, -4.973) | 0.701 / 0.726 / 0.621 (stopped by the base ring, 0.420 m flat from the ring centre; corrected after the 755 audit: 0.420 flat, not 0.419) |
| `gate_clear` | (34.6, -4.55) | (32.880, 0.301, -4.637) | (32.880, 0.301, -4.637) | 0.000 / 0.025 / -0.080 (closed gate slab) |
| `gate_corner` | (34.6, -5.56) | (32.855, 0.270, -6.187) | (32.855, 0.270, -6.187) | -0.025 / 0.000 / -0.105 |
| `gate_offset` | (34.6, -4.30) | (32.855, 0.316, -3.829) | (32.855, 0.316, -3.829) | -0.025 / 0.000 / -0.105 |

Hung point with no input (`stuckpoint`), placed at `(32.881, 0.817, -5.56)`:
falls to the ground, end `(32.881, 0.283, -5.560)` (before: `-5.562`),
floor=true, identical. Corrected after the 755 audit: the 754 log samples y
0.591, 0.546, 0.498, 0.444, 0.324, 0.283, 0.283 at frames 0, 1, 2, 3, 5, 9, 11,
so the "6 frames" figure is shown only by the 755 audit's own probe
(frame 4 = 0.386, frame 6 = 0.283).

Gate opened (homed; at the print 40 frames after homing `gate_layer=0`,
`gate_open=0.74`, the gate 74 % sunk), walking out from inside the nook, identical
before and after: `out_centre` (31.95, -5.00) ends at `(32.800, 0.292, -5.006)`
(stone hold ring); `out_half` (-5.60) ends at `(39.217, 0.400, -6.201)`;
`out_inner_post` (-5.80) and `out_post_side` (-5.90) end at `(39.365, 0.403,
-6.202)`; `out_post2_side` (-4.10) and `out_post2_inner` (-4.20) end at
`(39.359, 0.453, -3.801)`. Gap to the gate collider 6.337..6.485 m at the end.

Ring counts and opening after (`QA754 ring`): `base_boxes=7 post_boxes=2
hoop_boxes=24 hoop_lit=24 open_from=108.1445 open_to=251.8555 open_deg=143.7110`,
`StandRing shapes=57` — the same as before and as `9f4a322` (the recorded
108.1446 / 251.8554 / 143.7109 within 0.0001 deg, float32 trig).

The probe's gate geometry is unchanged: `gate_aabb=(32.290, 0.221,
-6.010)-(32.550, 1.971, -3.990)`, `gate_layer=1`, `gate_open=0.00`, posts A/B and
the child body AABB (`x -0.361..0.361`, `z -1.010..0.311`) identical.

## 6. Checks (changed tree, 754)

Commands `docs/qa/754/scripts/checks-754.sh` and `docs/qa/754/scripts/pins-754.sh`;
logs in `docs/qa/754/checks/`. Run at HEAD
`40dd89dbeb10a4883caeaaa68b81a731746d7101` with `tracked dirty: 2` on the 754
tree (corrected after the 755 audit: `docs/qa/754/checks/checks-start.txt`
records the head and the dirty count, not "tracked change:
godot/world/roll_stand.gd"; the file does not name which two tracked files
were modified).

| Check | Exit | PASS | FAIL | Time | Details |
|---|---|---|---|---|---|
| `qa_742_solid_props` (`solid_props742`, headless) | 0 | 80 | 0 | 168 s (script says 164 s) | `QA qa_742_solid_props: 80 check(s), 0 failure(s), 164 s`; hoop checks: walk-ins stop at 1.170 / 1.185 / 1.170 / 1.193 m; `hoop_jump_hole` rise 1.747; `hoop_run_jump_220` end z -3.83, far_side=false; `hoop_escape` 2 of 8 escape, best flat 8.946; `hoop_scan_e` 3 inside landings of 16, trapped 0; `hoop_land_unlit` on_hoop=true at (34.78, 2.27, -5.00) flat 0.780; `hoop_land_lit` on_hoop=true at (34.95, 2.68, -5.00) flat 0.952 |
| `qa_roll_stand` (windowed 1280x720 D3D12) | 0 | 116 | 0 | 184 s (script says 180 s) | `QA qa_roll_stand: 116 check(s), 0 failure(s), 180 s`; `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.52 lit_frame_ms=17.60 after_mean_ms=16.68 p95_ms=17.17 max_ms=17.60 over_22_2=0` |
| focused smoke `slice_smoke` (headless) | 0 | 20 | 0 | 20 s | |
| focused `qa_445_look_cuts_3` (headless) | 0 | 28 | 0 | 16 s | `QA445 hollow materials instances=195 keys=173` |

The roll stand frame time after is 16.68 ms, p95 17.17 ms, max 17.60 ms,
0 frames over 22.2 ms. Corrected after the 755 audit: the earlier text quoted a
16.67 / 16.66 / 16.69 ms reference range; no 754 log holds that reference, so
it is removed.

## 7. Pins and draws at window 1422x800

Windowed 1280x720 D3D12 (1422x800 capture window), `pins-754.sh`; logs
`checks/solid_props742-pins.log`, `checks/probe731-world.log`.

Pins (`QA731 world tag=754 state=after display=Windows`):

| Item | 11.130 numbers | Measured on 754 |
|---|---|---|
| Hollow bodies | 199 | 199 |
| Occluders | 122 | 122 |
| Lights | 9 | 9 |
| Shadow casters | 306 (277 / 6 / 6 / 17) | 306 = MeshInstance3D 277, MultiMeshInstance3D 6, CPUParticles3D 6, Sprite3D 17 |
| Moon solids | 6 | 6 |
| Dress batches | 3 | 3 |

Draws (five views, dress on, `QA731 stats tag=754`):

| View | 11.130 | Measured |
|---|---|---|
| hollow-arrival | 374 | 374 |
| hollow-mid | 161 | 161 |
| hollow-observatory | 214 | 214 |
| hollow-wishing | 275 | 275 |
| hollow-path | 393 | 393 |

No pin moved: the change is a collider box resize only (no node added or
removed, no visual, no light, no shadow flag), so the counts are the `9f4a322`
values. The 742 pins-mode log also reads 374 / 161 / 214 / 275 / 393.
Corrected after the 755 audit: the audit's first run on `5543fb3` read **216**
draws on `hollow-observatory` (all other counters identical); a repeat run of
the same command read 214. A collider-only change cannot add draws; the one
216 reading is draw-counter variance.

## 8. Full suite from a clean tree

Runner `docs/qa/754/scripts/suite-754.sh` (same runner and full list as 750:
`godot/tools/qa/run_suite.sh`, no `-Fast`, no threshold touched), background
job, logs in `docs/qa/754/suite/logs/`, summary in
`docs/qa/754/suite/suite-summary.txt`. The suite ran after the fix commit
`751e67b`, so the tree was clean (`tracked dirty before: 0`, `tracked dirty
after: 0`; the product change is in the suite tree).

- Start 2027-01-02 13:10:15 UTC, end 14:05:34 UTC, wall 3319 s (55 min 19 s).
  Logs: 128.
- `suite-start.txt`: `head: 751e67b...`, `version: godot-alpha.11.130`,
  `branch: godot-development`, `tracked dirty before: 0`, `tracked dirty after: 0`.
- Summary: `entries=128`, `pass-lines=5426`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`. Corrected after the 755 audit: the earlier text said
  the only untracked files were the suite logs; that is wrong. 36 pre-existing
  untracked entries were already in the tree (13 under `docs/qa/662`,
  `665`, `666`, `677`, `745`, `747`; 23 `.uid` files under `godot/`), plus the
  suite logs under `docs/qa/754/suite/logs/`. The summary line `tree=dirty`
  is the runner's label for any uncommitted file in the worktree.
- `guard_fixture` is the expected guarded crash fixture; its log holds the
  expected `FAIL` lines and the runner does not count them.

## 9. What is not proven

- The trim leaves the outer 0.26 m of the visible hoop tube (radial 0.66..0.92)
  in the 135..225 deg sector with only the 2 cm inner shell (radial 0.64..0.66)
  as collider. **Corrected after the 755 audit:** the earlier text here said a
  child dropped onto the hoop top in that sector would not land on it, and
  would pass through the outer shell; both are wrong. From the audit's own runs:
  there is **no fall-through hole and no pass-through** for her capsule. The
  2 cm inner shell catches her from above (the capsule bottom rests 0.02 to
  0.126 m below the visible hoop top, not through it) and stops her from the
  side (`crossed_shell=false` in every run). Pressed at hoop height her capsule
  overlaps the outer 0.26 m of the tube by up to 0.28 m (her front reaches
  radial 0.64, up to 0.28 m inside the visible outer radius 0.92). A drop at
  z -5.0 at radial 0.95 to 1.05 ends on the west post top at y 1.98 to 2.04.
  The 0.126 m sink onto the trimmed rim is the one open point left for the
  owner (see "Audit status").
- The lit hoop (`HoopBoxLit`, 1.22x: outer corners at x 32.88..33.22) is
  unchanged. It is only enabled when the ring is lit, and the gate is open then,
  so it is not a pinch partner of the closed gate. During the 0.9 s gate
  sinking after the ring lights the gate collider is still enabled while the
  lit hoop is on; I did not test a child pressed against the gate in that
  window. That state exists on `9f4a322` too.
- Scan delays 10..12 now end differently (see section 3): the closed gate can
  still be jumped over at the jump apex (1.79 m vs a 1.75 m gate top), but the
  hoop no longer pushes the child over it. Whether a child can still end inside
  the closed nook at other approach angles or timings is not proven; no case
  in the 20-case scan ends inside the nook after the trim.
- No visual capture, hardware controller, touch, real player or Windows export
  test was run. Headless and windowed harnesses only.

## 10. Where I stopped

All items of this piece are done: the fix, the two 20-case scans, the 7-sample
table, the stop test, the four checks, the pins and draws, the full suite from a
clean tree (128 entries, 0 fail lines), the record, commit and push. Open points
are in section 9.

## Audit status

- 755 audit (`docs/qa/755-audit-754.md`, commit `b9e961e`): verdict **product
  GO, record NO-GO**. The product fix is verified and unchanged.
- Audit commit: `b9e961e`.
- One open point left for the owner: the 0.126 m sink onto the trimmed rim. In
  the 135..225 deg sector a child capsule rests on the trimmed 2 cm rim with its
  bottom 0.02 to 0.126 m below the visible hoop top (radial 0.78: y 2.246..2.256;
  radial 0.92: y 2.142, 0.126 m below the art top 2.268). If this sink is not
  acceptable, it needs a small product change (for example a top-only collider
  strip on the trimmed sector), as a new piece, not a record edit.
