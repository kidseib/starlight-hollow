# 108 — A driver that looks, and a returns pass that did not earn its keep

Date: 9 December 2026. Branch `godot-development`, code `4b2fbbc` plus this note.

## Part A — the harness limit

The windowed `first_sixty` run stopped at 12/40 because the walker pressed
forward into the market crate at `(11,-1,22)`. The driver now looks before it
turns: at each physics frame it casts three rays (ankle, waist, eye) 2.1 m along
the aim, then at ±0.4, ±0.8 and ±1.2 rad, and takes the smallest heading whose
rays meet nothing. Smallest deviation first, so it still walks the trail.

Measured on this code:

| Run | Route points | Touches/min | Worst gap |
|---|---|---|---|
| windowed scenario (`15.flake3`) | **37/40** | **31.0** | **5.3 s** |
| headless suite (`15.suite`) | 31/40 | 27.0 | 4.6 s |

The crate wedge is gone and the windowed run now behaves like the suite. Two
honest limits remain:

1. **40/40 is not reachable in 60 s on this route.** The headless gate, which
   passes, reaches 31/40; the windowed run reaches 37/40. The 60-second clock is
   the density measure, not a route-completion measure. The remaining points
   are simply further than the walk covers in a minute.
2. The windowed worst gap is 5.3 s against the smoke's 5.0 s check, at the pond
   hedge between `(-0.38,-0.96,19.8)` and `(-5.45,-0.16,4.6)`: 15.9 m with a
   real hedge bend. The headless run is 4.6 s and green. I did not raise the
   ceiling. A tighter steering arc was tried and wedged at the market again
   (18/40), so it was reverted.

Suite on this code: **SUITE PASSED, exit 0** (`15.suite`), with the new check
"The opening hands control over before the clock starts" and the printed
`FIRST_SIXTY_WAIT`.

## Part B — the returns pass, built and withdrawn

Designed: three new secrets (a brass bell on the Meadow market crate, a paper
star up in the Grove arch, a painted pebble behind the Words arch post) and
three small lanterns that wake with the Star Lantern, one per opening zone.
Six new lines were authored and baked with Kokoro
(`secret-crate-2f9a1c40`, `secret-arch-6b3d7e21`, `secret-post-9c4e5a12`,
`return-meadow-3d1f8a55`, `return-grove-7e2b4c11`, `return-words-5a9f2d33`),
the trophy shapes (`bell`, `paperstar`, `pebble`) and a `ReturnLantern` prop
were written, and a walk-based probe (`qa_opening_returns.gd`) was run.

What the probe found (`15.returns`, 17 checks, 13 failures):

- the Words pebble works end to end: walking to it pays once;
- the Meadow crate bell is not reached by the walk (placement or crates in the
  way);
- the Grove arch star is not reached by the walk;
- none of the three lanterns woke (`RETURN_LANTERN` never printed), so the
  flag path from `checkpoint.story["star-lantern-lit"]` to the prop is wrong;
- narration ids are not captured by listening on `island.narrated` in the
  probe, so the "speaks its own line" checks cannot pass as written.

A feature that pays nothing, wakes nothing and speaks nothing is not ready to
ship, and there was no time left to debug and re-run the full chain. The whole
Part B change (content, prop, bake, probe) was reverted; the tree carries only
the Part A test change. The next pass should prove one zone with the probe
before building the other two, and should listen for the caption on
`game._record` rather than the island signal.

## What was not verified

No stamp was made: nothing that ships changed. The Windows build in
`builds/2026-12-09_1930_11.22-meadow-answer-dev/` (197,261,080 B, SHA-256
`e153ffd2…`) is still the build these tests ran beside. No child, controller or
listening review.
