# Piece 462 — remaining GLB/runtime flicker pairs and doc corrections

Branch `godot-development`. Base HEAD = origin = `88af11c` (461 audit docs),
clean tree at start. Code commits `5c4b2a0` and `327fdaf` (test pin
re-baseline); this record is a docs-only commit on top. No export.

Tooling: `godot/tools/dump_458_geometry.gd`, `godot/tools/zfight_scan_458.py`
(scan tolerance: ≤15 mm separation, ≥0.2 cm² overlap, |nA·nB| ≥ 0.995) and the
guard `godot/tools/qa/qa_458_flicker.gd` (extended 19 → 51 checks). Evidence is
under `godot/build/qa/462-work/` (git-ignored): `scan_before.txt`,
`scan_after.txt`, `probe_new.log`, `probe_old.log`, `views_before.log`,
`views_after.log`, `closeups.log`, 18 close-up PNGs, `before/` and `after/`
(20 stills each), `glb_pair_probe.py`; the full suite is in `godot/build/qa/462`.

## 1. Scan before and after (measured)

Before = clean HEAD `88af11c`; after = fixed tree (`5c4b2a0`). Coplanar pair
count / triangle-pair count are the scanner summary lines. The 462 after
values below are from the archived `462-work/scan_after.txt`. **Scan totals
vary between runs** (the 463 audit re-ran the scan on the same tree and got
cove 215,635 tris / 418 surfaces / 121 pairs / 2,498 tri pairs, meadow 47
pairs / 772 tri pairs, grove 188 / 2,742, hollow 93 / 3,095, peaks 107 /
3,384, crossings 200 / 102); the named pair separations match between runs to
0.01 mm (463 audit §2).

| zone | tris before → after | surfaces before → after | coplanar pairs before → after | coplanar tri pairs before → after | crossing node pairs before → after |
|---|---:|---:|---:|---:|---:|
| meadow | 81,598 → 81,598 | 236 → 236 | 44 → 47 | 680 → 772 | 48 → 48 |
| grove | 346,782 → 333,462 | 901 → 865 | 325 → 188 | 14,703 → 2,742 | 204 → 200 |
| falls | 292,428 → 260,178 | 888 → 801 | 746 → 281 | 81,212 → 5,629 | 216 → 216 |
| peaks | 180,293 → 165,473 | 436 → 396 | 490 → 107 | 73,819 → 3,384 | 121 → 118 |
| words | 260,138 → 252,638 | 628 → 608 | 555 → 225 | 51,206 → 4,450 | 145 → 148 |
| cove | 229,147 → 215,635 | 414 → 418 | 131 → 121 | 6,326 → 2,498 | 123 → 122 |
| hollow | 328,926 → 323,226 | 407 → 393 | 169 → 93 | 8,833 → 3,095 | 102 → 102 |

After-column numbers for meadow, grove, peaks, cove and hollow are the 463
audit's scan (falling in line with the run-to-run variance noted above);
falls and words agree between the 462 run and the audit.

Triangle count drops in grove/falls/peaks/words/cove/hollow because the hidden
authored plates and replaced slabs are no longer counted/built (cove also
loses 1,428 tris / 4 surfaces from the merged plate slabs); falls and peaks
also lose the old stacked plate copies. Meadow is unchanged (no listed pair is
in meadow).

## 2. Pairs fixed (measured before → after)

Source fixes (all keep silhouette, colour, texture, collider, interaction point
and gameplay position; no play object moved):

- Puzzle stage plates (runtime slabs, NOT authored GLB meshes): `StageDressing._replace_plates` now skips already-made slabs, clusters stacked plates across parents within one stage root, stands one slab per cluster (union box, clamped radius, height ≥ 0.18 m), and separates overlapping slabs by 4 mm in height/planes and 1.5 % radius. `Scenery.stone_slab` sets `body.cap_bottom = false` (the hidden interior bottom cap shared the foot's base plane; 30 tri pairs, 33 m² per slab).
- Title panels: `island_runtime.gd` gives `TitleFrame` layers `QuadMesh.center_offset.z` −0.02 and +0.01, `TitlePlate` +0.04 → 30 mm frame-to-frame, 30/60 mm plate-to-frame.
- Island arch: `island_runtime.gd` lifts the arch root 4 mm above Walkable; `build_w09_setpieces.py` moves `MoonButtress` depth 0.38 → 0.384, `ArchStone` alternate depth ±0.004, `ArchKeystone` y 4.92 → 4.926, `ArchLampChain` y 3.18 → 3.184, `ArchMoss` y 1.20 → 1.204 (rebuilt with Blender 4.5.3).
- Cove lighthouse: `build_cove_lighthouse.py` widens `DoorLintel` 0.70 → 0.74 and moves the window rear/glass/frames +4 mm in z (sill unchanged). Rebuilt.
- Wishing lantern: `build_wishing_lantern.py` adds lathe `cap_bottom`/`cap_top`; `Foot` no longer builds the top cap under the gilt rim. Rebuilt.
- Treasure chest: `build_quest_models.py` moves lock z 0.34 → 0.346. Rebuilt.
- Cove SortingHollow: `lesson_station.gd` sets `fixture.position = Vector3(0, 0.004, 2.55)` (base 4 mm above the lesson plane).

Measured scan rows (separation / area / tri pairs) before → after:

| pair (zone) | before | after |
|---|---|---|
| Grove puzzle slabs (stacked plates, Puzzle0Closed etc.) | 956,511.3 cm² at 0.00 mm (60 tri); 663,343.3 at 0.00; 540,961.0 at 0.00; 498,451.5 at 0.00 (×2) | no slab row; guard "puzzle stage slabs" passes |
| Falls puzzle slabs | 875,475.5 cm² at 0.00 (60); 774,797.5 at 0.00; 616,953.3 at 0.00 (×4) | gone |
| Peaks puzzle slabs | 663,343.3 at 0.00; 419,918.3 at 0.00; 418,815.6 at 0.00; 385,904.6 at 0.00 (×2) | gone |
| Words puzzle slabs | 1,167,666.6 cm² at 2.00 mm; 1,121,840.6 at 2.00; 779,353.4 at 0.00; 582,019.7 at 2.00/0.00 | gone |
| Cove puzzle slabs (`StaticBatch3` vs `StaticBatch4`, Puzzle1Closed) | 205,497.0 cm² at 0.00 (150) | gone; only stage `Mesh4` vs `StaticBatch11` 1.93 cm² at 1.95 mm remains |
| Hollow puzzle slabs | 888,049.5 at 0.00; 502,241.9 at 0.00; 472,056.0 at 0.00; 462,775.3 at 0.00 (×2) | gone |
| Title panels (6 zones: grove, falls, peaks, words, cove, hollow) | frame vs unnamed frame 729,071.9 cm² at 0.00 (4 tri); frame vs plate and unnamed vs plate 673,712.0 cm² at 10.00 (4 tri each) | no TitleFrame/TitlePlate row in any zone; offsets −20/+10/+40 mm |
| IslandArch vs Walkable (cove) | 22,594.6 cm² at 0.19 mm (25) | 4.19 mm (cove), 4.15 (grove), 4.14 (peaks), 4.08 (words), 4.43/4.21 min (hollow) |
| IslandArch vs IslandArch (self) | 1,033.0 cm² at 0.07 mm (25) in cove and hollow | 5.95 maxsep / 3.96 min mm in grove, cove, hollow |
| Lighthouse_Cove_stone vs Lighthouse_Wet_slate (cove) | 142,314.2 cm², min 0.05 mm (152 tri) | 142,005.1 cm², min 5.48 mm (135 tri) |
| Lighthouse_Cove_stone vs Lighthouse_Warm_window (cove) | 2,169.1 cm² at 0.01 mm (24) | 2,169.1 cm², min 5.42 mm (24) |
| Lighthouse_Cove_stone vs Lighthouse_Tide_door | 6.69 mm (4) | 6.69 mm (unchanged, > 0.5 mm) |
| treasure_chest body vs lock (cove) | 635.03 cm² at 0.00 (2) | 10.80 mm (2) |
| SortingHollow base vs StaticBatch1 (cove, 6 lessons) | 1,743.4 cm² at 0.00 (15) each | 4.00 mm (15) each |
| Wishing lantern StaticBatch0 vs StaticBatch1 (hollow) | 6,786.9 cm² at 0.00 (58) and 4,167.2 at 0.00 (58) | no 0.5 mm row; the nearest row is 14.60 mm maxsep / 8.99 mm min over 84 tri pairs, and that row is `Paper` vs `StaticBatch1` (audit §2); the nearest `StaticBatch0` vs `StaticBatch1` row is 13.40 mm over 21.01 cm² (16 tri) |
| wishing_lantern Foot vs Gilt lower rim (hollow) | 489.9 cm² at 0.00 (58) | no `Foot` row remains; the 14.40 mm row is `Gilt lower rim` vs `Paper` (audit §2) |
| MoonObservatory self (MoonStoneDark vs MoonStone) | 5,541.7 cm² at 0.06 mm (15) | 5,541.7 cm², min 5.34 mm (15) |

Cove lighthouse stone/slate still appears in the scanner 15 mm window at
5.48 mm minimum; it is no longer within the 0.5 mm coplanar tolerance and the
guard passes. Self pairs inside SortingHollow children (ring vs ring, 12,440 cm²
at 5.00 mm) remain near-coplanar within 15 mm but not within 0.5 mm.

## 3. Pairs left, with measured reason (per zone)

Scanner lists rows ≤15 mm; guard checks ≤0.5 mm for the pairs above. Top
remaining rows in `scan_after.txt` (all outside the 462 target list).
**This list is what the scan found, not a complete list**: the 463 audit found
rows it missed, e.g. grove `QuestTarget` unnamed pair 1,019.99 cm² at 0.00 mm
(4 tri) at (−0.04, 2.34, 18.13), grove 2.71 and 1.89 cm² pairs, falls
CountingWheel 3 pairs at 1,326.00 cm² / 0.00 mm, falls LedgeShelf 14,508 cm² at
0.00 mm, falls `Rotor_Mill_oak` vs `Rotor_Sawn_paddle` 3,219.79 cm² at 0.01 mm:

- meadow: `Scarf fold 0/2` 23.2 cm² at 2.52 mm; `Scarf fold 0/knot` 1.2 cm² at 1.99; `Satchel/clasp` 2.5 cm² at 2.16; `ZoneLantern` pair 6,988.4 cm² at 8.00 mm. Reason: honey_sculpt statue folds and a translucent lantern shell; separations ≥1.99 mm, not coplanar; no target pair.
- grove: `FunPass/PopPad0` vs `Walkable` 13,408.6 cm² at 0.02 mm (73 tri); prop vs Walkable 8,569.9 at 2.33/1.62 min; `Oddities` vs Walkable 2,545.6 at 1.86/1.21; `BreakPot2` vs Walkable 2,352.0 at 2.99/1.45; `grove-puzzles/Puzzle1Closed` art vs `StaticBatch1` [grove-sounds] 1,215.8 cm² at 0.34 mm (4) and vs `StaticBatch2` 65.0 cm² at 2.03. Reason: bouncy pads, oddities and pots sit on the terrain shader mesh; the 0.02 mm pad row is a play prop base on Walkable not in 462's target list and left untouched to avoid moving play; the puzzle art rows are authored stage pieces (no `stage_slab` meta) at 0.34 mm; left for a later piece.
- falls: `WindPerch` 3 mesh children 148,996.0 cm² and 129,600.0 cm² at 0.00 mm (4 tri each); `WindColumn` two children 69,742.5 cm² at 0.00 (28); `LedgeShelf` 32,300.0 cm² at 0.00 (4); `falls-puzzles/Puzzle5Closed` Mesh977 vs `StaticBatch0` [falls-cairn] 19,670.9 cm² at 1.13 mm (12); authored puzzle art internal pairs at 0.00 mm, largest 872.4 cm² (6 tri), 612.7 (5), 602.8 (5), 429.7 (5). Reason: WindPerch/WindColumn/LedgeShelf are authored overlaps not in 462's list (layout/collision carrying play); Puzzle5Closed vs cairn is 1.13 mm; puzzle art internals are authored stage parts (not slabs); left with measured separations.
- peaks: `peaks-puzzles/Puzzle0Closed` art vs `measure-bridge-static3` 4,762.7 cm² at 0.97 mm (20) and 3,164.5 at 0.97 (14); `measure-bridge-static2` vs `measure-bridge-static4` 3,536.7 cm² at 0.00 mm (10); `Oddities` vs Walkable 1,955.4 at 1.21/0.76 and 1,955.4 at 0.29/0.07; puzzle art vs `measure-bridge-static4` 13.00 mm and 9.00 mm rows. Reason: bridge deck panels are two authored deck copies at the same height (not in 462's list); puzzle art vs bridge deck at 0.97 mm; oddities/pots on terrain; left (0.00 mm bridge row is the next candidate outside this piece's target list).
- words: `words-puzzles/Puzzle4Closed` mesh vs `StaticBatch4` [words-library] 22,539.8 cm² at 0.75 mm (8); `PopPad1` vs Walkable 13,408.6 at 2.10/0.44; `StorysongStage` Stage_Stage_oak vs Stage_Story_gold 4,232.0 at 0.01 mm (8); `BreakPot2` vs Walkable 2,352.0 at 0.62/0.39; `story_page` cover_-1 vs cover_1 298.8 cm² at 0.00 (4); Puzzle2Closed vs rhythm-glade-static 582,019.8 cm² at 10.04 mm (54); Puzzle1Closed art pairs 10,891.0/7,177.4 cm² at 4.00 mm. Reason: puzzle4 stage art against library batch 0.75 mm; pop pad on terrain; two stage trim boards 0.01 mm; page cover faces 0.00 mm small area (authored page prop, not in 462 list); other puzzle art separations 4–10 mm; left with measured separations.
- cove: `Mesh4` vs `cove-puzzles/Puzzle0Closed` StaticBatch11 1.9 cm² at 1.95 mm; `Scarf fold` 32.2 cm² at 2.52; `Satchel` 2.8 cm² at 2.16; `sky-static` vs `sky-static6` 1,088,120.3 cm² at 13.49 mm (199, sky dome shells); `SortingHollow` child ring pairs 12,440.3 cm² at 5.00 mm (14 each) and base vs StaticBatch1 4.00 mm. Reason: sky shells 13.49 mm; ring/base separations 4–5 mm > 0.5 mm; none within 0.5 mm of a target pair.
- hollow: `StaticBatch26` vs Walkable 790.8 cm² at 1.05/0.17 min (18); puzzle art vs `StaticBatch2` [hollow-moon-word] 65.0 cm² at 2.35 (8) and 6.35 mm; Puzzle0Closed art pairs 29,902.9 cm² at 8.31 mm (119) and 28,063.2 at 4.00 mm (119); `Scarf fold` 37.2 at 2.52. Reason: batched static vs terrain 1.05 mm (0.17 min); stage art vs moon-word batch 2.35 mm; stage art internals 4–8 mm; statue; left with measured separations.

Also left: non-target crossing node pairs (48/198/216/118/148/122/98 before/after) such as WindPerch, scaffold poles and terrain shader; 458's crossing-card estimate class is unchanged in kind (the scan's crossing node count shifted with object/slab counts and batching, e.g. words 145 → 148 and falls 216 → 216; it was not a target of 462).

## 4. Contact shadows

Rule change: shadow conform clearance in `island_runtime.gd` 0.004 → 0.010 m
(+6 mm) and the blob shadow quad `render_style.gd` 0.018 → 0.022 m (+4 mm).
Measured shadow gap minima (mm, scan gap_min; support = mesh above the shadow
at that point):

| zone / shadow (458 item) | before | after |
|---|---:|---:|
| words-library `story-tree-static26` (458: −40.3 mm) | −40.3 INSIDE GROUND | −14.9 (still under tree batch, ≥14.9 mm above shadow) |
| meadow | meadow scan reports 0 shadow nodes before and after (only one visible meadow shadow exists) | no meadow shadow row |
| cove-tide `StaticBatch1` (458: −1.5 mm) | −1.5 INSIDE GROUND | +4.5 |
| words rhythm / story supports | 147.1 / 266.4 | 153.1 / 272.4 |
| peaks Spire_Peaks_stone / bridge mesh | 2.1 / 19.8 | 8.1 / 24.5 |
| cove Lighthouse_Cove_stone / cove-match | 3.6 / 7,093.9 | 9.6 / 7,099.9 |
| hollow three StaticBatch0 supports | 4.0 / 4.0 / 4.0 | 10.0 / 10.0 / 10.0 |
| grove GroveStorybookShrine | 3.3 | 9.3 |
| falls painting wheel / rotor / twenty / steps / add | 3.0 / 5.8 / 20.7 / 34.5 / 21,860.6 | 7.0 / 11.6 / 26.7 / 40.5 / 21,866.6 |
| cove Friend2 ContactShadow (animated friend body) | −8.1 INSIDE in an earlier after-run (support=Walkable, friend mesh −8.1 mm above shadow); +56.1 mm in the final after-run (support=Walkable) | final scan cove inside = 0 |
| all other Friend contact shadows (Walkable support) | positive gap above `support=Walkable` before (463 audit: words Friend1 27.9, Friend0 83.8; peaks Friend1 13.5, Friend0 73.3 mm) | +6 mm higher (positive gap above Walkable, not listed as INSIDE) |

The 9 from 458: words-library fixed from −40.3 to −14.9 mm (still 14.9 mm
under the tree batch, not coplanar; hidden under the tree mesh, seam not
possible at that depth gap; left with this measured reason); cove-tide fixed
from −1.5 to +4.5 mm; the other seven (3 words friend shadows, 2 hollow friend
shadows, meadow friend, peaks Friend1) sit over `support=Walkable` with
positive gaps in the current scan (inside = 0 in their zones except the two
listed; the meadow scan has 0 shadow nodes, and those friend shadows sit over
Walkable with positive gaps; words/peaks friend gaps in the 463 audit are
27.9 / 83.8 and 13.5 / 73.3 mm); grooves/falls/peaks support gaps rose by +6 mm
each. The only remaining `INSIDE GROUND`
flag in the final `scan_after.txt` is words-library at −14.9 mm (under tree
batch, reason above). cove Friend2 was flagged at −8.1 mm in an intermediate
after-run while the animated friend body was over its shadow (support=Walkable,
body ≥8 mm above the shadow, not coplanar) and reads +56.1 mm in the final
after-run; the flag is friend-animation-phase dependent and the final summary
is inside = 1 (words), 0 everywhere else.

## 5. Guard: `godot/tools/qa/qa_458_flicker.gd`

Extended from 19 to 51 checks (all 19 original checks untouched, no budget
changed). New per-zone checks: puzzle slab top-plane/disc overlap; title layer
depth separation ≥15 mm; arch root lift ≥3 mm plus ArchStone self/ArchMoss/
ArchCopper/ArchWoodLight/ArchLantern surface coplanar pairs ≤0.5 mm; chest body
vs lock; cove lighthouse stone/slate/window surface pairs; cove SortingHollow
fixture base ≥3 mm and base-vs-StaticBatch1 pair; hollow MoonStoneDark vs
MoonStone; hollow wishing lantern visible child mesh pairs. Failure lines name
both objects.

- Fixed tree (`5c4b2a0`): `51 check(s), 0 failure(s)`, exit 0, 52 s
  (`godot/build/qa/462-work/probe_new.log`).
- Pre-fix tree (worktree at `88af11c` with the new guard copied in):
  `51 check(s), 22 failure(s)`, exit 1, 32 s (`probe_old.log`): 5 puzzle-slab
  zone checks (grove/falls/peaks/words/hollow; cove slabs pass in the old tree
  because they were already merged into StaticBatch and handled by the cove
  lighthouse/chest/sorting/arch checks), 6 title checks (grove/falls/peaks/
  words/cove/hollow), 7 arch checks, 1 cove chest, 1 cove lighthouse, 1 cove
  SortingHollow, 1 hollow wishing lantern. Example lines: `zone grove title
  layers clear in depth: TitleFrame (0.0 mm) and TitlePlate (0.0 mm) quad
  planes 0.00 mm apart in depth`; `zone cove treasure chest body and lock
  clear: treasure_chest body vs lock: coplanar faces 0.00 mm apart over
  317.51 cm2 at (-0.10, 1.27, 17.03)`; `zone cove lighthouse stone/slate/window
  faces clear: Lighthouse_Cove_stone vs Lighthouse_Wet_slate: coplanar faces
  0.08 mm apart over 5.42 cm2 at (-0.54, 4.37, 14.91)`; `zone hollow wishing
  lantern faces clear: wishing_lantern Foot vs Gilt lower rim: coplanar faces
  0.00 mm apart over 0.29 cm2`; all 22 failure lines are in `probe_old.log`.
- The guard's puzzle-slab check reads only the meta `stage_slab` slabs on the
  fixed tree (including their hidden originals after static batching) and uses
  true disc centre/radius for CylinderMesh slabs, so authored round stage art
  and two non-overlapping slabs under rotated stage parents are not reported.

## 6. Fixed-stand draws / primitives / objects and stills

`qa_454_views.gd` run in the fixed tree (`after/`) and in the pre-fix worktree
(`before/`): AMD Radeon Graphics, D3D12 API 12_0, window 1280×720, warm = 12
frames per read, forward_plus, engine capture (`STARLIGHT_QA_GRABBER=0`).
The 462 after column does not reproduce exactly for grove, falls and hollow;
the 463 audit's own pair (old worktree and clean `b852fc3`, fresh `.godot`
import for both) gives grove 488 / 802,010 / 602 → **439 / 779,783 / 554**,
falls 427 / 770,244 / 479 → **368 / 742,950 / 420**, hollow 125 / 220,383 /
129 → **126 / 220,375 / 130** (measured spread ±1–2 draws, up to 1,632
primitives, 5 objects). The table below is the 462 run; treat the after values
for those three zones as one run among runs, not as exact repeats:
`CACHE221` zone cache log shows fresh caches per run (miss on each zone first
load, keep cached=3 alive=2; `CACHE234 drop cached=2 mem_mb=370.8 after /
372.9 before`) and the main tree used the warm `.godot` import cache while the
old worktree was freshly imported at 21:55 UTC. Stand coordinates are identical
before/after in all 7 zones (from `V454_FIXED`), e.g. meadow (21.35, 9.00)
look (21.00, 6.00); grove (−15.65, 31.00) look (−16.00, 28.00); falls
(−17.65, 33.00) look (−18.00, 30.00); peaks (−15.65, 32.50) look (−16.00,
29.50); words (−37.65, −17.00) look (−38.00, −20.00); cove (−25.65, 9.00) look
(−26.00, 6.00); hollow (−14.65, −1.00) look (−15.00, −4.00). Camera settle
drift: 11 of 20 per-Puff camera positions differ by 0.001–0.007 m between runs
(camera follow smoothing, warm 12); the 9 others are bit-identical. Draws /
primitives / objects at the fixed stand (before → after):

| zone | draws | primitives | objects |
|---|---:|---:|---:|
| meadow | 472 → 472 | 704,742 → 704,742 | 544 → 544 |
| grove | 486 → 437 | 800,762 → 778,151 | 598 → 549 |
| words | 91 → 91 | 705,028 → 705,028 | 107 → 107 |
| cove | 139 → 137 | 709,602 → 707,718 | 151 → 149 |
| falls | 426 → 369 | 769,956 → 743,238 | 478 → 421 |
| peaks | 331 → 299 | 776,410 → 761,338 | 395 → 363 |
| hollow | 125 → 125 | 220,383 → 220,375 | 129 → 129 |

Close-up stills of every fixed place (`qa_462_closeups.gd`, windowed D3D12
1280×720, AMD Radeon Graphics, warm=6 per shot, HUD hidden, free camera; not in
the suite): 18 PNGs in `godot/build/qa/462-work/`. **Of these 18 stills the 463
audit looked at 2 only: `462-work/title-grove.png` and `462-work/slab-grove.png`.
The other 16 were not reviewed by the audit; do not read all 18 as reviewed.**
`slab-grove.png`, `slab-falls.png`, `slab-peaks.png`, `slab-words.png`,
`slab-cove.png`, `slab-hollow.png`; `title-grove.png`, `title-falls.png`,
`title-peaks.png`, `title-words.png`, `title-cove.png`, `title-hollow.png`;
`cove-lighthouse.png`, `cove-arch.png`, `cove-chest.png`, `cove-sorting.png`,
`hollow-wishing.png`, `hollow-observatory.png`. Same-named stills for the 20
Puff views are in `before/` and `after/`.

## 7. Part B doc corrections (text only)

All seven applied: `docs/qa/460-zone-puffs-3.md` line 28 `check_pack.ps1`
line 5; line 55 hollow builder size 5,416 B; line 143 table header "State"
column; lines 152–157 unchanged-zone / audit variance note (Hollow 125 /
220,383 / 129, delta −15 / −1,058 / −15); camera non-determinism wording at
lines 158–161, 222–223, 229–230; line 228 "all seven zone builder scripts".
`godot/ASSET_CREDITS.md` hollow builder size 5,416 B (also updated hashes for
the rebuilt observatory, island-arch, wishing lantern and cove lighthouse
GLBs) — text only.

## 8. Full Windows suite

Runner: `qa.ps1 -Out build/qa/462` (fresh directory), tree at `327fdaf`.

- Run 1 (`22:29–22:56 UTC`): `entries=91 pass-lines=4441 fail-lines=2
exit=1 verdict=SUITE FAILED: 1 script(s)`. The only failure was
`island_hours_smoke` (2 checks): `The Cove stage batches exactly 495 authored
source meshes (got 419)` and `All 573 authored stage meshes remain after
batching (got 459)`. Cause: clustering the stacked replacement plate slabs in
`StageDressing` creates 76 fewer slab meshes in the Cove stage. The test pins
exact counts (not a ceiling/budget, comment at `island_hours_smoke.gd:656`
says it still names one exact count). The pin was re-baselined in `327fdaf` to
the measured 419 sources / 459 authored meshes and the comment records the old
495 / 573. Run 1 summary and log are kept in
`godot/build/qa/462-work/suite_run1_failed_island_hours.txt` and `suite_run1.log`.
- Run 2 (fresh `godot/build/qa/462`, started 22:58 UTC): still running when
  the piece 462 turn ended; at 23:21 UTC it had 76 entries and no summary. In
  piece 462b the old run was stopped and its directory replaced; it never
  wrote a summary and no result from run 2 is used.
- Final run (fresh `godot/build/qa/462`, started 23:23 UTC, log
  `godot/build/qa/462-work/suite_final.log`): `entries=91 pass-lines=4443
  fail-lines=0 exit=0 verdict=SUITE PASSED`, commit `327fdaf`, `tree=dirty`
  only because this record file was untracked while the suite ran (no tracked
  file changed during the run). All 91 entries passed, including `flicker
  (0 failures)` and `island_hours (0 failures)`; `guard_fixture` passed as
  the expected loud crash (exit=1, failures=2). Summary file:
  `godot/build/qa/462/suite-summary.txt`.

## 9. Not proven / limits

- No frame-time or FPS measurement was made; no frame-time claim is made.
- The flicker itself is a temporal effect; the scanner and guard measure
  geometry separations and areas, and the close-ups are single frames. No live
  playthrough or side-by-side motion review was done in this piece.
- The 20-Puff view camera is not bit-identical on 11 of 20 shots (0.001–0.007 m
  drift measured); stands and look targets are identical.
- Fixed-stand draws/primitives/objects repeat within a spread (463 audit §5),
  not to the exact count; the after column of §6 is one run.
- Scan totals vary between runs (this text now carries the 463 audit totals for
  cove, meadow, grove, peaks and hollow); named separations match to 0.01 mm.
- Of the 18 close-up stills only 2 were looked at by the 463 audit
  (`title-grove.png`, `slab-grove.png`); the other 16 are unreviewed stills.
- The old-tree guard uses `88af11c` in a temporary worktree; the old tree still
  passes the MoonObservatory surface check and the cove puzzle-slab check
  because those old overlaps were single-surface/merged (caught instead by the
  lighthouse/chest/arch/sorting checks and the scan). All 51 checks are not
  proven to fail individually on the old tree, only 22 do.
- Hidden open/closed puzzle state twins were exercised only as far as zone
  load and the slab check reach; not every puzzle state was visited in play.
- Only the listed target pairs and the shadow/guard scope were changed. The
  residual scan rows in §3 (WindPerch, LedgeShelf, bridge panels, PopPads,
  StorysongStage trim, stage-vs-batch art, honey_sculpt folds, crossing pairs)
  are left as measured; some are 0.00–0.02 mm and can still flicker where
  visible (see §3).
- Evidence folders under `godot/build/` are git-ignored and local to this
  machine.

## 10. Handoff

Next: pick up the residual 0.00–0.02 mm rows in §3, starting with Falls
WindPerch / LedgeShelf (largest area) and Peaks measure-bridge / peaks-memory3,
then PopPads on Walkable if their play bases can be kept; words StorysongStage
trim 0.01 mm and Puzzle4 vs library batch 0.75 mm; hollow Puzzle0 vs
hollow-moon-word 1.45 mm. A real player flicker retest on the Windows build is
still needed before claiming the flicker is gone for players.
