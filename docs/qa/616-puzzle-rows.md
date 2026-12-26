# Piece 616 — row-5 puzzle rows in the other five zones (partial: Grove gate and Hollow closed, rest handed off)

26 December 2026. Branch `godot-development`, start HEAD `8b7ff1b` (= origin,
tree clean). No build, no stamp, `godot/VERSION` stays `godot-alpha.11.75`,
Desktop untouched. The 110-minute stop was reached: **two of the five zones
have a verified fix; three zones and one puzzle node in Grove are left** (see
section 7). No gate, no probe run and no still was made before the stop.

## 1. Before numbers, from the same scanner 611 used

Fresh dump of the clean tree at `8b7ff1b`
(`godot/build/qa/616-work/dump_before/`, log `dump_before.log`), scanned with
`godot/tools/roof_scan_496.mjs <dump> <report> 15 cove,grove,hollow,peaks,words,falls`
(tolerance 15 mm, same as 611). Kept: `docs/qa/616/scan_before_all.txt`.

Zone totals before:

| zone | tris | surfaces | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|---|---|
| cove | 360821 | 1323 | 61 | 1569 | 14 |
| grove | 607656 | 1657 | 87 | 1613 | 28 |
| hollow | 784663 | 1438 | 47 | 2665 | 14 |
| peaks | 362589 | 941 | 64 | 4048 | 6 |
| words | 507534 | 1416 | 113 | 2597 | 19 |
| falls (already fixed, unchanged reference) | 558058 | 2461 | 123 | 3303 | 17 |

Section-5 (roof) rows that name `-puzzles/` stage art, per zone and puzzle node:

### cove — `cove-puzzles/Puzzle0Closed` (`cove-pebbles`, `buildShellGate`)
- `StaticBatch0 || StaticBatch3`: 12 crossings / 2.97 m (max 0.32)
- `StaticBatch1 || StaticBatch2`: 2 / 0.51 m
- `StaticBatch1 || StaticBatch3`: 2 / 0.38 m
- `StaticBatch0 || StaticBatch5`: 2 / 0.33 m
- `StaticBatch5 || StaticBatch6`: 2 / 0.32 m
- `StaticBatch0 || StaticBatch1`: 1 / 0.18 m
- total 21 crossings / 4.69 m.
- coplanar puzzle rows: `StaticBatch0 || StaticBatch11` 14.39 mm / 665.12 cm²
  (12 tri pairs); cross with living art `@MeshInstance3D@8931 || StaticBatch12`
  6.23 mm / 831.62 cm², `Mesh4 || StaticBatch11` 9.68 mm / 3.02 cm².

### grove
`grove-puzzles/Puzzle0Closed` (`grove-bramble`, `buildVeilGate`):
- `StaticBatch4 || StaticBatch8`: 8 crossings / 2.45 m (max 0.42)
- `StaticBatch1 || StaticBatch2`: 1 / 0.17 m
- total 9 / 2.62 m.

`grove-puzzles/Puzzle1Closed` (`grove-sounds`, `buildPatternLift`):
- `StaticBatch6 || StaticBatch7`: 4 / 1.68 m (max 0.56)
- `StaticBatch10 || StaticBatch12`: 4 / 1.31 m (max 0.38)
- `StaticBatch3 || StaticBatch4`: 4 / 0.83 m (max 0.25)
- total 12 / 3.82 m.
- coplanar internal: `StaticBatch10 || StaticBatch12` 4.00 mm / 2568.85 cm²
  (5 tri pairs).

### hollow — `hollow-puzzles/Puzzle0Closed` (`hollow-moon`, `buildVeilGate`, moths)
- `StaticBatch2 || StaticBatch4`: 8 crossings / 2.40 m (max 0.41)
- coplanar cross with living art: `hollow-moon-word` StaticBatch2 || `Puzzle0Closed`
  StaticBatch3, 6.35 mm / 64.95 cm² (8 tri pairs).

### peaks — `peaks-puzzles/Puzzle1Closed` (`peaks-lift`, `buildPatternLift`)
- `StaticBatch6 || StaticBatch7`: 14 / 5.29 m (max 0.56)
- `StaticBatch7 || StaticBatch8`: 15 / 4.88 m (max 0.45)
- `StaticBatch10 || StaticBatch9`: 16 / 3.73 m (max 0.28)
- `StaticBatch3 || StaticBatch4`: 4 / 0.83 m (max 0.25)
- `StaticBatch1 || StaticBatch10`: 2 / 0.67 m (max 0.52)
- total 51 crossings / 15.40 m.
- coplanar puzzle rows: `measure-bridge-static3 || measure-bridge-static4`
  9.97 mm / 12906.66 cm² (7), `measure-bridge-static2 || ...-static4` 4.99 mm /
  3536.72 cm² (10), plus `peaks-lift` vs `Puzzle1Closed` 12.63 mm / 1218.16 cm²
  and 14.99 mm / 64.81 cm².

### words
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

Falls before this piece (611 after): one puzzle row,
`StaticBatch1 || StaticBatch2 [falls-puzzles/Puzzle5Closed]`: 2 crossings /
0.44 m. This scan reproduces it exactly (17 roof pairs, 123 coplanar pairs,
3303 tri pairs).

## 2. What changed (done, verified)

Code: one edit in `src/world/puzzleArt.js`, `buildVeilGate`:

- The capstone (`DodecahedronGeometry(0.55)` scaled `(1.8, 0.6, 1)`, wax
  `moon` variant) sat at `y = 4.7`, base at 4.37 — 0.32 m inside the lintel top
  at 4.69. `StageDressing._replace_plates` (Godot) then stands a stone slab in
  the capstone's world footprint (`Puzzle0Closed/Node2/@Node3D@2730`), and that
  slab's base face crossed the lintel and posts: the roof rows
  `StaticBatch4 || StaticBatch8` (grove) and `StaticBatch2 || StaticBatch4`
  (hollow).
- The capstone now sits at `y = 5.03`: base 4.70, **5 mm clear above the lintel
  top** (4.69). The slab base follows it (5 mm above the lintel) and the
  crossing is gone. No change to node names, pivots, positions of the gate,
  the posts, the lintel, the curtain, the pocket, collision or any trigger;
  the capstone moves up 0.33 m. Comment added at the edit.

## 3. Exporter determinism and GLB changes

Node v22.14.0, `node scripts/export-godot-puzzle-stages.mjs <outdir>` from the
repo root.

- **Before the edit** (`glb_base/`): all six committed GLBs rebuilt
  byte-identical:
  - cove `075a68d3270a2a38c6dff602b8f3ffac7b9ff5956fcde5df0823d3f27a99f515`
  - grove `a846d671579a981e4f5582012402d30fc18c44583d6888ce4dc2d2aa726f8449`
  - hollow `6c18ce931c1fd59368143b46a002f56d58071cccfc15f296355fa961725be24d`
  - peaks `b020aaf5ce4f17889441dfe9ca2bbfccc62287fce419592e711c0f83cfb52bde`
  - words `7a759124d39c6ee3f63a7ab6b6dbfa731a80f7a82915b8510f10662a6425cc57`
  - falls `9eaddbb05881cf26a96837b327aff3ce9a298883824d3d3c381998833b2e6532`
- **After the edit** (`glb_after/`): cove, peaks, words and falls are
  **byte-identical** to the committed files; only the two zones whose
  `buildVeilGate` capstone changed differ, each by +4 bytes (one mesh's
  vertex buffer shifted up 0.33 m; the rest of the node/mesh layout is the
  same shape):

| file | before size / sha256 | after size / sha256 |
|---|---|---|
| `grove-puzzles.glb` | 2,346,816 / `a846d671…726f8449` | 2,346,820 / `b0638cb30fcd07d52c30f63b932c549bb894616479d2c91c1f4c68dd06728495` |
| `hollow-puzzles.glb` | 489,444 / `6c18ce93…725be24d` | 489,448 / `e021328cbed28bfb5b1d801b2311cba440a931027541858bf5c341ad9d229d8b` |

`grove-puzzles.glb` and `hollow-puzzles.glb` were copied into
`godot/assets/models/`, then `godot --headless --path godot --import` (exit 0,
`import_after.log`).

## 4. Scan after (same dump tool, same scanner, tolerance 15 mm)

Fresh dump at `dump_after/`, scan `docs/qa/616/scan_after_gh.txt` (grove and
hollow re-scanned; cove, peaks, words and falls GLBs unchanged, so their
before numbers stand).

| zone | coplanar pairs | coplanar tri pairs | roof crossing node pairs |
|---|---|---|---|
| grove before → after | 87 → 88 | 1613 → 1613 | 28 → **27** |
| hollow before → after | 47 → 47 | 2665 → 2662 | 14 → **13** |

Puzzle rows after:

- `grove-puzzles/Puzzle0Closed`: `StaticBatch4 || StaticBatch8` 8 / 2.45 m
  **gone**. One row remains: `StaticBatch1 || StaticBatch2` 1 crossing /
  0.17 m (max 0.17) — two bramble curtain leaves brushing each other. That is
  **below Falls' after numbers** (Falls: 2 crossings / 0.44 m).
- `grove-puzzles/Puzzle1Closed`: unchanged (3 rows, 12 / 3.82 m) — **left**.
- `hollow-puzzles/Puzzle0Closed`: **no puzzle row**. The coplanar cross
  `hollow-moon-word || Puzzle0Closed` 6.35 mm / 64.95 cm² is unchanged.
- The one new grove coplanar pair is snapshot drift on moving props
  (`FunPass/BonkBuddy`, `Oddities` — 12.85→12.86 mm, 48.29→48.28 cm², tri pairs
  unchanged), not from the puzzle art.

## 5. Proof made before the stop

- Before scan: `docs/qa/616/scan_before_all.txt` (all six zones).
- After scan: `docs/qa/616/scan_after_gh.txt` (grove, hollow).
- Exporter determinism before/after: `docs/qa/616/glb-after-hashes.txt`,
  `export_after.log`.
- Diagnostic per-node crossing dumps (used to find the causes):
  `docs/qa/616/cross_*.txt`, `maps.txt` (how each runtime `StaticBatchN` maps
  back to the GLB source meshes).
- After import: exit 0.

## 6. Not run (110-minute stop)

- **No gate suite.**
- **No probe re-runs** (`qa_611_windperch`, `qa_327_reach`, `qa_541_cam_occluders`,
  `qa_feel`, `qa_579_*`, `qa_599_*`, the five reds).
- **No stills.** No before/after capture of the Grove gate or Hollow Moonword.
- **No gameplay check** that the raised capstone reads right at child height.
  The capstone is 0.33 m higher in the gate's local frame (the gate is at
  normal scale). Its slab moves up with it; the gate, posts, lintel, curtain
  and interaction point do not move.

## 7. Handoff: what is done and what is left

Done and scan-verified:
- **hollow**: `Puzzle0Closed` (hollow-moon) — all puzzle roof rows cleared.
- **grove**: `Puzzle0Closed` (grove-bramble) — main row (8 / 2.45 m) cleared;
  one 0.17 m leaf-leaf row remains, below Falls' after level.

Left:
- **grove** `Puzzle1Closed` (grove-sounds, `buildPatternLift`): band/lintel
  (12-tri 4.8×1.16×0.16 band at arch y 3.3) and glyph tiles cross; rows
  `6||7`, `10||12`, `3||4`, plus internal coplanar 4.00 mm / 2568.85 cm².
  Cause seen in `cross_grove.txt`: the band's roof faces cut the glyph-tile
  walls (tiles sit at z 0.1 against a band whose front is at 0.08) and the
  glyph-tile meshes cross each other.
- **cove** `Puzzle0Closed` (`buildShellGate`): 6 rows, 21 crossings / 4.69 m.
  `cross_cove.txt`: the 6.1 m driftwood lintel (24-tri, y 5.33–5.85) runs
  through both coral doorposts (y up to 5.55); plus small cone shells vs
  lintel, shells vs arms, posts vs pebbles/arms rows.
- **peaks** `Puzzle1Closed` (`buildPatternLift`): 5 rows, 51 crossings /
  15.40 m — the same band/glyph-tile family as grove Puzzle1, plus the
  lintel/arch and stone-cap rows; coplanar rows 9.97 mm / 12906.66 cm² and
  4.99 mm / 3536.72 cm² in `peaks-bridge` (`measure-bridge-static`).
- **words**: `Puzzle0Closed` (`buildHollowWordTree`: four rows, 61 crossings /
  26.03 m — tree crown clumps and door/hollow parts cross each other);
  `Puzzle2Closed` (`buildRhythmGlade`: 2 rows, 16 / 4.00 m — glyph tiles vs
  static batches); `Puzzle3Closed` and `Puzzle4Closed` (`buildStoryTree`:
  each 4 rows, 35 / 8.71 m — `story-tree-static*` branches/leaves cross each
  other).
- The non-roof puzzle coplanar rows listed in section 1 are untouched.
- `godot/VERSION` untouched, no build, no Desktop change.

## 8. Commits and state

- Commit on `godot-development`: `src/world/puzzleArt.js` (capstone line +
  comment), rebuilt `godot/assets/models/grove-puzzles.glb` and
  `hollow-puzzles.glb`, this record and `docs/qa/616/` evidence. Pushed;
  HEAD = origin; tree clean.
- Scratch kept in gitignored `godot/build/qa/616-work/` (dumps, scans, maps,
  cross dumps, analyze scripts, glb_base/glb_after).
