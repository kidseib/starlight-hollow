# 11.21 — the two opening stalls are instrumented, measured, and still red

Date: 8 December 2026
Version: `godot-alpha.11.21`
Branch: `godot-development`
Stamp: `builds/2026-12-08_0625_11.21/`
EXE: **197,084,264 bytes**, SHA-256
`076cb52fd5ab65717af144babb2c1f7b047a312e648ed8819d787cd5e4ae732c`

## Verdict

The two repeatable stalls are no longer guesses. Both are renderer-side, both
reproduce from a cold shader cache in two consecutive fresh processes, and both
still fail the gate. **No frame-budget claim is made for 11.21.** Gameplay,
content, captions and the opening arc are unchanged.

## What was measured

### `golden_bud`

- Packaged first-five, final EXE, fresh process + cleared shader/Ogl caches:
  - run 1: **140.50 ms** at 16.235 s, 329 draws
  - run 2: **141.29 ms** at 16.261 s, 329 draws
  - 46/46 content checks, 0 failures, 0 soft locks,
    `performance_pass=false`, two beat frames over budget in both runs.
- GPU-profile run of the final EXE at the spike:
  - `setup_cpu_ms=566.0`
  - process 14.7 ms, physics 7.4 ms, 329 draws
  - GPU profile total for the surrounding frames ~10 ms
- A geometry probe run found **zero new visible GeometryInstance3D nodes on the
  stall frame**: the hub/GateBloom scene had already become visible on the
  preceding frame. The cost is deferred renderer setup being committed after
  the opening-completion activation, not a draw-call burst or a first mesh draw.
- Sub-timings in `_opening_complete` were only ~1.3 ms total (they are
  microseconds, not milliseconds), so script work is not the stall.

### Lit payoff

- Opening probe, final EXE, fresh process + cleared caches:
  - run 1: **602.29 ms** (process 8.97 ms, 111 draws, setup CPU 121 ms)
  - run 2: **604.25 ms** (1 failing check of 22)
- The remaining ~470 ms is outside the measured process and setup totals. It is
  the same beat that starts the lit voice clip. Warming the first playback of
  the lit and next-want clips under the veil did **not** remove it, so that
  experiment was removed rather than shipped as a false fix.

## What changed

- Added `setup_cpu_ms` to the packaged first-five spike record.
- Added `SAVE_WRITE_MS` to the QA save writer (writes measured 2.5–6.9 ms; save
  is not the cause).
- Added `-GpuProfile` to the Windows QA and first-five runners, and the
  `profile_first_five.ps1` direct packaged probe.
- Added the cold +5 s hand-off capture (`11.21-opening-handoff.png`) to the
  opening probe; both hand-off assertions still pass.
- Cached a lesson's collision bodies across `set_focus` calls instead of
  rescanning the subtree every time.
- Removed the unproven Starlight Lantern sky warmup (`destination_world_position`
  plus `next_want_points`). It did not remove the payoff stall.

## What did not work

Hub visibility/process warming, a temporary duplicate of the Star Tree crown
star, a warm camera on the GateBloom, and voice-clip playback warming did not
remove either stall. None of that scaffolding is in the shipped tree.

## Evidence

- `godot/build/qa/11.21-first-five-final1/`
- `godot/build/qa/11.21-first-five-final2/`
- `godot/build/qa/11.21-profile-final/`
- `godot/build/qa/11.21-opening-loop-final1/`
- `godot/build/qa/11.21-opening-loop-final2/`
- `godot/build/qa/11.21-suite-final2/`

## Remaining work

The golden-bud cost needs a renderer-level fix for the deferred setup batch
committed after the opening-completion activation, or activation work moved off
the visible frame without hiding the effect. The payoff cost needs a GPU/driver
trace finer than Godot's frame setup timer. Both are documented and deliberately
left failing; the gate was not relaxed.
