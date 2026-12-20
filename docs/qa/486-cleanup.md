# Piece 486 — cleanup of three notes from the piece 485 audit of 483

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`8c6d7b5bfbfbfbb7c17c28826efe5e9c69710eeb` ("485: audit the 483 scenery
batching change"), tree clean. Host `ErrorAlly`. No game limit, threshold,
performance bar, asset, save key, `godot/VERSION`, `project.godot`, Desktop
build or `starlight-build-11.78` clone was changed.

Code commit: `f5841f2abebb8835b0bad610a4f7ece11f53e366` ("486: restore slab
guard coverage, guard loose meadow merge, correct 483 record"). Record commit is
the one that adds this file.

## 1. Slab flicker guard reads hidden merged slabs again

File: `godot/tools/qa/qa_458_flicker.gd`.

- `_puzzle_slabs_line()` no longer skips `stage_slab` meshes because
  `is_visible_in_tree()` is false. Piece 483 hid the merged source slabs, so the
  check saw 0/24 Grove, 0/86 Falls, 0/36 Peaks, 2/22 Words, 0/38 Cove and 0/14
  Hollow. Marked `stage_slab` geometry is now read whether its mesh node is
  visible or hidden, like the Peaks bridge-vs-slab check. The old geometric
  fallback (trees without the meta) still filters on visible nodes.
- The check returns `{"line", "compared"}` and each PASS/FAIL row now prints
  `(N compared)`. A pair is skipped only when both slabs sit in mutually
  exclusive toggle groups of the same mechanism (`PuzzleNClosed` vs
  `PuzzleNOpen` vs `PuzzleNStep*`), because those are never shown together.
  This avoids false failures between a closed and open slab that overlap in
  the authored stage (Words `Puzzle1Closed` vs `Puzzle1Open` at 0.94 m, Cove
  `Puzzle0Closed` vs `Puzzle0Open` at 1.78 m and 1.36 mm) while still comparing
  pairs within one group and across different mechanisms.
- Proof it still fails on a real coplanar pair: ignored probe
  `godot/build/qa/486-work/probe486.gd` clones a hidden Grove `stage_slab` mesh
  in the same parent at the same transform. Before the clone: 23 compared, clear.
  After: 25 compared, FAIL `... and SlabDup486 slab tops 0.00 mm apart over
  67.87 m2`. Log: `godot/build/qa/486-work/probe2/probe486.log`, 3 checks / 0
  failures (the failure of the check is asserted).

Compared slab count on the clean gate (`flicker.log`), against the 485 audit's
full slab-mesh count:

| Zone | compared | full slab meshes (485) |
|---|---|---|
| Grove | 23 | 24 |
| Falls | 83 | 86 |
| Words | 20 | 22 |
| Peaks | 36 | 36 |
| Cove | 35 | 38 |
| Hollow | 14 | 14 |
| Meadow | 0 | none |

The small gaps are the check's size/shape filter (for example the 12.2 m
Puzzle2 slab in Words, and bodies taller than 0.8 m), not visibility.

## 2. Loose Meadow merge uses the batcher's full guard list

Files: `godot/world/static_geometry_batch.gd`, `godot/world/meadow_world.gd`.

- Added public `StaticGeometryBatch.is_mergeable(item, root)` as a thin wrapper
  around the existing `_mergeable()` guard list, so the loose Meadow pass does
  not duplicate or drift from it.
- `MeadowWorld._batch_static_art()` now filters loose direct `MeshInstance3D`
  children through `StaticGeometryBatch.is_mergeable(item, self)` after the
  contact-shadow skip. That covers `visible`, `visibility_range_begin/end`,
  `top_level`, queued-for-deletion, skin, script, material overlay and
  `static_batch_keep`. No visible change today: the gate still logs
  `STATIC263 merge=on groups=9 sources=556 batches=102` and draws are unchanged.

## 3. `STARLIGHT_QA_NO_MERGE=1` record correction

File: `docs/qa/483-perf.md`.

Picked the smaller true fix: the 483 record now says exactly what the switch
covers. `STARLIGHT_QA_NO_MERGE=1` turns off the older per-child batches and the
new GroveStory and MeadowWorld additions, and does **not** turn off the puzzle
stage-art merge in `island_runtime.gd` (no environment check there, as piece 485
measured). No runtime code was changed for this item, so the 485 audit's
unbatched run and every existing check keep the same behaviour.

## 4. Hollow added to the 483 record

File: `docs/qa/483-perf.md`.

The stage-art list is now Grove, Falls, Words, Peaks and Hollow, with the
measured Hollow build line: 1 group, 49 sources -> 5 draws.

## 5. Full gate on the committed tree

Command (tree clean at `f5841f2`, build folder is git-ignored):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/486-cleanup
```

`godot/build/qa/486-cleanup/suite-summary.txt` (run 2026-12-20 18:05:36 UTC):

```
commit=f5841f2abebb8835b0bad610a4f7ece11f53e366
tree=clean
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Matches 91 / 4,455 / 0. `flicker.log`: `QA qa_458_flicker: 63 check(s), 0
failure(s), 51 s` — 63 PASS / 0 FAIL, same row count as 483/485. No pre-existing
failure showed up.

Focused runs before the gate, ignored evidence under `godot/build/qa/486-work/`:
`flicker2/qa_458_flicker.log` 63 checks / 0 failures, exit 0; `probe2` as above.
`probelist/probe486_list.log` lists each slab with its toggle group and proved
the two cross-group pairs that a plain visible-hidden read would report.

## What is still not proven

- The slab check now compares all marked slabs outside mutually exclusive
  same-mechanism toggles; a pair of slabs that are only ever visible in
  different states of one mechanism is not checked against itself, by design.
- No visual walkthrough or new measurement was done; this piece changes only
  guards, one record and the loose-merge filter. Draw, material and frame
  numbers are those already measured in 483 and 485.
