# 109 — the Meadow return beat, proved by walking it (13.4)

**Date:** 2026-12-09. **Branch:** `godot-development`. **Commits:** `9605882`
(Meadow beat), plus this note's commit.

## What changed

- `godot/tests/first_sixty_smoke.gd`: Part A coda. The last three unreached
  trail points and the pond detour are printed and recorded in note 108. The
  walker and the 5.0 s gap check are unchanged.
- `godot/assets/adventure_voice/secret-crate-2f9a1c40.ogg` and
  `return-meadow-3d1f8a55.ogg`: two baked lines, logged in `docs/VOICE.md`
  before use.
- `godot/world/adventure/content.json`: the `meadow-crate-bell` secret at
  `(11.0, -0.75, 22.0)` — the market crate the trail already touches.
- `godot/world/return_lantern.gd`: the small standing lantern. Built at boot and
  hidden, so its mesh and material are warm inside the opening veil. It follows
  the `star-lantern-lit` flag every tick and answers once per visit.
- `godot/world/adventure/island_runtime.gd`: one lamp spot per opening zone
  (Meadow only in this build), the bell/paper-star/pebble trophy shapes, and the
  lamp's line routed through `narrated` so the normal caption path plays it.
- `godot/tools/qa/qa_meadow_return.gd`: the walk probe.

## Proof, from the run (`build/qa/16.meadow6`)

- The bell pays by walking the market row: child at `(11.0, -1.0, 22.0)`,
  treasure at `(11.0, -0.07, 22.0)`, distance 0.40 m. It leaves the world.
- Its caption appears on the HUD label the child reads:
  "A tiny brass bell on top of the crate! It rings when the wind finds it."
  A watcher records every distinct caption, because the mystery clue arrives
  1.4 s later and can replace it.
- The lamp exists at boot, dark; it wakes on the tick the flag flips
  (`RETURN_LANTERN ReturnLantern lit=true`), and the walk from the path takes
  **0.4 s**, well under the 20 s promise.
- Its caption appears on the HUD: "A small lantern by the path. It woke when
  the big light did."
- Reload with the same save: `paid=1 discoveries=1`, the bell is not rebuilt,
  the lamp is lit again, and walking the bell again pays nothing.
- **14 checks, 0 failures, exit 0.**

Debug that made it work, kept here because it is the whole job:

- The first bell at `(11.9, 0.55, 21.6)` never paid: the collector raises the
  declared `at` by the ground, so the treasure sat at y=1.23 while the child's
  feet were at y=-1.0 — 2.44 m away against a 1.85 m radius. Moving it to the
  crate at `(11.0, -0.75, 22.0)` put the node at y=-0.07 and the child 0.40 m
  away.
- The lamp never woke in the last pass because the build call never ran: the
  `_ready` insertion had silently not applied (`OPENING_LAMP build` never
  printed). This time the call is in `_ready` and prints every build:
  `OPENING_LAMP build id=meadow made=true at=(-9.0, -2.0, 11.0)`.
- The caption listener missed the line because it sampled once, after the walk,
  when the mystery clue had already replaced the text. The probe now watches
  every distinct HUD caption during the walk. The check fails if the text never
  appears.

## Grove and Words: written, then withdrawn

Both were built in this pass (star at `(3.2, 26.0)`, pebble at `(3.0, 26.5)`,
lanterns at `(-2.4, 24.0)` and `(-2.2, 24.5)`, four lines baked). The zones do
not exist as their own scenes — only `meadow.tscn` does — so proving them needs
a walk from the Meadow through the arch. That walk did not fit in the turn, and
unproven content is not shipped: all of it was removed, including the four OGGs
and their manifest entries. Next pass: extend `qa_meadow_route.gd`, which
already travels to the Grove, and prove one zone at a time.

## What was not verified

Chapter 1, chapter 2, the route probe, the suite, the build and the stamp were
re-run on this code; their numbers are in the final report. No human has played
the beat: a child's eye for "is the bell visible from the path" is still open.
