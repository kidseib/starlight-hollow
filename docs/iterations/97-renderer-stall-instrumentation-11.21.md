# 11.21 — both opening stalls are instrumented, and both remain red

Date: 8 December 2026
Version: `godot-alpha.11.21`
Branch: `godot-development`
Stamp: `builds/2026-12-08_0625_11.21/`
EXE: **197,084,296 bytes**, SHA-256
`5fcdd342c7a33cc06e6ae2a446a35b4040d42cd0771f410d9aa6e64c5bd30cc0`

## Verdict

The two repeatable stalls are no longer guesses. Both are renderer-side, both
reproduce from a cold shader cache in two consecutive fresh processes, and both
still fail the gate. **No frame-budget claim is made for 11.21.** Gameplay,
content, captions and the opening arc are unchanged.

## What was measured

### `golden_bud`

- Packaged first-five, final EXE, fresh process + cleared shader/Ogl caches:
  - run 1: **143.85 ms**, 329 draws
  - run 2: **136.70 ms**, 329 draws
  - 46/46 content checks, 0 failures, 0 soft locks,
    `performance_pass=false`, two beat frames over budget in both runs.
- The 143.85 ms spike itself records **15.99 ms process**, **5.53 ms physics**
  and **329 draws**. The next sample reports a contradictory **365.53 ms
  deferred process** time, so the process counter is not yet trustworthy at
  this beat.
- A separate GPU-profile probe on the final binary peaked at `mossy_vines`
  (`setup_cpu_ms=386`), not `golden_bud`. The earlier `setup_cpu_ms=566` was
  stage-misattributed and is withdrawn from the golden-bud claim.
- An earlier geometry diagnostic reported no new visible GeometryInstance3D
  node on the stall frame, but that probe is not retained and is not used as a
  claim here. Scene logic inside `_opening_complete` measured ~1.3 ms total.

### Lit payoff

- Opening probe, final EXE, fresh process + cleared caches:
  - run 1: **578.25 ms** (1 frame over budget)
  - run 2: **595.74 ms**
  - 23 checks, 1 failure (the payoff-frame check) in both. The added caption
    check passes.
- The payoff probe identifies **four new meshes and three new materials** on
  the lit frame, including `StarlightLanternPlinth`; the targeted plinth/sky
  warmup reduced the first run from **602.29 → 578.25 ms**, but did not remove
  the stall. The remaining ~470 ms is outside process and setup totals.

## What changed

- Added `setup_cpu_ms` to the packaged first-five spike record.
- Added `SAVE_WRITE_MS` to the QA save writer (writes measured 2.5–6.9 ms; save
  is not the cause).
- Added `-GpuProfile` to the Windows QA and first-five runners, and the
  `profile_first_five.ps1` direct packaged probe.
- Added the payoff plinth, sky ring and sleeping-return-lantern positions to the
  covered warmup, supported by the payoff probe's new-mesh log.
- Added the cold +5 s hand-off capture with its visible caption
  (`11.21-opening-handoff.png`); both hand-off assertions pass, and the caption
  presence is now its own check.
- Moved the opening probe's slow-frame mesh/material scan out of the measured
  frame and seeded its seen sets at mark time, so diagnostics no longer inflate
  the next frame's process time.
- Removed the unproven Starlight Lantern sky warmup and the unrelated lesson
  body cache; the payoff warmup that remains is the one supported by the
  new-mesh evidence.

## What did not work

Hub visibility/process warming, a temporary duplicate of the Star Tree crown
star, a warm camera on the GateBloom, first-play voice warming and the earlier
sky-only warmup did not remove the golden-bud stall. None of those experiments
are in the shipped tree.

## Evidence

- `godot/build/qa/11.21-ff-payoffwarm1/`
- `godot/build/qa/11.21-ff-payoffwarm2/`
- `godot/build/qa/11.21-opening-payoffwarm/`
- `godot/build/qa/11.21-opening-payoffwarm2/`
- `godot/build/qa/11.21-audit2-suite/`

## Remaining work

The golden-bud cost needs a renderer-level fix for the deferred setup batch, or
activation work moved off the visible frame without hiding the effect. The
payoff cost needs a GPU/driver trace finer than Godot's frame setup timer. Both
are documented and deliberately left failing; the gate was not relaxed.
