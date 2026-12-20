# Piece 499 — restore solid bodies after piece 493's scatter thinning

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`ed5a519` (497 record). Host `ErrorAlly`. Only `godot/world/storybook_scenery.gd`
(game code) plus this record and the two status files changed. No model,
texture, sound, puzzle stage, startup/loading or splash file was touched. No
`>= 24` check or any other check was loosened, and no body count is hidden.

**Result: all five zones now pass `collision` — Grove 29, Falls 28, Peaks 28,
Words 27, Cove 28 solid bodies (baseline 17 / 16 / 16 / 15 / 16; check needs
`>= 24`). `Collision smoke: 0 failure(s)`, exit 0.** Focused guards on the
final tree: `reachability` 128 checks / 0 failures (`126/126` taken),
`zone_flow` 7 / 0, `hub_clarity` 33 / 0, `first_guide` 89 / 0. The full suite
was **not** run in this piece (the tree was not quiet; the other chat was
rebuilding puzzle stages in the same worktree).

## 1. What piece 493 removed

From `docs/qa/493-zone-flow.md` section 4, the shared scatter in
`godot/world/storybook_scenery.gd` was thinned per zone with `ZONE_FLOW`
(keep fractions on the deterministic `_keep_index` plus a 2.8 m route corridor
around spawn -> landmark and landmark -> station). The solid-bearing families
were trees and boulders (only boulders with `size > 0.82` get a body):

| Zone | 493 trees keep | 493 rocks keep | Route margin | Solid bodies left (baseline on `ed5a519`) |
|---|---|---|---|---|
| Grove | 0.65 | 0.55 | 2.8 m | 17 = 14 trees (incl. 4 fixed framing trees) + 3 rocks |
| Falls | 0.65 | 0.50 | 2.8 m | 16 = 10 trees + 6 rocks |
| Peaks | 0.60 | 0.50 | 2.8 m | 16 = 10 trees + 6 rocks |
| Words | 0.60 | 0.50 | 2.8 m | 15 = 9 trees + 6 rocks |
| Cove | 0.60 | 0.50 | 2.8 m | 16 = 10 trees + 6 rocks |

The 493 cut of grass, flowers, shrubs, mushrooms, petals, blossoms, fireflies,
pebbles and station bed stems was **not** undone: every one of those `ZONE_FLOW`
values is unchanged. The random tree/boulder keep fractions and the route
corridor are also unchanged. Only solid edge bodies were added.

## 2. What came back

`godot/world/storybook_scenery.gd` now adds a deterministic solid edge frame of
**12 trees per cut zone** (`EDGE_SOLID_TREES = 12`) from the zone's own
`TREE_FILES` palette, appended to the existing `ScatterTrees_*` multi-meshes in
`_build_trees` and given the normal `_add_tree_collision` body (same layer 1,
same `island_solid` group, direct child of `StorybookScenery`). No new model,
material or draw-call type is added.

Placement rules in `_edge_trees` (rings at 28 / 32 / 36 / 40 / 44 m, 48 angles
per ring, walked in ring order until 12 are placed):

- at least 3.7 m from every route segment (`route_margin` 2.8 m + 0.9 m) and the
  2.8 m corridor itself is untouched, so the open centre stays open;
- at least 2.0 m outside every camera/station/landmark/portal/friend/secret/
  quest exclusion bubble (`_blocked_padded`);
- at least 4.0 m from every existing tree and every visible boulder/rock body
  in the zone, and from each earlier edge tree, so they spread along the rim
  instead of clumping;
- valid terrain height only; scale 1.25-1.43 (the same range as the 493 random
  trees and the Grove framing trees); tree variant cycles through the zone's two
  authored tree files.

Solid body counts before (baseline `collision-before.log`) and after
(`collision-after.log`):

| Zone | Before | After | Change | Trees after | Rocks after | `collision` (>= 24) |
|---|---|---|---|---|---|---|
| Grove | 17 | **29** | +12 | 26 (14 + 12 edge) | 3 | PASS |
| Falls | 16 | **28** | +12 | 22 (10 + 12 edge) | 6 | PASS |
| Peaks | 16 | **28** | +12 | 22 (10 + 12 edge) | 6 | PASS |
| Words | 15 | **27** | +12 | 21 (9 + 12 edge) | 6 | PASS |
| Cove | 16 | **28** | +12 | 22 (10 + 12 edge) | 6 | PASS |

Hollow has no `ZONE_FLOW` entry and was not touched (445 pins its scatter).
Meadow was not touched. No activity, pickup, station, story line, sign, portal,
curio, gate, landmark, friend or save key was removed or moved.

## 3. Focused checks (final tree)

| Check | Result | Log |
|---|---|---|
| `collision` (`tests/collision_smoke.gd`) | baseline exit 1, 5 failures (17/16/16/15/16); after exit 0, `Collision smoke: 0 failure(s)`, five `PASS: Authored trees and rocks are solid in ...` lines at 29/28/28/27/28 | `godot/build/qa/499-work/collision-before.log`, `collision-after.log` |
| `reachability` (`tools/qa/qa_327_reach.gd`) | exit 0, **128 check(s), 0 failure(s)**, 219 s, `REACH327_SUMMARY taken=126/126 failures=0` | `godot/build/qa/499-work/reach.log` |
| `zone_flow` (`tools/qa/qa_493_zone_flow.gd`) | exit 0, **7 check(s), 0 failure(s)**, all seven `blocked=0` (grove 28.0 m / 57 samples, falls/peaks/words/cove 14.6 m / 30 samples each) | `godot/build/qa/499-work/zone_flow.log` |
| `hub_clarity` (`tools/qa/qa_490_hub_guard.gd`) | exit 0, **33 check(s), 0 failure(s)** | `godot/build/qa/499-work/hub_clarity.log` |
| `first_guide` (`tools/qa/qa_495_first_guide.gd`, windowed 1280x720) | exit 0, **89 check(s), 0 failure(s)**, 40 s | `godot/build/qa/499-work/first_guide.log` |
| 493 flow probe walk check (five touched zones) | all `blocked=0`, 25 samples each at 0.32 m sphere | `godot/build/qa/499-work/perf-probe*.log` |

Probe solid split (diagnostic, headless, `godot/build/qa/499-work/probe.gd`):
grove `solids=29 trees=26 rocks=3`, falls `28 = 22 + 6`, peaks `28 = 22 + 6`,
words `27 = 21 + 6`, cove `28 = 22 + 6`.

## 4. Frame rate, cache state and host load

Tool: `godot/tools/qa/qa_493_flow_probe.gd` (same probe and 90-frame sample on
the 55% path stand as piece 493), windowed, `1280x720` window, `1152x648`
viewport, third person, low quality, probe sets vsync off and `max_fps = 0`.
Cache state in every 499 run: **warm, `cold=false`,
`user_shader_cache_files=281`**, static memory 286 MB. `imported_files` was
25634 in the first three runs and 25671 in the single-zone loop (the other chat
imported 37 more puzzle-stage files during the piece). Host load printed by the
probe at run start: 31%, 48%, 41%, then 57 / 52 / 40 / 34 / 45%.

```
zone   493 after fps  499 5-zone run 1  499 5-zone run 2  single-zone retries
grove  82.2           60.4              60.3              74.6, 74.9
falls  101.3          60.5              60.5              91.0
peaks  143.9          60.6              60.5              60.6
words  79.2           60.3              60.4              60.5
cove   131.9          60.6              60.6              60.6
```

The 5-zone runs were pinned at **60.3-60.6 fps with ms_mean 16.50-16.58,
p95 16.92-17.21 and max 17.10-18.39 in every zone**, while the monitor reports
120 Hz. That is a ~60 Hz present cap, not scene cost: five zones with very
different draw loads read the same number. The single-zone retries were uncapped
for Grove (74.6 and 74.9) and Falls (91.0) and capped again for Peaks, Words and
Cove (60.5-60.6).

**Honest fps statement:** the capped runs cannot be compared with 493's uncapped
79-144 fps, so **Peaks, Words and Cove have no valid 499 fps measurement** —
they read 60.5-60.6 only, and I do not claim they matched or regressed from 493.
Grove's uncapped retries read 74.6 and 74.9 against 493's 82.2, and Falls read
91.0 against 101.3, but the same probe's draw/prim counts on the same zone moved
by more than the added trees' own cost (Grove 493 after: 383 draws / 594,278
prims; 499 runs: 382-384 draws / 591,412-596,200 prims; Falls 424 / 611,669 vs
418-425 / 604,799-612,245), and host CPU ranged 31-57% with another chat
working in the tree. So I do not claim a 499 fps result for any zone; the
reliable cost figure is the scene delta in the 5-zone run 1 when the edge trees
are in view: draws +0 (grove), +1 (falls), +0 (peaks), +2 (words), +3 (cove);
primitives +1,538 (+0.26%), +576 (+0.09%), +0, +2,250 (+0.38%), +1,112
(+0.22%) against 493 after — within the run-to-run noise of the same probe.

Logs: `godot/build/qa/499-work/perf-probe.log` (5-zone run 1),
`perf-probe-2.log` (5-zone run 2), `perf-probe-grove.log`,
`perf-single-{grove,falls,peaks,words,cove}.log`. Stills (Grove spawn/path/
landmark, inspected at 1280x720 for the path view only): `godot/build/qa/499-after/`.

## 5. What is not proven

- No human or child played this; Grove's path still was the only new still
  viewed. The edge trees on the outer rings were not each inspected on screen;
  their placement is proven by coordinates/counts and the collision guard, not
  by eye. A review still of each zone is still worth doing.
- The new edge trees sit 3.7 m from the route centreline, so they frame the
  paths, but they were not tested against every side trail; `reachability`
  (126/126 pickups/finds) and `zone_flow` pass, and the collision guard counts
  bodies, so nothing here proves a child's walking feel on the new rim.
- FPS is not proven for any zone this piece (60 Hz cap on 10 of 13 samples; the
  two uncapped Grove samples and one Falls sample are single 90-frame runs on a
  busy shared host and cannot separate a few percent from noise).
- The full suite was not run (tree shared with the other chat). Only the five
  named focused guards plus the probe were run.
- 493's random tree/boulder thinning and all non-solid thinning remain as 493
  left them; this record does not re-measure props12/crowd feel beyond the
  counts above.
