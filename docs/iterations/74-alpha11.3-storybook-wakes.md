# Iteration 74 — Alpha 11.3: The Storybook Wakes

**Date:** 5 December 2026
**Milestone:** 11.3 Faces and Places — first slice, released
**Code checkpoint:** `00a640e`
**Version:** `godot-alpha.11.3`, annotated tag object `df94d11` → `00a640e`
**Records:** `958348b`
**Cycle:** started 09:31:45; 1 h 14 min 19 s to the records commit, with the tag
commit at 1 h 13 min 49 s

## What is playable

Letterleaf Grove's storybook is no longer a stack of flat boxes. It is a
hand-authored Blender landmark: dark green leather boards with gold corner caps,
a fanned cream page block with printed lines and page-edge grooves, a rounded
spine with five raised gold bands, a ribbon falling between the pages, and two
loose leaves that breathe in the wind.

At night a **Moonribbon** waits at the foot of the plinth:

> A Moonribbon! It slipped out of the storybook. It was saving the page with the
> silliest word in the whole book.

It uses the ordinary proximity path. Walking into it hides the ribbon before its
deferred free, captions and voices the line, records `grove-moonribbon`, raises
the Codex treasure total to 19 and the found count by one, and keeps the find
across a reload.

## The art

`godot/tools/build_grove_storybook.py` builds the model from scratch in Blender
4.5.3 and exports `godot/assets/models/grove-storybook.glb`: **9 objects after
merging the static pieces by material** (down from 53 candidate draw calls),
**535,800 bytes**, SHA-256
`0ba31532c188714b010c9e3eefd50e232b88d902751c6cbae71da0b4a21a26d1`.
The model is authored at the landmark's local footprint (about 4.4 × 2.9 m,
bottom at 0.5 m) so the existing 1.35 landmark scale, stone plinth, collision box
and `ZapTarget` keep their old sizes. The plinth and collision stay procedural; the
five floating motes still hang in front of the pages.

The first Blender pass had the ribbon at the same depth as the loose leaf and it
shattered into red slivers in the render. The fix sat the ribbon proud of the
leaf, made the corner caps smaller and flat, widened the cover border, and added
a low emission to the paper so the pages do not go black at night. The first
in-game night still was a violet silhouette; the runtime now adds one warm
`OmniLight3D` in front of the pages. The final still is
`godot/build/qa/alpha11.3-moonribbon6/grove-storybook-night.png` (player camera,
three-quarter view, 35 s run).

The loose leaves are named `PageLeft` and `PageRight`. `_tick_landmark` moves
them by ±0.035 rad on a slow sine, and reduced-motion stills them. If the GLB is
missing, the landmark falls back to a dark slab and the find still works, so
content loading cannot fail just because an import was skipped.

## The find

`grove-moonribbon` is authored at `(12.3, -0.168, 0.8)`, on the walkable ground
in front of the plinth, with `hour: "night"`, trophy `ribbon`, reward 12 and the
baked clip `secret-grove-moonribbon`.

The first placement at `(13.4, -0.168, -0.95)` looked tucked into the pages but
sat inside the landmark's 2.2 m round base collider. The native capture walked
forward for 180 physics frames and stopped **1.97 m** away, outside the 1.85 m
discovery radius; `WALK_MISS` recorded the start, end and target. Moving the find
to the front foot of the plinth removed the collision trap and kept the shot.
This is why the line says the ribbon slipped out of the book.

The `ribbon` trophy is a new procedural shape: a narrow strip, a split V tail and
a gold ring, all emissive enough to read in the dark. It is not a recoloured
existing trophy.

## Verification

- `island_hours_smoke`: **122 checks, 0 failures**; the 11.2 110 checks plus the
authored-model node, the live leaf flutter, the reduced-motion hold, the night
window, the shipped recording, hidden-at-dusk, visible-at-night, walk-in
discovery, removal, reload and ledger increment.
- Native `qa_moonribbon_capture`: **16 checks, 0 failures in 35 s**
  (`godot/build/qa/alpha11.3-moonribbon6/`). It frames the book through the
  player camera, walks into the ribbon through the real proximity path, checks
  the caption and removal, opens the Codex, and reloads.
- Full gate on the tagged tree (`godot/build/qa/alpha11.3-gate3/`):
  **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 103/0 campaign in 579 s**
  (campaign 355 s), **504 turn / 49 pitch injections**, exit 0.
- Stills inspected: `grove-storybook-night.png`, `grove-moonribbon.png`,
  `grove-moonribbon-found.png`, `grove-moonribbon-ledger.png`. The Codex shows
  `Treasures 1 / 19`; the found caption is the Moonribbon line. Not a human
  visual review.

The first full gate run (`godot/build/qa/alpha11.3-gate/`) passed the suite but
failed the campaign at the Falls wheel: the QA walk got stuck 5.0 m short after
54 dodges and could not place `falls-paddle-one`. A campaign-only rerun passed
that same step, proving it was a route pocket rather than a Grove regression.
The harness was then fixed instead of rerun until lucky: `_walk_to` retreats
every fourth stuck before strafing, and `_use_from` tries three alternate
approach points. The hardened campaign passed **103/0 in 373 s**, and the final
gate passed both halves. The pocket is closed.

## What this cycle did not do

- Nine of W-09's ten most visible placeholders remain. This slice replaced the
  Grove storybook only; the Falls wheel, Peaks spire, Words stage, Cove
  lighthouse and the island prop repeats are still procedural.
- No human listening, loudness, child-paced, controller, touch or human visual
  pass.
- The QA harness hardening is test-only. It does not change player movement,
  collision or the Falls wheel; it changes how the automation escapes props.
