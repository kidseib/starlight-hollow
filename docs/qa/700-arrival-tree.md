# Piece 700 - arrival sight of the Grove stand: move the one blocking tree, fix the 698 record

Date: 2026-12-30. Branch `godot-development`; base HEAD `e8165dd` (699 audit of 698). No
`VERSION` bump, no export, no build, no reseal, no full gate, no Desktop copy touched. Smoke
and probes only.

Two parts: (A) docs-only corrections to `docs/qa/698-stand-notice-2.md` from the 699 audit;
(B) move one Grove frame tree and its trunk collider so the stand ring is visible at the real
default arrival facing and camera state. Game code change: `godot/world/storybook_scenery.gd`
only (one point in the Grove frame-tree list and its comment). Nothing else moved; no QA bar,
tolerance, check or `qa_roll_stand.gd` changed.

## Part A - 698 record corrections (699 audit must-fixes 1, 2 and note 5)

In `docs/qa/698-stand-notice-2.md` (numbers in the tables did not change; wording only):

1. **§2 46 -> 42 checks and baseline failures.** Stated plainly: the 4 dropped checks are the
   `unlit_rest` "held flat at the hold ring" checks (one failed in baseline because the unlit
   left rest is at flat 1.1204 m at the closed gate; 3 passed), and the night-peak <= 190
   check was narrowed from lit + unlit to the **unlit state only**. Of the 20 baseline
   failures, 17 are old geometry (stop 2, unlit left flat 1, seated gap 4, W-held gap 4, lit
   ring box 6) and **3 are the unchanged lit emissive core (250.7 / 250.2 / 250.7)**, not old
   geometry. §4 now says the final probe does not check the lit peak against 190.
2. **§6 "2 m sideways ... 325 px" and the absolute scenery sentence.** Corrected: 698 tested
   only +/-2..6 m and did not test below 2 m; audit 699's 0.25 m scan on its re-placed camera
   (cam y 3.6) found 0 px at 0.25-0.75 m, 20 px at +1.0 m, 116 / 239 px at -1.25 / +1.25 m,
   279 / 341 px at -1.5 / +1.5 m, and full 341 px at +1.5 m on the + side and +/-1.75 m and
   beyond. The camera-state dependence at the real fresh camera is in Part B below. "Cannot
   be fixed without moving scenery" is now qualified: true only from the default facing and
   for small facing changes (0 px at -2.1 to -21.3 deg; full -42.6 deg re-facing shows 133 px,
   `spawn_look` 126 unlit / 185 lit at 54.4 m), so a re-aimed facing or moving the stand also
   reveals it without moving scenery.
3. **§1 capsule wording.** "Capsule y" corrected to capsule **top** (1.771-1.844 m world;
   capsule node y 1.021-1.094 m); feet at the hold ring measured 0.291-0.364 m world, i.e.
   0.004-0.077 m below the ring origin y 0.368 m (-0.004 back, -0.063 front, -0.077 left,
   -0.004 right), not "about 0.06 m" on every side.
4. **§6 arrival camera states and 695 comparison.** The fresh arrival camera (cam y 3.2 /
   measured 3.17) and the re-placed camera (cam y 3.6, pitch -0.10) are now separated in a
   small table. §3 states that 695's 43.5 x 10.4 px is a chase value and quotes the
   like-for-like chase number **`elbow_look` lit 58.1 x 10.9 px (660 visible px)**; the
   first-person 21.8 m eye value (76.9 x 12.6 px) is labelled a different camera.
5. A short §11 change list records the corrections. No code or numbers were resealed.

## Part B - the tree move

### What moved

`godot/world/storybook_scenery.gd`, in the Grove four-frame-tree loop:

- Old point: `(8.80, 26.00)` (ground y -0.080). New point: `(10.355, 27.257)` (ground y
  -0.059). This is **+2.0 m along the lateral axis (0.7776, 0.6287)** perpendicular to the
  fresh-arrival camera-to-ring line (old + 2.0 * lat).
- That one point builds **both** the render instance and its trunk collider:
  `ScatterTrees_CommonTree_1` instance index 7 (scale 1.55) and
  `_add_tree_collision(at, 0.34 * 1.55 = 0.527 m radius, 3.4 * 1.55 = 5.27 m height)`.
  Nothing else in the scenery list changed; no other frame tree, scatter tree, collider,
  wall, rock, shrub, grass or stage point moved.

Probe: `docs/qa/700/scripts/probe_700_arrival.gd` + `run-700.sh before|after`, windowed
`--resolution 1280x720`. Before log: `docs/qa/700/logs/probe-before-windowed.log` (tree at
the old point; taken with the source temporarily at HEAD, then re-applied). After log:
`docs/qa/700/logs/probe-after-windowed.log` (tree moved). Before run 3/0 checks, after run
**18 checks, 0 failures**.

### Camera state and resolution used (why y = 3.17)

- **Camera: fresh arrival, cam y 3.17** at (0.850, 3.170, 36.000), child (0.000, -0.080,
  32.000), yaw 0.0000, pitch 0.0000, third person, FOV 70, 52.7 m from the ring. This is the
  pose the game gives the child on loading Grove, captured after the settle with **no
  `_place` / teleport**. The chase head is child + 1.45 m, plus the 1.8 m boom height with
  0 pitch = 3.17 m.
- The audit's (and 698's lit row) **cam y 3.6** came from `_place(..., pitch -0.10)`, which
  sets a non-default pitch and tilts the 4 m chase boom up by about 0.40 m. It is a probe
  teleport-settled state, not the default arrival. 698 rounded this fresh state to cam
  (0.9, 3.2, 36.0); the probe now prints 3.17.
- **Lit column at the same camera:** after the unlit column the probe calls the stand's own
  `_seat()` while the child and camera stay untouched (not a teleport). Post-seat:
  `lit=true homed=true gate_open=1.000 child=(0.000,-0.080,32.000)
  cam=(0.850,3.170,36.000) cam_y=3.170 cam_move=0.00000`. The lit and unlit columns
  therefore use the same real default arrival camera.
- **Resolution:** request `--resolution 1280x720`; real capture **1920x1044** at 150% DPI,
  logical visible rect **1191x648**, `pscale` **1.61**. All px below are physical pixels in
  the 1920x1044 frame; in 1280x720 logical terms divide by 1.61 (e.g. 325 visible px /
  56.5 px width are logical 202 px / 35.1 px). Every saved still was checked as 1920x1044.
  (The first `R700 window` line in each log, printed before the settle, read 3095x1682 while
  the window was resizing; every measured grab and every R700 arrival line is 1920x1044 with
  pscale 1.61, and all table numbers use that frame.)

### Arrival visible ring pixels, before and after (real fresh arrival, cam y 3.17)

Ring bbox from the real torus through `ring_mesh.global_transform` (96 x 32 dense sample);
visible px = pixels changed inside ring bbox + 2 px between the frame with the stand shown
and the same frame with the stand hidden. Unlit bbox (1596,472)-(1642,478), 46.3 x 6.1 px;
lit bbox (1591,471)-(1647,479), 56.5 x 7.4 px.

| state | hour | before (tree in place) visible px | after (tree moved) visible px |
|---|---|---|---|
| unlit | green-noon | **0** | **325** |
| unlit | dusk | **0** | **325** |
| unlit | night | **0** | **325** |
| lit | green-noon | **0** | **433** |
| lit | dusk | **0** | **433** |
| lit | night | **0** | **433** |

After-move brightness on those visible pixels (0..255): unlit noon max 227.2 / mean 150.7,
rgb 170,150,102, bg 158.6, delta -7.9; unlit dusk max 127.5 / mean 105.0, rgb 137,92,89,
bg 137.4, delta -32.4; unlit night max 103.7 / mean 59.9, rgb 57,61,62, bg 72.1, delta
-12.2. Lit noon max 251.0 / mean 197.0, rgb 205,200,161, bg 158.5, delta +38.5; lit dusk
max 249.0 / mean 186.6, rgb 200,186,153, bg 137.4, delta +49.3; lit night max 249.0 / mean
168.7, rgb 174,172,139, bg 72.1, delta +96.6. Before the move no ring pixel reached the frame
(0 visible px in every hour and state).

### Why +2.0 m and not +1.5 m or the -1.75 m other side

Candidate shifts were measured in the before run by moving only instance 7 in the
MultiMesh (no source edit) at the same fresh arrival camera. The full reveal at that camera
is 325 visible px unlit (plateau at +2.0 m and beyond; 698 got the same 325 at cam y 3.2).

| shift (m, lateral) | world (x, z) | visible px unlit | nearest tree (m) | tree AABB gap (m) | nearest collider gap (m) | trunk collider overlaps |
|---|---|---|---|---|---|---|
| 0 (old tree) | 8.800, 26.000 | 0 | 11.00 | 6.46 | 0.53 | 0 |
| **+1.50** | 9.966, 26.943 | **3** | 10.30 | 7.10 | 1.70 | 0 |
| +1.75 | 10.161, 27.100 | 204 | 10.17 | 6.95 | 1.91 | 0 |
| +1.875 | 10.258, 27.179 | 286 | 10.11 | 6.87 | 2.02 | 0 |
| **+2.00 (chosen)** | 10.355, 27.257 | **325 (full)** | 10.05 | 6.79 | 2.13 | 0 |
| +2.25 | 10.550, 27.415 | 325 | 9.94 | 6.63 | 2.12 | 0 |
| +3.00 | 11.133, 27.886 | 325 | 9.62 | 6.16 | 1.52 | 0 |
| -1.50 | 7.634, 25.057 | 72 | 10.14 | 5.52 | **0.00** | **2** |
| -1.75 | 7.439, 24.900 | 208 | 10.01 | 5.36 | **0.00** | **2** |
| -2.00 | 7.245, 24.743 | 325 | 9.88 | 5.21 | **0.00** | **1** |

- **+1.5 m does not work at the real arrival camera.** Audit 699's +1.5 m full reveal (341 px)
  was measured at its re-placed camera y 3.6. At the fresh camera y 3.17, +1.5 m leaves
  only **3 px**. +1.875 m is 286 px; **+2.0 m is the first scanned shift that gives the full
  325 px** (0.125 m grid; 698's separate probe also read +/-2..6 m as full 325 px at cam
  y 3.2).
- **The - side is not usable.** At -1.5 and -1.75 m the moved trunk AABB overlaps a box
  collider at (7.07, 0.31, 25.63), size 1.35 x 1.10 x 1.35 m (gap 0.00, **2 collider
  overlaps each**; -2.0 m has gap 0.00 and **1 overlap**): the tree would sit in a solid
  prop. It also shows only 72 px at -1.5 m and 208 px at -1.75 m at the fresh camera, so it
  is not a full reveal either.
- **+2.0 m clips nothing and makes no new treeline hole.** After the move (measured in the
  after run): nearest other tree 10.05 m away at (8.44, 37.13), tree mesh AABB gap 6.57 m,
  **0 tree AABB overlaps**; nearest collider 2.13 m away (the same 1.35 m box), **0 trunk
  collider overlaps**. Before: nearest tree 11.00 m, mesh gap 6.46 m, nearest collider
  0.53 m. The moved tree still sits in the right-hand frame: its projected mesh AABB at the
  arrival camera is (1455, 385)-(2556, 853), 1101 x 469 px, i.e. it still covers the right
  edge of the 1920 frame (before: (1331, 401)-(2085, 776), 754 x 375 px). No other tree
  moved, and its old spot now shows the stand ring instead of the tree. The far right
  canopy remains in frame (the moved tree still covers the right edge). Whether the result
  reads as a new hole in the treeline is an art/human call judged from the arrival stills
  and the neighbour numbers above; no further treeline coverage metric was measured.

### Collider moved with the tree

- After-run check: `collider_move old_origin_colliders=0 new_origin_colliders=1` at
  (10.355, 27.257); one `StaticBody3D` with the tree's `CylinderShape3D` is now at the moved
  trunk (radius 0.527 m, height 5.27 m from `0.34 * 1.55` / `3.4 * 1.55`); the 699 audit
  recorded 1 collider at (8.80, 26.00) before the move.
- Counts identical before and after (both in the before log with tree in place and in the
  after log; fresh and end lines match):
  `scatter_nodes=10 scatter_instances=12245 trees_common=16 trees_birch=10
  static_bodies=296 island_solid=29 cylinder_colliders=50`.
  Families identical: `ScatterClouds=56 ScatterFlowerHeads=682 ScatterFlowerStems=682
  ScatterGrass=10718 ScatterRidgeFar=24 ScatterRidgeNear=20 ScatterRocks=21 ScatterShrubs=16
  ScatterTrees_BirchTree_1=10 ScatterTrees_CommonTree_1=16`. No zone dress count changed;
  no collider count changed; the tree still has 16 `CommonTree_1` instances and 10
  `BirchTree_1` instances.
- Instance 7 itself: before origin (8.800, -0.080, 26.000), after (10.355, -0.059, 27.257),
  scale 1.55, 16 instances, same `CommonTree_1` multimesh node (same draw count).

### Stills

`docs/qa/700/stills/` (all 1920x1044, real GPU, default fresh arrival facing, cam y 3.17):

- `700-lit-green-noon-arrival.png` and `700-lit-night-arrival.png`: the stand is lit; the
  wide pale gold hoop is visible at the right of the fish sign post, between the wooden
  planks and the moved tree at the right edge.
- `700-unlit-green-noon-arrival.png` and `700-unlit-night-arrival.png`: same view, unlit ring
  (dimmer gold bar).

Viewed: lit noon and night and unlit noon (downscaled and a 4x crop around the ring). The lit
ring is a cream/gold bar 56.5 x 7.4 px; at night it reads pale cream against the dark sky
(max 249.0, mean 168.7), not white. It is visible at the default arrival facing now, not a
large object: at 52.7 m it is still a small bar, as 698 reported for the 21.8 m eye view.

## Smoke set and lit frame line

Runner `docs/qa/700/scripts/smoke-700.sh`, summary `docs/qa/700/logs/smoke-summary.txt`,
per-run logs `docs/qa/700/logs/smoke-<name>.log`. Windowed runs `--resolution 1280x720`,
dummy audio; boots ran from the tree with `--qa-build-170` (not an export). No bar moved.

| run | mode | exit | checks | notes |
|---|---|---|---|---|
| `qa_roll_stand` (`roll_win`) | windowed 1280x720 | 0 | **116 / 0** | 191 s, 195 s wall; `COST688` lines below; frames=270 |
| `qa_roll_stand` (`roll_hl`) | headless | 0 | **108 / 0** | 112 s, 116 s wall |
| `qa_third_person` (`tp_hl`) | headless | 0 | **54 / 0** | 31 s, 34 s wall |
| `qa_third_person` (`tp_win`) | windowed 1280x720 | 0 | **56 / 0** | 43 s, 49 s wall |
| boot `--qa-build-170` (`boot_hl`) | headless | 0 | **37 / 0** | 28 s; `BUILD170_EXPORT ok=true` |
| boot `--qa-build-170` (`boot_win`) | windowed 1280x720 | 0 | **38 / 0** | 59 s; `BUILD170_EXPORT ok=true`; boot stills in temp build dir |
| `hit_miss` (`hit_miss`) | headless | 0 | **36 / 0** | 7 s; its own format: `Hit/miss sound guard: 36 check(s), 0 failure(s)`; summary PASS=0 FAIL=0 is the parser not matching its lines |
| `qa_feel` (`feel_win`) | windowed 1280x720 | 0 | **13 / 0** | 41 s, 47 s wall |

All eight runs exited 0; the summary ends `SMOKEDONE`. Check counts are unchanged from
698/695b: `qa_roll_stand` 116/0 windowed, 108/0 headless; `qa_third_person` 54/0 headless,
56/0 windowed; boot 37/0 and 38/0; `hit_miss` 36/0; `qa_feel` 13/0.

Lit frame line (`qa_roll_stand` windowed `COST688 frames_seat`):

```
frames=270 vsync_off=1 before_mean_ms=10.54 lit_frame_ms=17.14 after_mean_ms=16.67 p95_ms=16.96 max_ms=18.94 over_22_2=0
```

Bar unchanged: p95 <= 22.2 ms and 0 frames over 22.2 ms. This run: p95 16.96, max 18.94,
0 over. Compare 698's line (the frames count is rate-dependent; 698: `frames=307
before_mean_ms=8.95 lit_frame_ms=16.24 after_mean_ms=16.66 p95_ms=16.91 max_ms=18.59
over_22_2=0`) and 695b (`frames=194 before 16.56 lit 16.81 after 16.68 p95 17.09 max 17.74
over 0`): the lit frame is +0.90 ms over 698's while the pre-seat baseline also rose +1.59 ms
(host state), p95 is +0.05 ms, max +0.35 ms, 0 frames over. That is within run-to-run
variation, not a measured cost of moving one tree instance; the tree was drawn before and
after (same 16 `CommonTree_1` instances and the same MultiMesh, one instance translation
changed). No frame-cost regression is claimed and none was measured beyond this noise.

`COST688 view pairs=12 add_draws=7.92 add_prims=1303.5 (stand on minus off, same camera)`:
inside the unchanged bars (+<= 10.5 draws / +<= 2000 prims). The pair counts differ from
698's run (`4.58 / 512.5`) and 695b's (`4.75 / 514.0`); that metric is pair-sampled and noisy
between runs, while the stand mesh cost itself is unchanged (8 draws / 1,308 tris / 3
materials / 1 light from 698; no stand change in 700).

## Accepted LOW defect (699 audit item 3): jump-through, no fix

**Accepted by the owner; no fix in 700.** Audit 699 measured the raised hoop as
jump-through-able (LOW, non-blocking): jump in place at the back hold ring gives capsule
clearance **-0.3299 m** with **109 of 150 frames** overlapping; running W + Space from 2.2 m
gives clearance **-0.3268 m** with **32 overlapping frames**, feet max 2.100 / 2.099 m, flat
min 0.047 m. Reason it is accepted: **nothing is lost, no state breaks, and the hoop is a
light and gets no collider.** `roll_stand.gd` was not changed in 700 (`on_level` 1.6 m, no
barrier, no collider added to the hoop).

## Defects and notes left open

- LOW art/human (699 item 4): the lit hoop at night is a near-white clipped flat bar (core 249.6/255 at 21.8 m; 249.0 at arrival 52.7 m) and the side view is a pale hoop
  floating above the stone with nothing holding it. Not changed in 700; needs a human look.
- 698's record used its fresh camera for unlit arrival and its re-placed camera for lit;
  fixed in Part A. 700 uses the fresh camera for both columns.
- 700 moved the tree +2.0 m, not the +1.5 m named in the brief: at the real fresh arrival
  camera +1.5 m shows only 3 px (not full) and the -1.75 m alternative overlaps a 1.35 m
  box collider (0.00 m gap, 2 overlaps) and shows only 208 px. +2.0 m shows the full 325 px
  and has no overlaps (nearest collider 2.13 m, nearest tree 10.05 m). See the table above.

## Not proven

- No human or child: whether a 46.3 x 6.1 px unlit / 56.5 x 7.4 px lit ring at 52.7 m is
  noticed at the default arrival, and whether the moved tree still frames the right side
  well, are human/art calls from the numbers and stills only. The moved tree was judged for
  "no hole / no clip" from its AABB/neighbour numbers and the arrival stills, not a measured
  treeline coverage metric.
- The lit column at arrival was produced with the stand's own `_seat()` while the child
  stayed at the arrival pose (not a real W push from the arrival spot); the ring geometry,
  emission and camera are the real game state (camera move 0.0000 m), but no full W-push
  playthrough ending at arrival was run in 700. `qa_roll_stand` in the smoke set still
  pushes with real W from the hold side.
- The collider move was verified by the StaticBody3D count and position at the new/old tree
  origins and by the unchanged collider counts; no live walk-into-the-tree playtest was done
  in 700 (collision shape and radius/height come from the same `_add_tree_collision` call
  fed by the moved point).
- Candidate shifts were scanned along the lateral axis only (0.125-0.25 m steps around the
  threshold, larger further out); other directions were not tested.
- One host, one GPU (AMD Radeon), one DPI (150%; 1280x720 request -> 1920x1044 capture,
  visible rect 1191x648, pscale 1.61), one renderer path (tree engine, D3D12 Forward+). No
  export/DX12 pack, no full gate, no ROG Ally/lower GPU, no 4K/mobile frame check, dummy
  audio, injected input only.
- The first `R700 window` size print read 3095x1682 before settle; every measured grab and
  saved still is 1920x1044 and all numbers use that frame. No explanation for the early
  print was measured.
- Visible px = shown-minus-hidden frame difference inside the ring bbox + 2 px, so it
  includes the ring's glow around the mesh and depends slightly on the background; the
  "full reveal" 325 unlit / 433 lit is the plateau reached at +2.0 m and beyond.

## Commits

- `700`: `godot/world/storybook_scenery.gd` (Grove frame tree instance 7 at (8.80, 26.00)
  -> (10.355, 27.257), +2.0 m lateral, with its trunk collider), `docs/qa/698-stand-notice-2.md`
  (699 audit wording corrections), `docs/qa/700-arrival-tree.md`, `docs/qa/700/` (probe,
  runners, logs, stills), `MISSION_STATE.md`.
