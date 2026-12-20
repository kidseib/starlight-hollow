# Piece 483 — cut draw-call and material cost in the Meadow pickup window and the four fixed stands

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`812bcbc` (481 code `6369523`, 481 record `2a86c58`, 482 audit record `812bcbc`),
tree clean. Host `ErrorAlly`. No Desktop build, `starlight-build-11.78` or sealed
folder was touched, and `godot/VERSION` was not changed.

Code commit: `d202524824006c864cd19580b4cd6d950ab36273` ("483: merge static puzzle
stages, grove story dressing and loose meadow primitives"). Record commit is the
one that adds this file.

Result: four static-merge changes built on the existing exact-material
`StaticGeometryBatch`. No geometry, material value, light, position, collision,
script hook, node name or save key changed; the authored nodes stay in the tree
and are only hidden by the batcher. Draw calls fell at Grove, Falls, Peaks and
the Meadow pickup window; Words did not move (its stand shows 98 draws, mostly
the animated Honey and the landscape mesh). Frame time on ErrorAlly did not
move measurably; the honest reading is in section 5.

## 1. Environment block

Same harness as piece 481 (`godot/build/qa/483-work/perf483.gd`, a verbatim copy
of `481-work/perf481.gd`), run through the repo's Windows runner:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Out build/qa/483-work/<run> -Scenario build/qa/483-work/perf483.gd -Env QA481_MODE=tp|fp
```

Every run (before and after):

- Host `ErrorAlly`, GPU `AMD Radeon Graphics`, API `12_0`, renderer
  `forward_plus`, driver `d3d12`, window `1280x720`, viewport `1152x648`,
  desktop screen `1920x1080`, quality `low`, vsync off, window focused.
- Cache state for every run: warm (`cold=false`, `imported_files=25632`,
  `user_shader_cache_files=281`).
- Desktop host load: fast host state. Host CPU 23% (before TP) / 28% (before FP)
  / 32% (after TP) / 21% (after FP) at start, 20-40% in the windows; static
  memory 284 MB at start, 333-443 MB in the windows. No other job of mine was
  running while a measurement ran. The slow host state seen in piece 343
  (43.8 fps pickup window) was **not** present; every window held 59.9-92.9 fps.
- Stands and sampling are identical to piece 481: four fixed stands in Grove,
  Falls, Words, Peaks 3.0 m in front of the first Puff aiming at its body, plus
  the Meadow pickup stand (1.2 s idle, then 3.4 s with three `_take_pickup`
  calls), third person (settled chase camera) and first person, one process per
  view, 3 s settle + 3 s sample.

Logs: `godot/build/qa/483-work/before-{tp,fp}-1/perf483.log`,
`godot/build/qa/483-work/after-{tp,fp}-1/perf483.log`.

## 2. Before / after

Draws are `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` mean, prims
`RENDER_TOTAL_PRIMITIVES_IN_FRAME` mean, GPU ms is
`viewport_get_measured_render_time_gpu` mean (rcpu is render CPU ms). Material
counts are the visible unbatched material instances and distinct complete
material states from `census483.gd` at the same stand (it counts only nodes the
batch left visible, so it falls as nodes merge into fewer single-material
batches; the engine has no per-frame material counter).

Third person (`before-tp-1` -> `after-tp-1`):

| Window | draws | prims | materials (ids / states) | fps | ms mean | rgpu ms |
|---|---|---|---|---|---|---|
| Grove | 342 -> **318** (-24) | 728,543 -> 731,238 | 463/204 -> 289/157 | 60.5 -> 60.3 | 16.52 -> 16.57 | 11.18 -> 10.64 |
| Falls | 344 -> **244** (-100) | 715,895 -> 717,795 | 456/190 -> 201/168 | 60.4 -> 60.5 | 16.57 -> 16.53 | 10.33 -> 11.00 |
| Words | 98 -> 98 (0) | 689,784 -> 689,782 | 376/191 -> 298/170 | 60.4 -> 60.5 | 16.56 -> 16.52 | 9.12 -> 8.27 |
| Peaks | 298 -> **284** (-14) | 723,363 -> 723,363 | 248/150 -> 168/133 | 60.5 -> 60.5 | 16.53 -> 16.53 | 10.35 -> 10.21 |
| Meadow pickup idle | 392 -> **367** (-25) | 681,291 -> 683,893 | 370/201 -> 246/115 (pickup stand) | 61.1 -> 61.1 | 16.37 -> 16.35 | 10.86 -> 11.13 |
| Meadow pickup window | 393 -> **368** (-25) | 680,354 -> 683,010 | same census | 59.9 -> 59.9 | 16.71 -> 16.70 | 11.21 -> 11.08 |

(`after-tp-1` pickup window: p99 18.17 ms, max 22.57 ms, `over22=1`; before was
p99 17.47 ms, max 19.41 ms, `over22=0`. rcpu 1.58 -> 1.25 ms. The one 22.57 ms
frame is a host-side spike, not draw count: draws are 368 in both the idle and
pickup windows.)

First person (`before-fp-1` -> `after-fp-1`):

| Window | draws | prims | materials (ids / states) | fps | ms mean | rgpu ms |
|---|---|---|---|---|---|---|
| Grove | 488 -> **406** (-82) | 788,739 -> 798,427 | 463/204 -> 289/157 | 86.8 -> 88.0 | 11.52 -> 11.36 | 9.81 -> 9.71 |
| Falls | 466 -> **332** (-134) | 781,848 -> 788,310 | 456/190 -> 201/168 | 87.3 -> 92.9 | 11.46 -> 10.76 | 8.42 -> 7.90 |
| Words | 108 -> 109 (+1) | 693,193 -> 693,196 | 376/191 -> 298/170 | 60.5 -> 60.5 | 16.52 -> 16.52 | 7.76 -> 7.84 |
| Peaks | 331 -> **317** (-14) | 763,460 -> 763,460 | 248/150 -> 168/133 | 60.5 -> 60.5 | 16.53 -> 16.53 | 9.96 -> 10.88 |
| Meadow pickup idle | 347 -> 348 (+1) | 663,600 -> 672,281 | (pickup TP census above) | 61.2 -> 61.2 | 16.35 -> 16.35 | 10.42 -> 10.05 |
| Meadow pickup window | 350 -> 351 (+1) | 663,791 -> 672,523 | same census | 59.9 -> 60.0 | 16.69 -> 16.68 | 10.51 -> 10.64 |

Totals over the six windows: third person 342+344+98+298+392+393 = 1,867 ->
318+244+98+284+367+368 = 1,679 draws (-188, -10.1%); first person
488+466+108+331+347+350 = 2,090 -> 406+332+109+317+348+351 = 1,863 draws
(-227, -10.9%).

Admitted unchanged/worse rows:

- Words third person is unchanged at 98 draws; Words first person and the two
  Meadow first-person rows are +1 draw. These are the cell-batch cost in the
  Meadow (a merged cell draw is frustum-culled by its whole 40 m box, so a
  close first-person view pays a few draws it did not before) and runtime noise
  in Words (the merged Words stage is not in that stand's view).
- Primitives rose slightly where static batches pull in small off-centre
  pieces that were previously culled on their own (Grove +2.7k to +9.7k, Falls
  +1.9k to +6.5k, Meadow +2.6k to +8.7k; under 1.5% of the window). This is the
  culling trade that buys the draw cut.
- Frame rate and GPU ms did not improve measurably; see section 5.

## 3. What was merged, and what was excluded

All merges use the existing `StaticGeometryBatch` rules (exact material state
match, no script on the mesh, no visible child mesh, no shader/transparent
material, no skinned/untriangulated surface, non-uniform scale baked with
inverse-transpose normals, sources kept in the tree hidden). Three small
additions were made to that file: `merge_sources_into()` to batch a loose list
under one root, a `static_batch_keep` meta that pins a node out of the batch,
and a name prefix so several calls can share one root. `STARLIGHT_QA_NO_MERGE=1`
turns off the older per-child batches and the new GroveStory and MeadowWorld
additions. It does **not** turn off the puzzle stage-art merge in
`island_runtime.gd`, which has no environment check (piece 485 measured this:
the stage-art merge stayed on in its unbatched run).

1. **Puzzle stage art in Grove, Falls, Words, Peaks and Hollow**
   (`godot/world/adventure/island_runtime.gd`). The Cove already merged its
   `*-puzzles` art per toggle group; this removes the `id == "cove"` gate so the
   other five zones do the same. Each `Puzzle*Closed` / `Puzzle*Open` / `Step`
   group keeps its own visibility toggle (the batch nodes are children of that
   group), so `_stage_state`, `_step_forward`, `_show_partial` and the
   `WalkSurface` collision bodies are untouched. Measured at build:
   Grove 3 groups, 144 sources -> 30 draws; Falls 19 groups, 969 sources -> 161
   draws; Words 7 groups, 131 -> 57; Peaks 5 groups, 157 -> 37; Hollow 1 group,
   49 sources -> 5 draws. The three
   `measure-bridge-static*` meshes in Peaks stay authored and visible (pinned
   with `static_batch_keep`) so the flicker guard still reads them by name and
   visibility. Excluded: `WalkSurface` (hidden, owns collision), anything
   transparent or shader-bound, hidden unused `Puzzle*` groups (never drawn).
2. **GroveStory static dressing** (`godot/world/adventure/grove_story.gd`).
   Each static root batches its own pieces inside itself: the arch dressing
   frame, the guardian's staff, each rescue alcove base (vines/log/mushroom),
   each lever base, the vine groups, the log and mushroom props, and the seed
   glade's direct furniture, curtain, mote path and pedestal. Every animated
   thing is a whole node whose own transform/visibility is tweened or toggled
   (a vine shrinks, a log slides, a lever turns, the curtain drops, the star
   spins, the star shine pulses), and those nodes are untouched. Excluded: the
   guardian and the three letterlings (`StorybookCreature`, animated critters),
   the star and its shine (rotates/scales), the transparent moss carpet, the
   tuft MultiMesh.
3. **MeadowWorld's loose static primitives** (`godot/world/meadow_world.gd`).
   Its own path slabs and chips, lantern posts/globes/caps from
   `_build_path_details`, ground-relief discs/clumps/pebbles, market bunting
   cords and flags, fence posts and rails, flower barrels, the beehive nook,
   the woodpile and the places-pass rope/posts were direct `MeshInstance3D`
   children of the world with no group, so the per-child pass never saw them.
   They are now merged per 40 m cell and per exact material
   (`merge_sources_into`), which keeps one bounding box per cell for frustum
   culling. Measured at build (`STATIC263` line): before groups=7, sources=266,
   batches=38; after groups=9, sources=556, batches=102 - the two new cell groups
   fold 290 loose sources into 64 batch draws on the whole meadow. Excluded by
   the batcher: `Ground` and water (shader), contact shadows, anything with a
   script or a visible child. Excluded by name, as the existing code already
   did: `StarTree` (its canopy changes as the game opens up), market stalls and
   props (`VillageStall*`/`VillageProp*`), the pond bridge.
   `MarketCord*`/`MarketFlag*` keep their node names and transforms (hidden
   sources), so the market probes that read them still find the same data.
4. **What was left alone on purpose (by rule).** Anything animated, toggled,
   picked up, hit or quest-bound: FunPass pickups/pads/pots/puffs (each still
   its own batch, 48-59 draws at the stands), Honey and the other critters,
   ZoneLantern, MeadowReturnLantern, StarlightLantern, opening-quest saplings,
   the Letterlings/quest items, WindUses props, the route-lure `WornPath` discs
   (their material swaps `worn`/`worn_lit` at runtime), the bridge lantern and
   its pendulum, the island-hour hourglass, curios (already internally batched;
   zapped as a whole), the landscape island mesh and imported trees, and the
   Peaks bridge pins. Lights were not touched (481 already showed all 44
   visible lights are in use; no light was proved to do nothing).

## 4. Stills and what they show

Same camera as `perf483.gd` (third person, 1280x720, HUD visible, warm cache).
`before` was captured with the four changed source files checked out from
`812bcbc` (pre-483 code, old batches still on); `after` with the piece-483 code
`d202524`. Two runs of the same binary are never pixel-identical because the
grass, flags, fireflies, motes, butterflies and the bobbing pickup are
time-animated, so the pairs are for a person to judge, not a hash test.

- `godot/build/qa/483-work/stills-before2/before_falls.png` and
  `stills-after2/after_falls.png`
- `godot/build/qa/483-work/stills-before2/before_meadow_pickup.png` and
  `stills-after2/after_meadow_pickup.png`
- `stills-before/before_*.png` and `stills-after/after_*.png` (earlier pass; its
  before used `STARLIGHT_QA_NO_MERGE=1` and is not the reference pair).

The two `before2`/`after2` pairs were viewed side by side (also saved as
`side_falls.png` and `side_meadow_pickup.png`, halves at 640 px): buildings,
props, colours, UI, creature positions and composition match. A literal pixel
diff is **not** zero: 21.1% of Falls pixels and 40.8% of Meadow pixels differ by
small amounts (mean abs channel sum 17 and 33 of 765), and the amplified
difference maps (`diffmap_falls.png`, `diffmap_meadow_pickup.png`) put the
changes on moving edges - the swaying grass blades across the whole lawn, the
pennant flags, firefly/mote/butterfly positions, the pickup bob and the
creature's breathing - not on any merged prop, wall or stage. The exact-material
batch rule itself guarantees every merged face keeps its vertices, normals,
UVs, vertex colours and material state.

## 5. Honest reading of the numbers

- There is a real draw-call and material cut: TP draws 1,867 -> 1,679 (-10.1%)
  over the six windows, FP 2,090 -> 1,863 (-10.9%); the biggest single cut is
  Falls 344 -> 244 TP and 466 -> 332 FP. Visible material instances fell on every
  zone (e.g. Grove 463 -> 289, Falls 456 -> 201, Meadow 370 -> 246) and distinct
  material states also fell (Meadow 201 -> 115).
- Frame time did not move measurably on ErrorAlly: every window still held
  ~60 fps (or 87-93 fps in the two fast FP windows), GPU ms stayed within the
  ±0.7-1.0 ms run-to-run noise seen before the change (e.g. Falls TP 10.33 ->
  11.00 ms even though it lost 100 draws; Grove TP 11.18 -> 10.64 with -24
  draws). No fps gain is claimed for this host.
- This desktop Radeon is not draw-call bound at these counts in the way 481's
  "all meshes off" probe suggested; removing 100 draws in Falls changed its
  GPU timer within noise. The remaining ~10 ms GPU cost is not explained by
  draw count alone and is not proven to shrink on this machine.
- The ceiling of the safe merges without touching animated/toggled/critter/
  quest/dynamic-material nodes was reached for these stands: of Meadow's 368
  remaining draws, about 150 are still in the world root but only 102 batch
  draws plus the shader ground/water and a handful of per-prop groups that
  cannot beat their own source count; FunPass (48), Honey (41), the route lure
  (24) and WindUses (23) are excluded by the rules above. In Grove, FunPass
  (59), the Letterlings (40), Honey (41), curios (16) and stage/oddities are
  excluded or already batched.

## 6. Full suite and flicker

Command on the committed code, clean tree (`HEAD = d202524`, `git status`
empty; `build/qa/483-perf` is git-ignored):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/483-perf
```

`godot/build/qa/483-perf/suite-summary.txt` (run 2026-12-20 16:36:32 UTC):

```
commit=d202524824006c864cd19580b4cd6d950ab36273
tree=clean
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`godot/build/qa/483-perf/flicker.log`: `QA qa_458_flicker: 63 check(s), 0
failure(s)`, 63 PASS lines, 0 FAIL lines - 63 PASS / 0 FAIL, no new rows
(`build/qa/483-work/flicker/qa_458_flicker.log` from a separate earlier run on
the changed tree matches: 63 PASS, 0 FAIL). All 91 entries are `ok`; the only
non-zero exit in the summary is the intentional `guard_fixture` loud-crash
fixture.

## 7. What is still not proven

- No measurement on a real ROG Ally, and no measurement in the slow host state
  that gave the 43.8 fps pickup window in piece 343. No frame-rate gain is
  claimed for either.
- The desktop GPU timer did not move; the draw/material cut is expected to
  matter more on a weaker driver/hardware, which was not measured.
- The reference still pairs (`stills-before2`/`stills-after2`) are compared by
  eye and by an amplified difference map; no pixel hash is equal, because the
  world animates between captures. A render frozen in time would be needed for
  an exact byte diff.
- Merged cell batches trade a little off-frustum primitive work for fewer draws
  (up to +9.7k prims, <1.5% of a window); on a vertex-bound GPU that trade
  could offset part of the draw win, which was not measured.
- Stages that use transparent or shader materials, the market stalls, the Star
  Tree, landscape/tree imports and the animated/critter/quest groups remain
  unmerged by design; further cuts there would need new art or a different
  system, not this batcher.
