# Iteration 95 — 11.19: a reason to walk

7 December 2026 · `godot-alpha.11.19` · branch `godot-development`

## The problem

11.18 fixed how the game feels but not why a child would keep going. The opening
was a route through props with lessons in it; there was no visible thing to reach
and no chapter that resolved. The direction for this pass was one loop in the
first ten minutes only: see a destination, get a small request from a character,
arrive, change the world permanently, then want the next thing.

## What changed

- **A visible destination.** `world/adventure/starlight_lantern.gd` adds a dark
  sky lantern at `(-38, 34, -38)` with a brass cage, waiting ember, halo, a
  tapered gold light tower and a thin line to the sky. It is the only new piece
  of opening scene structure and it is built from the existing `Scenery` kit.
  It is visible above the Meadow arch from the opening spawns and remains the
  tallest bright vertical on the horizon.
- **A character ask instead of a checklist.** Honey's opening line is now
  `opening-lantern-ask`: the little star wick is in the Grove storybook. The
  Grove line points at the book, the carrying line names the Words plinth, the
  near line notices the dark lantern, and the arrival line hands over the next
  want. Nine new Kokoro clips are baked and preloaded.
- **A permanent payoff.** The wick is a proximity pickup in the Grove storybook.
  Carrying it into the Words plinth auto-lights the lantern: the dark body
  becomes warm, the halo and beam brighten, light motes rise, `restore` plays,
  the music switches to `wishing-lights`, the celebration fires and
  `progress.story["star-lantern-lit"]` is saved. Reloading keeps it lit.
- **A reachable loop.** The Words arch now opens after three sunbeams so the
  child can physically reach the destination in the same session. The other
  later-island gates are unchanged.
- **The worksheet is gone from the opening.** All 14 opening stations (the 13
  prior flags plus `words-library`) carry `opening_arc: true`. Their authored
  prompts and hints remain on disk for later saves and lesson-budget auditing,
  but they are never spoken or captioned in the opening. The correct step pad
  or loose stone gets a temporary warm prop cue; no text tells the child what to
  do. The HUD objective card is hidden in Meadow, Grove and Words, the old idle
  `GUIDE` line is removed, and “Zap a sign” is suppressed in the three zones.
  Echo pads from 11.18 still demonstrate by character/prop.
- **Persistence.** `star-wick` and `star-lantern-lit` are allow-listed story
  flags, so a hostile save cannot invent them and old saves default cleanly.
- **Harness.** `tools/qa/qa_opening_loop.gd` starts from a new save, waits for
  real play, walks the real route with injected movement input, harvests
  pickups, takes the wick, lights the lantern, reloads the disk save and checks
  the permanent flag. It records `teleports=0` and `forced_control=0`; the third
  waypoint stops short of the plinth so the final two metres are walked rather
  than teleported. It captures spawn, both thirds, the payoff and a wide after
  frame.

## Measured

`qa_opening_loop`, run `godot/build/qa/11.19-opening-loop-final3/` at
1280×720, 9 checks / 0 failures:

- **88.9 s** from control to the lit lantern (bar: under ~12 minutes).
- **12 interactions** across the run, **8.1 interactions/min**; 7 fun pickups
  and 5 story beats.
- Destination body **visible=true** at spawn `(354, 86)`, at the Grove third
  `(362, 97)` and at the Words two-thirds `(362, 98)`, each with
  `rect=true frustum=true behind=false occluded=false`.
- `teleports=0`, `forced_control=0`.
- Payoff: `carrying=false`, `lit=true`, `payoff=true` at
  `(-37.86, -3.29, -33.86)`; the persisted `star-lantern-lit` flag survives the
  disk reload.

The shorter route does not re-measure the 11.18 pickup density. `first_sixty`
still reports **40 route pickups in Words** and **31 interactions/min** on the
dedicated density route; the opening-goal harness is deliberately an honest
walk to the destination, not a pickup farm.

## Verification

- The full suite was interrupted by a host timeout after 27 scripts. The logs
  for those 27 have no failures, and the remaining 21 scripts were rerun
  individually in `godot/build/qa/11.19-suite-remaining/`; every one reports
  0 failures. All 48 suite scripts therefore passed, but the run is recorded as
  two batches rather than one uninterrupted `qa.ps1` invocation.
- Focused opening, progression, lesson budget, physical lessons, story flags,
  voice preload, first-sixty and caption-layout smokes are 0-failure.
- The destination stills are `docs/screenshots/11.19-before/spawn-lantern-dark.png`
  and `docs/screenshots/11.19-after/payoff-starlit-lantern.png`; the payoff
  caption still is `payoff-honey-line.png`.
- The first packaged export used the old `project.godot config/version`
  (`11.18`), so the version check correctly refused it; it is retained as
  `builds/2026-12-08_0037_11.19-version-mismatch/` and is not the delivered
  stamp. The corrected export was rebuilt after updating `project.godot`.
- The Windows export is stamped at `builds/2026-12-08_0037_11.19/`:
  `StarlightHollow.exe` 197,079,928 bytes, SHA-256
  `bf14ba38bce1fc992ce482eb6f0ab6deaa0af5aa48c10dd24d511ba7e8f64d2e`,
  version `godot-alpha.11.19`, `BUILD.txt` and `SHA256.txt`. The packaged
  smoke on the real GPU is exit 0, version match, 78.5 fps mean, p95 13.33 ms,
  max 134.99 ms on a first-use frame, 1,089 mean / 1,730 max draws. This is the
  generic packaged boot slice, not the 11.18 first-five route gate; it records a
  first-use spike rather than hiding it.

## What a human still has to check

- Whether the lantern is genuinely **unmistakable to a child** at 1280×720 and
  at normal play distance, not merely visible in the harness projection. The
  capture was reviewed by the agent; no child or adult playtester has seen it.
- Whether the 88.9 s cold route feels like a first chapter or still too quick.
- Whether the diegetic cues (warm pad, gold trail, Honey's lines) are enough for
  a child who cannot read; no human listening or child session was run.
- Controller, touch, audio balance, and the full Windows build boot.
