# Iteration 88 — The first-look audit, the HUD glyph, and a real beat gate

**Date:** 6 December 2026 · **Version:** `godot-alpha.11.5`
**Stamp:** `builds/2026-12-06_1830_11.5/` · **Supersedes:** `…_1800_cc72e14`

## What the audit broke

The 11.4 stamp claimed the four first-use beats no longer crossed the 22.2 ms
budget. An independent audit ran the same EXE once and got **136.69 ms at
`golden_bud` (17.122 s)** with `frames_over_budget = 1`; a previous audit run of
an earlier EXE had 141.78 ms at the same beat. The claim was withdrawn and the
stamp marked superseded.

The audit also found two defects in the change itself:

- `meadow.gd` started the opening burst and every lesson sparkle for the warmup
  but stopped only the gate bloom. Their 1.2 s and 0.65 s lifetimes could
  outlive the veil and appear around spawn.
- The warmup warmed only the 22/26 px caption labels. The HUD task card, goal,
  status and prompt are drawn with `draw_string` at 16/17/19/20 px. A new glyph
  there — `•` in "Look up • zap the golden bud", `✓` on the solve badge — could
  rasterize and upload its first atlas entry on the beat.

## The fix

- `opening_quest.gd` and `lesson_station.gd` gained `warm_stop()`; the warmup
  stops every one-shot before the veil lifts.
- The warmup draws every authored character at the HUD's real draw sizes by
  setting the goal, title, prompt and solve badge for two covered frames, and
  restores them exactly. It also warms the golden bud from eight cardinal
  eye-height views plus a five-step approach pitch arc, matching the route's
  turn-and-look-up.
- The first-five report gained `stage_max_ms`, `beat_stage_max_ms` and
  `beat_gate_pass` over `golden_bud`, `grove_arch`, `physical_lesson`,
  `physical_carry` and `replay_ring`; `performance_pass` now fails if any of
  them crosses 22.2 ms. The Windows driver throws on that and on a missing
  second pass over the bud/replay ring. A rare beat stall can no longer hide in
  the three-over-budget allowance.

## Evidence

Four stored packaged runs (1920×1080, `-NoPrewarm`, full route plus second pass):

| Run | Max | Beat-stage max | Golden bud | Arch | Lesson arrival | Lesson solve | >22.2 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | 15.05 | 11.43 | 11.28 | 11.43 | 9.73 | 6.63 | 0 |
| 2 | 13.89 | 11.11 | 11.11 | 11.11 | 10.10 | 7.39 | 0 |
| 3 | 16.76 | 12.83 | 12.83 | 11.28 | 11.55 | 6.16 | 0 |
| 4 | 15.54 | 14.93 | 14.93 | 10.49 | 10.75 | 9.72 | 0 |

Mean fps 130.1–131.5, p95 11.38–12.12 ms, each 46/46 with 0 failures, 0 soft
locks, 0 teleports, 0 fallbacks. Worst overall frames are first control
(16.76), the second-pass walk (14.84) and the floating sunbeam (15.54).

A fifth run under heavy host load hit **79.66 ms at `physical_lesson`** with
`process_ms = 80.66` on a 131-draw view and took five times as long as the
others. `beat_gate_pass` failed it and it is stored as
`loaded_host_failure_not_stored.json`, not counted as a pass. That is
descheduling, not a first-use draw, and the gate is now honest about it.

## Suite

34 scripts, **2,470 PASS lines, no failing script, exit 0**
(`godot/build/qa/alpha11.5-suite3/`). The voice-preload smoke remains the
version that asserts every manifest id is in the boot cache (149 total), not
that the cache equals the 118-entry manifest.

## Open

- Human, child, controller and touch review remain unproven.
- A starved host can still exceed budget; the gate fails it rather than
  excusing it.
- The second-pass walk and startup control view are the next draw-cost surface
  (14–17 ms), not first-use beat work.
