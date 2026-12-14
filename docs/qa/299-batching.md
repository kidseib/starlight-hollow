# 299 — batching the one-by-one meshes: the mesh count fell 40 %, the block did not move

**Outcome up front.** The batching works and the count is real: the opening view's
drawn meshes fell from **1,275 to 771 (−40 %)**, merged meshes rose from 78 to
187, and the still of the first playable frame is the same picture. **The block did
not move: 24,285 ms before and 24,466 ms after (medians of three runs each), and
the CPU burned inside it stayed at 47.4–47.9 s.** So the target is missed again, and
this time the number says something new and useful: **the cost does not follow the
number of things drawn.**

**Two rules kept:** no seal folder was read or written (every `--qa-out` was an
absolute path under `%TEMP%`), and no build was cut — the EXE below is a scratch
export in `godot/build/qa/299-exe/`. The version stays `godot-alpha.11.59`.

## 1. The suite I owed from 298

I left 298 with the suite at 34 of 72 logs. Overnight it reached **41 of 72 logs,
1,313 `PASS` lines, 0 `FAIL` lines**, and it was still running. **It never
finished, so there is no 72-log total and no exit code to report, and this note
does not invent one.** I stopped it to free the machine for 299's own runs and
copied what it had to `godot/build/qa/298-suite-stopped/`. Its tree was `21a782c`,
which differs from this piece's tree, so it proves nothing about this change.

**For 299 the full suite was not run at all.** The box ran out first. That is the
largest gap in this piece and it is stated here, not buried.

## 2. The buckets

| bucket | 298 count | now | what I did |
|---|---|---|---|
| blocked only by non-uniform scale | 466 | **248** | baked the scale into the vertices (change A) |
| pass every rule, still drawn one by one | 680 | **—** | flat per-material merge (change B) |
| transparent material | 32 | 32 | not touched |
| shader material | 18 | 18 | not touched |
| already in a batch | 78 | **187** | result of A and B |

| measure | before (298 census) | after (299 census) |
|---|---|---|
| visible meshes | **1,275** | **771** |
| meshes in a batch | 78 | **187** |
| owner groups | 528 | 412 |
| material keys | 212 | **219** |

Census command, unchanged from 298:

```text
../.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
  --audio-driver Dummy --script res://tools/qa/qa_298_census.gd -- build/qa/299/census-island.txt
CENSUS298 visible_meshes=771 merged=187 scripted=0 owners=412 material_keys=219
STATIC299 flat world sources=633 batches=107
STATIC299 flat island zone=falls sources=395 batches=68
```

Material keys rose from 212 to 219 because a batch is keyed on material **and**
shadow, GI mode and layers; the merge splits a few keys rather than merging them.

## 3. Change A — bake the non-uniform scale

`world/static_geometry_batch.gd`: a prop with a non-uniform scale used to be
refused, because `SurfaceTool.append_from` moves vertices as points and would
shade a stretched prop wrong. Now `_baked_mesh` moves the vertices by the
transform and the **normals and tangents by its inverse-transpose**, carrying
indices, UVs, UV2 and vertex colours through unchanged. A mirroring or flattening
transform (negative determinant) is still refused.

Measured by the census alone: non-uniform refusals **466 → 248**, visible meshes
**1,275 → 1,098**. Switch: `STARLIGHT_QA_NO_BAKE_SCALE=1` refuses them again.

## 4. Change B — the flat per-material merge, with the toggle guard

`merge_flat(root)` gathers every static mesh under one root — across authored
group boundaries — and batches it by exact material into that root. It is called
on the meadow world and on the island. **The guard is the important half:** a mesh
with a scripted or animated ancestor between it and the root is never baked,
because that ancestor is what hides or moves it later. The run prints
`STATIC299` counts, so the merge is proven, not assumed. Switch:
`STARLIGHT_QA_NO_FLAT_MERGE=1`.

| big owner | 298 meshes | what happened |
|---|---|---|
| `Puzzle1Closed` 75, `Puzzle4Closed` 72, `Puzzle0Closed` 69, `Puzzle5Closed` 63, `Puzzle3Closed` 37, `Puzzle2Closed` 33 | **349 (27 %)** | **skipped by the guard** — every tile sits under a scripted lesson that swaps open/closed state, so baking them would freeze the answer tiles. This is the one bucket a merge must not take. |
| `QuestTarget` | 50 | **skipped by the guard** (scripted quest node) |
| `Hourglass`, `WickBenchGear`, `FallsWheel` | 23, 11, 11 | **skipped by the guard** (animated) |
| `Friend0/1/2`, `Curio0/1/2` | 17 each, 10–11 each | **skipped by the guard** (scripted) |
| world scenery (633 sources) | spread over 516 small owners | **merged**: 633 sources → **107 batches** |
| island static scenery (395 sources) | the long tail | **merged**: 395 → **68 batches** |

**What the guard cost:** the six puzzle sets are 27 % of the opening view and they
are exactly what the guard must refuse, as the brief said. The 504 meshes the
merge did take are the long tail.

## 5. The block, six runs on one built EXE

`godot/build/qa/299-exe/StarlightHollow.exe`, **211,077,736 B**,
`godot-alpha.11.59`, built from this tree with `build.ps1`. Every run: 1920x1080,
`--audio-driver Dummy --qa-no-focus-pause --qa-start294`, one at a time, fresh
throwaway data root, absolute `--qa-out` under `%TEMP%`. Baseline = **both
switches on** (`NO_FLAT_MERGE=1`, `NO_BAKE_SCALE=1`); result = **both off**.

| run | first drawn frame | block (frame1 → first frame) | CPU in block | load before/after | AMD cache |
|---|---|---|---|---|---|
| base-r1 | 34,383 | **28,681** | 61.6 s | 25 % / 25 % | 28 files / 76,619,776 B |
| base-r2 | 29,185 | **24,199** | 47.7 s | 35 % / 46 % | 29 / 78,716,928 |
| base-r3 | 29,084 | **24,043** | 47.4 s | 44 % / 24 % | 29 / 78,716,928 |
| batch-r1 | 31,234 | **25,286** | 50.1 s | 17 % / 22 % | 29 / 78,716,928 |
| batch-r2 | 30,426 | **24,341** | 47.9 s | 24 % / 43 % | 29 / 78,716,928 |
| batch-r3 | 30,293 | **24,324** | 47.7 s | 39 % / 22 % | 29 / 78,716,928 |

**Medians: baseline 24,285 ms, result 24,466 ms. Taken back: 0 ms — the result is
181 ms slower, which is inside the spread.** The AMD cache gained **one file
(28 → 29, +2,097,152 B)** during `base-r1` and then held; that run is the only one
that started from the older cache, and its block (28,681) is the highest of the
six, which is why it is listed first and not hidden. No run after it compares a
cold state with a warm one.

**The CPU number is the finding.** 47.4–47.9 CPU-seconds inside the block in both
sets, against **504 fewer meshes**. Same work, 40 % fewer objects to do it with.
So the block is not per-object draw setup: it is per vertex, per pipeline or per
state change, and merging objects does not reduce any of those. **That is a
hypothesis from this measurement, not a proof** — it would be settled with vertex
counts per bucket or a driver-level trace, which this piece did not take.

## 6. The picture

Same camera, same probe, same moment (the probe's `control.png`, four frames after
control arrives), baseline and result, both 1920x1050:

```text
tools/qa/windows/qa_299_diff.ps1 -A <base control.png> -B <batch control.png>
SIZE a=1920x1050 b=1920x1050
DIFF299 samples=504000 mean_abs=0.63 max=215.3 pct_over_1=5.07 pct_over_8=1.57
```

**Mean difference 0.63 of 255, and 1.6 % of sampled pixels differ by more than 8.**
I opened both at 960 px: the same meadow at the same camera, the same child on the
same lit pad, the same caption and the same legend. The differences I can see are
the **animated motes and lantern glow** (they move between any two runs) and one
small red-and-white prop near the path that reads slightly differently. I found
**no missing, black or misplaced prop**, and the baked normals did not darken the
stretched props. **That is an eye check on one frame, not a proof about every frame
and every camera** — a zone-by-zone pass was not run.

## 7. What was skipped, and what is not proven

- **Not run: the draw-across-frames experiment.** The box ran out before it. It is
  still open, and this piece's result makes it less attractive, not more: if the
  work is per vertex or per pipeline, splitting one frame into twenty spreads the
  same total and only moves it.
- **Not run: the full suite.** No 72-log total, no exit code, no claim.
- **Not proven:** the cause of the 47 CPU-seconds; whether vertex count explains
  the block; whether a second camera or another zone shows a bake error; whether
  the merge changes any later frame (it should not — it is the same geometry).
- **Not touched:** the ~6.8 s floor (as the brief said), any ceiling, the child's
  first view, the seal folders.

## 8. Where the next piece should aim

Do not add more batching: it is measured and it does not pay. Measure **vertices
and state changes per first frame** — mesh surface counts, the number of distinct
pipelines the first frame binds, and whether the cost tracks either — with the
same six-run method and the same switches. The prize is still 297's **12.2 s of
18.9 s** of world content, plus the **6.8 s** floor that nobody has attributed.

**Nothing was changed to make any of this true.** The two changes stand on their
own measured counts, the block was measured six times on one EXE, and the number
that came back is the one written here.
