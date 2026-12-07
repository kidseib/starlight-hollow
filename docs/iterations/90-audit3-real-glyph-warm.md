# Iteration 90 — Audit 3: the glyph warm never ran

**Date:** 6 December 2026 · **Version:** `godot-alpha.11.7`
**Stamp:** `builds/2026-12-06_2100_11.7/`

## What the audit found

The third audit ran the stamped **11.6** EXE freshly and measured **133.79 ms
at `golden_bud`** (17.1 s), `frames_over_budget = 2`,
`beat_gate_pass: false`, 408 draw calls, 13.6 ms process, no voice or save
event. The previous stamp's "did not reproduce" was therefore false, and the
four clean 11.6 runs were insufficient sampling.

It also found why the 11.5/11.6 glyph warm could not have helped:

```gdscript
func _draw() -> void:
    if not is_instance_valid(explorer) or not explorer.active:
        return          # warmup ran before this became true
    ...
    if not glyph_warm_text.is_empty():   # never reached
```

`_warm_hidden_views()` runs before `explorer.set_active(true)`, so the warm
block was dead code in play. The `•` in the first golden-bud prompt therefore
rasterized its font-atlas entry on the beat.

## Fix

- The warm draw moved to the **top of `_draw`**, above both the active and
  start-card guards, while the veil covers the screen.
- `☀`, `◎` and `Ⅱ` added to the sample; `•`, `✓`, `✦`, arrows, music and UI
  marks were already there.
- The camera warm now turns **8 yaws × 3 pitches** from the exact approach spot
  the route looks up from, because the failing view drew 408 calls and the old
  cardinal orbit did not reproduce it.

## Evidence

Five packaged `-NoPrewarm` runs; run 1 is the first cold run of the new EXE
hash:

| Run | Max | >22.2 | Golden bud | Arch | Arrival | Solve | Replay | Practice | 2nd ring |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 14.83 | 0 | 13.00 | 10.42 | 11.11 | 9.76 | 9.10 | 11.71 | 13.99 |
| 2 | 14.65 | 0 | 11.99 | 10.49 | 9.70 | 6.76 | 10.95 | 10.64 | 12.28 |
| 3 | 16.67 | 0 | 11.11 | 10.42 | 12.09 | 6.66 | 9.36 | 10.47 | 11.67 |
| 4 | 15.00 | 0 | 12.55 | 10.61 | 10.88 | 7.73 | 8.60 | 12.45 | 13.01 |
| 5 | 14.00 | 0 | 13.24 | 10.42 | 9.59 | 7.72 | 8.60 | 10.46 | 11.67 |

Every run 46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks, p95
11.67–12.12 ms, mean 128.9–131.6 fps. One host-starved run (110 s, 30 checks,
route incomplete) was refused and is not stored.

## Suite

34 scripts, **2,470 PASS lines, no failing script, exit 0**
(`godot/build/qa/alpha11.7-suite5/`).

## Remaining

- Human, child, controller and touch review.
- The 14–17 ms startup/first-control frame is the next draw-cost surface.
- The 133.79 ms cause is attributed to the dead warm by signature and by the
  fix that now executes, not by a captured profiler trace.
