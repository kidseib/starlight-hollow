# 165 — the Falls ground gets a shape

## Why

The game measures every zone's look from the real chase camera (`qa_look_play`:
mean, structure, colours, near band, on a 32x18 sample of the saved still). The
Falls read as the weakest or second-weakest on structure (0.121 in the brief,
0.126 measured on this tree before the change), because the middle, the bank and
the wind column's foot were all the same flat field. Both new ways to move (162)
live there, so a child spends time in the zone.

## What changed

`godot/world/adventure/island_runtime.gd`, one new `_add_falls_dress()` called
from the Falls branch of the build, plus a `falls_dress` handle and
`set_falls_dress_visible()` so a probe can measure the cost against a control.

Seven `MultiMeshInstance3D` batches under one `FallsDress` node: grass clumps in
drifts, low-poly leafy clumps, rounded boulders, a kerb of set stones on the worn
way, cream/gold flower drifts, a flag-stone ring at the wind column's foot and
four of a possible seven standing stones on its west arc (three sit inside the
shelf pad's 2.2 m cleared bed and are skipped). 495 pieces, 7 draws, no collider.

Known gap, not fixed: the cleared-spot list hard-codes the six node positions
instead of reading `bounce_pads`, `ledge`, `wind` and `wind_perch`. The same
coupling caused the 163 placement bug, so this belongs in a later pass.

No movement constant, shelf height, wind value, pad, colour, light, fog or
exposure was touched. No gameplay, no new mechanic.

## Two mistakes found and fixed while building it

1. **`_dress_multimesh` never applied the batch material.** The MultiMeshes
   rendered in the engine's default grey: the "grass" came out as grey-blue fans
   and the kerb as white slabs. One line (`node.material_override = surface`)
   fixed the palette; the stills before that line are not in `docs/`.
2. **The stills probe photographed her eye, not her view.** Without
   `_wait_control()` the explorer never gets control, the chase camera stays at
   her head (1.42 m from her feet), and every still was a lens with no child and
   no 4 m of ground behind her. The probe now starts play first and prints
   `third= blocked=` with the first shot.

## Evidence

- `qa_look_play`: falls structure 0.126 -> 0.129, colours 86 -> 94, 7 checks,
  0 failures. Ranking after: peaks 0.112, words 0.122, falls 0.129, grove 0.135,
  cove 0.139.
- `qa_165_falls_look`: 6 checks, 0 failures. Seven batches, 493+ instances, 0
  bodies, and 0 of 16 ray samples blocked on the worn way in to the shelf at
  ankle and waist height.
- `qa_165_falls_cost`, five runs: 15.02-16.91 ms at 1920x1050 (59.1-66.6 fps) and
  15.05 ms at 1280x720 (66.4 fps), 3 checks each, 0 failures. The added ground's
  cost is -0.01 to +0.24 ms across those runs and -0.18 ms in an independent
  audit: **below the noise floor**, so seven draws are not separable here. The
  45 fps floor is 22.22 ms and the frame held it with 5-7 ms to spare on this
  machine; no weak-hardware number exists.
- Stills `docs/qa/165-falls-look/`, five, 1920x1050 (the window's viewport), from
  the chase camera.
- Full suite: see `MISSION_STATE.md` for the run on this tree.

## Open

Nobody has played or walked this with a child, the measure barely moved, the fps
is one desktop machine, and no build or export was made.
