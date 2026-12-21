# 498 — Puzzle-stage roof rebuild and remaining 496 rows

Date: 2026-12-20 (UTC). Branch: `godot-development`. Work started on `765b744`
(piece 496). Piece 497 (another chat) was running on `godot/tools/qa/` in the
same worktree at the same time: no file under `godot/tools/qa/` was edited, no
suite was run, no stash, revert, reset or clean was used. `git pull --rebase`
could not run at the start because that chat had unstaged edits in the
worktree; `origin` was not ahead of `765b744` then.

During this piece that chat committed and pushed `dab1d28`, `ed5a519` (497:
tools and records only) and `9e11771` (499: `godot/world/storybook_scenery.gd`,
extra edge trees appended to the zones' tree MultiMeshes; the scanner skips
`Scatter`-named nodes, so the counts below are not affected). The final tree
is `9e11771` plus this piece; before stills and the 496 baseline scan are the
`765b744` state (old runtime scripts and old GLBs).

## 1. Toolchain

Node is not on PATH. The repo carries Node 22.14.0 in `.toolchain/node/node-v22.14.0-win-x64`
(Node v22.14.0, npm 10.9.2). `PATH` was prefixed with that folder.

Tools folder: `C:\Users\error\freebuff\tools` (never Documents).

```
cd /c/Users/error/freebuff/tools
npm init -y
npm install three@0.169.0
npm install @napi-rs/canvas
```

Installed versions (`C:\Users\error\freebuff\tools\package.json`):
`three ^0.169.0`, `@napi-rs/canvas ^1.2.1` (both resolved on 2026-12-20).
A Windows junction `StarlightHollow\node_modules` → `C:\Users\error\freebuff\tools\node_modules`
lets the builder scripts resolve `three` and canvas. `node_modules` is gitignored.

Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe`. Blender:
`.toolchain/blender-4.5.3-windows-x64/blender.exe` (not used this piece).

## 2. Stage model build (`puzzleArt.js` → GLB)

New exporter: `scripts/export-godot-puzzle-stages.mjs` (untracked → added in
this piece). It is `scripts/export-godot-adventure.mjs` narrowed to the puzzle
stages only (`optionalKinds`: `fallspuzzle/steps`, lift, bridge, gate, cairn,
shelf, story, rhythm…), same builders, same RNG seeds, same node names, same
pivots, same material bake and same GLTF export step. Command:

```
export PATH="$PWD/.toolchain/node/node-v22.14.0-win-x64:$PATH"
node scripts/export-godot-puzzle-stages.mjs [outdir]   # default godot/assets/models
```

Fidelity check before any art edit: the rebuilt "base" models in
`godot/build/qa/498-work/base/` have the same node, mesh, triangle and vertex
counts as the committed GLBs and **0 differing vertices** (`glbdiff.mjs`).

Reimport after the rebuild (must finish before dump, stills or guards):
`"$ENGINE" --headless --path godot --import` (the `.godot/imported/*-puzzles.glb-*.scn`
files were newer than the GLBs afterwards).

### Triangle / vertex / byte counts (before → after)

| GLB | tris | verts | meshes | nodes | bytes |
|---|---|---|---|---|---|
| cove-puzzles.glb | 15956 → 15956 | 25721 → 25721 | 421 → 421 | 480 → 480 (same names) | 1404804 → 1404792 |
| falls-puzzles.glb | 33434 → 33434 | 66814 → 66814 | 1007 → 1007 | 1150 → 1150 (same names) | 3471656 → 3472048 |
| grove-puzzles.glb | 24116 → 24116 | 66730 → 66730 | 167 → 167 | 228 → 228 (same names) | 2346676 → 2346816 |
| hollow-puzzles.glb | 4270 → 4270 | 12808 → 12808 | 61 → 61 | 98 → 98 (same names) | 489440 → 489444 |
| peaks-puzzles.glb | 8974 → 8974 | 20518 → 20518 | 169 → 169 | 211 → 211 (same names) | 831236 → 831120 |
| words-puzzles.glb | 32652 → 32652 | 63906 → 63906 | 183 → 183 | 245 → 245 (same names) | 2423820 → 2423868 |

Before bytes are the committed 496 files (`8ff7c31^` = `765b744`); after bytes
are the committed 498 files. Only vertex positions changed, and only in grove
and peaks (2 meshes, 78 vertices each, max move 40 mm: rim rocks, cone, post
caps, lintel, curl in `buildPatternLift`). Falls, words, cove and hollow have
0 differing vertices and the same node and mesh counts (`glbdiff.mjs`), but
their byte size changed because the JSON float text from the exporter differs
from the committed 496 file; the rebuild base already differed in byte size
from the committed 496 files before any art edit (cove 1404792, falls 3472048,
grove 2346760, hollow 489444, peaks 831064, words 2423868). No GLB was
hand-edited.

## 3. What was wrong and what was done, per row

### Row 1 — closed puzzle-stage roofs (grove, peaks, falls, words, cove, hollow)

The scan rows came from the Godot stage dressing, not from the exported art
alone. Three source causes were found and fixed:

1. **`godot/world/scenery.gd` `stone_slab`: the foot cut through the body.**
   Every replacement slab had a body (bottom radius 1.01 R at the base, top
   0.93 R) and a foot (top radius 1.02 R, bottom 0.96 R) standing inside the
   lower part of the body. The foot's top rim stuck out through the body side,
   so body side and foot side crossed in a ring around **every** slab in every
   zone (in the Grove alone this was the 51.90 m row, 30 crossings).
   Fix: the body now stands **on top of** the foot. Same total height
   (`max(height, 0.18)`), same top radius 0.93 R, foot height `max(0.34*height, 0.1)`,
   body height = total − foot, body bottom radius 0.99 R so the body base sits
   3 % inside the foot top as a ledge. No slab face crosses another; the slab
   top stays at the same height (the 462/458 slab guards still read it).
2. **`godot/world/adventure/stage_dressing.gd` `_replace_plates`: the roundness
   rule was only applied in `sweep()`, not in `dress()`.**
   The comment says "A plate is round; planks, docks and signboards are long,
   and they are left exactly as authored", but the test was
   `if visible_only and roundness < 0.65`. `dress()` therefore replaced the
   6 m arch lintel (roundness 0.11) with a 3 m radius, 0.4 m thick round slab
   and the bridge boxes (roundness 0.42) with 1.8–2.3 m discs. The lintel disc
   stood on the arch posts as a giant "umbrella roof" and crossed the post
   caps, the vector curl and the shelf. Fix: `if roundness < 0.65: continue`
   in `dress()` too (same rule as `sweep()`).
3. **`src/world/puzzleArt.js` `buildPatternLift`: authored parts crossed the
   stage slab** (all fixed at source, then rebuilt):
   - shelf rim rocks (9 Dodecahedron 0.42, scale y 0.6) had their centres on
     the shelf disc top (y 5.9), so the slab top plane (disc top + 4 mm) cut
     every rock through its middle (grove `StaticBatch7||8` 36 crossings
     16.40 m, peaks the same at peaks height). They now **rest on the slab
     top**: centre y = 5.85 + 0.004 + 0.001 + 0.2354 = 6.090 (bottom vertex
     1 mm above the slab top).
   - `shelfUnder` cone base reached 5 cm into the shelf disc, so its top rim
     crossed the slab base face in a 2.6 m radius ring (`StaticBatch1||11`
     36 crossings, 16.40 m in grove and peaks). Cone is now 3.32 tall at
     y 3.46: base y 5.12, 30 mm below the shelf disc bottom 5.15, apex still
     y 1.80.
   - arch post caps' top faces reached above the lintel top face and cut
     through the beam. The lintel now **rests on the cap tops** (lintel centre
     y 5.032: bottom 4.833, cap top 4.832) and the curl stands on the lintel
     top (curl y 5.335, lintel top 5.231).

Not fixed in row 1 (still in the scan, see table):
- **words** (47.45 m, unchanged): the closed hollow word tree (Puzzle0Closed)
  and the two story trees (Puzzle3/4Closed) have leaf-blob icosahedra and
  trunk cylinders that interpenetrate each other (crown clusters). These are
  authored foliage overlaps, not slabs; separating them needs a new crown
  layout (not done).
- **hollow** (2.40 m, unchanged): `gate-stone-static` arch stones cross each
  other (Puzzle0Closed).
- **falls** (15.21 m left, was 49.73): the number cairn (Puzzle5Closed, 84
  crossings 15.21 m) is a stack of slabs whose upper disc base sits 7 cm below
  the lower disc top; the lower disc body side crosses the upper disc base
  cap. In `StageDressing` stacked-slab separation only moves slabs whose
  planes are within 4 mm; the cairn stack (from the authored cylinder stack)
  needs a builder fix (step the stones so each rests on the one below).
- **grove** (6.44 m left, was 79.24): socket tiles cross the arch band
  (`StaticBatch6||7`, 1.68 m), a shelf slab crosses a 12-tri accent piece
  (`StaticBatch10||12`, 1.31 m), veil gate stones (`Puzzle0Closed`,
  2.45 m + 0.17 m), plus one 0.83 m beam/cap edge row.
- **peaks** (15.40 m left, was 77.47): the lift shelf slab base and shelf
  undersides at peaks height (5.29 m + 4.88 m + 1.06 m + 0.83 m + small) and
  measure-bridge step discs (`Puzzle0Closed`); the peak lift's remaining rows
  are the same lifted shelf/cap geometry at the Peaks ground height, not yet
  re-measured in detail.
- **cove** (4.69 m left, was 20.77): shell-gate pebbles/dome stones
  (`Puzzle0Closed`).

### Row 2 — Words: 12 oak/gold crossings at the Storysong stage top post corners

**NOT FIXED.** `godot/tools/build_storysong_stage.py` was not edited and
`storysong-stage.glb` was not rebuilt. Still `Stage_Stage_oak || Stage_Story_gold`
12 crossings, 3.55 m, max 0.52 at (-2.93, 5.23, 12.95).

### Row 3 — Cove: lighthouse slate/stone crossings

**NOT FIXED.** `godot/tools/build_cove_lighthouse.py` was not edited and
`cove-lighthouse.glb` was not rebuilt.

### Row 4 — Falls: mill frame/paddle and ledge/perch layers

**NOT FIXED** (builder/scene geometry untouched). Still in the scan:
`Frame_Mill_oak || Frame_Sawn_paddle` 28 crossings 26.85 m, `Rotor_Mill_oak ||
Rotor_Sawn_paddle` 28 crossings 9.70 m, `FindLedge` 26.93 m, `WindPerch` layers
14.4 m / 14.4 m / 13.89 m etc., `LedgeShelf` 7.87 m / 7.17 m. The fall of the
falls total in the table (49.73 → 15.21 puzzle length) is row 1 only, not row 4.

### Row 5 — Peaks: spire brass/stone row at 0.02 mm

**NOT FIXED.** `godot/tools/build_peaks_spire.py` was not edited and
`peaks-spire.glb` was not rebuilt.

### Row 6 — Falls: hourglass inside the south bounce pad

**FIXED.**
- Cause: every zone's default hourglass stand is `spawn + dir*8.5 + side*5.8`
  = (5.80, ·, 23.5) in Falls, with a base disc radius 0.98 m. The south pad
  `BouncePad_pad-shelf-south` is at (7.0, 24.0) with radius 1.15 m, centre
  distance 1.31 m → the base disc overlapped the pad
  (`BouncePad_pad-shelf-south || IslandHour/Hourglass` 11 coplanar tris
  7,068.87 cm² at 0.21 mm at (6.40, 0.26, 23.75)).
- Fix: `godot/world/adventure/content.json`, zone `falls` only, gets
  `"hour_at": [7.0, 0.0, 27.0]` (`IslandHour.stand_position` already reads
  `hour_at`; y is replaced by `_ground_at`). New measured stand from the dump:
  hourglass mesh at **(7.00, 0.39, 27.00)**. Ground there is 0.321 m.
- Clearances at the new spot: to pad-shelf-south 3.00 m (pad r 1.15 +
  hourglass r 0.98 = 2.13 needed → 0.87 m gap); to pad-trail (9.2, 28.4)
  2.60 m; to the trail walk line x = 4.2 is 2.80 m; to the grab stand
  (4.2, 25.4) 3.25 m; nearest authored prop within 2.6 m. Both the pads and the
  hourglass keep working (the hourglass is a normal layer-2 zap target and
  `island_hours_smoke` sweeps its stand).
- Pins: no guard pins the Falls hourglass position. The two pins that exist
  (`godot/tools/qa/qa_364_peaks_check.gd:23` and `qa_365_frame.gd:24`,
  hourglass (5.8, 23.5)) are for Peaks, which is unchanged. No check was
  loosened.
- Verified: `BouncePad` no longer appears anywhere in the final scan
  (`scan_after3.txt`, 0 rows; was 1 row in 496 `scan_after.txt`).

## 4. Scan before/after (496 scanner, final tree)

Tool: `"$FREEBUFF_BUN" godot/tools/roof_scan_496.mjs <dumpDir> <out> 15`.
Before = 496 final tree (`godot/build/qa/496-work/scan_after.txt`, dump
`dump_after3` of 496); after = this tree (`godot/build/qa/498-work/scan_after3.txt`,
dump `godot/build/qa/498-work/dump_after3`, taken after reimport).
"puzzle roof len" = sum of the listed roof-crossing row lengths whose path
contains `-puzzles/`, `story-tree` or `measure-bridge` (the report lists at most
the top 40 roof rows per zone; shorter rows are not in the list).

| zone | coplanar pairs | roof crossing node pairs | puzzle roof len (rows) |
|---|---|---|---|
| meadow | 35 → 35 | 10 → 10 | 0.00 (0) → 0.00 (0) |
| grove | 86 → 87 | 33 → 28 | 79.24 m (10) → 6.44 m (5) |
| falls | 141 → 138 | 52 → 54 | 49.73 m (3) → 15.21 m (1) |
| peaks | 58 → 55 | 10 → 6 | 77.47 m (9) → 15.40 m (5) |
| words | 116 → 114 | 21 → 21 | 47.45 m (14) → 47.45 m (14) |
| cove | 64 → 64 | 25 → 25 | 20.77 m (6) → 4.69 m (6) |
| hollow | 42 → 43 | 14 → 14 | 2.40 m (1) → 2.40 m (1) |

Notes on the small increases: grove coplanar 86 → 87 and hollow coplanar
42 → 43 are inside the ±1–2 run-to-run scatter of this scanner (scatter and
node-id noise, see 496). Falls roof pairs 52 → 54: the list diff shows no new
falls roof row in the top 40; the +2 are short rows below the listing cutoff
(the two Falls hourglass self-crossing rows moved with the stand and one
hourglass row is `IslandHour/Hourglass || IslandHour/Hourglass` 4 rows
1.12 m, which is the hourglass's own bulb/frame overlap and exists in every
zone). No `BouncePad` row remains.

## 5. Stills (same camera, same probe)

Probe: `godot/tools/qa496/qa_496_views.gd` (5 spots added for 498: grove
lift-arch, grove lift-shelf, peaks lift-arch, falls cairn, words hollow-tree,
words story-tree, cove shell-gate; the 8 original 496 spots are kept).
Command (windowed D3D12 1280x720, AMD Radeon Graphics):

```
"$ENGINE" --path godot --audio-driver Dummy --resolution 1280x720 \
  --script res://tools/qa496/qa_496_views.gd -- "$PWD/godot/build/qa/498-before"
```

Before = tree at `765b744` runtime scripts with the committed (old) GLBs
(`godot/build/qa/498-before/`, 15 PNGs). After = this tree
(`godot/build/qa/498-after/`, 15 PNGs). Both runs printed 15 `V496_SHOT`
lines with the same camera positions.

I looked at `grove-lift-arch.png` and `grove-lift-shelf.png` before/after:
before, a large round slab stood on the arch posts in place of the lintel and
the rim rocks were half sunk into the shelf disc edge; after, the lintel beam
rests on the post caps with the curl on top, and the rim rocks sit on the
shelf disc. I did not view the other 13 after stills.

## 6. Guards (final tree)

| guard | result |
|---|---|
| `qa_458_flicker.gd` (headless) | 63 PASS / 0 FAIL |
| `qa_492_hit_miss_guard.gd` (headless) | 31 PASS / 0 FAIL |
| `qa_490_hub_guard.gd` (headless) | 33 PASS / 0 FAIL |
| `qa_493_zone_flow.gd` (headless) | 7 PASS / 0 FAIL |
| `qa_489_look_flicker.gd` (windowed) | 15 PASS / 0 FAIL |
| `qa_495_first_guide.gd` (windowed) | 89 PASS / 0 FAIL |
| `qa_491_3p_aim.gd` (windowed) | 41 PASS / 0 FAIL |
| `qa_494_loading_splash.gd` (windowed) | 23 PASS / 0 FAIL |

Logs: `godot/build/qa/498-work/guards/` and `godot/build/qa/498-work/win_*/`.
No frame rate was measured; none is claimed. No full suite was run.

## 7. What is not proven

- Rows 2, 3, 4 and 5 are not fixed and not rebuilt (builders and scene code
  untouched). Row 1 is only partly fixed: words and hollow puzzle roofs are
  unchanged, and the falls cairn, peaks lift remainder, grove sockets/shelf
  accent and cove shell-gate remain.
- The scanner lists at most 40 roof rows per zone, so "puzzle roof len" is a
  truncated sum, not the total crossing length.
- The 13 after stills that were not viewed were not checked by eye.
- The peaks lift rows were not re-diagnosed after the slab changes (its
  remaining rows look like shelf/cone geometry at the Peaks height; not
  verified).
- Behaviour of the game in play (jumping on the pads, zapping the moved
  Falls hourglass) was not exercised; only the guard scripts above ran and
  the dump measured the new stand.

## 8. Files changed

- `scripts/export-godot-puzzle-stages.mjs` (new): puzzle-stage-only exporter.
- `src/world/puzzleArt.js`: `buildPatternLift` rim rocks, shelf cone, post
  caps, lintel and curl.
- `godot/world/scenery.gd`: `stone_slab` body on foot.
- `godot/world/adventure/stage_dressing.gd`: roundness rule in `dress()`.
- `godot/world/adventure/content.json`: `hour_at` for `falls`.
- `godot/assets/models/{grove,peaks,falls,words,cove,hollow}-puzzles.glb`
  (rebuilt by the exporter).
- `godot/tools/qa496/qa_496_views.gd`: extra 498 spots.
- `docs/qa/498-stage-roof-rebuild.md` (this file).

Evidence (gitignored): `godot/build/qa/498-work/` (base rebuild, dump_after,
dump_after2, dump_after3, scan_after1/2/3, logs, probes), `godot/build/qa/498-before/`,
`godot/build/qa/498-after/`.

## 9. Handoff — what is left

1. Words Storysong stage top post corners: `godot/tools/build_storysong_stage.py`,
   top trim/post cap oak vs gold by 3.55 m; rebuild `storysong-stage.glb`.
2. Cove lighthouse slate/stone: `godot/tools/build_cove_lighthouse.py`; rebuild
   `cove-lighthouse.glb`; keep the flicker guard's lighthouse lines.
3. Falls mill and ledge/perch: `FallsWheel` frame/paddle/rotor (26.85 m + 9.70 m),
   `FindLedge`, `LedgeShelf`, `WindPerch`/`WindColumn` layers in
   `island_runtime.gd` / `ledge_shelf.gd` / `wind_column.gd`.
4. Peaks spire brass/stone 0.02 mm: `godot/tools/build_peaks_spire.py`.
5. Puzzle roof rows left: words hollow tree + story-tree leaf blobs, hollow
   gate stones, falls cairn stack (step the stones), grove socket tiles vs
   arch band and shelf slab vs accent ring, peaks lift shelf remainder, cove
   shell-gate stones.
6. Optional: add the 498 exporter to the piece record or a build script so the
   next rebuild is one command.
