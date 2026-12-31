# 717 — Sunbeam Meadow opened up: shared scatter cut hard, lane lanterns and way-in goods removed, entrance sign and flower barrels moved off the lane

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `dce30a6` (= origin, build 11.125 docs),
tracked tree clean (pre-existing untracked foreign files remain unstaged,
including `docs/qa/716-audit-11.125.md`, which was not read, edited or
committed). No rebase or force-push. Version `godot-alpha.11.125` unchanged.

No QA bar, tolerance, check, gate, script list, version, export, build, seal or
Desktop copy was changed. No lighting exposure, save path or other zone was
changed. Two product files only:
`godot/world/meadow_world.gd` and `godot/world/meadow_lanterns.gd` (`POSTS`).

## 1. The look-review targets checked against the real code first

The 436 review notes are not on disk; the brief targets were checked against
the live 11.125 runtime at start (`docs/qa/717/logs/probe-717-before.log`,
taken on the unmodified `dce30a6` tree with the two product files stashed):

| Brief target | Before this piece | Action in 717 |
| --- | --- | --- |
| One arrival gate; keep Star Tree and the better gate | 441 already retired the Welcome Arch: `MeadowWelcomeArch` absent, `MeadowSunGate` present (1 mesh at `(0.55, 14.20)`), Star Tree present, arrival eye at `(0, 30)` sight line hits `star_tree_alpha8` (`sight_on_tree=true`) | **Kept the Sun Gate** (the only gate and the better first frame, see section 2). Nothing to retire; ground and sight line untouched |
| 25 lane discs | 441 already cut them: `lane_discs=0` | Confirmed; the lane reads as a path by its stone slabs (stills) |
| 56 grass strips, 17 lanterns, 16 fruit bunches | 441 already cut the hanging trim: lanterns 4, strips 6, fruit 0 (pinned by `qa_441`: 1..4, <=6, ==0). **Still live:** 5 more lantern posts down the arrival lane (with 5 `OmniLight`s) that 441 did not count, and 7 garden-trail posts | Cut the 5 lane posts to 0 and the 7 trail posts to 4 (3 lit). Market hanging stays 4 / 6 / 0 |
| 3 stalls with an open centre, not a ring of small props | Stalls 3 / props 8 (pinned by `qa_441`). Centre `(0, 0)`: no solid within 4 m (`SpireFoot` at 4.81 m). The way in and the lane corridor held the `MarketFocal334` side poles at `(4.20, 12.05)` / `(9.85, 11.55)` with 8 rope lanterns, a barrel at `(4.50, 12.60)`, a crate stack at `(9.25, 11.95)`, the painted sign at `(4.6, 27.4)` and two flower barrels at `(-6.4, 22.2)` / `(6.0, 18.4)` | Cut the side poles, ropes, rope lanterns, barrel and crate stack; moved the sign to `(9.6, 28.6)` and the flower barrels outside the fence line. Stalls not moved (owner list `VillageStalls.STALLS`; 4.41 m clear of the walked lane in `qa_village_stalls`) |
| Cut FunPass pickups 40 -> about 24 | 40 (`qa_441` `MEADOW_PICKUPS := 40`, exact) | **Bar-blocked, left at 40** (section 7) |
| Thin the dress hard (the real clutter is usually shared scatter) | `Grass` MultiMesh **13,610** instances, `Flowers` **714** = **14,324** scatter pieces, about half the arrival primitives | Cut to **4,537 + 238 = 4,775** (−9,549, −66.7%) |
| Nothing floats, sinks, overlaps or is left behind | 1 hanging bell (`MarketBell`, bottom 1.31 m: it hangs from its frame, not grounded); 0 colliders orphaned; 7 pre-existing plan-AABB touches between stall and prop colliders | Unchanged; no collider was removed or added (the solid list is identical before and after) |

## 2. What changed, and why

### Shared scatter cut hard for the Meadow only

`_scatter_grass()` and `_scatter_flowers()` build their transforms with the
world's one `rng`. The cut keeps **every third accepted transform and its
colour** after the loops, so the rng stream and every position are unchanged:
flowers, trees, pads, star-tree parts and all colliders built later stay
exactly where they were (the `SOLID717` list is identical before and after).
`Grass` 13,610 -> 4,537; `Flowers` 714 -> 238.

### Lantern family cut to a clear few

- `_build_path_details()`: the five little lantern posts down path 0
  (`(3.1, 9.5)`, `(3.95, 12.5)`, `(3.8, 15.5)`, `(1.7, 18.0)`, `(-0.3, 20.5)`),
  15 meshes and 5 `OmniLight`s at 0.30, were the lantern scatter in the arrival
  view. `lane_lanterns := 0` builds none of them.
- `MeadowLanterns.POSTS`: 7 -> 4 posts on the garden trail, same posts, `at`,
  `stretch`, `sink`, `lean` and `lit` values; kept indices 0, 1, 3, 5 (3 lit,
  1 unlit). Removed the two unlit posts that were crowded beside them, the
  leaning one and the sunk one (index 4, sink 0.28).
- Market hanging lanterns stay 4, strips 6, fruit 0 (pinned by `qa_441`).
- Light nodes in the world: 21 -> 16.

### Way-in goods and side poles cut; sign and flower barrels moved

In `_market_focal()` the tall striped canopy itself **stays** (`qa_334_places`
pins the `market_focal` group at 20+ pieces as the market centre above the
stall roofs, and that check was not to be dropped). What went is everything
that flanked the way in or stood on the ground beside the Sun Gate:

- 2 side poles at `(4.20, 12.05)` and `(9.85, 11.55)` with their knobs and
  hanging strips, 2 ropes, the 8 rope lanterns and 1 rope strip;
- the barrel at `(4.50, 12.60)` and the crate stack at `(9.25, 11.95)` with
  its tray and 3 produce orbs (4 `market_read` nodes).

In `_build_village_dressing()`:

- the painted arrival sign moved from `(4.6, 27.4)` (yaw −0.55) to
  `(9.6, 28.6)` (yaw −0.85), out of the arrival frame and 2.0 m from the old
  tree at `(10.8, 30.2)`;
- the flower barrels moved from `(-6.4, 22.2)` / `(6.0, 18.4)` to
  `(-9.4, 22.6)` / `(9.2, 18.6)`, outside the split-rail fence line at
  `x = ±7.3`.

### Decision: the Sun Gate is the one arrival gate kept

The parent tree already has one gate: `MeadowWelcomeArch` is absent and
`MeadowSunGate` is the arrival arch (`qa_441` and the probe agree). In the
arrival still the Sun Gate stands on the lane axis with the Star Tree behind
it and the six land name plates around it: it is the frame the zone opens
with. The Star Tree is kept behind it. Nothing was retired, so no ground was
opened and no collider was left behind.

### Decision: the 3 stalls stay where the owner puts them

`VillageStalls.STALLS` (5.60, 3.40), (7.00, 4.60), (10.30, 7.60) is the owner of
the square and `qa_village_stalls` (in the suite) walks the child past it. The
three stalls stand 6.5–12.8 m from the centre and 4.41 m clear of the walked
lane. The open ground in the middle is proved by measure: no solid within 4 m
of `(0, 0)`, nearest solid `SpireFoot` at 4.81 m; nearest drawn dress to the
lane (gate excluded) 3.64 m after, 2.86 m before.

## 3. Measured counts before and after

Probe: `docs/qa/717/scripts/probe_717.gd`, windowed D3D12 on the real GPU,
1422x800 captured image (1152x648 logical canvas). Logs
`docs/qa/717/logs/probe-717-{before,after}.log`. Before was taken on the
unmodified `dce30a6` tree (the two product files stashed, same probe), after on
the final tree. Before: **21 checks / 0 failures** (33 s); after:
**21 checks / 0 failures** (33 s).

### Dress pieces and scatter

| Piece | Before | After |
| --- | ---: | ---: |
| `Grass` MultiMesh instances | 13,610 | **4,537** |
| `Flowers` MultiMesh instances | 714 | **238** |
| **Shared scatter total** | **14,324** | **4,775** (−9,549, −66.7%) |
| `MeadowSunDaisies` | 10 | 10 |
| `MarketHangingLanterns` / `Strips` / `Fruit` | 4 / 6 / 0 | 4 / 6 / 0 |
| `MarketValance` / `MarketPennants` | 28 / 6 | 28 / 6 |
| Garden-trail lanterns (`MeadowLanterns.POSTS`, lit) | 7 (3 lit) | **4 (3 lit)** |
| Lane lantern posts (path 0) | **5** | **0** |
| Light nodes under the world | 21 | 16 |
| Stalls / village props | 3 / 8 | 3 / 8 |
| Sun Gate meshes / `MeadowWelcomeArch` | 1 / absent | 1 / absent |
| Tree collider groups | 74 | 74 |
| World solid bodies (non-occluder) / camera occluders | 117 / 74 | 117 / 71 |
| Island collider bodies | 161 | 161 |
| FunPass pickups (crouch-only, covers, pads, pots, puffs) | 40 (1, 1, 3, 3, 2) | 40 (1, 1, 3, 3, 2) |

### Arrival, mid, edge and stop camera counts

`frame_draws` and `frame_prims` are the engine rendering counters averaged over
6 settled frames at `dawn` (the Meadow's day hour); `nodes`, `surfaces`,
`instances`, `tris`, `materials` and `material_keys` are the visible scene-mesh
tally for the island and the Meadow world at that camera.

| View | Before | After | Change |
| --- | ---: | ---: | ---: |
| Arrival (child `(0,28)`, aim centre; the 351-01 stand) — frame draws | 785.0 | **762.8** | **−22.2** |
| Arrival — frame primitives | 869,785.7 | **551,744.7** | **−318,041 (−36.6%)** |
| Arrival — visible instances | 15,117 | 5,559 | −9,558 |
| Arrival — triangles | 923,643 | **609,598** | **−314,045 (−34.0%)** |
| Arrival — nodes / surfaces | 637 / 850 | 628 / 829 | −9 / −21 |
| Arrival — materials / material keys | 412 / 222 | 410 / 220 | −2 / −2 |
| Mid (child `(0,20)`, aim centre) — frame draws | 683.0 | 669.0 | −14.0 |
| Mid — frame primitives | 831,123.0 | **516,394.0** | **−314,729 (−37.9%)** |
| Mid — visible instances / triangles | 15,114 / 922,779 | 5,556 / 608,734 | −9,558 / −314,045 |
| Edge (child `(18,26)`, aim centre) — frame draws | 819.0 | 807.0 | −12.0 |
| Edge — frame primitives | 885,352.0 | **571,019.0** | **−314,333 (−35.5%)** |
| Edge — visible instances / triangles | 15,115 / 923,067 | 5,557 / 609,022 | −9,558 / −314,045 |
| Stop (child `(-8,21.6)`, aim `meadow-shape`) — frame draws | 260.0 | 257.0 | −3.0 |
| Stop — frame primitives | 662,051.0 | **356,950.0** | **−305,101 (−46.1%)** |
| Stop — visible instances / triangles | 15,114 / 922,779 | 5,556 / 608,734 | −9,558 / −314,045 |

`frame_draws` varies by about ±1–2 run to run (the 351-01 stand measured 784.5
and 790.0 in earlier runs of the same tree). **Meadow arrival draws: 785.0 ->
762.8 (−22.2, −2.8%)** and primitives −318,041. The draw cut is small because
the arrival frame is shared: in the arrival frustum there are 871 visible
geometry nodes before and 853 after (−18), and of those the Meadow world owns
about 300. The largest single group is `island:FunPass` with 124 nodes (the 40
pickups at 2 node-draws each, pinned by `qa_441`), then the opening chain
(`@Node3D@…` 76), the Meadow trees (`meadow_world:RootNode` 69), the Meadow's
own loose dress (60 -> 56), the Star Tree dressing (52) and `StarlightLantern`
(46). The −18 arrival nodes are the 15 lane-lantern meshes (5 posts, 5 lamps,
5 caps) and 3 merged nodes removed with the way-in goods/rope material. The
−314,045 triangles at every view are the grass and flower clumps removed.

### `COST688` cost lines and bars

From `qa_roll_stand` (the Grove stand window, untouched by this piece; logs
`docs/qa/717/logs/smoke-{before,after}-roll_win.log` and `-roll_hl.log`):

| Line | Before | After |
| --- | --- | --- |
| `COST688 frames_seat` windowed | `frames=195 before_mean_ms=16.52 lit_frame_ms=17.04 after_mean_ms=16.68 p95_ms=17.12 max_ms=17.57 over_22_2=0` | `frames=195 before_mean_ms=16.53 lit_frame_ms=16.76 after_mean_ms=16.67 p95_ms=17.16 max_ms=17.83 over_22_2=0` |
| `COST688 view pairs` | `view pairs=12 add_draws=5.67 add_prims=626.0` | `view pairs=12 add_draws=8.33 add_prims=1511.0` |
| `ROLL688 mesh` (windowed and headless) | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

`frames_seat` is not a Meadow camera and is flat (mean 16.68 -> 16.67 ms, 0
frames over 22.2 ms both runs). `view pairs` is also the Grove window; it moved
+2.66 adds / +885 prims between runs on the same camera in different runs and
no Grove file changed, so that difference is run variance, not this piece. No
frame-time sample was taken on the Meadow cameras.

## 4. Walk, grounded props, pickups, overlaps and colliders

Injected-W walks (probe `_walk_all`, logs kept). Before and after are identical
line for line:

| Walk | Frames | Start -> end | Walked | Reached | Clearance min/max | Max drop | Holes | Below | Max stall |
| --- | ---: | --- | ---: | --- | --- | ---: | ---: | ---: | ---: |
| `arrival_to_gate` | 125 | (0.06, 31.04) -> (0.06, 16.96) | 14.08 m | yes | 0.02 / 0.02 | 0.01 | 0 | 0 | 0 |
| `far_side` | 148 | (0.00, 11.00) -> (0.00, -5.64) | 16.64 m | yes | 0.02 / 0.02 | 0.01 | 0 | 0 | 0 |
| `edge_left` | 118 | (-19.50, 31.00) -> (-19.50, 17.72) | 13.28 m | yes | 0.02 / 0.02 | 0.01 | 0 | 0 | 0 |
| `edge_right` | 175 | (19.00, 31.00) -> (19.35, 11.67) | 19.33 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `stop:meadow-shape` | 60 | (-11.96, 25.91) -> (-13.39, 22.73) | 3.49 m | yes | 0.02 / 0.03 | 0.01 | 0 | 0 | 0 |
| `stop:meadow-color` | 29 | (7.00, 20.00) -> (10.20, 20.00) | 3.20 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `friend:Friend1` | 28 | (16.01, 9.33) -> (18.59, 7.59) | 3.11 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |

All 7 walks end on the floor (clearance 0.02 m). The shape station sits inside
the stone circle, so its walk enters by the open gap at 80 degrees between the
65 and 95 degree stones; the first attempt from due east stopped against the
east stone at `(-9.20, 20.00)`, which is the ring, not a snag.

- **Solid <-> walk-through changes: none.** The `SOLID717` list (117 world
  solids with positions) is identical before and after (diff empty). No
  collider was removed, added or moved; the removed pieces (lane lanterns,
  way-in poles, rope lanterns, barrel, crate stack) had no collider. The 8
  village props, 3 stalls, spire foot, gate feet and trees keep their bodies.
- **Orphan colliders: 0** in the hub either run (`orphan_solids=0`).
- **Ground gaps** (`QA717 ground`): checked 22 -> 19 (stalls, props, market
  read, bell, spire, Sun Gate, daisies, trail lanterns). Floating > 0.30 m:
  1 both runs, the `MarketBell` (bottom 1.31 m; it hangs from its frame, it is
  not a grounded prop). Sunk < −1.2 m: 0. Lowest gap −0.21 m (`MarketRead346`).
  Worst grounded gap other than the bell: Sun Gate, stalls, props and daisies
  all at or under 0.30 m.
- **Collider overlaps** (`QA717 overlap`, plan AABB of each body, pond/bridge/
  ground excluded): 87 bodies, 7 overlapping pairs, 4.90 m^2, identical before
  and after. All 7 are pre-existing authored contacts on the market square:
  `StallCollider0` / `StallCollider1` plan boxes (2.94 m^2) and six
  `StallCollider` / `PropCollider` touches of 0.12–0.72 m^2 where the 8 village
  props sit at the stall feet. Not created by 717; `qa_village_stalls` passes
  18/0 both runs (3/3 colliders inside their mesh footprint, none thin, counter
  reach 0.13 m, lane clearance 4.41 m).
- **Pickups** (`QA717 pickups_clear`): 40 both runs. Two pickups have their
  centre inside a market plan rectangle (`meadow:8` under the stall 2 awning by
  the 2D plan measure, d = −0.36 m; `meadow:10` within the `MarketRead346`
  container box, d = −0.53 m at the produce counter). **0 pickups have no free
  stand point**: 12 stand points on the 1.20 m take circle were tested at
  ankle, waist and eye height against mask 1, and every pickup has at least one
  free point. `first_sixty_smoke` passes 23/0 both runs (`reached=30/40
  interactions=26 per_minute=26.0 max_gap=3.3`).

## 5. Stills

`docs/qa/717/{before,after}/717-<tag>-{arrival,mid,edge,stop}-{day,noon}.png`,
captured by the probe (1280x720 request, 1422x800 image). I looked at the
arrival (day and noon), mid (day and noon), edge (day) and one stop view
before and after.

- **Arrival (day), before:** the Sun Gate stands on the lane with the Star Tree
  behind it; the right foreground is filled by the big cream painted sign board
  at `(4.6, 27.4)`; five lantern posts with warm lamps run up the right side of
  the lane toward the gate; the amber honey skep stands at right; the tall
  red/blue striped canopy peeks out behind the gate; the ground is dense with
  grass tufts and flowers; six large black land name plates cross the sky.
- **Arrival (day), after:** the painted sign is gone from the frame (green
  hedge and open grass at right instead); the lantern posts down the lane are
  gone; the ground cover is visibly thinner and the lane slabs read clearly;
  the Sun Gate, Star Tree, honey skep, market canopy and name plates are as
  before. One gate, open right side, lighter ground.
- **Arrival (noon), before/after:** same composition in noon light: before,
  the sign board fills the bottom right and the lane posts stand beside the
  gate; after, that corner is grass and fence, the lane reads by its slabs.
- **Mid (day), before:** at `(0, 20)` the Sun Gate dominates with the Star
  Tree behind it; two lantern posts with golden lamps stand on the lane's
  edges in the foreground; the flower barrel sits just inside the fence at
  right; the striped canopy and the honey skep are behind-right; the fence and
  the grass are dense.
- **Mid (day), after:** the same gate and lane, no lamp posts beside the lane,
  the flower barrel is moved outside the fence, the ground is thinner. The
  canopy is still visible behind the gate (it was kept).
- **Edge (day), before/after:** at `(18, 26)` the same tree, mossy boulders,
  Storysong Glade plate and meadow; the grass is sparser after.
- **Stop (day), after:** at `(-8, 21.6)` looking at `meadow-shape`: the nine
  standing stones of the stone circle, the flower-topped station inside it, the
  pond bridge and the Cove/Grove arches to the right, with thin grass. The
  first stop framing from `(-13, 26.2)` was blocked by a tree canopy in front
  of the chase camera, so the stop still was moved to the open east approach;
  the before still in `before/` is the same view.
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes, run the same way before (unmodified `dce30a6` tree) and after
(final tree); headless, logs in `docs/qa/717/logs/focused-{before,after}-*.log`:

| Probe | Before | After | Notes |
| --- | --- | --- | --- |
| `qa_441_look_cuts` | exit 0, 37 / 0 | **exit 0, 37 / 0** | Meadow lines identical: stalls 3, props 8, lane_discs 0, hanging lanterns 4 / strips 6 / fruit 0, pickups 40 / crouch 1 / covers 1, axis_min 13.0, sight on tree; Words and Falls lines identical |
| `qa_443_words_landmarks` | exit 0, 49 / 0 | **exit 0, 49 / 0** | PASS/FAIL set identical |
| `qa_444_look_cuts_2` | exit 0, 24 / 0 | **exit 0, 24 / 0** | PASS/FAIL set identical |
| `qa_362_words_check` (not in `run_suite.sh`) | 59 / 1 | **59 / 1** | same pre-existing failure; set identical |
| `qa_366_falls_check` (not in `run_suite.sh`) | 52 / 4 | **52 / 4** | same 4 pre-existing failures; set identical |
| `qa_611_windperch` | exit 0, 40 / 0 | **exit 0, 40 / 0** | 22 parts, same |
| `qa_493_zone_flow` | exit 0, 7 / 0 | **exit 0, 7 / 0** | `FLOWGUARD zone=meadow ... blocked=0`, all 7 zones identical |
| `collision_smoke` | exit 0, 103 PASS / 0 | **exit 0, 103 PASS / 0** | set identical |
| `island_hours_smoke` | exit 0, 290 PASS / 0 | **exit 0, 290 PASS / 0** | set identical |
| `qa_path_lanterns` (suite) | exit 0, 7 / 0 | **exit 0, 7 / 0** | `posts=7 expected=7 lit=3` -> `posts=4 expected=4 lit=3 floating=0 buried=0 min_clearance=0.68 -> 1.15 lit_wrong=0` |
| `qa_village_stalls` (suite) | exit 0, 18 / 0 | **exit 0, 18 / 0** | set identical; 3 stalls / 8 props / 3 colliders inside / counter reach 0.13 / clearance 4.41 |
| `qa_490_hub_guard` (suite) | 39 checks / 0 | **39 checks / 0** | six arches and name plates visible and clear from load-in |
| `first_sixty_smoke` (suite) | exit 0, 23 / 0 | **exit 0, 23 / 0** | `reached=30/40 interactions=26 per_minute=26.0 max_gap=3.3` both |
| `qa_crown_density` (suite) | exit 0, 8 / 0 | **exit 0, 8 / 0** | `trees=41` both |
| `qa_ground_sites` (suite) | exit 0, 50 / 0 | **exit 0, 50 / 0** | set identical |
| `collision_audit` (tests) | 0 failure(s) | **0 failure(s)** | set identical |

The sorted PASS/FAIL line set of every one of these probes is identical before
and after except `qa_path_lanterns`, whose only changed lines are the owner
count itself (7/7 -> 4/4 and the clearance 0.68 -> 1.15) — the intended cut.

Smoke set (`docs/qa/717/scripts/smoke-717.sh`, fresh data root and out dir per
run; before logs `smoke-before-*`, after logs `smoke-after-*`):

| Run | Before exit / checks | After exit / checks | After detail |
| --- | --- | --- | --- |
| `qa_roll_stand` windowed | 0, 116 / 0 (192 s) | **0, 116 / 0 (194 s)** | `COST688` lines in section 3; `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_roll_stand` headless | 0, 108 / 0 (115 s) | **0, 108 / 0 (117 s)** | `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_third_person` windowed | 0, 56 / 0 (50 s) | **0, 56 / 0 (50 s)** | — |
| `qa_third_person` headless | 0, 54 / 0 (34 s) | **0, 54 / 0 (35 s)** | — |
| boot windowed (`--qa-build-170`) | 0, 38 / 0 (59 s) | **0, 38 / 0 (60 s)** | `BUILD170_EXPORT ok=true checks=38 failures=0`, stills written to the out dir |
| boot headless (`--qa-build-170`) | 0, 37 / 0 (29 s) | **0, 37 / 0 (29 s)** | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| `hit_miss` | 0, 36 checks / 0 (7 s) | **0, 36 checks / 0 (7 s)** | own summary format |
| `qa_feel` windowed | 0, 13 / 0 (50 s) | **0, 13 / 0 (49 s)** | — |

Summary files: `docs/qa/717/logs/smoke-{before,after}-summary.txt` and
`focused-{before,after}-summary.txt`. The before set ran on the unmodified
`dce30a6` tree; the before probe ran with the two product files stashed and the
after probe on the final tree. The windowed smoke set ran alone on the GPU for
each tag.

## 7. What is not proven, and what needs a human

- **The look goal is not proven.** "Opened up, open centre, lighter arrival" is
  judged from counts and stills, not by a child or a human playtest. The new
  stills need a human look and a live walk.
- **Arrival draws fell only 22.2 (785.0 -> 762.8, −2.8%) and the heavy entry
  view is still heavy.** Most of the arrival draw count comes from the shared
  island, not from the Meadow world that this piece edits: 124 nodes from
  FunPass (40 pickups, pinned), the opening chain, the six arch groups and name
  plates, `StarlightLantern` and the Star Tree dressing. A real arrival draw
  cut needs an owner decision on those systems, not a dress cut in
  `meadow_world.gd`.
- **Pickups 40 -> 24 is bar-blocked.** `qa_441_look_cuts` pins the Meadow
  pickups to `MEADOW_PICKUPS == 40` exactly ("keeps its 40 pickups so
  first_sixty's 5 s gap holds"), and `first_sixty_smoke` fails its "No
  interaction gap exceeds five seconds" rule below that — 441's own trial at
  24, 28, 30, 32 and 34 pickups failed (7.2 s, 5.5 s, 7.1 s, 6.6 s and stuck; see
  `fun_pass.gd`). The pickups were left at 40; the 1.45 m take circle and the
  crouch-only pickup 39 are unchanged.
- **The second arrival gate was already gone.** 441 retired the Welcome Arch;
  this piece confirmed one gate (Sun Gate) and kept it. No gate, sign or dress
  of a second gate remained to retire.
- **The 25 lane discs, the 56 strips and the 16 fruit bunches were already
  cut** by 441 (0 discs, 6 strips, 0 fruit). 717 adds only the lantern cut
  (5 lane posts and 3 trail posts) and the hanging lanterns stay at 4.
- **Stalls and their 8 props are not moved or cut.** `qa_441` pins 3 stalls
  and 8 props; `qa_village_stalls` and the lookup probes read
  `VillageStalls.STALLS` / `PROPS` as the owner. The 8 props still stand at the
  stall feet and 7 pre-existing collider plan-box touches remain on the square
  (section 4). Moving the props into a tidier spread needs an owner decision.
- **The focal canopy stays.** `qa_334_places` (not in `run_suite.sh`) pins the
  `market_focal` group at 20+ pieces; only its side poles, ropes, rope lanterns
  and ground goods were cut. `qa_334_places` was not run; it would still see
  the canopy and 3 stalls, but its other checks were not re-measured in 717.
- **The bell floats by design.** `MarketBell` bottom is 1.31 m above the
  ground (it hangs from its frame); the probe's grounded check counts it as the
  one float, before and after.
- **Stop walk enters through a gap.** The `meadow-shape` stop is inside the
  stone circle; its injected-W walk uses the 80 degree opening. A straight walk
  from the east is blocked by the east stone — that is the ring, not a change.
- **Two pickups sit in the market plan boxes** (`meadow:8` under the stall 2
  awning, `meadow:10` at the produce counter). All 40 have at least one free
  stand point and `first_sixty_smoke` passes, but a child's eye-level look at
  those two was not checked.
- **One machine / renderer / run.** Windows D3D12 on AMD Radeon Graphics, Dummy
  audio, 1422x800 captured image. No hardware controller, touch, ROG Ally, night
  hour beyond dawn + green-noon, GL branch or exported build was checked.
- **No full clean-tree suite / export / build / reseal.** Only the 16 focused
  probes and the 8-run smoke set (before and after) ran; `godot/VERSION` stays
  `godot-alpha.11.125`; no build, seal or Desktop copy was touched.
- **No Meadow frame-time sample.** `COST688 frames_seat` is the Grove window
  and `qa_roll_stand`/`qa_third_person`/`qa_feel` pass, but no per-frame ms
  sample was taken at the four Meadow views. The primitive cut (−36.6% at
  arrival) is a draw-work measure, not a measured frame time, so no speed claim
  is made.
- **Human look needed:** the arrival at dawn and green-noon (sign and lane
  posts gone from the frame, right side open, thinner ground), the mid view
  (lane reads by its slabs), the stone-circle stop view, and whether 4,775
  total pieces (4,537 grass clumps) is the right density for the Meadow.
