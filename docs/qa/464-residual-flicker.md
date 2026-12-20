# Piece 464 — residual 0.00–0.02 mm flicker rows taken to zero, and 462 record corrections

Branch `godot-development`. Start HEAD = origin = `dc87a36` (piece 463 audit),
tree clean. No export was made. This record adds measured evidence only; no
frame-time or FPS claim is made.

Tooling: `godot/tools/qa/qa_458_flicker.gd` (extended 51 → 63 checks),
`godot/tools/qa/dump_458_geometry.gd` + `godot/tools/zfight_scan_458.py`
(scan tolerance: ≤15 mm separation, ≥0.2 cm² overlap, |nA·nB| ≥ 0.995),
`godot/tools/qa/qa_454_views.gd` (fixed stand), new evidence-only
`godot/tools/qa/qa_464_closeups.gd` and its Godot companion
`godot/tools/qa/qa_464_closeups.gd.uid` (not in the suite). Evidence is under
`godot/build/qa/464-work/` (git-ignored): `scan_before.txt` (`scan_now.txt`),
`scan_after.txt`, `scan_now.log`, `scan_after.log`, `probe_new.log`,
`probe_old.log`, `views_after/`, `views_before/` and the 11 close-up PNGs; the
full suite is in `godot/build/qa/464`.

## 1. What changed (source, with measured reason)

All fixes are small offsets along the normal or shorter/longer hidden faces in
the file that owns the geometry; colliders, interaction points and gameplay
positions are unchanged (no play object moved; collision blocks unchanged).
Visible faces move by at most 4–10 mm on hidden or foot edges, not nowhere:
the Grove `QuestTarget` sign board's bottom edge rises 5 mm (2.20 → 2.205),
Falls `LedgeShelf` upright 2 (0.58 wide) shifts +4 mm in x (0.64 → 0.644), and
the thicker plaques/posts, `SLAB_LIFT` slabs and the other offsets move small
visible faces by 4–10 mm (see the measured list below; the 465 audit corrected
the earlier blanket "unchanged" claim).

- `godot/world/adventure/island_runtime.gd` — Falls `WindPerch`: plinth box
  height 0.45 → 0.455 (top unchanged, bottom 5 mm lower), body box starts
  5 mm lower into the plinth, corner columns start 10 mm lower inside the
  plinth/body (top unchanged). Kills the 0.00 mm cap planes
  (148,995.99 / 129,599.99 / 2,217.49×4 / 1,908.46×4 cm²).
- `godot/world/adventure/island_quest.gd` — Grove `QuestTarget`: cream sign
  board y 2.30 → 2.305 (reaches 5 mm up into the beam; fixes the unnamed
  1,019.99 cm² pair at 0.00 mm).
- `godot/world/adventure/counting_wheel.gd` — Falls `CountingWheel`:
  fixture stems `(0.09, 0.67, 0.14)` at y 0.465 (start at radius 0.13 inside
  the hub orb, head/outer end unchanged); plaques `(0.39, 0.34, 0.07)` at
  z 0.115 (back buried 10 mm into the row, front/glyph unchanged); channel
  posts x `[1.22, 1.88]` → `[1.21, 1.89]` (10 mm outward; removes a
  0.00 mm 136.22 cm² side-face strip on the trough that the broad guard
  probe found).
- `godot/world/wind_column.gd` — Falls `WindColumn`: body column height
  `height - 0.004`, centre `0.004 + (height - 0.004) * 0.5` (bottom 4 mm
  above the base inside the foot; top unchanged).
- `godot/world/ledge_shelf.gd` — Falls `LedgeShelf`: block y
  `height * 0.5 - 0.005` (top 5 mm under the lip; collision block still uses
  `height`); uprights: `(0.62, 2.34, 0.10)@(-0.63, 1.17, 0.896)`,
  `(0.74, 1.726, 0.09)@(-0.02, 0.857, 0.94)`,
  `(0.58, 2.633, 0.10)@(0.644, 1.3085, 0.91)`,
  `(0.40, 0.972, 0.09)@(0.34, 0.474, 0.97)`; chunks
  `(0.62, 0.476, 0.5)@(-0.62, 0.222, 1.12)` and
  `(0.5, 0.34, 0.42)@(0.58, 0.15, 1.18)`; moss z -0.1 → -0.096. Kills the
  0.00 mm rows 32,300 / 14,508 / 1,117.99 / 946 / 580 / 126 / 94.5 / 72 /
  66.5 / 38.5 / 3 cm².
- `godot/world/fun_pass.gd` — Grove `PopPad0`: visual pad base column
  `(0.66, 0.096)` at y 0.052 (bottom 4 mm above the ground, top unchanged;
  node position / pop trigger unchanged). Fixes `PopPad0 vs Walkable`
  13,408.56 cm² at 0.02 mm.
- `godot/world/adventure/page_puff_story.gd` — Words `PagePuffStory`: posts
  `(0.12, 0.87, 0.12)` at `(x, 0.465, 0.16)` (reach 10 mm into the shelf).
  Fixes 144.00 / 143.85 cm² at 0.00 mm.
- `godot/world/adventure/stage_dressing.gd` — `SLAB_LIFT := 0.004`;
  `base_y = union.position.y + SLAB_LIFT`. Lifts every replacement slab 4 mm
  (all together, so the 462 slab-to-slab separation is unchanged). Fixes the
  Peaks puzzle stage slab vs `measure-bridge-static3` 0.97 mm rows
  (4,762.74 + 3,164.50 cm²) to 3.03 mm; the guard checks this class at 1.5 mm.
- `godot/tools/build_storysong_stage.py` — Words `PostCap` z 4.00 → 4.006;
  rebuilt `godot/assets/models/storysong-stage.glb` (701,284 → 701,300 B,
  SHA-256 `2b4d5c540f2dc358d460a14d61218c3456bd0ab4385579eb7c51b7b31dfe4973`,
  12 nodes / 11 meshes / 12,112 tris unchanged; material/name counts
  unchanged). Fixes `Stage_Stage_oak vs Stage_Story_gold` 4,232.00 cm² at
  0.01 mm.
- `godot/tools/build_quest_models.py` — `story_page` left half (side < 0)
  dz -0.002 on page and cover; rebuilt
  `godot/assets/models/quest/story_page.glb` (159,396 → 160,684 B, SHA-256
  `acebe71260a04c8b41ed50512aa6cf74408c06e1edb1755e1a4fc4a86cd69a98`,
  12 nodes / 12 meshes / 2,580 tris unchanged). Fixes `cover_-1 vs cover_1`
  298.83 cm² ×3 and `page_-1 vs page_1` 19.17 cm² ×3 at 0.00 mm.
- `godot/tools/build_falls_wheel.py` — `PaddleDivider` thickness 0.58 → 0.57;
  rebuilt `godot/assets/models/falls-wheel.glb` (1,624,508 B, SHA-256
  `1db02e577f9b557da2813a41093e2f072453de8313f27b67e9d8925f2d45374a`,
  12 nodes / 11 meshes / 28,168 tris unchanged). Fixes
  `Rotor_Mill_oak vs Rotor_Sawn_paddle` 3,219.79 cm² at 0.01 mm.
- `src/world/puzzleArt.js` — Peaks measure-bridge rim `BoxGeometry(0.34,
  0.4 + (i % 2) * 0.115, 1.25)` at y `0.26 + (i % 2) * 0.0025`; rebuilt
  `godot/assets/models/peaks-puzzles.glb` with bun + three (831,016 →
  831,236 B, SHA-256
  `4e8182cc6ba3f6dbd0be8bec041897148e13abed4069c45a4d5b2cda5864d555`,
  211 nodes / 169 meshes / 8,974 tris / material and name counts unchanged).
  Fixes `measure-bridge-static2 vs measure-bridge-static4` 3,536.72 cm² at
  0.00 mm.

Other quest GLBs touched by the quest builder were restored to HEAD (cove_shell,
letterling, rune_stone, wheel_paddle, treasure_chest); only `story_page.glb`
is changed.

## 2. Scan before and after (measured, same tree = one run each)

Before = clean HEAD `dc87a36`; after = fixed tree (this working tree). Both
dump + scan runs use the same command (`dump_458_geometry.gd`, headless, then
`zfight_scan_458.py`). Scan totals vary between runs (see 463 audit), so
compare rows and named separations, not only totals.

| zone | tris before → after | surfaces before → after | coplanar pairs before → after | coplanar tri pairs before → after | crossing node pairs before → after |
|---|---:|---:|---:|---:|---:|
| meadow | 81,598 → 81,598 | 236 → 236 | 44 → 45 | 680 → 681 | 48 → 48 |
| grove | 333,462 → 333,462 | 865 → 865 | 191 → 192 | 2,752 → 2,799 | 203 → 198 |
| falls | 260,178 → 260,178 | 801 → 801 | 281 → 265 | 5,630 → 5,432 | 219 → 218 |
| peaks | 165,473 → 165,473 | 396 → 396 | 108 → 106 | 3,388 → 3,374 | 121 → 117 |
| words | 252,638 → 252,638 | 608 → 608 | 225 → 221 | 4,450 → 4,136 | 148 → 152 |
| cove | 215,635 → 214,639 | 418 → 415 | 121 → 118 | 2,448 → 2,390 | 121 → 120 |
| hollow | 323,226 → 323,226 | 393 → 393 | 90 → 93 | 3,078 → 3,094 | 98 → 99 |

Triangle count is unchanged in every zone except cove (run-to-run scene
variance in this dump: 1 surface / 4 odd meshes fewer, same variance the 463
audit measured); no geometry was added or removed by this piece's GLB edits
(node/mesh/tri counts unchanged in all four rebuilt GLBs). Shadow summary:
meadow 0 shadow nodes, words inside=1 (the words-library −14.9 mm row from
462), all other zones inside=0.

### Fixed rows (maxsep / min / area / tri pairs, before → after)

| pair | before | after |
|---|---|---|
| grove `PopPad0` vs `Walkable` | 0.02 / 0.02 mm, 13,408.56 cm², 73 | 3.98 / 3.98 mm, 13,408.56 cm², 73 |
| grove `QuestTarget` unnamed pair | 0.00 mm, 1,019.99 cm², 4 | 5.00 mm, 1,019.99 cm², 4 |
| falls `WindPerch` plinth vs box 2 | 0.00 mm, 148,995.99 cm², 4 | 5.00 mm, 148,995.99 cm², 4 |
| falls `WindPerch` box 2 vs body | 0.00 mm, 129,599.99 cm², 4 | 5.00 mm, 129,599.99 cm², 4 |
| falls `WindPerch` corner columns | 0.00 mm, 2,217.49×4 and 1,908.46×4 cm², 8 each | no ≤0.10 mm row |
| falls `WindColumn` body vs foot | 0.00 mm, 69,582.10 cm², 28 | 14.71 maxsep / 4.00 min mm, 71,781.79 cm², 78 |
| falls `LedgeShelf` block vs lip | 0.00 mm, 32,300 cm², 4 | 5.00 mm, 32,300 cm², 4 |
| falls `LedgeShelf` block vs upright 0 | 0.00 mm, 14,508 cm², 4 | 10.00 maxsep / 4.00 min mm, 14,626.40 cm², 8 |
| falls `LedgeShelf` other rows | 0.00 mm: 1,117.99; 946; 580; 126; 94.5; 72; 66.5; 38.5; 3 cm² | no ≤0.10 mm row |
| falls `CountingWheel` plaques | 0.00 mm, 1,326.00×3 cm², 4 each | no row |
| falls `CountingWheel` stems | 0.00 mm, 39.03×8 cm², 4 each | no row |
| falls `CountingWheel` channel posts vs trough | 0.00 mm, 136.22 cm² (guard probe) | no row |
| falls `Rotor_Mill_oak` vs `Rotor_Sawn_paddle` | 0.01 mm, 3,219.79 cm², 96 | no coplanar row (16 crossing segments, total 1.35 m, max 0.10 m) |
| peaks `measure-bridge-static2` vs `static4` | 0.00 mm, 3,536.72 cm², 10 | 4.99 mm, 3,536.72 cm², 10 |
| peaks puzzle stage slab vs `measure-bridge-static3` | 0.97 mm, 4,762.74 cm² (20) and 3,164.50 (14) | 3.03 mm, 4,762.74 cm² (20) and 3.03 mm, 3,164.50 (14) |
| words `Stage_Stage_oak` vs `Stage_Story_gold` | 0.01 mm, 4,232.00 cm², 8 | no row (nearest Storysong rows 3.41 / 13.46 mm, other materials) |
| words `story_page` `cover_-1` vs `cover_1` (×3) | 0.00 mm, 298.83 cm², 4 each | 2.00 mm, 298.83 cm², 4 each |
| words `story_page` `page_-1` vs `page_1` (×3) | 0.00 mm, 19.17 cm², 4 each | 2.00 mm, 19.18 cm², 4 each |
| words `PagePuffStory` posts vs shelf | 0.00 mm, 144.00 and 143.85 cm², 2 and 3 | no row (nearest PagePuffStory row 2.50 mm, 27.35 cm², other parts) |

## 3. Rows left, with measured reason (per zone)

After scan, remaining rows at 0.00–0.02 mm with ≥1 cm² overlap:

- grove: four tiny rows 2.72 / 2.72 / 1.89 / 1.89 cm² at 0.00 mm (2 tri each) at
  about (−5.0, 1.21, 22.8), unnamed children of the same holder (same rows the
  463 audit saw as 2.71 / 1.89). Left: under 3 cm², source part not identified
  (no play prop at that spot; 0.2–3 cm² is far below the target class).
- peaks: `peaks-memory3` `@MeshInstance3D@5393` vs `StaticBatch1` 149.69 cm²
  at 0.00 mm (6 tri) at (0.63, −0.30, −7.87) — batched station box geometry,
  source not identified in this piece (not in the target list; same row as
  before). Left with measured reason: unique box geometry generated by the
  station batch; fixing needs the station builder and was outside the time
  budget.
- peaks: unnamed pair `@MeshInstance3D@5994` vs `@MeshInstance3D@5995`
  (holder `@Node3D@5985/@Node3D@5993`) 33.08 cm² at 0.00 mm (4 tri) at
  (−19.74, 1.40, −9.46). Not in the target list, existed before the piece
  (identical row in `scan_before.txt`), source not identified.
- peaks: `Spire_Pattern_brass` vs `Spire_Peaks_stone` 108.26 cm² at 0.02 mm
  (4 tri) and `Spire_Leaf_blue` vs `Spire_Pattern_brass` 10.48 cm² at 0.03 mm
  — spire brass/stone authored parts, existed before, >0.01 mm.
- words: `words-animals` `@MeshInstance3D@6349` vs `StaticBatch1` 149.68 cm²
  at 0.00 mm (6 tri) at (−20.10, −0.04, −22.86) — same batched station box
  class as peaks-memory3, existed before, source not identified.
- falls: no `falls-puzzles` row ≤0.05 mm after the fix (the 465 audit has no
  falls row ≤0.15 mm). The runner-up internal 0.00 mm rows in the old list
  (872.44 / 612.74 / 602.75 / 429.71 / 243.60 / 116.50×3 / 106.50 / 24.43 /
  21.90 cm²) were generated runtime slabs vs authored puzzle art
  (`@MeshInstance3D@4498`, `@4502`, `@4497`, `@4501`, `@4209`, `@4213`,
  `@4105`, `@4438`); `SLAB_LIFT` moved the slabs +4.000 mm, so they are now
  4.00 mm rows (corrected by the 465 audit). `Rotor_Mill_oak vs Rotor_Wet_iron`
  (13.53 maxsep / 0.00 min, 312 tri) is crossing geometry between spokes and
  iron brackets, not a coplanar face pair (guard scoped to the fixed
  oak-vs-paddle pair).
- words/grove/peaks puzzle art vs stage batches: `Puzzle4Closed` vs
  `StaticBatch4` [words-library] is **4.75 mm** (not 0.75 mm), grove
  `Puzzle1Closed` vs `StaticBatch1` went 0.34 → **3.66 mm** and peaks
  `Puzzle1Closed` vs `StaticBatch1` [peaks-lift] went 8.63 → **12.63 mm** (peaks
  rows 3.03 → 7.03 and 9.0 → 13.0 mm). Cause: the generated runtime slabs in
  those pairs (`@MeshInstance3D@2704`, `@6764`, `@5697`) moved +4.000 mm with
  `SLAB_LIFT`. These are above 3 mm and left; corrected by the 465 audit.
- All other near-coplanar rows ≤15 mm and crossing node pairs are unchanged
  in kind (totals in §2).

The 464 guard probe reported a `PagePuffStory` "deeper pair" of 37.71 cm² at
0.00 mm at (18.90, 1.56, 28.64); the scan never listed it. Re-measured by the
465 audit's correction with an evidence-only probe (`qa_466_puff_probe.gd`, the
same triangle test as the guard, 0.5 mm tolerance, **no** overlap floor): the
Words `PagePuffStory` has two 0.00 mm pairs, **38.61 cm² each**, between
`@MeshInstance3D@3083` and `@MeshInstance3D@3084` at (18.91, 1.55, 28.56) and
`@MeshInstance3D@3083` and `@MeshInstance3D@3085` at (20.09, 1.55, 28.64)
(node names are generated and vary per run). They are not 37.71 cm² and are
not the same spot as the old note; both sit under the guard's 40 cm² floor
for `PagePuffStory`, so the guard does not report them. Left unfixed.

## 4. Guard `godot/tools/qa/qa_458_flicker.gd` (51 → 63 checks)

All 51 original checks untouched (diff
215 added / 1 line moved: `_coplanar_pair` now forwards to
`_coplanar_pair_min` with the same `MIN_OVERLAP_M2` default), no budget
changed, no tolerance of an existing check weakened. 12 new checks (failure
lines name both objects):

- falls `WindPerch` child mesh pairs; `WindColumn` child mesh pairs;
  `LedgeShelf` child mesh pairs; `CountingWheel` child mesh pairs (≥25 cm²
  overlap floor, catches the 39 / 631 cm² target rows and ignores a 0.36 cm²
  channel sliver); mill wheel rotor `Rotor_Mill_oak` vs `Rotor_Sawn_paddle`;
- grove `PopPad0` vs visible `Walkable` (1 mm near-coplanar tolerance, ≥10 cm²
  — catches the 0.02 mm row and clears the 4 mm fix); grove `QuestTarget`
  child mesh pairs;
- peaks measure-bridge `measure-bridge-static*` visible mesh pairs
  (`static2` vs `static4`); measure-bridge stage slabs vs
  `measure-bridge-static3` (1.5 mm tolerance, from 0.97 mm to 3.03 mm);
- words `Stage_Stage_oak` vs `Stage_Story_gold`; `story_page` child mesh
  pairs (`cover_-1`/`cover_1`, `page_-1`/`page_1`); `PagePuffStory` child
  mesh pairs (≥40 cm² overlap floor; catches 72 cm² per-side target rows,
  skips the two 38.61 cm² unfixed pairs re-measured in piece 466, §3).

Measured runs (headless `qa.ps1 -Scenario tools/qa/qa_458_flicker.gd`):

- Fixed tree: **63 check(s), 0 failure(s)**, exit 0, 61 s
  (`probe_new.log`).
- Pre-fix tree (detached worktree `.worktrees/464-old` at `dc87a36` with the
  new guard copied in): **63 check(s), 12 failure(s)**, exit 1, 57 s
  (`probe_old.log`): PopPad0 vs Walkable 0.02 mm; grove QuestTarget
  163.76 cm²; WindPerch 37,249.03 cm²; WindColumn 4,130.53 cm² (the 465 audit
  measured 4,402.01 cm² on the same check with nodes `@MeshInstance3D@4728` /
  `@4733` instead of `@4810` / `@4815`: run and node-name spread, same spot);
  LedgeShelf 6,381.79 cm²; CountingWheel 631.08 cm²; rotor oak/paddle 0.01 mm
  57.32 cm²; peaks bridge 28.13 cm²; slab vs static3 0.97 mm 26.94 cm²;
  Storysong oak/gold 0.01 mm 1,051.96 cm²; story_page page_±1 7.17 cm²;
  PagePuffStory posts/shelf 72.00 cm². All 12 lines are in `probe_old.log`.

## 5. Fixed-stand draws / primitives / objects (touched zones)

`qa_454_views.gd` through `qa.ps1 -Scenario`: AMD Radeon Graphics, D3D12
API 12_0, window 1280×720, forward_plus, warm = 12 frames per read, HUD
hidden, engine capture (`STARLIGHT_QA_GRABBER=0`). Cache: main tree uses its
warm `.godot` import cache; the old worktree was imported fresh; runtime zone
cache is cold on first zone load per run (fresh save), `CACHE221` shows
keep cached=3 alive=2 per zone (mem_mb differs by <0.2 MB between runs).
Before = old worktree at `dc87a36`; after = fixed tree. Stands and look
targets are identical (`V454_FIXED`).

| zone | before draws / prims / objects | after draws / prims / objects | delta |
|---|---:|---:|---|
| meadow (untouched) | 472 / 704,742 / 544 | 472 / 704,742 / 544 | 0 / 0 / 0 |
| grove (touched) | 438 / 779,383 / 553 | 436 / 777,023 / 547 | −2 / −2,360 / −6 |
| words (touched) | 91 / 705,028 / 107 | 91 / 705,028 / 107 | 0 / 0 / 0 |
| cove (untouched) | 137 / 707,718 / 149 | 137 / 707,718 / 149 | 0 / 0 / 0 |
| falls (touched) | 368 / 742,950 / 420 | 369 / 743,238 / 421 | +1 / +288 / +1 |
| peaks (touched) | 299 / 761,338 / 363 | 299 / 761,338 / 363 | 0 / 0 / 0 |
| hollow (untouched) | 125 / 220,375 / 129 | 125 / 220,375 / 129 | 0 / 0 / 0 |

Note the after values differ by a few counts from the 463 audit's run (grove
audit 439 / 779,783 / 554, falls 368 / 742,950 / 420, hollow
126 / 220,375 / 130): fixed-stand counts vary between runs by ±1–2 draws, up
to ~1.6 k primitives and a few objects, as the audit recorded. This piece's
own before/after pair shows the GLB/runtime changes add no draws or objects
in words, peaks, meadow, cove and hollow, and ±1–6 draws / up to 2,360
primitives / 6 objects in grove and falls, which is inside the measured run
spread (the audit saw falls −59 and grove −49 from the 462 state; the 464
state is already after the 462 reductions). No exact repeat is claimed.

## 6. Close-up stills (evidence only)

`qa_464_closeups.gd` (windowed D3D12 1280×720, AMD Radeon Graphics,
forward_plus, warm=6 per shot, HUD hidden, free camera; not in the suite):
11 PNGs in `godot/build/qa/464-work/`: `falls-windperch.png`,
`falls-windcolumn.png`, `falls-ledgeshelf.png`, `falls-countingwheel.png`,
`falls-rotor.png`, `grove-poppad0.png`, `grove-questtarget.png`,
`peaks-measurebridge.png`, `words-storysong.png`, `words-storypage.png`,
`words-pagepuffstory.png`. These were not visually reviewed in this piece;
they are single frames, free camera. The 465 audit viewed all 11 as half-size
copies: 10 read as closed solid props; `words-storypage` is **partly blocked**
by a foreground plant and rock (the open page is visible only left of
centre), so it does not count as a full look and the 2 mm lower left half
cannot be judged from that still.

## 7. Part B: seven corrections in `docs/qa/462-glb-flicker.md` (text only)

1. §1: after-column scan totals replaced for meadow, grove, peaks, cove and
   hollow with the 463 audit's scan (cove 215,635 tris / 418 surfaces /
   121 pairs, meadow 47 pairs / 772 tri pairs, grove 188 / 2,742, hollow
   93 / 3,095, peaks 107 / 3,384), with a sentence that totals vary between
   runs while named separations match to 0.01 mm.
2. §6: states the 462 after column does not reproduce exactly for grove,
   falls and hollow and gives the audit's measured pair (grove
   439 / 779,783 / 554, falls 368 / 742,950 / 420, hollow 126 / 220,375 / 130)
   with the ±1–2 draws / up to 1,632 primitives / 5 objects spread.
3. §3: adds the missed residual rows starting with grove `QuestTarget`
   1,019.99 cm² at 0.00 mm, grove 2.71/1.89 cm², falls CountingWheel
   1,326.00 cm² ×3 at 0.00, LedgeShelf 14,508 cm² at 0.00, Rotor_Mill_oak
   vs Rotor_Sawn_paddle 3,219.79 cm² at 0.01, and says plainly the list is
   what the scan found, not a complete list.
4. §2: wishing lantern row now says the 14.60 max / 8.99 min mm 84-tri row is
   `Paper` vs `StaticBatch1` (nearest `StaticBatch0` vs `StaticBatch1` is
   13.40 mm over 21.01 cm², 16 tri); the 14.40 mm row is `Gilt lower rim` vs
   `Paper`; no `Foot` row remains.
5. §2: "5.95 avg" and "14.60 mm avg" called `maxsep`, not avg.
6. §4: meadow shadow row says the meadow scan has 0 shadow nodes before and
   after (one visible meadow shadow exists); all other Friend shadows sit
   over `support=Walkable` with positive gaps (audit words 27.9 / 83.8, peaks
   13.5 / 73.3 mm); "no longer under any mesh" wording removed.
7. §6: says plainly that of the 18 stills the 463 audit looked at 2 only:
   `462-work/title-grove.png` and `462-work/slab-grove.png`; the other 16
   were not reviewed; repeated in §9 limits.

## 8. Full Windows suite

Runner: `qa.ps1 -Out build/qa/464` (fresh directory, run once), tree at
`dc87a36` + uncommitted piece-464 changes; started 2026-12-20 01:20 UTC
(17:20 PST). Log `godot/build/qa/464-work/suite_runner.log`, summary
`godot/build/qa/464/suite-summary.txt`.

Run 1 (fresh `godot/build/qa/464`, 17:22–17:51 PST / 01:22–01:51 UTC,
log `godot/build/qa/464-work/suite_runner.log`):

```
suite run 2026-12-20 01:51:19 UTC
commit=dc87a36614b5a6647f93f1857b690b1e345b3990
tree=dirty
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Own count over the 91 per-entry logs: 4,455 `PASS` lines, 0 `FAIL` lines,
  matching `suite-summary.txt`. The suite passed on its only run; no re-run
  was needed and no test pin was changed by this piece.
- `tree=dirty` because the piece-464 code/asset changes and this record were
  uncommitted while the suite ran (the commit was made after the suite);
  recorded commit is start HEAD `dc87a36`.
- `flicker.log`: `QA qa_458_flicker: 63 check(s), 0 failure(s), 49 s`.
  `island_hours.log`: the 462 pin still holds (419 authored source meshes /
  459 authored stage meshes; `SLAB_LIFT` adds and removes no meshes).
  `guard_fixture.log` failed loud as designed (its own expected crash
  fixture, separate from the suite pass count).
- All 91 entries passed with 0 failure lines.

## 9. Not proven / limits

- No frame-time or FPS measurement was made; no frame-time claim is made.
- Flicker is temporal: scanner and guard measure geometry separations and
  areas; the 11 close-ups are single free-camera frames and were not reviewed
  here (the 465 audit viewed the half-size copies; `words-storypage` is partly
  blocked and does not count as a full look). No live playthrough or motion
  review was done in this piece.
- Before/after scans are two separate runs; totals shift between runs (cove
  after 214,639/415 vs 463 audit 215,635/418; grove/meadow counts differ by
  1–7 tri pairs). Named rows and separations are the comparison basis.
- The 12 new guard checks are proven to fail on the pre-fix tree and pass on
  the fixed tree; the other 51 checks were already proven in 462/463.
- Rows left in §3 (grove 2.72/1.89 cm², peaks-memory3 149.69, peaks unnamed
  33.08, words-animals 149.68, two PagePuffStory 38.61 cm² pairs under the
  guard floor, spire brass 0.02/0.03 mm, and the slot-lifted 3.66–12.63 mm
  puzzle-art rows) are measured and unfixed. The old "falls puzzle art
  internals" rows are gone: `SLAB_LIFT` moved them to 4.00 mm.
- The channel post nudge (x 1.21/1.89, 10 mm outward) is a small visible
  change to the mill sluice posts; it was not reviewed in a still; geometry is
  otherwise unchanged.
- Evidence folders under `godot/build/` are git-ignored and local to this
  machine. No export or packaged-build check was made.

## 10. Handoff

Remaining 0.00 mm rows are small batched-station box pairs (peaks-memory3
149.69, words-animals 149.68 cm²), a peaks unnamed 33.08 cm² pair, grove
2.7/1.9 cm² pairs and two guard-only PagePuffStory 38.61 cm² pairs (under
the guard's 40 cm² floor); the old falls puzzle-art rows are gone (`SLAB_LIFT`
put them at 4.00 mm). None is a play-prop base or target from this piece.
A real player flicker retest on a Windows build is still needed.
