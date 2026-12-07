# Iteration 89 — Audit 2: real glyph warm, no leftover particles, seven-stage gate

**Date:** 6 December 2026 · **Version:** `godot-alpha.11.6`
**Stamp:** `builds/2026-12-06_1900_11.6/`

## Findings that were fixed

1. **Warmup particles were still visible.** `warm_stop()` set `emitting =
   false` but live particles lived out their 1.2 s / 0.65 s lifetimes; only the
   gate bloom was hidden. All three one-shots now also set `visible = false`
   and are made visible again by their start path.
2. **The HUD prompt glyph warm did not paint.** The 11.5 warmup wrote
   `hud.prompt_text`, but `Meadow._update_prompt()` rewrites it every
   `_process` before `_draw`, so the 17/19 px badge path was never warmed. A
   HUD-owned `warm_glyphs(text)` now draws the sample at 16/17/19/20/26 px in
   `_draw` for two covered frames.
3. **Two beat stages were ungated.** `practice_carry` (where a replay solve
   lands) and `second_pass_ring` are now in the gated set alongside
   `golden_bud`, `grove_arch`, `physical_lesson`, `physical_carry` and
   `replay_ring`.
4. **A direct EXE run could exit 0 with a failed performance gate.**
   `_finish` now requires `performance_pass`; only the explicit driver
   `-AllowPerformanceFailure` overrides it.
5. **A rejected run was stored as a route JSON.** It is now
   `GATE_REJECTED.txt` (summary only), so every stored route report meets the
   "no frame over 22.2 ms" constraint.

## Evidence

Four packaged `-NoPrewarm` runs, full route plus second pass:

| Run | Max | >22.2 | Golden bud | Arch | Arrival | Solve | Replay | Practice | 2nd ring |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 15.34 | 0 | 12.38 | 12.05 | 10.10 | 6.57 | 10.08 | 10.51 | 12.37 |
| 2 | 14.71 | 0 | 14.67 | 10.00 | 9.90 | 12.01 | 8.70 | 10.63 | 12.42 |
| 3 | 16.67 | 0 | 13.57 | 10.42 | 9.74 | 8.77 | 9.60 | 12.51 | 13.90 |
| 4 | 16.40 | 0 | 12.27 | 10.68 | 9.29 | 7.44 | 9.11 | 11.44 | 12.16 |

Mean fps 130.4–131.9, p95 11.67 ms in all four, 46/46 with 0 failures, 0 soft
locks, 0 teleports, 0 fallbacks. The worst gated beat is 14.67 ms.

The 136.69 ms audit frame did not reproduce in these runs or in a cold
bud-look probe. Its exact cause is unproven; what changed is that any
recurrence at a beat now fails the run, and the two plausible first-use causes
found in the code (HUD glyph rasterization and leftover warmup one-shots) are
closed.

## Suite

34 scripts, **2,470 PASS lines, no failing script, exit 0**
(`godot/build/qa/alpha11.6-suite4/`).

## Open

- Human, child, controller and touch review.
- The 14–17 ms second-pass walk and startup control frame are the next draw-cost
  surface.
- A starved host can still exceed budget; the run now fails instead of hiding.
