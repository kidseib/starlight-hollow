# Piece 496 — roof and overhang clipping, and flicker in areas

Date: 2026-12-20 (UTC 23:05–23:50). Branch `godot-development`.
Base at start: `883981c`; other chats moved HEAD to `5999e1a` and `101160c` while this
piece ran (piece 497, same worktree). This piece did not edit any file under
`godot/tools/qa/`, did not run the full suite, and did not stash, revert, reset or clean.

## What was asked

kidseib2: "still many clipping roof objects and other things very flickery in areas".
Job: walk all 7 zones, scan for roof-roof / roof-wall / roof-ground intersections,
gaps and coplanar or near-coplanar surfaces; fix the worst ones by moving or reshaping
geometry; work through the 489/486 rows and older per-zone rows; re-run the scan and
show before/after counts per zone; before/after stills per zone; keep 8 guards green;
record what was fixed, not fixed and not proven.

## Method

No Python is installed on this machine, so the Python scanner `godot/tools/zfight_scan_458.py`
was not used. This piece adds a Bun scanner:

- `godot/tools/roof_scan_496.mjs` — reads the same live geometry dump as piece 458
  (`godot/tools/qa/dump_458_geometry.gd`, unchanged, read-only) and reports, per zone:
  1. **Coplanar / near-coplanar pairs**: same-facing only (`|nA.nB| >= 0.995`,
     opposite-facing contact faces excluded), both-way plane distance <= 15 mm,
     projected overlap >= 0.2 cm², grouped by `node[parent]mat || node[parent]mat`.
  2. **Roof intersections**: "roof" = non-ground triangle with `n.y >= 0.35` and centre
     y >= 1.6 m; triangle-triangle crossing segments >= 0.15 m against walls, ground and
     other roofs. This flags by-design joints too (arch stones, ribs, wheel spokes);
     a human picks the real ones.
- Run: `"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs <dump dir> <report.txt> 15`.

Notes on the counts:

- Totals are **not** comparable to the 458/462 Python totals or the 489/486 lists: other
  tool, different aggregation (node+material pairs), and the tree has moved on. Before
  and after here use the same scanner on the same dump tool.
- The scanner prints at most 60 coplanar rows and 40 roof rows per zone; the pair counts
  in the summary are complete.
- The dump has run-to-run noise: random scatter (grass, pebbles, props) is re-seeded per
  run and the zone node numbering shifts (hollow: Hourglass/Lantern ids differ by 4–5
  between dumps). That moves non-meadow totals by ±1–2 pairs and roof triangle counts by
  a few hundred with unchanged geometry. See the note under the table.

Dumps and scans (gitignored): `godot/build/qa/496-work/`
- `dump_before/` + `scan_before.txt` (base tree: before any fix)
- `dump_after/` (first pass, thicket 12 mm — superseded), `dump_after2/`, `dump_after3/` +
  `scan_after.txt` (final tree: thicket 20 mm stagger, rebuilt storysong-stage GLB)
- `views_before2.log`, `views_after.log`, `guards/`, `win_*/`

Stills probe: `godot/tools/qa496/qa_496_views.gd` (new, free camera, HUD hidden, same
camera in both runs, 1280x720):
`--path godot --audio-driver Dummy --resolution 1280x720 --script res://tools/qa496/qa_496_views.gd -- <abs out dir>`

## Before / after scan counts per zone

| zone | tris | coplanar pairs before | coplanar pairs after | roof crossing node pairs before | roof crossing node pairs after |
|---|---|---|---|---|---|
| meadow (hub) | 110336 | 90 | **35** | 14 | **10** |
| grove | 334780 | 86 | 86 | 33 | 33 |
| falls | 263062 | 139 | 141* | 52 | 52 |
| peaks | 164609 | 57 | 58* | 10 | 10 |
| words | 251198 | 114 | 116* | 21 | 21 |
| cove | 213343 / 214771* | 65 | 64* | 25 | 25 |
| hollow | 327126 | 42 | 42 | 14 | 14 |

\* Noise, not a regression: the same scan on the intermediate dump `dump_after` (same
geometry as `dump_after3` except the trim z by 5 mm) gave grove 87, falls 139, peaks 58,
words 114, cove 65, hollow 42; cove's triangle count (213343 → 214771) and roof triangle
counts in grove/falls/words move with the per-run scatter seed. Only meadow changes by
more than the noise band: −55 pairs (all six locked hub arches' bramble), −4 roof node
pairs.

## What was found and what was done

### 1. Sunbeam Meadow / hub — locked-arch bramble (lock thicket): FIXED

- Found: every locked hub arch has a 7-stem "lock thicket" (the dark bramble bars across
  the opening, visible in the meadow-arch-lock still). The stems are boxes
  0.21 × 2.82 × 0.25 m at x = (i−3)·0.49, z = 0.24, leaning `cos(i·1.6)·0.29`, so
  neighbouring stems crossed each other with their front and back faces on one plane:
  **0.00 mm coplanar pairs, up to 963.99 cm² per pair**, 44 printed rows across the 6
  arches in the meadow dump, plus 4 roof-crossing node pairs (stems through the arch and
  through each other, max 0.39 m). The 458 guard checks the arch stone/moss/copper faces
  only, so it never saw the bramble stems.
- Done: `godot/world/adventure/island_runtime.gd`, the 7-stem loop: each stem now sits
  20 mm deeper than the last (`z = 0.24 + (i−3)·0.020`, z centres 0.18…0.30). The 0.25 m
  deep stems still cross and still read as one bramble, but no two stem faces are within
  15 mm of each other (the scan tolerance, and far past any z-fight range).
- After: meadow coplanar pairs 90 → 35; thicket rows 44 → 0; meadow roof crossing node
  pairs 14 → 10. The 10 left are 6 `IslandArch || IslandArch` internal stone joints (max
  0.32 m) and 4 stem-into-arch-stone roots (stems 1542/1557/1572/1602, 2 segments,
  0.35 m total, max 0.18 m each — the outer stem of each bramble is rooted in the arch
  stone; hidden joint, left). The other 4 stem/arch rows (0.36–0.39 m) are gone.
  Remaining 35 meadow pairs are the arch
  self-joints (5.95 mm, 1007.85 cm²), the ZoneLantern glass layers (6.00 mm), terrain and
  sky layers, Hourglass stem (10.00 mm, 448 cm²), FunPass/BonkBuddy (9.4–14.9 mm) — all
  below 15 mm and either designed layers or inside a prop.
- Stills: `godot/build/qa/496-before/meadow-arch-lock.png` and
  `godot/build/qa/496-after/meadow-arch-lock.png` (same camera at (−0.80, 2.10, −36.00)
  → target (−2.00, 1.50, −42.00)). The bramble looks the same silhouette; the change is
  that the stems no longer share a plane. Also kept: `meadow-arch-north` (earlier shot).

### 2. Words (Storysong Glade) — Storysong stage gold roof trim inside the oak top beam: PARTLY FIXED

- Found: `Stage_Stage_oak || Stage_Story_gold`: 14 crossing segments, 9.89 m, max 3.86 m
  at world (−1.18, 5.46, 12.95); coplanar row 8.04 mm / 4232.00 cm² / 8 tris at
  (0.31, 5.52, 12.48); plus `Stage_Stage_oak || Stage_Story_velvet` 3 crossings 5.41 m
  (valance top tucked into the beam).
- Cause: builder `godot/tools/build_storysong_stage.py` put `TopTrim` (gold box
  4.92 × 0.20 × 0.10) at z 4.12 → 4.07…4.17, with the oak `TopBeam` top at 4.11: the
  trim's lower 40 mm was buried in the beam along the whole top (the long 3.86 m
  crossing line), and the two gold post caps reach 4.116.
- Done: `TopTrim` moved to z 4.170 (bottom 4.120, top 4.220: 10 mm shadow reveal above
  the beam top 4.11, 4 mm clear of the gold post caps at 4.116). Rebuilt with
  `.toolchain/blender-4.5.3-windows-x64/blender.exe -b --python godot/tools/build_storysong_stage.py`
  → `godot/assets/models/storysong-stage.glb`, 11924 tris, 6090 verts, 11 mesh
  instances, 701300 B, sha256 `9898aa8880081b192a7d60025822f13fc886c1e401cc844b002d028042e8db0c`
  (was `2b4d5c540f2dc358d460a14d61218c3456bd0ab4385579eb7c51b7b31dfe4973`). Reimported
  with `--headless --path godot --import` (`reimport | storysong-stage.glb`).
- After: `Stage_Stage_oak || Stage_Story_gold` crossings **14 / 9.89 m / max 3.86 m →
  12 / 3.55 m / max 0.52 m** at (−2.93, 5.23, 12.95). The long trim-in-beam line is
  gone; 12 short segments (≤ 0.52 m) remain at the stage top corners and were not
  identified further — **left, not fixed**.
- The 8.04 mm / 4232 cm² oak-vs-gold coplanar row did **not** change: it is not the
  trim. It is an 8 mm gold-on-oak layer on the proscenium (above the 0.5 mm guard
  tolerance; 8 mm does not z-fight at play distance). **Left**.
- `Stage_Stage_oak || Stage_Story_velvet` 3 crossings 5.41 m: curtain valance tucked
  into the oak top beam, hidden behind the beam face. **Left with reason** (hung joint).
- Stills: `godot/build/qa/496-before/words-storysong-roof.png` and
  `godot/build/qa/496-after/words-storysong-roof.png` (same camera at (0.40, 5.80, 19.15)
  → target (−1.20, 5.20, 12.95)), plus the earlier wide shot `words-storysong.png` in
  `496-before/`.

### 3. Rows examined and NOT fixed, by zone

Other-zone coplanar rows (printed rows after the fix; pair totals in the table):

- All zones: `StaticBatch0 || StaticBatch4` 7.50 mm, 164082 cm², 20 tris per station
  patch (terrain top vs underlay, same material family, 7.5 mm is inside the 15 mm scan
  band but is a fixed large-offset layer, not a z-fight at play distance) — **left**.
- All zones: `sky-static || sky-static6` 9–15 mm, 1–2 × 10⁶ cm² (sky dome layers) —
  **left**.
- Hub (all zones load the hub arch scenes in the dump): `IslandArch || IslandArch`
  5.95 mm / 1007.85 cm² (arch stone self-joints, guard passes; arch is `island-arch.glb`
  with no builder in the repo) — **left**.
- Words: `PagePuffStory` two pairs 38.61 cm² at 0.00 mm at the two post tops, which
  reach 10 mm up into the shelf from the 464 fix (see `page_puff_story.gd` comment
  "464"); the contact face is inside the shelf volume, 38.61 cm² each — **left**,
  small and inside the shelf joint.
- Peaks: `@MeshInstance3D@5293 [peaks-memory3] || StaticBatch1 [peaks-memory3]`
  0.00 mm / 149.69 cm² at (0.48, −0.30, −7.70): station batch box, y −0.30 is under the
  ground plane, not visible — **left, hidden**.
- Peaks: `@MeshInstance3D@5894 [@Node3D@5885/@Node3D@5893] || @MeshInstance3D@5895`
  0.00 mm / 33.08 cm² at (−19.82, 1.67, −9.30): unnamed scatter pair too small to name
  in play — **left**.
- Falls: `BouncePad_pad-shelf-south || IslandHour/Hourglass` 0.21 mm / 7068.87 cm² at
  (6.40, 0.26, 23.75): the south shelf bounce pad (r 1.15 at (7.0, ·, 24.0)) and the
  zone's time hourglass base disc (r 0.92 at about (6.4, ·, 23.75)) overlap, their top
  faces 0.21 mm apart. This is a play-prop collision, not a roof. Moving either changes
  pinned play positions (`qa_170_build.gd` pins both shelf pads at (7.0, 24.0) and
  (7.0, 20.2); the hourglass spot is content data) — **left, flagged for the owner**.
- Falls: `FindLedge @5066 || @5067` 3.00 mm / 450000 cm² (45 m²), 8 crossings 26.93 m:
  the 458 fix sank the pale cap 3 mm below the stone body top; the cap top is now inside
  the solid body (hidden), its plane cuts the body's sides inside the stone. The
  crossing is not visible. **Left** (a better fix would make the cap not overlap the
  body top at all; would change the landing top face material).
- Falls: `LedgeShelf @4575 || @4583` 5.00 mm / 32300 cm², `WindPerch @4621 || @4622/24/26/28`
  5.00 mm / 1908 cm² each, `WindColumn transp1` 10.81 mm / 71972 cm², `Frame_Mill_oak ||
  Frame_Sawn_paddle` 13.51 mm / 17349 cm² and 28 crossings 26.85 m, `Frame_Mill_oak ||
  Frame_Mill_stone` 13.48 mm / 2452 cm²: designed layering (shelf top slab over
  under-layer, perch beams 5 mm stepped, column glass sheets, wheel paddles passing the
  frame). Visible in the `falls-windperch` / `falls-wheel` stills as normal. **Left**.
- Cove: `Lighthouse_Whitewash || gallery disc` 8.10 mm / 34992 cm² (the 458 guard
  requires the gallery disc >= 2 mm clear of Whitewash, currently 8.1 mm, passes);
  `Lighthouse_Cove_stone || Lighthouse_Wet_slate` 13.56 mm / 2527.67 cm² (stone cornice
  vs slate roof, 13.6 mm), `Lighthouse_Tide_door || Wet_slate` 4.21 mm / 57.31 cm²;
  roof crossings are decorative bands/stripe/door crossing the masonry by 0.3–0.6 m
  each (42 segments max 0.59 m). Rewriting `build_cove_lighthouse.py` would risk the
  two lighthouse guard checks (gallery disc clearance, stone/slate/window coplanar
  ≤ 0.5 mm, both green now) — **left**; stills `cove-arch-lock`, `cove-lighthouse` do
  not show a clip.
- Grove: no coplanar row above the noise band besides the shared arch/terrain/sky
  layers; the big roof crossing rows are the puzzle stage GLB (below). **Left**.
- Hollow: same (shared layers + `StaticBatch20 || StaticBatch21` 4.21 m crossing at
  (−151.66, 16.02, −64.35) far Hollow structures, not investigated). **Left**.

Puzzle stage GLBs (`godot/assets/models/{grove,peaks,falls,words,cove,hollow}-puzzles.glb`)
— the largest roof-crossing rows in 6 zones:

- grove Puzzle1Closed StaticBatch7||StaticBatch8 51.9 m; peaks Puzzle1Closed
  StaticBatch10||StaticBatch9 47.9 m (+16.4 + 5.3 m); falls Puzzle5Closed StaticBatch0||
  StaticBatch1 28.9 m (+15.2 m); words Puzzle0Closed StaticBatch4||StaticBatch5 16.1 m
  (+6.2 m); cove Puzzle0Closed StaticBatch10||StaticBatch11 16.5 m; hollow
  Puzzle0Closed 2.4 m.
- These GLBs are exported by `scripts/export-godot-adventure.mjs` from
  `src/world/puzzleArt.js`. That needs `three` (no `node_modules` in this tree) and an
  APK argument, so the GLBs are **not rebuildable in this worktree**. **Left, not
  fixed** — the real "roofs cutting through each other" in the puzzle stages remain.

Toggle-state rows from 489/486 (skipped with reason):

- Words `Puzzle1Closed || Puzzle1Open` 0.94 m (486): the two states are mutually
  exclusive (only one shows at a time) — **skipped**.
- Cove `Puzzle0Closed || Puzzle0Open` 1.78 m / 1.36 mm (486): mutually exclusive states
  — **skipped**.
- 489 `look_flicker`: row list covered rows in the 458/486 scanner families; the guard
  is green (15/0) on this tree; no new row from that list was changed by this piece
  other than the arch bramble above.

464 residual rows:

- `peaks-memory3 @MeshInstance3D@5293 vs StaticBatch1` 149.69 cm² at y −0.30: below
  ground, hidden — **skipped**.
- `words-animals … vs StaticBatch1` 149.68 at y −0.04: hidden station batch box —
  **skipped**.
- `Spire_Pattern_brass || Spire_Peaks_stone` 0.02 mm / 108.26 cm² at (0.20, 0.90, 15.40)
  (464 §3): in `peaks-spire.glb` from `godot/tools/build_peaks_spire.py`. The brass
  member at that world height could not be matched to a named builder part (the collar,
  medallion cores and bands are all at other local heights), so the builder edit was
  **not attempted**. **Left, not fixed**.
- `PagePuffStory` pairs (see words above) — left.

## Guards (final tree, run one by one; no full suite)

| guard | result | where |
|---|---|---|
| flicker (`qa_458_flicker.gd`, headless) | 63 check(s), 0 failure(s), 118 s | `godot/build/qa/496-work/guards/flicker2.log` |
| look_flicker (`qa_489_look_flicker.gd`, windowed) | 15 check(s), 0 failure(s), 57 s | `godot/build/qa/496-work/win_look/qa_489_look_flicker.log` |
| zone_flow (`qa_493_zone_flow.gd`, headless) | 7 check(s), 0 failure(s) | `godot/build/qa/496-work/guards/zone_flow.log` |
| hub_clarity (`qa_490_hub_guard.gd`, headless) | 33 check(s), 0 failure(s) | `godot/build/qa/496-work/guards/hub_clarity.log` |
| first_guide (`qa_495_first_guide.gd`, windowed) | 89 check(s), 0 failure(s), 29 s | `godot/build/qa/496-work/win_first/qa_495_first_guide.log` |
| aim_491 (`qa_491_3p_aim.gd`, windowed) | 41 check(s), 0 failure(s), 12 s | `godot/build/qa/496-work/win_aim/qa_491_3p_aim.log` |
| hit_miss (`qa_492_hit_miss_guard.gd`, headless) | 31 check(s), 0 failure(s) | `godot/build/qa/496-work/guards/hit_miss.log` |
| loading_splash (`qa_494_loading_splash.gd`, windowed) | 23 check(s), 0 failure(s), 11 s | `godot/build/qa/496-work/win_splash/qa_494_loading_splash.log` |

The first flicker run (`guards/flicker.log`, 63/0, 82 s) was on the intermediate
geometry; `flicker2.log` is the final one. No guard was edited, no tolerance raised.
The five known-failing suite scripts were not touched or run.

## Stills

Same camera in both folders; 1280x720; camera and target are logged in
`views_before2.log` / `views_after.log` (`V496_SHOT` lines).

| zone | before | after | what it shows |
|---|---|---|---|
| meadow | `godot/build/qa/496-before/meadow-arch-lock.png` | `godot/build/qa/496-after/meadow-arch-lock.png` | locked hub arch with bramble (FIXED) |
| grove | `godot/build/qa/496-before/grove-arch-lock.png` | `godot/build/qa/496-after/grove-arch-lock.png` | arrival arch (OPEN — no bramble; unchanged) |
| falls | `godot/build/qa/496-before/falls-arch-lock.png` | `godot/build/qa/496-after/falls-arch-lock.png` | arrival arch, open; unchanged |
| peaks | `godot/build/qa/496-before/peaks-arch-lock.png` | `godot/build/qa/496-after/peaks-arch-lock.png` | arrival arch, open; unchanged |
| words | `godot/build/qa/496-before/words-arch-lock.png` + `words-storysong-roof.png` | `godot/build/qa/496-after/words-arch-lock.png` + `words-storysong-roof.png` | arch open; stage top with the raised gold trim (PARTLY FIXED) |
| cove | `godot/build/qa/496-before/cove-arch-lock.png` | `godot/build/qa/496-after/cove-arch-lock.png` | arrival arch, open; unchanged |
| hollow | `godot/build/qa/496-before/hollow-arch-lock.png` | `godot/build/qa/496-after/hollow-arch-lock.png` | arrival arch, open; unchanged |

Earlier exploration stills from the first pass (not before/after pairs) are also in
`godot/build/qa/496-before/`: `grove-puzzle1-roof`, `grove-puzzle0-roof`,
`grove-questtarget`, `falls-puzzle5-roof`, `falls-stage-steps`, `falls-windperch`,
`falls-wheel`, `peaks-puzzle1-roof`, `peaks-puzzle1-roof2`, `words-puzzle0-roof`,
`words-story-tree`, `cove-puzzle0-roof`, `cove-lighthouse`, `hollow-kiosk`,
`hollow-far`, `meadow-arch-north`.

Honest limit on the stills: only the hub arches (meadow) and the Words stage were
changed by this piece. The other five zones' arch stills were taken as the candidate
"worst spot", but those arches are open in a fresh save, so they show no before/after
difference. **Grove, Falls, Peaks, Cove and Hollow have no fixed spot and no visible
before/after still** beyond the shared hub arch.

## Not proven / not done

- **Fixed:** hub (meadow) locked-arch bramble coplanar pairs and stem crossings; Words
  Storysong stage top trim long crossing (partial — 12 short oak/gold crossings remain).
- **Not fixed:** Words puzzle stage roofs, Grove / Peaks / Falls / Cove / Hollow puzzle
  stage roofs (GLB not rebuildable here); cove lighthouse stone/slate roof crossings;
  falls mill frame/paddle crossings and LedgeShelf/WindPerch/FindLedge layer rows;
  peaks spire brass/stone 0.02 mm row; Falls bounce pad vs hourglass overlap; the 12
  short oak/gold crossings at the Storysong stage top; all rows listed under section 3
  above.
- No motion review (no video recording of the camera moving through a zone): z-fighting
  disappears when surfaces are separated, but no frame-by-frame flicker recording was
  taken. The flicker guard is a static coplanar check.
- No third-person walk of the zones was made in this piece: the stills use a free
  camera at fixed spots; gameplay paths, character occlusion and overhang silhouettes
  from the child's camera were not reviewed.
- Frame rate was **not measured** (no fps number is claimed). The geometry delta is
  tiny: 7 boxes moved 0–60 mm in z, and the stage GLB has the same triangle/vertex count
  and byte size.
- No full suite was run (piece 497 owns that); only the 8 guards named above.
- `docs/qa/486`, `489`, `464` row lists are Excel-like text lists from older scanners;
  rows were matched by node/surface name where the names still exist. Rows whose node
  names no longer exist in the live dump could not be matched one-to-one.

## Where a human should look

1. Meadow: walk to any locked hub arch and look through the bramble while moving — the
   stems should no longer shimmer. Check the unlock animation still opens the arch.
2. Words: stand at the stage front and look up at the gold trim over the top beam and at
   the two top post corners (12 short oak/gold crossings remain there, max 0.52 m).
3. Falls: the time hourglass standing in/over the south shelf bounce pad
   (`BouncePad_pad-shelf-south`, (6.4, 0.26, 23.75)) — is that overlap intended?
4. Grove / Peaks / Falls / Words / Cove / Hollow puzzle stages: the closed-stage roof
   models still cross each other (largest single rows in this scan). Needs the
   `puzzleArt.js` → GLB export in an environment with npm/three.
5. Peaks spire band at (0.20, 0.90, 15.40) and cove lighthouse slate/stone cornice — small
   (108 cm² / 10 cm²) and (2527 cm² at 13.6 mm), visible only at distance.

## Files changed by this piece

- `godot/world/adventure/island_runtime.gd` — thicket stem z stagger (20 mm per stem).
- `godot/tools/build_storysong_stage.py` — `TopTrim` z 4.12 → 4.170 (+ comment).
- `godot/assets/models/storysong-stage.glb` — rebuilt from the builder above.
- `godot/tools/roof_scan_496.mjs` — new Bun scanner (not run by the suite; dev tool).
- `godot/tools/qa496/qa_496_views.gd` (+ `.uid`) — new stills probe (not in the suite list).
- `docs/qa/496-roof-clipping-flicker.md` — this record.
