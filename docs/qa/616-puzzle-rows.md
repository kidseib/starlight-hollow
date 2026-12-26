# Piece 616 — row-5 puzzle rows in the other five zones

26 December 2026. Branch `godot-development`. Start HEAD `8b7ff1b` (= origin).
No build, no stamp, `godot/VERSION` stays `godot-alpha.11.75`, Desktop untouched.

State after block one (commit `d8d0609`): Grove `Puzzle0Closed` and Hollow
`Puzzle0Closed` were fixed and scan-verified; Grove `Puzzle1Closed`, Peaks
`Puzzle1Closed`, Cove `Puzzle0Closed` and all four Words puzzle nodes were left.

State after block two (commit `c515b78`, this record): **Grove `Puzzle1Closed`,
Peaks `Puzzle1Closed` and Cove `Puzzle0Closed` are fixed and scan-verified.
The four Words puzzle nodes are NOT fixed** — see section 8. Gate, probes and
stills are reported in sections 5 and 6.

## 1. Before numbers, from the same scanner 611 used

Fresh dump of the clean tree at `8b7ff1b`
(`godot/build/qa/616-work/dump_before/`), scanned with
`godot/tools/roof_scan_496.mjs <dump> <report> 15 cove,grove,hollow,peaks,words,falls`
(tolerance 15 mm, same as 611). Kept: `docs/qa/616/scan_before_all.txt`.
The scan reproduces the 611 Falls after numbers exactly (17 roof pairs,
123 coplanar pairs, 3303 tri pairs; `StaticBatch1 || StaticBatch2`
[falls-puzzles/Puzzle5Closed] 2 crossings / 0.44 m).

Zone totals before:

| zone | tris | surfaces | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|---|---|
| cove | 213197 | 413 | 61 | 1569 | 14 |
| grove | 333476 | 621 | 87 | 1613 | 28 |
| hollow | 336342 | 367 | 47 | 2665 | 14 |
| peaks | 169937 | 351 | 64 | 4048 | 6 |
| words | 254942 | 582 | 113 | 2597 | 19 |
| falls (611 after, unchanged reference) | 254290 | 610 | 123 | 3303 | 17 |

Correction (617): the `tris` and `surfaces` columns first given here (cove
360820 / 1323, etc.) were not in the cited scan. The values above are the
SUMMARY block of `docs/qa/616/scan_before_all.txt`; the coplanar and roof
columns did not change.

Section-5 (roof) rows that name `-puzzles/` stage art, per zone and puzzle node.

### cove — `cove-puzzles/Puzzle0Closed` (`cove-pebbles`, `buildShellGate`)
- `StaticBatch0 || StaticBatch3`: 12 crossings / 2.97 m (max 0.32) — lintel through the two doorposts.
- `StaticBatch1 || StaticBatch2`: 2 / 0.51 m — coral arms crossing each other.
- `StaticBatch1 || StaticBatch3`: 2 / 0.38 m — coral arm against lintel.
- `StaticBatch0 || StaticBatch5`: 2 / 0.33 m — valve spheres through the posts.
- `StaticBatch5 || StaticBatch6`: 2 / 0.32 m — ridges crossing the valve skin.
- `StaticBatch0 || StaticBatch1`: 1 / 0.18 m — pocket coral arm brushing a gate post.
- total 21 crossings / 4.69 m.
- coplanar puzzle rows: `StaticBatch0 || StaticBatch11` 14.39 mm / 665.12 cm²
  (12 tri pairs); cross with living art `@MeshInstance3D@8931 || StaticBatch12`
  6.23 mm / 831.62 cm², `Mesh4 || StaticBatch11` 9.68 mm / 3.02 cm².

### grove
`grove-puzzles/Puzzle0Closed` (`grove-bramble`, `buildVeilGate`):
- `StaticBatch4 || StaticBatch8`: 8 crossings / 2.45 m (max 0.42) — stage slab standing on the capstone crossing the lintel and posts.
- `StaticBatch1 || StaticBatch2`: 1 / 0.17 m — two bramble curtain leaves brushing (left, per instruction).
- total 9 / 2.62 m.

`grove-puzzles/Puzzle1Closed` (`grove-sounds`, `buildPatternLift`):
- `StaticBatch6 || StaticBatch7`: 4 / 1.68 m (max 0.56) — pattern band bottom face through the socket tiles (tiles 45 mm inside the band front).
- `StaticBatch10 || StaticBatch12`: 4 / 1.31 m (max 0.38) — bridge underside crossing the shelf slab body.
- `StaticBatch3 || StaticBatch4`: 4 / 0.83 m (max 0.25) — post tips inside the post caps.
- total 12 / 3.82 m.
- coplanar internal: `StaticBatch10 || StaticBatch12` 4.00 mm / 2568.85 cm² (5).
- coplanar cross with living art: `grove-sounds` `StaticBatch1 || Puzzle1Closed StaticBatch11` 3.66 mm / 1215.86 cm²; `Puzzle1Closed StaticBatch10 || grove-sounds StaticBatch2` 6.03 mm / 64.95 cm².

### hollow — `hollow-puzzles/Puzzle0Closed` (`hollow-moon`, `buildVeilGate`)
- `StaticBatch2 || StaticBatch4`: 8 crossings / 2.40 m (max 0.41) — same slab-on-capstone cause as Grove.
- coplanar cross with living art: `hollow-moon-word StaticBatch2 || Puzzle0Closed StaticBatch3` 6.35 mm / 64.95 cm² (8).

### peaks — `peaks-puzzles/Puzzle1Closed` (`peaks-lift`, `buildPatternLift`)
- `StaticBatch6 || StaticBatch7`: 14 / 5.29 m (max 0.56) — band bottom and band face through the tiles.
- `StaticBatch7 || StaticBatch8`: 15 / 4.88 m (max 0.45) — gold ring inside its own tile plate.
- `StaticBatch10 || StaticBatch9`: 16 / 3.73 m (max 0.28) — bogus stage slabs (lintel, bridge, rail) crossing each other.
- `StaticBatch3 || StaticBatch4`: 4 / 0.83 m (max 0.25) — post tips inside the caps.
- `StaticBatch1 || StaticBatch10`: 2 / 0.67 m — shelf cone against the bogus lintel slab.
- total 51 crossings / 15.40 m.
- coplanar puzzle rows: `measure-bridge-static3 || measure-bridge-static4`
  9.97 mm / 12906.66 cm² (7), `measure-bridge-static2 || ...-static4` 4.99 mm /
  3536.72 cm² (10), plus `peaks-lift` vs `Puzzle1Closed` 12.63 mm / 1218.16 cm²
  and 14.99 mm / 64.81 cm².
- peaks zone roof pairs before = 6: the 5 above plus 1 non-puzzle row.

### words (unchanged by 616)
`words-puzzles/Puzzle0Closed` (`words-cat`, `buildHollowWordTree`):
- `StaticBatch4 || StaticBatch5`: 37 / 16.10 m (max 1.08)
- `StaticBatch0 || StaticBatch5`: 13 / 6.20 m (max 1.11)
- `StaticBatch0 || StaticBatch4`: 8 / 3.16 m (max 0.70)
- `StaticBatch0 || StaticBatch1`: 3 / 0.57 m (max 0.20)
- total 61 / 26.03 m.

`words-puzzles/Puzzle2Closed` (`words-rhythm`, `buildRhythmGlade`):
- `StaticBatch5 || StaticBatch6`: 6 / 2.24 m (max 0.41)
- `StaticBatch0 || StaticBatch1`: 10 / 1.76 m (max 0.19)
- total 16 / 4.00 m.

`words-puzzles/Puzzle3Closed` (`words-story`, `buildStoryTree`):
- `story-tree-static5 || story-tree-static6`: 15 / 4.92 m
- `story-tree-static6 || story-tree-static7`: 13 / 2.62 m
- `Mesh90 || story-tree-static6`: 5 / 0.85 m
- `story-tree-static5 || story-tree-static7`: 2 / 0.32 m
- total 35 / 8.71 m.

`words-puzzles/Puzzle4Closed` (`words-library`, `buildStoryTree`):
- `StaticBatch3 || StaticBatch4`: 15 / 4.92 m
- `StaticBatch4 || StaticBatch5`: 13 / 2.62 m
- `StaticBatch14 || StaticBatch4`: 5 / 0.85 m
- `StaticBatch3 || StaticBatch5`: 2 / 0.32 m
- total 35 / 8.71 m.

## 2. What changed

### Round A (block one, commit `d8d0609`)
`src/world/puzzleArt.js`, `buildVeilGate`:
- capstone `position.y` 4.7 → 5.03 (written here as "5 mm above the lintel
  top 4.69"). **Corrected in 617 by measurement:** the capstone base sat at
  world y 5.117 and the lintel top at 5.040 in both Grove and Hollow, a
  **7.7 cm gap**, not 5 mm. 617 seated it to 5 mm (section 30).
  The stage slab standing on the capstone's footprint had crossed the lintel and
  posts. Fixes Grove `Puzzle0Closed` 8 / 2.45 m and Hollow `Puzzle0Closed`
  8 / 2.40 m. No gate part, reach, node name, pivot or collision moves.

### Round B (block two, commit `c515b78`)
`godot/world/adventure/stage_dressing.gd` (runtime slab dressing, no GLB):
- The roundness test now measures the mesh's own vertex spread in the ground
  plane (`_is_round_plate`, covariance eigenvalue ratio ≥ 0.65) instead of its
  world AABB. A plank set diagonally has a square world box, so before this
  rule the Humming Lift **lintel, bridge and rail** were each replaced by a
  round slab; those bogus slabs crossed the shelf slab, the shelf cone and each
  other (Peaks rows `10||9` 16 / 3.73 m and `1||10` 2 / 0.67 m). They are no
  longer replaced. Real discs and rings (vertex spread even in all directions)
  are still replaced as before.

`src/world/puzzleArt.js`, `buildGlyphTile` callers in `buildPatternLift`:
- Pattern row tiles and sockets: z 0.10 → 0.15 (back plate clears the band
  front face at 0.08 by 5 mm). Fixes the band-vs-tile rows (`6||7` in Peaks,
  `6||7` in Grove).
- On those tiles only: gold ring z 0.07 → 0.092 (5 mm clear of its plate front
  0.065), glyph face z 0.08 → 0.115. Fixes `7||8` in Peaks (ring inside plate).
  `buildGlyphTile` itself is unchanged, so Words GLB stays byte-identical.

`src/world/puzzleArt.js`, `buildPatternLift`:
- post caps y 4.63 → 4.807 (base 4.605, 5 mm above the post top 4.6);
  lintel y 5.032 → 5.213 (bottom 5.014, 5 mm above cap top 5.009);
  curl y 5.335 → 5.516. Fixes post-vs-cap rows (`3||4`, 4 / 0.83 m).
- bridge and rail length 3.6 → 3.31, centre along 3.45 → 3.305, so the bridge
  underside stops 5 mm short of the shelf slab side. Fixes the shelf-slab-vs-
  bridge row (`10||12` Grove 4 / 1.31 m, `11||13` Peaks 4 / 1.35 m). Walk reach
  is the fixed `surfaceAt` band, unchanged.

`src/world/puzzleArt.js`, `buildShellGate` and `buildPocketRing` (cove):
- lintel y 4.25 → 4.49 and the four shells y +0.24. **Corrected in 617 by
  measurement:** the leave was 18 mm, not 1.5 cm (post tops 4.2118, lintel
  bottom 4.2302). 617 lowered lintel and shells 13.4 mm to a 5 mm gap (section
  30). Fixes 12 / 2.97 m (posts vs lintel) and 2 / 0.38 m (shells vs lintel).
- coral arms on the doorposts: x spacing 0.28 → 0.50, y spacing 0.4 → 0.42,
  z 0.1 → 0.62, tilt 0.35 + 0.2b → 0.35 − 0.1b (arms sit in front of the post
  and no longer cross each other). Fixes `1||2` 2 / 0.51 m and part of `0||1`.
- valves: offset 1.2 → 1.6 inward from the pivot. **Corrected in 617 by
  measurement:** this is a near-touch, not a 0.35 m clearance — the valve's
  outer edge is at x 2.300 and the post's inner face at x 2.315, **1.5 cm**
  apart at the closest point (0.11 m between nearest vertices);
  ridges: same offset, z 0.3 → 0.62 (valve front z 0.542, so the ridge back at
  0.572 is 3.0 cm in front of the skin, not 2 cm).
  Fixes `0||5` 2 / 0.33 m (valve vs post) and `5||6` 2 / 0.32 m (ridges vs valve).
- pebble stems: height 0.95 → 0.60 (round rock) / 0.75 (flat rock), centre at
  half height; the rock and pebbles do not move. **Corrected in 617 by
  measurement:** the stem does not end under the rock's bottom face. The round
  stem top (0.600) is **2.0 cm above the rock's lowest vertex (0.580)**; the
  flat stem top (0.750) is **3.0 cm above its lowest vertex (0.720)**. The rim
  still hangs below the stem top, and no crossing remains. Fixes the 6 / 1.14 m
  stem-vs-rock row.
- cove pocket coral rock: local position (0.6, 0.3, 0.3) → (0, 0.3, 1.0)
  (outward, clear of its stem and of neighbour arms). Fixes the 6 / 1.14 m
  rock-vs-stem row.

Nothing the player relies on moved: no puzzle position, reach, trigger, node
name, pivot, collision, save key or guard changed; no scanner tolerance or bar
moved.

## 3. Exporter determinism and GLB changes

Node v22.14.0, `node scripts/export-godot-puzzle-stages.mjs <outdir>`.
- At `8b7ff1b` (before any edit) all six committed GLBs rebuilt
  byte-identical: cove `075a68d3…`, grove `a846d671…`, hollow `6c18ce93…`,
  peaks `b020aaf5…`, words `7a759124…`, falls `9eaddbb0…`.
- At final code (`c515b78`, `glb_final2/`): **words and falls rebuild
  byte-identical to the committed files** (`7a759124…`, `9eaddbb0…`); cove,
  grove, hollow and peaks rebuild byte-identical to the in-tree files below.

| file | at `8b7ff1b` | at `d8d0609` | final (`c515b78`) | delta vs `8b7ff1b` | final sha256 |
|---|---|---|---|---|---|
| `cove-puzzles.glb` | 1,404,792 | 1,404,792 | 1,404,636 | −156 B | `6475e6ff26b9c4d0a832d7f0a013158f16eb7b0d632276b211d64299df540e1d` |
| `grove-puzzles.glb` | 2,346,816 | 2,346,820 | 2,346,840 | +24 B | `a774934f3765099d501cbdae4947739806718aeba0ffa9f8fc97b1f51b12681e` |
| `hollow-puzzles.glb` | 489,444 | 489,448 | 489,448 | +4 B | `e021328cbed28bfb5b1d801b2311cba440a931027541858bf5c341ad9d229d8b` |
| `peaks-puzzles.glb` | 831,120 | 831,120 | 831,152 | +32 B | `5bcb055fdde37987706de36e530fefda90a5b55547928cd820dcf80753572150` |
| `words-puzzles.glb` | 2,423,868 | 2,423,868 | 2,423,868 | 0 | `7a759124d39c6ee3f63a7ab6b6dbfa731a80f7a82915b8510f10662a6425cc57` |
| `falls-puzzles.glb` | 3,471,984 | 3,471,984 | 3,471,984 | 0 | `9eaddbb05881cf26a96837b327aff3ce9a298883824d3d3c381998833b2e6532` |

What changed in which GLB (only the nodes listed; no node count, mesh count,
name, pivot or triangle count changed):
- `cove-puzzles.glb`: `Puzzle0Closed` — lintel + shells y, arm x/y/z/tilt, valve
  and ridge x/z, pebble stems (shorter), pocket coral rocks (offset x/z). All
  rows in Cove `Puzzle0Closed` fixed except the 0.18 m arm-vs-post brush.
- `grove-puzzles.glb`: `Puzzle0Closed` capstone y (`buildVeilGate`); and
  `Puzzle1Closed` caps/lintel/curl y, tile and ring/face z, bridge + rail
  length. Rows fixed: `Puzzle0Closed` 8 / 2.45 m, `Puzzle1Closed` all 3 rows.
- `hollow-puzzles.glb`: only `Puzzle0Closed` capstone y (`buildVeilGate`).
- `peaks-puzzles.glb`: only `Puzzle1Closed` — same `buildPatternLift` changes as
  Grove `Puzzle1Closed`. All 5 rows fixed.
- `words-puzzles.glb`, `falls-puzzles.glb`: untouched, byte-identical.

`docs/qa/616/export_final.log` kept (export log), `docs/qa/616/glb-final-hashes.txt`.

## 4. Scan after (same dump tool, same scanner, tolerance 15 mm)

Fresh dump at `c515b78` (`dump_final2/`), scan `docs/qa/616/scan_after_all.txt`.

Zone totals before → after:

| zone | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|
| cove | 61 → 59 | 1569 → 1548 | 14 → **9** |
| grove | 87 → 86 | 1613 → 1608 | 28 → **24** |
| hollow | 47 → 47 | 2665 → 2664 | 14 → **13** |
| peaks | 64 → 64 | 4048 → 4048 | 6 → **1** |
| words | 113 → 113 | 2597 → 2597 | 19 → 19 |
| falls | 123 → 123 | 3303 → 3303 | 17 → 17 |

Note: tips of the puzzle trig counts drift by a few hundred triangles between
dumps (cove roof_tris 34159 → 34105, falls 46286 → 46362) because the zone art
includes moving props; node-pair counts and triangle-pair counts are stable.

Puzzle rows after, per zone and node:

| zone / node | before | after | verdict |
|---|---|---|---|
| cove `Puzzle0Closed` | 6 rows, 21 / 4.69 m | 1 row, 1 / 0.18 m | **below Falls** (2 / 0.44 m) |
| grove `Puzzle0Closed` | 2 rows, 9 / 2.62 m | 1 row, 1 / 0.17 m | **below Falls**, left as instructed |
| grove `Puzzle1Closed` | 3 rows, 12 / 3.82 m | **0 rows** | done |
| hollow `Puzzle0Closed` | 1 row, 8 / 2.40 m | **0 rows** | done |
| peaks `Puzzle1Closed` | 5 rows, 51 / 15.40 m | **0 rows** | done |
| words `Puzzle0Closed` | 4 rows, 61 / 26.03 m | 4 rows, 61 / 26.03 m | **LEFT — above Falls** |
| words `Puzzle2Closed` | 2 rows, 16 / 4.00 m | 2 rows, 16 / 4.00 m | **LEFT — above Falls** |
| words `Puzzle3Closed` | 4 rows, 35 / 8.71 m | 4 rows, 35 / 8.71 m | **LEFT — above Falls** |
| words `Puzzle4Closed` | 4 rows, 35 / 8.71 m | 4 rows, 35 / 8.71 m | **LEFT — above Falls** |
| falls `Puzzle5Closed` | 1 row, 2 / 0.44 m | 1 row, 2 / 0.44 m | 611 reference |

Rows that stay on a puzzle roof row:
- Cove `Puzzle0Closed` `StaticBatch0 || StaticBatch1`: 1 crossing / 0.18 m at
  (32.91, 2.56, 3.41). Cause: a pocket-ring coral arm brushes the gate doorpost
  (the ring passes within ~0.4 m of the post). Decorative, 0.18 m, below Falls'
  2 / 0.44 m — not fixed.
- Grove `Puzzle0Closed` `StaticBatch1 || StaticBatch2`: 1 crossing / 0.17 m at
  (36.25, 3.20, 14.97). Two bramble curtain leaves brush. Left as instructed
  (below Falls).
- Words (21 rows, 143.7 m total across the 4 nodes): **left — above Falls'
  after level**. Causes known from the before dumps: `buildHollowWordTree`
  crown clumps cross each other and the hollow (Words `Puzzle0Closed`);
  `buildRhythmGlade` glyph tiles vs static batches and two static parts
  (`Puzzle2Closed`); `buildStoryTree` branches/leaves cross in both
  `Puzzle3Closed` and `Puzzle4Closed`. Not started in block two (time).

Coplanar rows after (no new puzzle coplanar row from 616; puzzle cross rows
still present, values unchanged in substance, batch indices renamed by the new
slab set): for example Peaks `peaks-lift || Puzzle1Closed` 12.63 mm /
1218.16 cm² and 14.99 mm / 64.81 cm²; Hollow `hollow-moon-word || Puzzle0Closed`
6.35 mm / 64.95 cm²; Grove `grove-sounds || Puzzle1Closed` 3.66 mm /
1215.86 cm² and 6.03 mm / 64.95 cm²; Cove `Mesh4 || Puzzle0Closed` 9.68 mm /
3.02 cm². Falls' own after coplanar rows (e.g. 13.05 mm / 483.79 cm²,
4.00 mm rows, water rows up to 15 mm) are untouched. Words keeps its coplanar
cross rows (`words-library || Puzzle4Closed` 4.75 mm / 22539.77 cm², etc.).

## 5. Probes and gate

Run on the clean tree at `c515b78`, headless D3D12 console build unless marked windowed
(1280x720, `--qa-no-focus-pause`), logs in `godot/build/qa/616-probes/`.

| probe | checks / fails | exit | note |
|---|---|---|---|
| `qa_611_windperch` | 40 / 0 | 0 | same as 611 headless reference 40/0 |
| `qa_327_reach` | 128 / 0 | 0 | ran inside the gate run (220 s); same as reference |
| `qa_feel` (windowed) | 13 / 0 | 0 | same as reference |
| `qa_579_aim_quest_objects` (windowed) | 21 / 0 | 0 | same as reference |
| `qa_579_vines_pointer` (windowed) | 12 / 0 | 0 | same as reference |
| `qa_599_closing_card` (windowed) | 23 / 0 | 0 | same as reference |
| `qa_599_desktop_menus` (windowed) | 23 / 0 | 0 | same as reference |
| `qa_541_cam_occluders` | 11 / **1** | 1 | **pre-existing, not 616** — see below |

`qa_541_cam_occluders` fails as `cove: the chase camera enters no solid
scenery mesh` (2 poses inside, 2 meshes) at one cove spot `(-22.75, 0.87,
-27.25)`, camera `(-21.90, 4.12, -23.25)`, distance 0.048 m against a 0.05 m
limit, inside the cove-more prop `@Node3D@…/@MeshInstance3D@…` (a floating
prop at `(-22, 4.19, -23)` with a Sprite3D glow). It is **identical at the
starting HEAD `8b7ff1b`**: the same probe run with `puzzleArt.js`,
`stage_dressing.gd` and the puzzle GLBs checked out from `8b7ff1b` gives
11 checks / 1 failure, exit 1, same spot and camera (`541_at_8b7.log`). It is
not caused by, and not fixed by, piece 616; no tolerance was moved.

**Full gate: NOT COMPLETE.** The gate was started on the clean tree at
`c515b78` (`powershell … qa.ps1 -Out build/qa/616-gate2`, 03:36 local). It ran
29 entries with **0 failures** (slice, movement, movement_feel, game_feel,
first_sixty, collision, collision_audit, reachability 128/0, and the qa_
entries listed in its logs; **29 of the 30 logs show 0 failure(s)** — the 30th,
`guard_fixture`, is expected to fail 2 checks with exit 1 and passes as an
entry), then was stopped at the 110-minute session limit
because the full 124-entry run needs well over the remaining time on this
machine (~1.2 min per entry average so far). The five expected reds
(`qa_first_fifteen` 21/7, `qa_opening_loop` 7/2, `qa_331_perf` 7/1,
`qa_331_stills` 24/1, `qa_356_cove_check` 90/1) did not run before the stop.
**The gate result is therefore NOT proven at `c515b78`**; it must be run in
the next session on a fresh output directory.

## 6. Stills

Captured windowed D3D12 1280x720 on the real GPU (`AMD Radeon Graphics`,
forward_plus) at `c515b78` with `godot/tools/qa/qa_616_stills.gd`
(`--script res://tools/qa/qa_616_stills.gd -- <out>`), HUD hidden, free camera.
10 PNGs in `docs/qa/616/stills/` (`run.log` kept). I viewed all 10 (downscaled
to 640x360 in a temp folder; originals kept at 1280x720).

What I see in each still:
- `616-grove-bramble-far` — the Grove bramble gate: two stone posts on rock
  feet, lintel across, flat dark capstone resting on top of the lintel, vine
  curtain and leaves inside, two teal buds, hedge and path beyond. Reads
  correct; the capstone sits on the lintel, no floating gap visible.
- `616-grove-bramble-cap` — close low view of the capstone: flat dark stone
  seated on the lintel top. Looks seated; no visible gap at this angle.
- `616-hollow-moon-far` — the Hollow Moonword gate, mostly hidden by the
  black `?` question marker that floats in front of it (that marker is the
  station's own icon stone); only the lintel ends and caps are visible around
  it. The raised capstone is behind the `?` from this angle.
- `616-hollow-moon-cap` — low view above the lintel: the dark capstone sits
  on the lintel top under the gold ring ornament of the Hollow station. Looks
  seated; no gap visible.
- `616-grove-sounds-arch` — the Sound Arch: posts, caps, lintel, curl, band
  with three dark empty sockets (no pattern row on this arch), deck disc with
  three lamp posts in front; the stone shelf slab (bowl shape with cone
  underside) stands high behind the arch and from this low angle reads as a
  heavy stone hovering just above the lintel. This is the shelf at its authored
  distance behind the arch; looks heavy/odd from below but nothing is crossed.
- `616-grove-sounds-shelf` — same arch from further back/up: caps sit on the
  posts, lintel on the caps, curl on top, the shelf with its rim rocks sits
  behind/above. Fine.
- `616-peaks-lift-arch` — the Humming Lift arch: rust choice frame with `?` in
  front, stone arch behind with the row of six glyph tiles clear on the band,
  three socket tiles below, deck disc with lamps, shelf slab with rim rocks and
  shrine above. Tiles read clearly in front of the band, caps/lintel clean.
- `616-peaks-lift-shelf` — shelf close view: shrine and crystal on the shelf,
  rim rocks around, arch below with caps/lintel; bridge not in this frame. Fine.
- `616-cove-shell-gate` — the Great Shell: driftwood lintel now sits on its two
  pale coral posts with the four shells under it, big closed valve shell with
  the ridge rings visible in front, pebble rocks on plinths either side, pocket
  corals behind. What looks slightly off: the coral **arms** are now three
  separate pale bars floating in front of each post (they no longer grow from
  the post), like loose splinters beside the posts. The lintel leaves a small
  visible sky gap above the post tops (1.5 cm) so it reads as resting just
  above them. Valve ridges look good.
- `616-cove-shell-pebbles` — wide view of the gate with both pebble rocks on
  their short stems in the foreground. The pebble rocks sit on the shortened
  stems with their rims hanging over the stem tops (no visible floating gap),
  the flat rock's two yellow pebbles read on top; on the round rock the three
  pebbles are small from this distance. Lintel gap on the gate visible but
  small.

No before stills were captured (block one made no stills), so the stills show
only the after state; the before state is measured by the scanner numbers.

## 7. Proven / not proven

**Proven by measurement at `c515b78`:**
- Before numbers at `8b7ff1b` and after numbers at `c515b78` with the same
dump, same scanner, tolerance 15 mm (`docs/qa/616/scan_before_all.txt`,
`scan_after_all.txt`).
- Exporter determinism: words and falls rebuild byte-identical to their
committed GLBs; cove, grove, hollow and peaks rebuild byte-identical to the
in-tree GLBs; header hashes in `docs/qa/616/glb-final-hashes.txt`.
- Puzzle roof rows after: cove 1 / 0.18 m, grove `Puzzle0Closed` 1 / 0.17 m,
grove `Puzzle1Closed` 0, hollow `Puzzle0Closed` 0, peaks `Puzzle1Closed` 0,
falls 2 / 0.44 m (unchanged) — every fixed zone is at or below Falls' after
level. Words: 4 nodes, 21 rows / 143.7 m, unchanged and above the bar.
- Probes: `qa_611_windperch` 40/0, `qa_327_reach` 128/0, `qa_feel` 13/0,
`qa_579_aim` 21/0, `qa_579_vines_pointer` 12/0, `qa_599_closing_card` 23/0,
`qa_599_desktop_menus` 23/0. `qa_541_cam_occluders` 11/1 and shown identical
at `8b7ff1b` (pre-existing).
- 10 after stills captured on the real GPU and viewed.

**Not proven:**
- Full gate (124 entries, five expected reds) did not finish; only the first
29 entries ran, 0 failures. Gate state at `c515b78` is open.
- No before stills; only after views.
- Did not walk or play any of the changed puzzles by hand; the reach probe and
the 611 guard pass, no child or person has looked at them.
- No check of the raised/trimmed parts in the **open** state (deck raised,
valves open, puzzles solved) beyond what existing tests cover.
- Words puzzle nodes remain above the bar.


## 8. Handoff: what is done and what is left

**Done and scan-verified (roof rows below Falls' 2 / 0.44 m):**
- **hollow** `Puzzle0Closed` (hollow-moon): 0 puzzle roof rows.
- **grove** `Puzzle0Closed` (grove-bramble): 1 / 0.17 m leaf-leaf brush only.
- **grove** `Puzzle1Closed` (grove-sounds): 0 rows.
- **peaks** `Puzzle1Closed` (peaks-lift): 0 rows.
- **cove** `Puzzle0Closed` (cove-pebbles): 1 / 0.18 m arm-post brush only.

**Left (above Falls' after level):**
- **words** `Puzzle0Closed` (`buildHollowWordTree`), `Puzzle2Closed`
  (`buildRhythmGlade`), `Puzzle3Closed` and `Puzzle4Closed` (`buildStoryTree`):
  21 roof rows / 143.7 m, plus their internal and cross coplanar rows. Nothing
  in the Words GLB changed.

No build, `godot/VERSION` untouched, Desktop untouched.

---

# Block three (26 December 2026): Words nodes 0/2/3/4 and the Cove coral arms

Start HEAD = origin `b34c850` (clean tree). No build; `godot/VERSION` stays
`godot-alpha.11.75`; Desktop untouched. This section is the final state of
piece 616 and replaces the "left" lines about Words in sections 4 and 8.

## 9. What changed

All in `src/world/puzzleArt.js`; no size, position, reach, trigger, node name,
pivot, collision, save or guard moved; no tolerance moved. `buildGlyphTile`
itself is unchanged (the Humming Lift still uses its defaults).

- **Words `Puzzle0Closed` — `buildHollowWordTree`**
  - Five leaf clumps (radius 1.35 / 1.65) sat at 1.15 from the axis on the
    trunk top (radius 2.15, top y 6.4) and cut the trunk and each other (21 +
    69 triangle crossings). Now the big clumps stand 2.4 from the axis, the
    small ones 2.95, at y 8.1–8.5; each clears the trunk and its neighbours.
  - Three pane frames (torus r 0.44, tube 0.08) sat at z 1.94 inside the trunk
    side (radius 2.29 there) and cut it (3 crossings). Now at z 2.32 just in
    front of the trunk surface, glyph faces at z 2.44 (was 1.98).
- **Words `Puzzle2Closed` — `buildRhythmGlade`**
  - Lintel (cylinder r 0.2, y 5.15) cut both post tops (5.2) at its ends (10
    crossings). Now y 5.405. **Corrected in 617 by measurement:** the heptagon
    cylinder's bottom is 5.210, so the gap is 1.0 cm, not 5 mm (bottom 5.205
    was wrong); no crossing remains.
  - Beat tile edge ring (z 0.07, tube 0.022) sat inside the tile back plate
    (front 0.065), glyph face (0.08) sat in the ring (6 crossings). Same fix
    as the Humming Lift tiles: ring z 0.092, face z 0.115.
- **Words `Puzzle3Closed` and `Puzzle4Closed` — `buildStoryTree`**
  - The five crown blobs sat on the trunk top and the bough tips (y 4.9–6.7,
    z −2.9..−3.2) and cut the trunk, the boughs, the lantern cords, caps and
    globes, and each other (5.24 + 3.02 + 0.32 + 1.00 crossings per tree).
    Now they form a canopy above the boughs at z −3.95, behind the lantern
    row: radius 0.9–1.4 at x −5.15, −2.8, 0, 2.8, 5.15 and y 7.15–8.45; each
    blob is clear of the trunk top, of the boughs, of the lantern row and of
    its neighbours. The four tufts cap four canopy blobs (y 8.16–9.79).
- **Cove `Puzzle0Closed` — `buildShellGate` (the look problem from block two)**
  - Choice: **removed the three coral arms on each post.** In the block-two
    still they read as six loose pale splinters floating beside the posts.
    The only way to keep them without a crossing face was to leave a gap, and
    a gap is what looked wrong. Without them the posts read as plain coral
    pillars on rock feet, and the gate reads clean at player height (see
    stills below). No other part of the gate moved.

## 10. Exporter check and GLB changes (block three)

Exported at the final source state into `glb_t8/`, compared byte for byte with
the in-tree GLBs (`docs/qa/616/glb-block3-hashes.txt`):

| GLB | size before → after | delta | rebuild vs in-tree |
|---|---|---|---|
| cove | 1,404,636 → 1,375,184 | −29,452 B | byte-identical |
| grove | 2,346,840 | 0 | byte-identical |
| hollow | 489,448 | 0 | byte-identical |
| peaks | 831,152 | 0 | byte-identical |
| words | 2,423,868 → 2,423,912 | +44 B | byte-identical |
| falls | 3,471,984 | 0 | byte-identical |

Only `cove-puzzles.glb` and `words-puzzles.glb` changed. The Cove file loses
12 small meshes (the removed arms: nodes 480 → 468, materials 393 →
381, accessors 1500 → 1452): JSON chunk 514,024 → 499,068 B (−14,956), binary
buffer 890,584 → 876,088 B (−14,496). Hash (sha256): cove
`5b8e49846ce928b70cc79043e613721653b53adf0db207355c1133be52bb03cd`,
words `f07a89073ddb921e3634390212f86c97576074c0eedc5be0aa0f4e176d6b6b37`.

## 11. Final scan table (all six zones, same dump tool, same scanner, 15 mm)

Before = `docs/qa/616/scan_before_all.txt` (HEAD `8b7ff1b`), after =
`docs/qa/616/scan_final_block3.txt` (dump `dump_t7` at final state, covers all
six zones so the five earlier zones are re-measured in the same pass).

Zone totals before → after:

| zone | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|
| cove | 61 → 59 | 1569 → 1548 | 14 → **9** |
| grove | 87 → 86 | 1613 → 1608 | 28 → **24** |
| hollow | 47 → 47 | 2665 → 2665 | 14 → **13** |
| peaks | 64 → 64 | 4048 → 4048 | 6 → **1** |
| words | 113 → 113 | 2597 → 2597 | 19 → **5** |
| falls | 123 → 123 | 3303 → 3303 | 17 → 17 |

Puzzle roof rows, per zone and node. "Lines" = scanner pair lines, "rows" =
triangle crossings, "m" = scanner summed crossing length:

| zone / node | before | after | verdict |
|---|---|---|---|
| cove `Puzzle0Closed` | 6 lines, 21 rows / 4.69 m | 1 line, 1 row / 0.18 m | **below Falls** (2 / 0.44 m) |
| grove `Puzzle0Closed` | 2 lines, 9 rows / 2.62 m | 1 line, 1 row / 0.17 m | **below Falls**, leaf brush, left as instructed |
| grove `Puzzle1Closed` | 3 lines, 12 rows / 3.82 m | **0** | done |
| hollow `Puzzle0Closed` | 1 line, 8 rows / 2.40 m | **0** | done |
| peaks `Puzzle1Closed` | 5 lines, 51 rows / 15.40 m | **0** | done |
| words `Puzzle0Closed` (`buildHollowWordTree`) | 4 lines, 61 rows / 26.03 m | **0** | done in block three |
| words `Puzzle2Closed` (`buildRhythmGlade`) | 2 lines, 16 rows / 4.00 m | **0** | done in block three |
| words `Puzzle3Closed` (`buildStoryTree`) | 4 lines, 35 rows / 8.71 m | **0** | done in block three |
| words `Puzzle4Closed` (`buildStoryTree`, Library) | 4 lines, 35 rows / 8.71 m | **0** | done in block three |
| falls `Puzzle5Closed` | 1 line, 2 rows / 0.44 m | 1 line, 2 rows / 0.44 m | the bar, unchanged |

Every puzzle roof row left in the game, with its reason:

- **cove `Puzzle0Closed`** `StaticBatch0 || StaticBatch12`: 1 row / 0.18 m at
  (32.91, 2.56, 3.41). A pocket-ring coral arm brushes the gate doorpost.
  Decorative, **below Falls' 2 / 0.44 m**.
- **grove `Puzzle0Closed`** `StaticBatch1 || StaticBatch2`: 1 row / 0.17 m at
  (36.25, 3.20, 14.97). Two bramble curtain leaves brush. Decorative,
  **below Falls' 2 / 0.44 m**, left as instructed in block one.
- **falls `Puzzle5Closed`**: 2 rows / 0.44 m — the bar itself, untouched.
- **No puzzle node is above Falls' bar any more.**

The 5 remaining Words-zone roof node pairs are station decor, not puzzle
art, and were not touched by 616: `island-arch` (28 rows), `words-story`
static vs static (8), `IslandHour` hourglass (4), `words-rhythm` static vs
static (6), `StorysongStage` velvet vs shadow (3). Before 616 the same decor
pairs were present; they are not puzzle nodes and not in the puzzle table.
Coplanar pairs in all six zones are unchanged by block three (compare the
zone table above and `docs/qa/616/scan_final_block3.txt`).

## 12. Stills: Words before/after and the reworked Cove posts

Captured windowed D3D12 1280x720 on the real GPU with
`godot/tools/qa/qa_616_block3_stills.gd` ("before" = GLBs from `b34c850`,
"after" = final GLBs), HUD hidden, eye 1.6 m above the ground (player height)
looking straight at each site. 12 PNGs in `docs/qa/616/stills-b3/` plus the two
run logs. I viewed all 12.

What I see:

- **Hollow Word Tree (words `Puzzle0Closed`)**
  - Before: the crown is a squat brown lump sunk into the trunk top; only the
    outer side of the two outer pane rings shows; the third ring is buried.
  - After: the crown is five separate leaf blobs in a ring just above the
    trunk top (they rest on it from this low view; a thin gap shows against
    the sky between some blobs); the three pane rings now read clearly across
    the trunk front. Reads as a tree with a low leafy crown and three round
    panes; it is a different crown shape from before and a little taller.
- **Clapping Glade (words `Puzzle2Closed`)**
  - Before and after look almost the same from the front: stage disc, two
    posts, lintel, banner, three beat tiles in the middle, two curls on the
    posts. After: the lintel sits a little higher and now rests on the post
    tops instead of cutting through them; nothing else visibly moves.
- **Storykeeper's Tree (words `Puzzle3Closed`)**
  - Before: dark crown blobs hug the lantern globes, the lanterns sit inside
    the leaves, the `?` marker stone hides the middle.
  - After: the crown
 is five separate dark blobs in a high arc
    under the sky, each with a small tuft on top; the lanterns now hang on
    their cords below the crown and the cords read as cords. Clearer and
    tidier; the tree is taller and the canopy is a little wider.
- **Storykeeper's Library (words `Puzzle4Closed`)**
  - Before: same hugging blobs around the lanterns, hexagon blobs read as one
    lump.
  - After: an umbrella-like canopy of five blobs with tufts, lanterns hanging
    from cords below it; the cover colour and borrowed books stay as before.
    Reads clean.
- **Cove Great Shell (cove `Puzzle0Closed`)**
  - At player height, wide (`cove-gate-height`) and closer (`cove-post-height`):
    two plain tapered coral posts on rock feet, driftwood lintel with the
    four pale shell points under it, the big pearl valve with its rope arcs
    and the yellow pearl in the middle, the pocket corals behind. No pale
    bars, no loose splinters, nothing floating. Removing the arms was the
    right choice.
- The block-two still (`docs/qa/616/stills/616-cove-shell-gate.png`) shows
  the floating arms that were removed; there is no other before still for
  the Cove arms.

## 13. Probes (block three, clean tree at the final state)

Logs in `godot/build/qa/616-probes-b3/` (not vendored); counts copied to
`docs/qa/616/probes_block3.txt`. Headless unless
marked windowed 1280x720.

| probe | checks / fails | exit |
|---|---|---|
| `qa_611_windperch` (headless) | 40 / 0 | 0 |
| `qa_feel` (windowed) | 13 / 0 | 0 |
| `qa_579_aim_quest_objects` (windowed) | 21 / 0 | 0 |
| `qa_579_vines_pointer` (windowed) | 12 / 0 | 0 |
| `qa_599_closing_card` (windowed) | 23 / 0 | 0 |
| `qa_599_desktop_menus` (windowed) | 23 / 0 | 0 |
| `qa_327_reach` (headless) | 128 / 0 (217 s) | 0 |

**Known debt, not re-run this block:** `qa_541_cam_occluders` fails 11 / 1
(exit 1) on cove: one camera pose at spot (-22.75, 0.87, -27.25), camera
(-21.90, 4.12, -23.25), 0.048 m from the cove-more prop
`@Node3D@.../cove-more/@StaticBody3D@.../@Node3D@.../@MeshInstance3D@...`
(a floating prop with a Sprite3D glow). It fails the same way at the
starting HEAD `8b7ff1b` (`docs/qa/616/541_at_8b7.log`), so it is pre-existing
debt, not 616.

## 14. Gate owed

**The full 124-entry gate was owed after block three; it ran in block four —
see section 16 below.** (Text of section 14 kept as written at the end of
block three.) It had to run in its own block on a fresh output directory
against the final HEAD, and its five known reds
(`qa_first_fifteen` 21/7, `qa_opening_loop` 7/2, `qa_331_perf` 7/1,
`qa_331_stills` 24/1, `qa_356_cove_check` 90/1) must be confirmed unchanged.
Until then the gate state of piece 616 is open.

## 15. Proven / not proven (piece 616 final)

**Proven by measurement:** the before/after scan numbers for all six zones;
the two GLB files that changed and the byte-identical rebuild of the other
four; 0 puzzle roof rows above Falls' bar; the fast probes above; the stills
(12 viewed).

**Not proven:** the full 124-entry gate (owed); walking or playing the
changed puzzles by hand (no play test in any block); the open/solved state of
the changed art (door open, lanterns lit, flowers open, glade solved) beyond
what the probes cover; no human child or adult has looked at the stills.
---

# Block four (26 December 2026): the full 124-entry gate at `99b7973`

No code, test, tolerance or version change in this block. `godot/VERSION`
stays `godot-alpha.11.75`; Desktop untouched.

## 16. Gate run

- **Tree:** fresh clean clone at `C:/Users/error/AppData/Local/Temp/616-gate-clone`,
  detached at `99b79732a4f34244ace94a1b1c86339a726bc0e1`, one import, then never
  touched. Clone `git status --porcelain` after the run: **0 lines (clean)**,
  HEAD still `99b7973`. (The fresh clone first showed 1,024 `.import` files as
  modified from Windows CRLF conversion only; `git add -u` after
  `core.autocrlf=false` cleared that with no content or index change.)
- **Runner:** `docs/qa/616/suite/gate_run.sh` — a resumable runner that reads
  the same `godot/tools/qa/run_suite.sh` list and reproduces the `qa.ps1`
  command lines and pass rules (headless unless `window`; `window` entries run
  windowed 1280x720; same flags; `guard_fixture` expected loud crash;
  `close_clean` ERROR check; per-entry timeout 1000 s headless / 1100 s
  windowed, none hit). State in `docs/qa/616/suite/`: `done.tsv` (one line per
  finished entry), `left.txt` (empty: 0 left), `logs/<name>.log` (124 logs),
  `runner.log`, `summary-table.tsv`. One call ran all 124 entries in 2,791 s.
- **Recount from the kept logs near the end of this block:**
  - entries = **124** (121 listed + 3 slow full-campaign: adventure, quest,
    quest_campaign)
  - PASS lines (`^PASS`) = **5,072**
  - FAIL lines (`^FAIL`) = **2** (both in `island_hours`)
  - non-ok entries = **1**: `island_hours` exit 1, 2 failures
  - suite exit code = **1**; verdict = `SUITE FAILED: 1 script(s)`
  - `guard_fixture` = ok (expected loud crash: exit 1, 2 failures, guard FAIL
    line present)
  - clone tree = **clean** before, during and after.
  Summary: `docs/qa/616/suite/suite-summary.txt`; all logs in
  `docs/qa/616/suite/logs/`.

## 17. Known reds (run separately; they are not in the 124-entry list)

The five named reds are standalone probes that `run_suite.sh` does not list;
they were run windowed 1280x720 on the same green-tree clone after the suite,
logs in `docs/qa/616/suite/reds/`. All five read exactly the expected counts:

| probe | checks / fails | exit | expected |
|---|---|---|---|
| `qa_first_fifteen` | 21 / 7 | 1 | 21 / 7 |
| `qa_opening_loop` | 7 / 2 | 1 | 7 / 2 |
| `qa_331_perf` | 7 / 1 | 1 | 7 / 1 |
| `qa_331_stills` | 24 / 1 | 1 | 24 / 1 |
| `qa_356_cove_check` | 90 / 1 | 1 | 90 / 1 |

## 18. New entries

- `windperch611` (`qa_611_windperch`, headless, in the suite list): **ok**,
  exit 0, `QA qa_611_windperch: 40 check(s), 0 failure(s), 11 s` (the log's own
  line; the runner's wall seconds in the block-four `done.tsv` are 14 s),
  40 PASS lines — see `block4/logs/windperch611.log`.
- `exit_audio` (`qa_605_exit_audio_leak`, headless, in the suite list): **ok**,
  exit 0, `QA qa_605_exit_audio_leak: 3 check(s), 0 failure(s), 92 s` (log's own
  line; `done.tsv` runner seconds 93 s in block four, 92 s in block six;
  corrected in 617), 3 PASS lines — see `block4/logs/exit_audio.log`.

## 19. The one unexpected failure: `island_hours`

`docs/qa/616/suite/logs/island_hours.log` (exit 1, 2 failures, 288 PASS):

- `FAIL: The Cove stage batches exactly 419 authored source meshes (got 407)`
- `FAIL: All 457 authored stage meshes remain after batching (got 443)`

Cause: block three removed the six coral arms on the Cove Great Shell posts.
The exporter writes each removed arm as 2 small meshes (12 meshes in all; the
Cove GLB node count fell 480 → 468). `godot/tests/island_hours_smoke.gd`
lines 671 and 674 pin the Cove authored mesh counts to 419 and 457, the
numbers measured before the arm removal. The drop is exactly 12 (419 → 407,
457 → 443), so the only difference is the removed arms.

Nothing was changed for this in block four (no-code block, and a test must not
be weakened). **Open next block:** confirm the diff against the `99b7973`
parent is only the arms, then re-baseline the two counts in
`godot/tests/island_hours_smoke.gd` (419 → 407, 457 → 443, with a comment
naming piece 616), re-run `island_hours`, and commit. Until then the gate at
`99b7973` is **RED on 1 entry (island_hours)**, not green; the five known reds
are unchanged and no other entry failed.

## 20. Gate status after block four

- 124/124 entries ran on one clean tree at `99b7973`, nothing skipped,
  nothing weakened, 123 ok, 1 fail (`island_hours`, cause known, fix pending).
- Known reds unchanged (exact counts above).
- New entries `windperch611` ok and `exit_audio` ok.
- Gate verdict at `99b7973`: **SUITE FAILED: 1 script(s)**. After the
  `island_hours` count re-baseline the whole 124-entry gate must be run again
  on the new tree in its own block.
---

# Block five (26 December 2026): Cove mesh-count re-baseline and the 12-mesh proof

Start HEAD = origin `a64fa03`, tree clean. No build; `godot/VERSION` stays
`godot-alpha.11.75`; Desktop untouched. No tolerance, bar or other expectation
changed.

## 21. The 12-mesh proof (`b34c850` vs `a64fa03`)

Tool and method: `docs/qa/616/suite/probe_cove_mesh_audit.gd` (copy in the
clean clone as `res://audit_probe.gd`), headless, on the same clone checked out
first at `a64fa03` (new Cove GLB) and then at `b34c850` (parent, old Cove GLB),
one import each. It uses the same counting method as
`tests/island_hours_smoke.gd`: children of `island.stage_art` with meta
`static_batch_sources`, the `cove_static_batch` group, and every
`MeshInstance3D` under `stage_art`. Logs and raw lists:
`docs/qa/616/suite/audit/` (`cove_mesh_b34c850.log`, `cove_mesh_a64fa03.log`).

Counts, same probe, same method:

| measure | b34c850 | a64fa03 (99b7973 + test) | change |
|---|---|---|---|
| `stage_sources` (authored batch sources) | **419** | **407** | −12 |
| batch nodes (`cove_static_batch` group) | 45 | 45 | 0 |
| all `MeshInstance3D` under `stage_art` | 500 | 488 | −12 |
| authored stage meshes (all − batch nodes) | **455** | **443** | −12 |

Matching on the stable identity (mechanism group + parent + triangle count +
position; runtime node names renumber when nodes are removed, so they are not
an identity across trees):

- **Only in `b34c850` (12 sources, nothing else):** six 20-triangle meshes in
  `Puzzle0Closed` child `Node5` and the same six positions in `Puzzle0Open`
  child `Node28` — the closed and the open state of the Great Shell gate:

  | node in `b34c850` | group / parent | tris | position |
  |---|---|---|---|
  | `Mesh2` / `Mesh193` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (31.98, 4.24, 2.74) |
  | `Mesh3` / `Mesh194` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (31.89, 4.66, 3.23) |
  | `Mesh4` / `Mesh195` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (31.80, 5.08, 3.72) |
  | `Mesh7` / `Mesh198` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (30.99, 4.24, 8.05) |
  | `Mesh8` / `Mesh199` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (30.89, 4.66, 8.54) |
  | `Mesh9` / `Mesh200` | `Puzzle0Closed` `Node5` / `Puzzle0Open` `Node28` | 20 | (30.80, 5.08, 9.03) |

  Those are the six coral arms removed in block three: three arms on each of
  the two gate posts (x 31.80–31.98 and 30.99–30.80, rising y 4.24 → 5.08),
  20-triangle tapered 5-sided cylinders, present once in the closed group and
  once in the open group (2 × 6 = 12).
- **Only in `a64fa03`:** **0 sources, 0 authored nodes.** Nothing appeared.
- Every other source and mesh node matches one to one (same group, parent,
  triangle count and position). The only other numeric change is inside the
  batch draws: the batched draw triangles over the Cove stage fall from
  720 + 720 + 360 + 360 to 640 + 640 + 320 + 320, i.e. exactly **240 triangles
  fewer = 12 meshes × 20 triangles**. The batch node count stays 45.
- Side note (clarified in 617): the authored pin went 457 → 443, a drop of 14.
  12 of those are the removed coral arms (455 → 443, measured here); the other
  2 are from block two's round-plate rule in `stage_dressing.gd` (457 → 455
  between `8b7ff1b` and `b34c850`). The old pin of 457 was already 2 above the
  measured **455** at `b34c850`; the new pin uses the measured 443.

Conclusion: the drop is exactly the 12 coral-arm meshes (6 arms × closed/open
copy), all children of the Cove `Puzzle0Closed` / `Puzzle0Open` gate groups.
Nothing else vanished or appeared.

## 22. Test re-baseline

`godot/tests/island_hours_smoke.gd`, two lines only (about 671 and 674) plus
the comment above them naming piece 616 and the removed arms:

- `stage_sources == 419` → **`stage_sources == 407`**
- `authored_stage_meshes == 457` → **`authored_stage_meshes == 443`**

No other line, no tolerance, no other expectation changed.

## 23. Results on the changed tree

- `island_hours` (headless): **exit 0, `Island hours smoke: 0 failure(s)`**,
  290 PASS lines (`godot/build/qa/616-probes-b5/island_hours.log`).
- Fast guards on the same tree: all pass, exit 0 each: `qa_611_windperch` 40/0, `qa_feel` 13/0, `qa_579_aim_quest_objects` 21/0, `qa_579_vines_pointer` 12/0, `qa_599_closing_card` 23/0, `qa_599_desktop_menus` 23/0, `qa_327_reach` 128/0 (218 s). Counts in `docs/qa/616/probes_block5.txt`.

## 24. Tree state after block five

The 124-entry gate has NOT been run on the re-baselined tree yet (as
instructed: no full gate in this block). The tree is ready for the gate block:
HEAD = origin, clean, this commit changes only the two numbers in the test,
the comment, this record and its evidence.
---

# Block six (26 December 2026): the final 124-entry gate at `373de8f`

No code, test, tolerance or version change in this block. `godot/VERSION`
stays `godot-alpha.11.75`; Desktop untouched. Evidence copied to
`docs/qa/616/suite/final/` (`suite-summary.txt`, `summary-table.tsv`,
`done.tsv`, `left.txt`, `runner.log`, `import.log`, `logs/` 124 logs,
`reds/`). The block-four run stays in `docs/qa/616/suite/block4/`.

## 25. Gate run at `373de8f`

- **Tree:** fresh clean clone `C:/Users/error/AppData/Local/Temp/616-gate-clone6`,
  detached at `373de8f123d5b8411a88d30dde0d95e6c00c78b8`. `git status
  --porcelain` 0 lines before the run. During the run Godot's own import
  rewrote line endings on 1,024 `.import` files; `git diff --numstat` was 0
  lines and the blob hashes equal HEAD, so no content changed; `git add -u`
  returned status 0 and HEAD stayed `373de8f` after the run. The clone stayed
  at `373de8f` with identical file content before, during and after.
- **Runner:** same `docs/qa/616/suite/gate_run.sh`, same entry list parsed from
  `godot/tools/qa/run_suite.sh`, same command lines and pass rules as
  `qa.ps1`. No entry skipped, changed or relaxed. One call ran all 124 entries
  in **2,828 s** (47 min).
- **Recount from the kept logs:**
  - entries = **124** of 124 (121 listed + 3 slow full-campaign)
  - PASS lines (`^PASS`) = **5,074**
  - FAIL lines (`^FAIL`) = **0**
  - entries not ok = **0**
  - suite exit code = **0**; verdict = **SUITE PASSED**
  - `guard_fixture` = ok (expected loud crash: exit 1, 2 failures, guard FAIL
    line present)
  - `done.tsv` has 124 ok rows; `left.txt` 0 lines.

## 26. Confirmed entries

- `island_hours`: **ok**, exit 0, 0 failures, 290 PASS lines — now green with
  the re-baselined Cove counts (407 sources / 443 authored, section 21).
- `windperch611`: **ok**, exit 0, `QA qa_611_windperch: 40 check(s), 0
  failure(s)`, 40 PASS lines.
- `exit_audio`: **ok**, exit 0, `QA qa_605_exit_audio_leak: 3 check(s), 0
  failure(s)`, 3 PASS lines.

## 27. Known reds (not in the 124 list; run separately on the same clone)

Windowed 1280x720, logs in `docs/qa/616/suite/final/reds/`. All five read
exactly the expected counts:

| probe | checks / fails | exit | expected |
|---|---|---|---|
| `qa_first_fifteen` | 21 / 7 | 1 | 21 / 7 |
| `qa_opening_loop` | 7 / 2 | 1 | 7 / 2 |
| `qa_331_perf` | 7 / 1 | 1 | 7 / 1 |
| `qa_331_stills` | 24 / 1 | 1 | 24 / 1 |
| `qa_356_cove_check` | 90 / 1 | 1 | 90 / 1 |

## 28. Gate status at `373de8f`: GREEN

**The gate is GREEN at `373de8f`.** All 124 suite entries pass (0 failures,
exit 0, SUITE PASSED) on a clean clone of that commit, and the five known
reds outside the suite read exactly their expected counts. This closes the
gate that was red on `island_hours` at `99b7973` (section 19) after the
re-baseline in block five.
---

# Piece 617 (26 December 2026): the four look nits of 616 and record text corrections

Branch `godot-development`, start HEAD = origin `c8ed08a`, tree clean, gate
green there. No build, `godot/VERSION` stays `godot-alpha.11.75`, Desktop
untouched. Only `src/world/puzzleArt.js`, the four rebuilt puzzle-stage GLBs,
this record, `MISSION_STATE.md` and evidence under `docs/qa/617/` changed.

## 29. What changed (`src/world/puzzleArt.js`, same rules as 616)

No puzzle position, reach, trigger, node name, pivot, collision, save key or
guard moved; no tolerance or bar moved (scanner tolerance 15 mm, Falls bar
2 / 0.44 m unchanged).

1. **Hollow Word Tree crown now reads as leaves** (`buildHollowWordTree` +
   new `leafClumpGeometry`). Before: five bare icosahedrons in muted sage green
   (`0x7fae6a` / `0x8fbe73`); in the warm Hollow dusk light they read as dark
   brown rock lumps. Now: each clump is a rosette of 12 pointed leaf blades
   (7 drooping, 5 lifted; `OctahedronGeometry` blades merged into one mesh per
   clump) in a brighter green with a little emissive (`0x4fae3e` + emissive
   `0x1e5a16` x0.32 big, `0x69c94d` x0.40 small). All blades stay inside the
   old clump radius (1.65 / 1.35), so the same 0.18 m clearance to neighbours
   and the trunk top is kept. Words `Puzzle0Closed` triangle count 920 → 1,300
   (+380 = 5 x (96 − 20)); node count, pivots and positions unchanged.
2. **Grove and Hollow capstone seated** (`buildVeilGate`, capstone
   `position.y` 5.03 → 4.958, −7.2 cm). Measured before (dump `dump_t7`):
   lintel top world y 5.040 (Grove) / 3.2668 (Hollow), capstone base 5.117 /
   3.2721 — a **7.7 cm gap** in both. Measured after (`dump_t8`): lintel top
   5.0401 / 3.2668, capstone base 5.0454 / 3.2721 — **5.3 mm**, not sunk in.
3. **Cove Great Shell gate** (`buildShellGate`):
   - lintel `position.y` 4.49 → 4.4766 and the four shells with it
     (`4.24 → 4.2266`, −13.4 mm). Measured before: post tops 4.2118, lintel
     bottom 4.2302 — 18.4 mm sky gap. After: lintel bottom 4.2168 — **4.8 mm**
     above the post tops; the shells stay on the lintel face. No crossing.
   - ridges: the six half-arcs reached 0.8..1.5 m toward the seam, so the two
     valves' arcs crossed each other in the middle. Each arc is now compressed
     along its bulge (`ridge.scale.y = 0.72 / (R + 0.05)`), so its outer edge
     stops at x ±0.03 from the seam: every arc stays on its own valve and no
     two arcs cross (sector gap 6 cm at the seam). Radius, height rows, ring
     spacing and z (0.62) unchanged; same 18 triangles per arc.
4. **Code comments corrected to measured truth** (comments only):
   - `buildVeilGate` capstone comment: the old "5 mm above the lintel top
     (base 4.70)" was wrong; now records the measured 7.7 cm and the seating.
   - `buildShellGate`: lintel comment now records post tops 4.2118 / bottom
     4.2302 (18 mm), then 4.2168 (5 mm); valve comment now says near-touch
     (valve edge x 2.300, post inner face x 2.315, 1.5 cm) instead of "0.35 m
     clear of the post"; ridge comment records the compression; pebble-stem
     comment now records the measured stem top 2.0 cm (round) / 3.0 cm (flat)
     above the rock's lowest vertex (0.580 / 0.720), not "under the bottom
     face".
   - `buildRhythmGlade` lintel comment: the old "5 mm, bottom 5.205" was
     wrong; measured bottom 5.210, 1.0 cm above the post tops (5.2).
   - Checked and left (true by measurement): `buildPatternLift` cap 5.2 mm and
     lintel 5.0 mm; glyph tile / ring 5 mm; rim/slab 5 mm note (611).

## 30. Exporter and GLB changes

Node v22.14.0 (`node scripts/export-godot-puzzle-stages.mjs
godot/build/qa/617-work/glb_t1`), one deterministic rebuild, log
`docs/qa/617/export.log`, hashes `docs/qa/617/glb-after-hashes.txt`.

| GLB | before (373de8f) | after (617) | delta | changed? | rebuild vs in-tree |
|---|---|---|---|---|---|
| `cove-puzzles.glb` | 1,375,184 | 1,375,364 | **+180 B** | yes | byte-identical |
| `grove-puzzles.glb` | 2,346,840 | 2,346,836 | **−4 B** | yes | byte-identical |
| `hollow-puzzles.glb` | 489,448 | 489,444 | **−4 B** | yes | byte-identical |
| `peaks-puzzles.glb` | 831,152 | 831,152 | 0 | no (untouched) | **byte-identical** to committed |
| `words-puzzles.glb` | 2,423,912 | 2,498,052 | **+64,140 B** | yes | byte-identical |
| `falls-puzzles.glb` | 3,471,984 | 3,471,984 | 0 | no (untouched) | **byte-identical** to committed |

sha256 after: cove `d8cc1b78f0f5eb941be9b3dc22cd0cd61047f3e35b9d739edac2de98212ba0c6`,
grove `ae902865ea58f088250984c2edd68a946dcfc8bf07f68d11378fa5e5d61003f6`,
hollow `c3402f8c51a30fdd65e9a6d0e2fdcf6ed3eda7b735a1894bcea36b52c7261de6`,
peaks `5bcb055fdde37987706de36e530fefda90a5b55547928cd820dcf80753572150`
(unchanged), words `14675e15d01349e8f9f1b5468182adf0cdec115295dea417c021ef106de6ebb0`,
falls `9eaddbb05881cf26a96837b327aff3ce9a298883824d3d3c381998833b2e6532`
(unchanged). No node name, node count, pivot or collision changed in any GLB.

## 31. Scan after (all six zones, same dump tool, same scanner, 15 mm)

Fresh headless dump at the new GLBs (`godot/build/qa/617-work/dump_t8/`, one
import), scan `docs/qa/617/scan_after_all.txt` (compare
`docs/qa/616/scan_final_block3.txt`).

| zone | tris | surfaces | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|---|---|
| cove | 214109 | 417 | 59 | 1548 | **9** |
| grove | 332822 | 620 | 87 | 1609 | **24** |
| hollow | 334540 | 370 | 47 | 2665 | **13** |
| peaks | 167915 | 353 | 64 | 4048 | **1** |
| words | 253966 | 582 | 113 | 2597 | **5** |
| falls | 254290 | 610 | 123 | 3303 | **17** |

- Roof node pairs are unchanged in every zone (cove 9, grove 24, hollow 13,
  peaks 1, words 5, falls 17). Zone tri drift outside the puzzle nodes is
  moving-prop scatter (cove 214,109 vs 212,681; words +380 is exactly the new
  leaf blades). Puzzle-node triangles: cove 18,948, grove 4,888, hollow 3,782
  (unchanged), words 20,520 → 20,900 (+380) — measured from the dumps.
- Puzzle roof rows after, every puzzle node in the game:
  - cove `Puzzle0Closed`: 1 row / 0.18 m (pocket-ring coral arm brush — below Falls).
  - grove `Puzzle0Closed`: 1 row / 0.17 m (bramble leaves brush — below Falls).
  - grove `Puzzle1Closed`, hollow `Puzzle0Closed`, peaks `Puzzle1Closed`,
    words `Puzzle0Closed` / `Puzzle2Closed` / `Puzzle3Closed` /
    `Puzzle4Closed`: **0 rows**.
  - falls `Puzzle5Closed`: 2 rows / 0.44 m — the bar, unchanged.
  - **No puzzle node is above Falls' bar (2 / 0.44 m).**
- Coplanar: cove, hollow, peaks, words, falls unchanged. Grove 86 → 87 pairs
  (1608 → 1609 tri pairs): the extra row and the ±0.01 mm value changes are
  moving non-puzzle props (Oddities, FunPass/BonkBuddy, the Grove letterling
  tiles), not puzzle art; no puzzle coplanar row was added or changed.

## 32. Fast guards (changed tree, `docs/qa/617/probes.txt`, logs in `godot/build/qa/617-work/guards/`)

| probe | mode | checks / fails | exit |
|---|---|---|---|
| `qa_611_windperch` | headless | 40 / 0 (11 s) | 0 |
| `qa_327_reach` | headless | 128 / 0 (217 s) | 0 |
| `qa_feel` | windowed 1280x720 | 13 / 0 (39 s) | 0 |
| `qa_579_aim_quest_objects` | windowed 1280x720 | 21 / 0 (29 s) | 0 |
| `qa_579_vines_pointer` | windowed 1280x720 | 12 / 0 | 0 |
| `qa_599_closing_card` | windowed 1280x720 | 23 / 0 | 0 |
| `qa_599_desktop_menus` | windowed 1280x720 | 23 / 0 | 0 |
| `island_hours` | headless | 290 PASS / 0 FAIL, exit 0 | 0 |

(The five windowed probes were run windowed as in section 13; a headless
`qa_feel` run was stopped after 4 minutes of route resets with no result.)

## 33. Stills (windowed D3D12 1280x720, real GPU, HUD hidden)

`godot/tools/qa/qa_617_stills.gd` (`--script res://tools/qa/qa_617_stills.gd
-- <outdir>`), 9 PNGs in `docs/qa/617/stills/` plus `run.log`. I viewed all 9.
Before stills: `docs/qa/616/stills-b3/616b3b-hollow-tree.png`,
`docs/qa/616/stills/616-grove-bramble-cap.png`,
`docs/qa/616/stills/616-hollow-moon-cap.png`,
`docs/qa/616/stills-b3/616b3a-cove-gate-height.png`.

- `617-hollow-tree-height` (player height, 12 m): the crown now reads as green
  leaves — five rosettes of pointed leaf blades, clearly green against the
  warm dusk sky where the 616 still showed dark brown rock lumps. Trunk, panes
  and door are unchanged; nothing floats.
- `617-hollow-tree-crown` (player height, 7.5 m): each rosette shows its
  pointed blades; all green, no brown; five separate clumps with a small gap
  between them.
- `617-grove-cap-height` (player height): capstone sits on the lintel; no sky
  gap visible above the lintel.
- `617-grove-cap-side` (side, near capstone height): the capstone's base sits
  flush on the lintel top; the 7.7 cm gap of 616 is gone (5.3 mm, not
  visible).
- `617-hollow-cap-side`: capstone sits directly on the dark lintel top, no
  visible gap.
- `617-hollow-cap-height`: **not useful** — the Hollow station's hanging
  ornament fills the top of the frame from this low angle and hides the
  capstone. The side still above shows the seating.
- `617-cove-gate-height` (player height, 6.5 m): lintel sits right on the
  posts (no sky gap visible); the six ridge arcs now form two mirrored
  brackets that end short of the seam without crossing.
- `617-cove-lintel-side` (side close-up of the post-lintel joint): lintel
  bottom meets the post top; no usable gap seen. (619 correction, from
  re-viewing the same still: the sawtooth edge in this close-up is the four
  hanging cone shells on the lintel and the six-sided lintel end seen
  edge-on, not a ridge arc; the ridge arcs sit about 1.7 m lower (arc top about
  2.47 m, lintel bottom about 4.22 m) and are not in this frame. Nothing in
  this still changed in 619.)
- `617-cove-ridges-height` (player height, 3.8 m): the two valves' three arcs
  each stay on their own valve and end with a clear 6 cm gap at the seam; no
  arc crosses another. Reads as a deliberate paired fan design.

Still not perfect (not part of this fix): the Hollow `?` station ornament
still blocks the Hollow gate from a low front view; the ridge arcs still stand
in front of the valve face at their ends (as in 616); the crown leaves are
spiky low-poly star rosettes rather than soft foliage; in boot still `170-09`
(Cove bridge lantern still) a "Cove" sign stands in front of a partly covered
"Letterleaf Grove" sign (found by the 618 audit from stills only; nobody has
confirmed it by hand). No before stills were taken in this block; the 616
stills are the before.

621 note: the ridge arcs no longer stand in front of the valve (619 bent the
ends in, 621 pulled the mid-bulge 0.08 m onto the skin); the crown is no longer
spiky rosettes with gaps (619 broad leaves, 621 a bridging ring of five clumps,
one continuous mass); and in `170-09` the Grove plate now reads in full from
the bridge deck (621 gate change). See `docs/qa/621-look-pass.md`. The Cove
plate at arrival reads in full only from the spawn chase camera; in the `170-06`
boot camera (child (21,-1,2)) the lantern pole still crosses it (621b
correction).


## 34. Record text corrections (docs only; made in place above)

All corrected to the measured truth, never the other way:
- Section 1 `tris` / `surfaces` columns: were not in the cited scan; replaced by
  the `scan_before_all.txt` SUMMARY values (cove 213197 / 413, grove 333476 /
  621, hollow 336342 / 367, peaks 169937 / 351, words 254942 / 582, falls
  254290 / 610).
- Section 2 capstone: "5 mm above the lintel top 4.69" → measured 7.7 cm gap
  (lintel top 5.040, capstone base 5.117 world), seated in 617.
- Section 2 valves: "0.35 m clear of the post" → near-touch, 1.5 cm between
  valve edge (x 2.300) and post inner face (x 2.315); ridges: 3.0 cm in front
  of the valve skin (0.542), not 2 cm.
- Section 2 cove lintel: "1.5 cm above the post tops" → 18 mm measured; 617
  seated to 5 mm.
- Section 2 pebble stems: "ends under the rock's bottom face" → stem tops sit
  2.0 cm (round) / 3.0 cm (flat) above the rock's lowest vertex (0.580 / 0.720).
- Section 5: "all 30 logs show 0 failure(s)" → 29 of 30 do; `guard_fixture`
  is expected to fail 2 checks (exit 1).
- Section 18: windperch log line reads 11 s (runner 14 s in `done.tsv`);
  exit_audio log line reads 92 s (93 s in block-four `done.tsv`, 92 s in
  block-six `done.tsv`); log paths now `block4/logs/`.
- Section 9 (Rhythm lintel): "bottom 5.205, 5 mm" → measured bottom 5.210,
  1.0 cm.
- Section 21 note (block five): the authored drop is 14 in total (457 → 443):
  2 from block two's round-plate rule (`stage_dressing.gd`, 457 → 455 between
  `8b7ff1b` and `b34c850`) and 12 from the removed coral arms (455 → 443,
  measured in block five). The old pin 457 was 2 above the 455 measured at
  `b34c850`.

## 35. Tree state

HEAD = origin, clean tree after commit. Gate: the full 124-entry gate was
green at `373de8f` (section 28); after 617's art change the fast guards above
pass, and a new full gate run is **not** done in this block.
