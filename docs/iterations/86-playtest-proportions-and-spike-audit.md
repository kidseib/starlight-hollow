# Iteration 86 — playtest proportions, spike audit and a re-stamped first five

**Date:** 7 December 2026 (00:46 UTC build)
**Code:** `2318b11` on `godot-development`
**Build:** `builds/2026-12-06_1646_2318b11/` — `godot-alpha.11.3`, 212,182,728 bytes,
SHA-256 `62e970e937eafdc05d7e38a049aca1cb414acb0c27780b799a6509ce6eceeb9d`
**Tag:** none moved

## What the playtest said

Two decisions from the person testing the build:

1. A rare one-off frame spike is acceptable; a spike that repeats on a cadence, on every
   interaction, or reliably at the same moment is not.
2. "The scaling of the blaster compared to the leaf thing is way off."

## The proportion fix

The complaint was correct, and the direction was **the Starbolt was too small**.

Measured from the authored GLB bounds and the scene transform in the real camera:

| Tool | Authored bounds | Held transform | On-screen height at 70° FOV |
| --- | --- | --- | --- |
| Starbolt (before) | 0.300 × 0.440 × 0.292 m | scale 0.48, 0.92 m from the eye | 0.216 m → **≈21%** |
| Leafwhisk | head ≈0.35 m | scale 1.0, 0.79 m | ≈0.35 m → **≈36%** |

The Blaster node is scaled `0.48 → 0.64` and moved from `-0.92` to `-0.84` on the
camera's z axis. It now measures 0.288 × 0.306 × 0.564 m and reads ≈36% of screen
height, the same visual weight as the Leafwhisk; the Leafwhisk remains the larger
two-handed tool. The muzzle spark, emitter ring and recoil pose are children, so they
moved with it and no other code changed.

The Leafwhisk GLB also carries a stray `Mesh12` of 2.2 m with `albedo.a = 0` and
alpha-depth-pre-pass transparency. It never draws but inflates the model bounds; that is
why a bounds-only comparison can look worse than the picture. It was left untouched and
is noted for anyone measuring this model again.

Evidence: `godot/tools/qa/qa_tool_proportions.gd` prints the held and authored bounds and
captures both tools from the same camera and spot;
`builds/2026-12-06_1646_2318b11/proportions-starbolt.png` and
`…/proportions-leafwhisk.png` are the stills. Neither is a human visual review, and no
other aspect ratio was checked.

## The spike audit

The packaged EXE was driven through the whole first-five route three times with
`-NoPrewarm` (the product's own covered warmup, not the QA benchmark warmup).

| Run | Frames | Mean fps | Mean ms | p95 | p99 | Worst | Checks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 5,247 | 137.0 | 7.30 | 10.61 | 11.17 | 12.96 ms | 46/0 |
| 2 | 5,345 | 139.6 | 7.17 | 10.61 | 11.11 | 13.89 ms | 46/0 |
| 3 | 5,505 | 140.7 | 7.11 | 10.61 | 11.11 | 12.96 ms | 46/0 |

Every run: 0 soft locks, 0 teleports, 0 look/move fallbacks, real Play press, lesson
first/practice/replay and the disk reload all true.

**Verdict: no repeatable spike ships.** The worst frame stays within 12.96–13.89 ms
(72–77 fps), and it lands at a different moment in each run, so it is not attached to a
story beat, an interaction or a cadence. p95 is identical to the hundredth of a
millisecond across all three runs.

For completeness, the same route run from the editor on this machine does show three
recurring 32–55 ms frames at fixed beats: Grove arch opening (≈18.47 s), lesson arrival
(≈25.64 s) and lesson solve (≈36.8 s). They do not reproduce in the exported build, so
they are recorded as an editor/tooling observation and a future profiling item rather
than a shipping defect. The route's own `performance_pass` now uses mean ≥75 fps and
p95 ≤22.2 ms, and the report still carries every worst frame with its stage and nearby
events so a cadence can be spotted across runs.

## Verification run

- Three packaged first-five runs, 46 checks / 0 failures / 0 soft locks each
  (`builds/2026-12-06_1646_2318b11/SMOKE.txt`, `first_five.json`, `first_five_run2.json`,
  `SPREAD.txt`).
- The Windows driver's stricter manifest: exact 46 names, no duplicates, positive
  turn/pitch injections, `teleports == 0`, `play_pressed == true`, cold-open lines and
  cues, lesson first/practice/replay/reward and the save reload.
- Proportion capture: 5 checks / 0 failures, both tools held and photographed in the same
  camera, plus authored bounds printed.

## Not verified

- No human, child, controller, touch or broad-hardware playtest.
- No full headless suite rerun after the scene-value scale change; the change is a scene
  transform on the held model and the packaged route exercised it end to end. The next
  milestone gate still requires the full suite.
- The editor-only 32–55 ms stalls were measured but not fixed.
- Other aspect ratios and smaller screens were not reviewed.
