# Iteration 86 — playtest proportions, spike audit and a re-stamped first five

**Date:** 7 December 2026 (01:03 UTC build)
**Code:** `e3e5f40` on `godot-development`
**Build:** `builds/2026-12-06_1714_e3e5f40/` — `godot-alpha.11.3`, 212,183,128 bytes,
SHA-256 `4e151e6d2ff9f484d4f9dbf81a82ec608cef66ea5017f8825cf3157200b261a6`
**Tag:** none moved

## What the playtest said

Two decisions from the person testing the build:

1. A rare one-off frame spike is acceptable; a spike that repeats on a cadence, on every
   interaction, or reliably at the same moment is not.
2. "The scaling of the blaster compared to the leaf thing is way off."

## The proportion fix

The complaint was correct, and the direction was **the Starbolt was too small**.

Measured from the authored GLB bounds and the camera transform at 70° FOV (projected
height is `h / (2 * distance * tan(35°))`):

| Tool | Authored height | Held transform | Projected screen height |
| --- | ---: | --- | ---: |
| Starbolt (before) | 0.230 m held | scale 0.48 → 0.230 m, 0.92 m from the eye | **≈18%** |
| Leafwhisk drawn body | 0.386 m held | scale 1.0, 0.79 m | **≈35%** |
| Starbolt (after) | 0.440 m | scale 0.64 → 0.306 m, 0.84 m | **≈26%** |

The Blaster node is scaled `0.48 → 0.64` and moved from `-0.92` to `-0.84` on the
camera's z axis. It now measures 0.288 × 0.306 × 0.564 m and projects to ≈26% of screen
height, so the pair read as the same family of tools while the Leafwhisk remains the
larger, two-handed one. The muzzle spark, emitter ring and recoil pose are children, so
they moved with it and no other code changed.

The Leafwhisk GLB also carries a stray `Mesh12` of 2.2 m with `albedo.a = 0` and
alpha-depth-pre-pass transparency. It never draws but inflates the model bounds; that is
why a bounds-only comparison looks worse than the picture. It was left untouched and is
noted for anyone measuring this model again.

Evidence: `godot/tools/qa/qa_tool_proportions.gd` prints the held and authored bounds and
captures both tools from the same camera and spot;
`builds/2026-12-06_1714_e3e5f40/proportions-starbolt.png`,
`…/proportions-leafwhisk.png` and the both-tools frame `…/proportions-together.png` are the
stills; the tool measures only meshes that draw, so the invisible 2.2 m mesh cannot
inflate the number. Neither is a human visual review, and no
other aspect ratio was checked.

## The spike audit

The packaged EXE was driven through the whole first-five route three times with
`-NoPrewarm` (the product's own covered warmup, not the QA benchmark warmup). The route now
counts frames over the 22.2 ms (45 fps) budget and fails above three of them, so a cadence
fails the gate instead of being argued about.

| Run | Frames | Mean fps | Mean ms | p95 | p99 | Worst | >12 ms | >15 ms | >22.2 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 5,607 | 139.3 | 7.18 | 10.89 | 11.53 | 13.33 ms | 7 | 0 | **0** |
| 2 | 5,613 | 139.5 | 7.17 | 10.96 | 11.90 | 15.34 ms | 44 | 1 | **0** |
| 3 | 5,433 | 138.9 | 7.20 | 10.88 | 11.43 | 14.69 ms | 21 | 0 | **0** |

Every run: 46 checks, 0 failures, 0 soft locks, 0 teleports, 0 look/move fallbacks, real
Play press, lesson first/practice/replay and the disk reload all true.

**Verdict: no frame over budget, so no spike.** Frequency: **0.1%, 0.8% and 0.4% of
frames crossed 12 ms; 0, 1 and 0 crossed 15 ms; none crossed 22.2 ms.** The slowest
frames repeat in the same window — the first Leafwhisk and sunbeam beats at 12.8–15.5 s,
plus the first sampled frame at the handoff — at 13.33–15.34 ms, 7–9 ms under the budget.
That is a small repeatable cost, not a hitch; p95 is 10.88–10.96 ms and p99 is
11.43–11.90 ms.

**One later run of the same stamped EXE, on a loaded host, produced a single 141.78 ms
frame at `golden_bud` (17.15 s) with 391 frames over 12 ms; a second run on that host was
clean.** The three-run sample therefore under-samples a rare first-use stall at that beat.
The gate allows up to three over-budget frames, so it passes that run, but the beat is
recorded as open work rather than as a proven-clean build.

For completeness, the same route run from the editor on this machine does show three
32–55 ms frames at fixed beats: Grove arch opening (≈18.47 s), lesson arrival (≈25.64 s)
and lesson solve (≈36.8 s). They do not reproduce in the exported build, so they are
recorded as an editor/tooling observation and a future profiling item rather than a
shipping defect.

## Verification run

- Three packaged first-five runs, 46 checks / 0 failures / 0 soft locks each
  (`builds/2026-12-06_1714_e3e5f40/SMOKE.txt`, `first_five.json`, `first_five_run1.json`,
  `first_five_run2.json`, `SPREAD.txt`).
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
