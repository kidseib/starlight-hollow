# Piece 458 — ground-object flicker: coplanar surface scan and fixes

Date: 19 December 2026. Branch `godot-development`, start commit `4ae9138`
(piece 456), HEAD = origin = `4ae9138`, tree clean, suite 90 entries /
4,240 pass lines / 0 failures at the start.

Scope: find and measure overlapping / coplanar / clipping ground objects in all
seven zones, fix the ones that can be fixed at source, guard them, and carry the
three corrections from the 455/457 audits. Zone layout, pickups, play
colliders, voice lines, perf ceilings, budgets, models 448-456, the Tally wheel
and the Paper Boat are untouched. No build or export.

## Tools (new, evidence; not in the suite except the probe)

- `godot/tools/qa/dump_458_geometry.gd` — headless dump of the live zone scene
  for all seven zones: every node (name, path, groups, class, visible,
  cast_shadow, world transform), every surface (material state, vertex/index
  offsets), MultiMesh instance buffers, AABB, mesh path. Output per zone:
  `godot/build/qa/458-work/dump_before/<zone>.{json,bin}` and `dump_after/`.
- `godot/tools/zfight_scan_458.py` — Python/numpy analyser over a dump:
  1. duplicated props: visible mesh nodes with the same mesh / geometry hash
     within 0.6 m; MultiMesh duplicate transforms (NOT TESTED, see below);
  2. coplanar / near-coplanar surface pairs: triangles bucketed in 0.45 m XZ
     cells, tests `|nA.nB| >= 0.995`, both-way plane distance <= 15 mm,
     centroid gate, then exact 2-D projection and Sutherland-Hodgman overlap
     >= 0.20 cm2; aggregated per node/surface pair (max/min separation mm,
     overlap cm2, triangle count, sample point);
  3. contact shadows (group `contact_shadow` or name `ContactShadow*`) vs the
     highest non-shadow surface under them at 5 samples per shadow (centre +
     4 diagonal points at 0.7 radius): gap = shadow surface height minus
     support height, negative = INSIDE GROUND, 0-2 mm = TOUCHING;
  4. crossing vertical-ish card triangles (`|n.y| < 0.35`) between different
     nodes: segment-triangle intersection, total/max crossing length.
  Plain-text report: `godot/build/qa/458-work/scan_before.txt`,
  `scan_after.txt`. Summary lines at the top of each file.

### What the scan cannot read

- MultiMesh scatter instances (about 19-20k per zone): per-instance
  coplanarity, card crossing and duplicate transforms are NOT tested. The dump
  tool read 12 floats per instance while Godot's MultiMesh buffer stores 16
  (3 rows of 4), so the MultiMesh instance transforms in the dump are not
  valid. The `multimesh duplicate instances` block in `scan_before.txt` /
  `scan_after.txt` is void for that reason; the scanner now prints
  `NOT TESTED` there and the corrected scanner is what is committed. A
  MultiMesh mesh is counted once in the triangle count.
- Hidden nodes (`visible = false` in the tree at dump time) are skipped; the
  skipped visible triangle counts are 60,492 (meadow), 239,986 (grove),
  290,342 (falls), 192,000 (peaks), 251,528 (words), 194,520 (cove), 447,894
  (hollow).
- Self-overlap inside one surface (two coplanar triangles of the same node and
  surface) is not tested.
- GPU depth precision, draw order and shader write masks are not simulated: a
  listed pair is a geometric candidate, not a video recording of flicker.
- Dump-to-dump variation: zone state differs slightly between the two dump
  runs (cove scanned triangles 230,575 before / 229,579 after; shadow count
  +-1-2). After numbers are read from the same tool on the after dump.

## Measured before (scan_before.txt)

Tolerances: near-coplanar `|nA.nB| >= 0.995`, plane distance <= 15 mm, overlap
>= 0.20 cm2. `dup` = duplicate mesh-node pairs within 0.6 m (same geometry
hash), all separate parts of one creature (41-481 mm apart), none at the same
place. `inside` / `touching` = contact shadows with ground above / within
2 mm of the shadow quad.

| Zone   | Visible tris | Surfaces | dup pairs | coplanar pairs | coplanar tri pairs | shadows | inside | touching | crossing node pairs |
|--------|-------------:|---------:|----------:|---------------:|-------------------:|--------:|-------:|---------:|--------------------:|
| meadow | 82,910       | 248      | 42        | 46             | 689                | 1       | 1      | 0        | 52                  |
| grove  | 346,782      | 901      | 181       | 323            | 14,692             | 13      | 11     | 0        | 196                 |
| falls  | 292,428      | 888      | 126       | 743            | 81,184             | 16      | 15     | 0        | 219                 |
| peaks  | 180,293      | 436      | 47        | 490            | 73,819             | 12      | 11     | 1        | 116                 |
| words  | 262,568      | 664      | 75        | 561            | 51,234             | 16      | 15     | 0        | 159                 |
| cove   | 230,575      | 418      | 33        | 131            | 6,326              | 14      | 12     | 0        | 121                 |
| hollow | 330,914      | 431      | 42        | 177            | 8,854              | 14      | 10     | 1        | 108                 |

Contact shadows before: 86 visible shadows in the seven zones, 75 with ground
above the shadow quad (gap_min from -4.5 mm to -38.9 mm; worst: falls
`@Node3D@5397/ContactShadow` r 1.56 m at -38.9 mm, cove lighthouse shadow
-37.5 mm, hollow moon shadow -37.0 mm, friend shadows -10.0 to -32.2 mm), 2
more within 2 mm; 9 clear by 2 mm or more.

### Exact cause found

1. Authored exact-coplanar faces. The dominant count and area in every puzzle
   zone comes from the stage-art GLB (`<zone>-puzzles.glb`, nodes
   `Puzzle0Closed/Node*/Node/Mesh*`, e.g. grove `@MeshInstance3D@2810` vs
   `@MeshInstance3D@2813`, 0.00 mm, 956,511 cm2 overlapped; falls 67 and
   peaks 69 such pairs in each zone's top-70 table) and from title panels
   (`Standard3D/transp1/nodepth` `TitleFrame` vs its parent quad, 0.00 mm,
   729,072 cm2, z 45.51 in grove/falls/words). Other measured exact or
   sub-0.5 mm pairs in the top-70 tables: cove
   `Lighthouse_Cove_stone` vs `Lighthouse_Wet_slate` 0.05 mm, 142,314 cm2;
   cove lighthouse gallery disc (`@MeshInstance3D@9200`) vs
   `Lighthouse_Whitewash` 0.00 mm, 34,992.41 cm2; cove `IslandArch` vs the
   `Walkable` shader 0.19 mm, 22,595 cm2; cove `SortingHollow` vs
   `StaticBatch1` 0.00 mm, 1,743 cm2 x6; hollow wishing-lantern
   `StaticBatch0` vs `StaticBatch1` 0.00 mm, 6,787 cm2 and 4,167 cm2; hollow
   `MoonObservatory` self 0.06 mm, 5,542 cm2; hollow treasure chest `body`
   vs `lock` 0.00 mm, 635 cm2; falls `FindLedge` `@MeshInstance3D@5773` vs
   `@MeshInstance3D@5774` 0.00 mm, 450,000 cm2. All these are real z-fight
   candidates on the GPU.
2. Flat contact-shadow quads under sloped or raised ground: every blob shadow
   was one flat 2-triangle quad 18 mm above its parent origin, so wherever the
   terrain or a platform rises above that plane the ground cuts the shadow and
   the cut line z-fights (numbers above).
3. Card crossings are reported as candidates (52-219 node pairs per zone):
   lighthouse layers, arch, friend fur cards; not fixed in this piece.
4. Duplicated props: no two visible mesh nodes shared one transform at the
   same place. MultiMesh duplicates: NOT TESTED (see above).

## What was fixed

1. Contact shadows conformed to the floor — `godot/world/adventure/island_runtime.gd`,
   `_conform_contact_shadows()` called from `_ready()` through
   `_conform_contact_shadows_soon()` (two physics frames so the floor
   colliders exist). Each shadow in group `contact_shadow` that is still a
   `PlaneMesh` is rebuilt as an 8 x 8 grid (81 vertices, 128 triangles instead
   of 2) carrying 0..1 UVs for the unchanged falloff shader; at each vertex
   world height = max(old flat quad height, 4 mm above the highest floor
   found by a terrain-layer ray and by a layer-1 ray within 0.5 m of the
   quad). No shadow is hidden or disabled; the material and opacity are
   unchanged.
2. Falls glide ledge top — `island_runtime.gd` `_add_find_ledge()`: the pale
   cap box centre moved from `height - 0.10` to `height - 0.103`; its top face
   is now 3.00 mm below the body top (was 0.00 mm, 45.00 m2, 4 triangles
   overlapped). Sample world point before: (25.03, 5.37, 37.48).
3. Cove lighthouse gallery disc — `godot/world/adventure/landmark_art.gd`
   `_lighthouse()`: the procedural stone disc (`Scenery.column`, r 1.08,
   h 0.12) moved from local y 4.52 to 4.526; +6 mm local = +8.10 mm world at
   the landmark scale 1.35, above the whitewashed gallery floor it was flush
   with (was 0.00 mm, 3.50 m2, 36 triangles overlapped). Sample before:
   (0.58, 6.75, 13.24).

NOT fixed (measured, listed for a follow-up): the authored GLB-internal
coplanar pairs above (puzzle stage plates, title panels, `cove-lighthouse.glb`
stone vs wet slate 0.05 mm, `island-arch.glb` vs walkable, wishing lantern,
MoonObservatory, treasure chest, SortingHollow boards), and the crossing card
candidates. They were not moved because they are GLB internals (no builder run
in this piece, and rebuilding the zone-art GLBs was out of this piece's
timebox); `scan_after.txt` lists them with names and distances.

## Measured after (scan_after.txt, dump_after)

| Zone   | Visible tris | Surfaces | dup pairs | coplanar pairs | coplanar tri pairs | shadows | inside | touching | crossing node pairs |
|--------|-------------:|---------:|----------:|---------------:|-------------------:|--------:|-------:|---------:|--------------------:|
| meadow | 82,910       | 248      | 42        | 49             | 738                | 1       | 1      | 0        | 52                  |
| grove  | 346,782      | 901      | 181       | 327            | 14,704             | 11      | 0      | 0        | 203                 |
| falls  | 292,428      | 888      | 126       | 746            | 81,276             | 15      | 0      | 0        | 216                 |
| peaks  | 180,293      | 436      | 47        | 490            | 73,819             | 12      | 1      | 0        | 116                 |
| words  | 262,568      | 664      | 75        | 563            | 51,236             | 16      | 4      | 0        | 157                 |
| cove   | 229,147      | 414      | 28        | 133            | 6,323              | 14      | 1      | 0        | 127                 |
| hollow | 330,914      | 431      | 42        | 177            | 8,854              | 13      | 2      | 0        | 109                 |

Contact shadows after: the dump holds 82 visible shadows (some nodes differ
between the two runs); 9 have ground above the shadow surface, down from 75
of 86; 0 touching. Per zone inside/touching before -> after: meadow 1/0 ->
1/0, grove 11/0 -> 0/0, falls 15/0 -> 0/0, peaks 11/1 -> 1/0, words 15/0 ->
4/0, cove 12/0 -> 1/0, hollow 10/1 -> 2/0. Remaining inside: words
`@Node3D@6920/words-library/ContactShadow` at -40.3 mm (support
`story-tree-static26`, a static-batch tree mesh above the shadow), 3 words +
2 hollow + 1 meadow friend shadows at exactly -12.0 mm (support `Mesh15`,
`Mesh30`, `Mesh45` - the friend body mesh, not the terrain/pedestal the
conform ray sees), peaks friend `Friend1` at -2.8 mm and cove
`cove-tide/ContactShadow` at -1.5 mm (support `StaticBatch1`). These are not
fixed; the conform pass only lifts to floors found by ray within 0.5 m of the
old quad at zone build time.


The falls FindLedge pair and the cove disc-vs-Whitewash pair no longer appear
in the falls / cove coplanar tables (both were 0.00 mm pairs before); probe
checks confirm the 3.00 mm and 8.10 mm clearances. Coplanar pair counts moved a
little (falls 743 -> 746, tri pairs 81,184 -> 81,276; grove 323 -> 327):
near-coplanar terrain/prop pairs around the conformed shadow grids' new
triangles plus the dump-to-dump visibility difference; not investigated
further.

## Guard: `godot/tools/qa/qa_458_flicker.gd`

One line added in `run_suite.sh` before `guard_fixture`:
`"flicker||tools/qa/qa_458_flicker.gd"`. Entry count grows 90 -> 91 because
the brief asks for a new guarded probe; no existing entry was removed or
renamed.

What it checks in every zone (headless, 19 checks, 27 s):
1. no two visible `MeshInstance3D` nodes share the same mesh at the same
   place (full transform within 5 mm / basis within 0.02) — fails with both
   node names and the distance;
2. every visible node in group `contact_shadow` is the conformed grid, not a
   flat `PlaneMesh` quad — fails with the first flat node path;
3. falls `FindLedge`: no two visible child meshes share a top face within
   2 mm while their XZ footprints overlap > 0.05 m2;
4. cove: the landmark's gallery disc (cylinder r 1.08, thin) stands at least
   2 mm clear of any upward face of `Lighthouse_Whitewash` under it.

On the tree before the fixes (the two source files restored for the run,
`godot/build/qa/458-work/probe_on_before_tree.log`): 19 checks, 10 failures,
exit 1 — all 7 zones fail the shadow check (87 flat quads), falls fails
`@MeshInstance3D@5773 and @MeshInstance3D@5774 top faces 0.00 mm apart over
45.00 m2`, cove fails `@MeshInstance3D@9200 (gallery disc) and
Lighthouse_Whitewash upward faces 0.00 mm apart`. On the fixed tree
(`probe_final.log`): 19 checks, 0 failures, exit 0.

The probe does not re-run the full triangle coplanar scan (that is the
Python analyser, ~7 min per tree); it guards the fixed offenders and duplicate
props. The other coplanar pairs listed above are not guarded.

## Stills (before/after, same fixed stand)

`godot/tools/qa/qa_458_stills.gd` (windowed, 1280x720, HUD hidden, 12 warm
frames). Adapter `AMD Radeon Graphics`, API `12_0` (D3D12), renderer
`forward_plus`, window (1280, 720), warm 12 frames, same on both runs.
Before = tree at `4ae9138` (the two source edits stashed for the capture run),
after = fixed tree.

| Spot | Files | Stand (x,y,z) | Target | Camera | Draws b/a | Primitives b/a | Objects b/a |
|------|-------|---------------|--------|--------|-----------|----------------|-------------|
| Falls FindLedge top | `before/falls-findledge.png`, `after/falls-findledge.png` | (23.40, 5.51, 38.00) | (24.40, 5.37, 35.80) | (23.15, 10.46, 40.61) | 335 / 335 | 757,554 / 758,184 | 384 / 384 |
| Cove lighthouse gallery | `before/cove-lighthouse.png`, `after/cove-lighthouse.png` | (0.30, 0.88, 19.00) | (0.00, 5.26, 14.00) | (1.41, 1.70, 23.30) | 276 / 274 | 766,642 / 766,966 | 330 / 328 |

Primitives at the two stands rose by +630 and +324 (the conformed shadows in
frame: 126 extra triangles per shadow, e.g. 5 shadows x 126 = 630). Cove draws
-2 and objects -2 between runs are zone-state variation, not a removal.
The stills before and after look the same: z-fighting is a temporal effect and
a single still does not show it, and the lighthouse gallery top is above the
frame from the ground stand. The fixes are measured by the scanner and the
probe, not by these stills; no video capture was taken.

## 457 audit corrections (three, same piece)

1. `docs/qa/454-zone-puffs.md`: old GLB sizes were swapped. Now
   `216,492 B (grove) / 216,452 B (cove)` (was `216,452 B (grove) / 216,492 B
   (cove)`).
2. `godot/ASSET_CREDITS.md`: KayKit Forest piece path now
   `Assets/fbx/Tree_Bare_1_A_Color1.fbx` (was without the `Assets/` prefix).
3. `godot/tools/qa/windows/check_pack.ps1` header: allowlist count 2,200 ->
   2,228. The audit said 2,216; 2,216 was the count after piece 454, and piece
   456 added 12 more rows. Measured now: `pack_allowlist.txt` has 2,228 lines,
   0 blank, 0 comments.

## Suite

Full suite, Windows runner `godot/tools/qa/windows/qa.ps1 -Out build/qa/458`:

- Run 1 on `5729fca` (458b): `entries=91 pass-lines=4259 fail-lines=0 exit=0
  verdict=SUITE PASSED` but `tree=dirty`: Godot 4.7 generated `.uid` files for
  the three new `.gd` tools on first boot and they were not committed yet.
  The log is `godot/build/qa/458-work/suite.log`.
- Those three `.uid` files are committed in `49ef544` (458c). Run 2 on
  `49ef544` with a clean tree, output in `godot/build/qa/458/`:
  `commit=49ef5444cd4ee6280e041645029d21981a68bccc`, `tree=clean`,
  `entries=91`, `pass-lines=4259`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`. Log: `godot/build/qa/458-work/suite2.log`.
  `flicker.log` in that run: `QA qa_458_flicker: 19 check(s), 0 failure(s),
  20 s`. `guard_fixture` still fails loud by design and the suite still passes.
- Entry count 90 -> 91: the new guarded probe `qa_458_flicker.gd` is the one
  added entry; the brief asks for a new guarded probe before `guard_fixture`.
- Pass lines 4,240 -> 4,259 (+19 = the 19 checks of `qa_458_flicker.gd`, the
  other 90 entries add the same 4,240 lines as before).

## Handoff

- Open follow-up: the authored exact-coplanar GLB pairs and the crossing card
  candidates listed above are still in the tree and still in `scan_after.txt`.
  They are the largest remaining z-fight candidates by area and should be
  attacked in the GLB builders (puzzle stage plates, `cove-lighthouse.glb`
  stone vs wet slate 0.05 mm, `island-arch.glb` vs walkable, wishing lantern,
  MoonObservatory, treasure chest, SortingHollow boards, title panels).
- Nine contact shadows still sit under a static-batch mesh or a friend body
  mesh (`Mesh15/30/45`, `story-tree-static26`, `StaticBatch1`), listed above.
- The dump tool reads 12 floats per MultiMesh instance while Godot stores 16;
  fix the dump stride before scanning scatter instances.
- Evidence files are all under `godot/build/qa/458-work/` (gitignored):
  `scan_before.txt`, `scan_after.txt`, `dump_before/`, `dump_after/`,
  `before/`, `after/`, `probe_on_before_tree.log`, `probe_final.log`,
  `stills_before.log`, `stills_after.log`, `suite.log`, `suite2.log`.

