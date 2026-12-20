# Piece 465 — independent audit of piece 464 (residual 0.00–0.02 mm flicker rows and 462 record corrections)

Date: 20 December 2026 (PST 19 December). Branch `godot-development`. Start
HEAD = origin = `cf5b1240a4d57190f98960eb11eb1b3b14011b5e` (`464`, single commit
on top of `dc87a36`). This audit changed no game code, asset, test, probe or
threshold. All runs used two detached worktrees: `.worktrees/465` at `cf5b124`
and `.worktrees/465-old` at `dc87a36` with the new guard copied in. Evidence is
in the git-ignored `godot/build/qa/465/` (own full suite) and
`godot/build/qa/465-work/` (own GLB parse, dump, scan, guard logs, helper
scripts, downscaled copies of the 464 close-ups). Both worktrees are removed
after the docs commit. No export was made.

## Verdict

**PASS WITH CORRECTIONS.** Every claimed source change, GLB rebuild, guard
change and the 12 new guard checks are real and reproduce. The named
separations reproduce to 0.01 mm on a clean `cf5b124` worktree, the full suite
passes on the committed tree, and the seven 463 corrections are in
`docs/qa/462-glb-flicker.md`. Eight documentation corrections are needed,
mostly in `docs/qa/464-residual-flicker.md` §3 (rows that the record says are
still at 0.00 mm or 0.75 mm are gone or moved 4 mm because `SLAB_LIFT` also
moved the runtime slabs that take part in those pairs) and one stale-credits
correction in `godot/ASSET_CREDITS.md`. No play value, collider, trigger or
interaction point moved.

## 1. Diff `dc87a36..cf5b124`

`git diff --name-status dc87a36 cf5b124` lists 21 files (805 insertions,
42 deletions). Every one is claimed or disclosed in the record:

| file | record claim |
|---|---|
| `docs/qa/462-glb-flicker.md` | §7, the seven 463 corrections |
| `docs/qa/464-residual-flicker.md` | the record itself |
| `godot/assets/models/falls-wheel.glb`, `quest/story_page.glb`, `storysong-stage.glb`, `peaks-puzzles.glb` | §1 (4 rebuilt GLBs) |
| `godot/tools/build_falls_wheel.py`, `build_quest_models.py`, `build_storysong_stage.py`, `src/world/puzzleArt.js` | §1 |
| `godot/world/adventure/counting_wheel.gd`, `island_quest.gd`, `island_runtime.gd`, `page_puff_story.gd`, `stage_dressing.gd`, `godot/world/fun_pass.gd`, `godot/world/ledge_shelf.gd`, `godot/world/wind_column.gd` | §1 (8 runtime files) |
| `godot/tools/qa/qa_458_flicker.gd` | §1, §4 |
| `godot/tools/qa/qa_464_closeups.gd` | §1, §6 |
| `godot/tools/qa/qa_464_closeups.gd.uid` | **not named** (companion `.uid`, 1 line; correction 8) |

No other file changed. `godot/tools/qa/run_suite.sh`, `island_hours_smoke.gd`
and `godot/ASSET_CREDITS.md` are unchanged (`ASSET_CREDITS.md` is stale, see
correction 7). No other quest GLB changed: only `quest/story_page.glb`.

## 2. Own full Windows suite on the committed tree

`qa.ps1 -Out godot/build/qa/465` from the clean `.worktrees/465` at `cf5b124`
(fresh output folder), own log `465-work/suite_runner.log`:

```
suite run 2026-12-20 02:25:58 UTC
commit=cf5b1240a4d57190f98960eb11eb1b3b14011b5e
tree=dirty
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Own count over the 91 per-entry logs: 4,455 `PASS` lines, 0 `FAIL` lines,
  matching `suite-summary.txt` (the same counts 464 reported). Run time
  17:58–18:26 PST, `runner_exit=0`.
- `tree=dirty` has the same cause the 463 audit recorded: the first Godot
  `--import` in a fresh worktree rewrote 1,019 tracked `.import` files
  (line-ending only; `git diff --numstat` was 0 lines and no non-`.import`
  file is modified; `git status --porcelain | grep -v '\.import$'` is empty).
  No tracked content changed during the run. This run does replace 464's
  dirty-tree run: it ran with the committed `cf5b124` content, and the
  printed commit is `cf5b124`.
- `flicker.log`: `QA qa_458_flicker: 63 check(s), 0 failure(s), 48 s`.
- `island_hours.log`: the 462 pin still holds — `The Cove stage batches
  exactly 419 authored source meshes (got 419)` and `All 459 authored stage
  meshes remain after batching (got 459)`; both PASS.
- `guard_fixture.log`: `QA qa_360_fixture_unguarded: 4 check(s), 2 failure(s),
  3 s`, the expected loud failure of its own crash fixture (separate from the
  suite pass count), same as 464.

## 3. Rebuilt GLBs (own parse of `dc87a36` and `cf5b124` blobs)

Script `465-work/glb_cmp.py` (GLB JSON + BIN accessors, world transforms).

| GLB | bytes old → new | sha256 new | nodes | meshes (mesh nodes) | tris | materials | animations | min y old → new |
|---|---|---:|---:|---:|---:|---:|---:|---|
| falls-wheel | 1,624,508 → 1,624,508 | `1db02e577f9b557da2813a41093e2f072453de8313f27b67e9d8925f2d45374a` | 12 | 11 (11) | 28,168 | 7 | 0 | 0.0 → 0.0 |
| peaks-puzzles | 831,016 → 831,236 | `4e8182cc6ba3f6dbd0be8bec041897148e13abed4069c45a4d5b2cda5864d555` | 211 | 169 (169) | 8,974 | 147 | 0 | −0.261937293253057 → −0.261937293251626 (float noise 1.4 nm) |
| quest/story_page | 159,396 → 160,684 | `acebe71260a04c8b41ed50512aa6cf74408c06e1edb1755e1a4fc4a86cd69a98` | 12 | 12 (12) | 2,580 | 3 | 0 | −0.070000000298 → −0.070000000298 |
| storysong-stage | 701,284 → 701,300 | `2b4d5c540f2dc358d460a14d61218c3456bd0ab4385579eb7c51b7b31dfe4973` | 12 | 11 (11) | 12,112 | 10 | 0 | 0.0 → 0.0 |

- All four sizes, SHA-256 values, node / mesh / triangle counts match the
  record and §1 of the record. Node-name sets, material-name lists and
  `extras` are identical old to new in all four. Skins and cameras are 0 in
  both. No mesh node, animation, skin, collider or interaction point exists
  or is lost in these files; the rebuilt models keep every node and every
  primitive.
- Only the record's attribute changes: `falls-wheel` 28,168 tris both; the
  divider thickness changed but triangle count did not; `peaks-puzzles`
  min/max y differ by 1.4 nm (float rounding of the re-export), no geometry
  was lowered.
- Credits: `godot/ASSET_CREDITS.md:535–536` still gives the old
  `falls-wheel.glb` SHA-256 (`0e269378…`) and `:561–563` still gives the old
  `storysong-stage.glb` size (701,284 B) and SHA-256 (`93158af0…`); it also
  says 14,804 triangles for `storysong-stage.glb` while the GLB carries
  12,112 (pre-existing). `peaks-puzzles.glb` and `quest/story_page.glb` have
  no hash/size entry (the quest GLBs are listed generically at line 522).
  464 did not update `ASSET_CREDITS.md` and does not claim to (correction 7).

## 4. Own scan on clean `cf5b124` (`dump_458_geometry.gd`, `zfight_scan_458.py`)

Own totals (before = record §2 `scan_before.txt` from `dc87a36`; after = my
run; the record's after column is 464's run):

| zone | tris | surfaces | cop pairs mine / record after | cop tri pairs mine / record | crossings mine / record |
|---|---:|---:|---:|---:|---:|
| meadow | 81,598 | 236 | 45 / 45 | 681 / 681 | 48 / 48 |
| grove | 333,462 | 865 | 192 / 192 | 2,831 / 2,799 | 197 / 198 |
| falls | 260,178 | 801 | 265 / 265 | 5,432 / 5,432 | 218 / 218 |
| peaks | 165,473 | 396 | 106 / 106 | 3,374 / 3,374 | 117 / 117 |
| words | 252,638 | 608 | 220 / 221 | 4,134 / 4,136 | 153 / 152 |
| cove | 214,639 | 415 | 118 / 118 | 2,390 / 2,390 | 121 / 120 |
| hollow | 323,226 | 393 | 93 / 93 | 3,094 / 3,094 | 99 / 99 |

Every printed coplanar row of my scan matches the record's `scan_after.txt`
row for row, node for node, to 0.01 mm (comparison `463-work/cmp_scan.py`:
only float rounding differences, e.g. grove 2.71 vs 2.72 cm², cove
5,776.02 vs 5,776.03 cm²). The small total differences in grove, words and
cove are run-to-run variance, the same class the 463 audit recorded. The
scanner prints all rows with maxsep ≤3 mm (the 70-row cap cuts rows above
3 mm), so no ≤0.05 mm row is hidden by the print cap.

Named separations from my scan (record value in brackets; all match to
0.01 mm unless marked):

| pair | own scan after |
|---|---|
| grove `PopPad0` vs `Walkable` | 3.98 mm, 13,408.56 cm², 73 tri |
| grove `QuestTarget` `@3228` vs `@3229` | **5.00 mm**, 1,019.99 cm², 4 tri (record §2 says "no row": correction 1) |
| falls `WindPerch` plinth vs box 2 | 5.00 mm, 148,995.99 cm², 4 |
| falls `WindPerch` box 2 vs body | 5.00 mm, 129,599.99 cm², 4 |
| falls `WindPerch` corner columns | no row ≤0.10 mm (no WindPerch row below 5.00 mm) |
| falls `WindColumn` body vs foot | 14.71 max / 4.00 min mm, 71,781.79 cm², 78 |
| falls `LedgeShelf` block vs lip | 5.00 mm, 32,300.00 cm², 4 |
| falls `LedgeShelf` block vs upright 0 | 10.00 max / 4.00 min mm, 14,626.40 cm², 8 |
| falls `LedgeShelf` other rows | no row ≤0.10 mm; next 10.00 mm 15,254.00 cm² |
| falls `CountingWheel` plaques, stems, channel posts | no row ≤0.10 mm (falls has no row ≤0.15 mm at all) |
| falls `Rotor_Mill_oak` vs `Rotor_Sawn_paddle` | no coplanar row; crossing 16 segments, 1.35 m, max 0.10 m |
| peaks `measure-bridge-static2` vs `static4` | 4.99 mm, 3,536.72 cm², 10 |
| peaks puzzle slab vs `measure-bridge-static3` | 3.03 mm, 4,762.74 cm² (20) and 3.03 mm, 3,164.50 cm² (14) |
| words `Stage_Stage_oak` vs `Stage_Story_gold` | no row; nearest Storysong rows 3.41 / 13.46 mm other materials |
| words `story_page` `cover_-1` vs `cover_1` (×3) | 2.00 mm, 298.83 cm², 4 each |
| words `story_page` `page_-1` vs `page_1` (×3) | 2.00 mm, 19.18 cm², 4 each |
| words `PagePuffStory` posts vs shelf | no row; nearest PagePuffStory row 2.50 mm, 27.35 cm², StoryCardStarry |
| words `Puzzle4Closed` vs `StaticBatch4` | **4.75 mm**, 22,539.77 cm², 8 (record §3 says 0.75 mm: correction 3) |
| grove `Puzzle1Closed` vs `StaticBatch1` | **3.66 mm**, 1,215.85 cm², 4 (was 0.34 mm; record §3 says unchanged/below 1 mm: correction 3) |
| peaks `Puzzle1Closed` vs `StaticBatch1` [peaks-lift] | **12.63 mm**, 1,218.16 cm², 4 (was 8.63 mm; correction 3) |
| falls `falls-puzzles` rows ≤0.05 mm | **none** (record §3 lists 872.44 … 21.90 cm² at 0.00 mm: correction 2) |

Before/after causes confirmed from the dumps: the generated runtime slabs
(`@Node3D@…/@MeshInstance3D@…` children of the puzzle groups) moved +4.000 mm
in y (`SLAB_LIFT`), e.g. falls `@MeshInstance3D@4498` y −1.02762 → −1.02362,
grove `@MeshInstance3D@2704`, words `@MeshInstance3D@6764`, peaks
`@MeshInstance3D@5697`. That is why the falls "puzzle-art internal" 0.00 mm
rows, the words 0.75 mm row and the grove 0.34 mm row now sit 4 mm apart.

## 5. Guard `godot/tools/qa/qa_458_flicker.gd`

Own headless runs (`--headless --audio-driver Dummy --script
res://tools/qa/qa_458_flicker.gd`):

- Fixed tree `cf5b124`: **63 check(s), 0 failure(s), exit 0**, 60 s
  (`465-work/probe_new.log`). `flicker.log` in the suite agrees.
- Old tree `dc87a36` with only the new guard (and its `.uid`) copied in:
  **63 check(s), 12 failure(s), exit 1**, 58 s (`465-work/probe_old.log`).
  The 12 failure lines are the 12 new checks: PopPad0 0.02 mm 639.30 cm²;
  QuestTarget 0.00 mm 163.76 cm²; WindPerch 0.00 mm 37,249.03 cm²;
  WindColumn 0.00 mm **4,402.01 cm²** (record §4: 4,130.53 cm²; node names
  `@MeshInstance3D@4728/@4733` in my run vs `@4810/@4815` in theirs; same
  spot, run difference); LedgeShelf 0.00 mm 6,381.79 cm²; CountingWheel
  0.00 mm 631.08 cm²; rotor oak/paddle 0.01 mm 57.32 cm²; peaks bridge
  0.00 mm 28.13 cm²; slab vs static3 0.97 mm 26.94 cm²; Storysong oak/gold
  0.01 mm 1,051.96 cm²; story_page page_±1 0.00 mm 7.17 cm²; PagePuffStory
  0.00 mm 72.00 cm².
- `git diff --numstat dc87a36 cf5b124 -- godot/tools/qa/qa_458_flicker.gd` is
  `215 1`: additions plus one refactor line, as the record states. The
  deleted line is inside `_coplanar_pair`, which now forwards to the new
  `_coplanar_pair_min(..., MIN_OVERLAP_M2)`, so all 51 original checks keep
  the same tolerance and overlap floor. No constant, tolerance, overlap floor
  or budget was changed in the existing checks. The new checks use the
  existing `COPLANAR_TOL_M` (0.5 mm) except two new checks with their own
  margins: PopPad0 vs Walkable 1 mm (0.01 m² floor) and peaks slab vs
  `measure-bridge-static3` 1.5 mm; CountingWheel 0.0025 m² and PagePuffStory
  0.004 m² floors are set only on the new checks. `run_suite.sh` and
  `island_hours_smoke.gd` are unchanged.

## 6. Close-up stills (464-work) and what a still can show

I viewed all 11 PNGs in `godot/build/qa/464-work/` as half-size copies in
`465-work/small/` (the originals are 1280×720 D3D12, free camera, warm 6,
captured on the fixed tree; there is no before still at the same camera):
`falls-countingwheel`, `falls-ledgeshelf`, `falls-rotor`, `falls-windcolumn`,
`falls-windperch`, `grove-poppad0`, `grove-questtarget`,
`peaks-measurebridge`, `words-pagepuffstory`, `words-storypage`,
`words-storysong`.

What the stills show: all 11 places read as closed, solid props. No gap,
seam, stepped lip or floating piece is visible at any of them:
- `grove-poppad0`: the round tan pad base meets the grass with no visible
  gap at this distance.
- `falls-countingwheel`: the three plaques 1/2/3 sit flush on the row; the
  sluice posts read as part of the trough frame.
- `falls-ledgeshelf`: the block, warm lip and uprights read as one stone
  piece; the 5 mm lowered block top is hidden under the lip.
- `falls-windperch`: plinth, body and corner columns read as one column,
  no seam on the faces.
- `falls-windcolumn`: the soft air column reads over the stone foot, no
  visible floating edge at the base.
- `falls-rotor`: the paddle/divider wheel reads solid; the 1 cm thinner
  divider is hidden between paddles.
- `grove-questtarget`: the cream sign reads flush under the wooden beam.
- `peaks-measurebridge`: the bridge and its stepped stage slabs read as
  separate levels, no coplanar face visible.
- `words-storysong`: the oak/gold trim reads as layered, no seam.
- `words-pagepuffstory`: the posts meet the shelf, no gap.
- `words-storypage`: **partly blocked** by a foreground plant and rock; the
  open page is visible only left of centre, so the 2 mm lower left half
  cannot be judged from this still.

What a still cannot show (and did not measure here):
- The 10 mm outward channel-post nudge and the 10 mm thicker plaque backs:
  without a matched before image there is no scale to read 10 mm on a
  ~6 m-wide frame; both are small changes to faces that are partly hidden
  (plaque backs are inside the row).
- The 4 mm PopPad0 lift and the 4 mm slab lift: 4 mm is below one pixel at
  this camera distance (the pad base is ~100 px wide, 4 mm ≈ 0.5 px); the
  whole-frame captures cannot show a 4 mm gap either way. No low grazing
  camera was shot.
- Flicker itself is temporal: a single frame cannot prove a coplanar pair is
  gone. The scan and guard numbers are the geometry evidence; the stills only
  show that nothing visibly broke in one frame at these cameras.
The 464 record's statement that the stills were not reviewed is now replaced
by this review; a before/after still pair at the same camera was not shot.

## 7. The seven 463 corrections and the remaining rows

All seven corrections are applied in `docs/qa/462-glb-flicker.md`:

1. §1 scan totals: lines 18–24 variance note, 28–34 table (meadow 44 → 47 /
   680 → 772, grove 325 → 188 / 14,703 → 2,742, peaks 490 → 107 / 73,819 →
   3,384, cove 229,147 → 215,635 / 414 → 418 / 131 → 121 / 6,326 → 2,498,
   hollow 169 → 93 / 8,833 → 3,095 / 102 → 102), 36–38 sentence. Present.
2. §6 fixed-stand spread note at lines 181–189 (463 pair grove
   439/779,783/554, falls 368/742,950/420, hollow 126/220,375/130; ±1–2
   draws / 1,632 primitives / 5 objects) and limits line 271–272. Present.
3. §3 residual list: lines 89–95 (`QuestTarget` 1,019.99 cm² at 0.00 mm,
   grove 2.71/1.89, CountingWheel 1,326.00, LedgeShelf 14,508, Rotor
   3,219.79 at 0.01) and "not a complete list" at line 90. Present.
4. §2 wishing lantern: line 77 (`Paper` vs `StaticBatch1` 14.60/8.99, 84 tri;
   `StaticBatch0` vs `StaticBatch1` 13.40 mm / 21.01 cm² / 16 tri); line 78
   (`Gilt lower rim` vs `Paper`, no `Foot` row). Present.
5. §2 `maxsep` labels: lines 71 and 77. Present.
6. §4 shadow rows: line 116 (meadow 0 shadow nodes), 125 and 131–135
   (positive gap above `Walkable`, 463 words 27.9 / 83.8, peaks 13.5 / 73.3);
   "no longer under any mesh" is gone. Present.
7. §6 stills note at lines 213–217 (audit looked at 2 of 18) and limits
   lines 275–276. Present.

Remaining rows at ≤0.05 mm in my scan (all rows are listed, the scanner
prints every row with maxsep ≤3 mm):

| zone | rows ≤0.05 mm (≥0.2 cm²) | record §3 |
|---|---|---|
| meadow | none | none |
| grove | 4 rows 0.00 mm: 2.71 / 2.71 / 1.89 / 1.89 cm² (2 tri each) at (−5.0, 1.21, 22.8) | named (as 2.72 / 1.89) |
| falls | none | lists `falls-puzzles` 0.00 mm rows — **not present** (correction 2) |
| peaks | 0.00 mm 149.69 cm² (6 tri, `peaks-memory3` vs `StaticBatch1`); 0.00 mm 33.08 cm² (4 tri, `@5994` vs `@5995`); 0.02 mm 108.26 cm² (4 tri, `Spire_Pattern_brass` vs `Spire_Peaks_stone`); 0.03 mm 10.48 cm² (5 tri, `Spire_Leaf_blue` vs `Spire_Pattern_brass`) | all named |
| words | 0.00 mm 149.68 cm² (6 tri, `words-animals` `@6349` vs `StaticBatch1`) | named |
| cove | none | none |
| hollow | none | none |

No row at 0.00–0.05 mm is left out of the record. The record instead
over-lists the `falls-puzzles` rows and the words 0.75 mm row, and lists a
`PagePuffStory` 37.71 cm² 0.00 mm pair "not in the scanner's ≥1 cm² list":
my scan has no such row (words has one row ≤0.05 mm, the 149.68 one), and
the scanner would print it if it were at 0.00–3 mm. The 37.71 cm² value is
only a guard-internal statement, not reproduced by the scan (correction 4).
Only `INSIDE GROUND` flag: words-library −18.9 mm (support
`story-tree-static26`), the same row class the 462/463 records report
(−14.9 mm in those runs, sample variation).

## 8. Smoke check: play-critical values

- Diff read in full. No `StaticBody3D`, `CollisionShape3D`, `Area3D`,
  collision size/position, trigger radius, interaction point, node position
  of a play object, quest position, save key or gameplay constant is changed.
  `fun_pass.gd` keeps `node.position = at` and the pad list/trigger unchanged;
  `ledge_shelf.gd` keeps the collision body and `height` (comment lines 39–40,
  body lines 121–123 untouched); `island_runtime.gd` changes only the three
  `Scenery.box/column` calls of the Falls `WindPerch` visual; the counting
  wheel trough box and `channel` node are untouched.
- Every changed literal is one of the offsets the record lists: plinth
  0.45 → 0.455 @ y 0.7725, body height ±0.005 / centre −0.0025, columns
  height +0.010 / centre −0.005; QuestTarget y 2.30 → 2.305; wheel stems
  height 0.76 → 0.67 @ y 0.465, plaques z-thickness 0.06 → 0.07 @ z 0.115,
  posts x 1.22 → 1.21 and 1.88 → 1.89; wind column body height −0.004 /
  centre +0.004 + half; ledge block centre −0.005, uprights and chunks as
  listed, moss z −0.1 → −0.096; PopPad0 column height 0.10 → 0.096 @ y 0.052;
  PagePuffStory posts height 0.86 → 0.87 @ y 0.465; `SLAB_LIFT := 0.004`;
  builder edits (`PaddleDivider` 0.58 → 0.57, `PostCap` z 4.00 → 4.006,
  `story_page` left half dz −0.002, peaks rim 0.4 + (i%2)*0.115 at
  0.26 + (i%2)*0.0025). The record's values match the diff.
- Small visible face motions follow from the offsets, and the record's
  blanket sentence "visible outer faces … unchanged" (§1 line 16) is not
  exact: the Grove sign board's bottom edge rises 5 mm (2.20 → 2.205), the
  LedgeShelf upright 2 (0.58 wide) moves +4 mm in x (0.64 → 0.644), so its
  outer face moves 4 mm, and the thicker plaques/posts and lifts move small
  visible faces by 4–10 mm. Also `ledge_shelf.gd`'s new comment says upright 2
  is "4 mm narrower"; the code keeps width 0.58 and shifts x. None of these
  is a play value (correction 6).
- Nothing else: no changed position, size, collider, trigger or interaction
  value outside the offsets above.

## 9. Corrections

1. `docs/qa/464-residual-flicker.md:123`: the grove `QuestTarget` unnamed pair
   after is not "no row". Both the record's own `scan_after.txt` (line 259)
   and my scan show it as a row: **5.00 mm, 1,019.99 cm², 4 tri** at
   (−0.04, 2.34, 18.13). Change the after cell to "5.00 mm, 1,019.99 cm², 4".
2. `docs/qa/464-residual-flicker.md:166–171` (§3): the falls `falls-puzzles`
   internal-pairs bullet is false for the after scan. Neither the record's
   `scan_after.txt` nor my clean scan has any falls row ≤0.15 mm; those
   rows existed only in `scan_before.txt`. They were generated runtime slabs
   vs authored puzzle art (`@MeshInstance3D@4498`, `@4502`, `@4497`,
   `@4501`, `@4209`, `@4213`, `@4105`, `@4438`), and `SLAB_LIFT` moved them
   +4.000 mm, so the rows are now 4.00 mm. Remove the bullet or rewrite it
   as fixed by the slab lift.
3. `docs/qa/464-residual-flicker.md:173–175` (§3): the words `Puzzle4Closed`
   vs `StaticBatch4` row is **4.75 mm** after (not 0.75 mm), and the
   grove/peaks rows are not unchanged or below 1 mm: grove `Puzzle1Closed`
   vs `StaticBatch1` went 0.34 → 3.66 mm, peaks `Puzzle1Closed` vs
   `StaticBatch1` [peaks-lift] went 8.63 → 12.63 mm (and the peaks rows
   3.03 → 7.03, 9.0 → 13.0 mm). Cause: the generated slabs in those pairs
   (`@MeshInstance3D@2704`, `@6764`, `@5697`) moved +4.000 mm. Reword to the
   measured 3.66–12.63 mm and name `SLAB_LIFT`.
4. `docs/qa/464-residual-flicker.md:336–338` (§9 limits), `:351` (§10
   handoff) and `:180–182` (also §3): the "falls puzzle art internals" and
   "stage art >0.5 mm" rows left are not what the scan shows (see 2 and 3);
   and the `PagePuffStory` 37.71 cm² 0.00 mm "deeper pair" is not in my scan
   (all rows with maxsep ≤3 mm are printed), so state it as a guard-only
   measurement or re-measure it.
5. `docs/qa/464-residual-flicker.md:16–18` (§1 blanket sentence): "visible
   outer faces … unchanged" is not exact: the Grove `QuestTarget` sign board
   bottom edge rises 5 mm (2.20 → 2.205) and LedgeShelf upright 2 shifts
   +4 mm in x (0.64 → 0.644, width stays 0.58), so its outer face moves 4 mm
   (the same bullet's numbers at :47–49 are right; the code comment at
   `godot/world/ledge_shelf.gd:52–53` says "4 mm narrower", which the code
   does not do). Say "visible faces move by at most 4–10 mm on hidden or
   foot edges" instead of "unchanged".
6. `docs/qa/464-residual-flicker.md:10–11` (§tooling) and §1: the commit
   also adds `godot/tools/qa/qa_464_closeups.gd.uid` (1 line, companion
   `.uid`); the record names only the `.gd`. Add the `.uid`.
7. `godot/ASSET_CREDITS.md:535–536` and `:561–563`: stale values for two
   rebuilt GLBs. `falls-wheel.glb` SHA-256 should be
   `1db02e577f9b557da2813a41093e2f072453de8313f27b67e9d8925f2d45374a`
   (bytes unchanged 1,624,508); `storysong-stage.glb` should be 701,300 B
   and SHA-256 `2b4d5c540f2dc358d460a14d61218c3456bd0ab4385579eb7c51b7b31dfe4973`
   (and its 14,804 triangles at :561 is not the GLB's 12,112). Add
   `peaks-puzzles.glb` (831,236 B, SHA-256 `4e8182cc…`) and
   `quest/story_page.glb` (160,684 B, SHA-256 `acebe712…`) or note they have
   no hash entry. The 464 record does not claim this update; add it.
8. `docs/qa/464-residual-flicker.md:214` (§4): the old-tree guard failure
   for WindColumn measured **4,402.01 cm²** in my run (node
   `@MeshInstance3D@4728` and `@4733`), not 4,130.53 cm²
   (`@4810`/`@4815`). The check, the 0.00 mm separation and the 12 failures
   reproduce; update the area or note the run spread.

## 10. Not proven / limits

- No frame-time, FPS or live flicker observation; a still cannot prove
  flicker is gone, and the 11 stills are single after-fix frames with no
  before pair.
- Fixed-stand views (`qa_454_views.gd`) were not re-run by me; the record's
  §5 fixed-stand counts are only claimed (its own before/after logs are
  archived in `464-work/`). I did not re-measure the close-ups with
  `qa_464_closeups.gd` either.
- Scan totals differ between runs (grove, words, cove here by 1–32 tri
  pairs); rows and named separations match to 0.01 mm.
- The guard old-tree WindColumn area and node names differ slightly between
  runs (correction 8). The PagePuffStory 37.71 cm² guard-only pair was not
  re-measured with a custom probe.
- Credits were not updated (correction 7). No export or packaged-build check
  was made. MultiMesh scatter instances are not tested by the scanner, and
  invisible nodes are skipped (scanner CANNOT READ lines).
- What a still can and cannot show is stated in §6; the words-storypage
  close-up is partly blocked.
