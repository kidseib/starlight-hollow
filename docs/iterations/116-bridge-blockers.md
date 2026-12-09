# 11.22 — the two blockers, named and partly fixed

## The 8 m blocker is Mossy, not a tree body

A diagnostic probe listed every static body within 2 m of (-7, 15):

    /root/SunbeamMeadow/Mossy/body at (-8, 0, 15) shapes=BoxShape3D
    /root/SunbeamMeadow/FunPass/FunPickup9 at (-5, 0, 15)
    /root/SunbeamMeadow/FunPass/FunPickup30 at (-9, 0, 14)

So the unnamed body the sight ray hit was **Mossy, the Meadow creature**, resting
at its opening-beat spot on path 4 at (-8, 15). The white round object in the
8 m stills was Mossy's body. The fun-pass pickups were left alone.

**Fixed:** Mossy's resting spot moves 2.8 m off the path (`first_at.z += 2.8` in
`world/meadow.gd`). The opening beat, its sunbeam and its greeting are unchanged;
the creature simply waits two steps to the side.

## The remaining 8 m obstruction

The still at 8 m after the move still shows a **tree trunk with round leaf pads**
in the centre of the frame, just left of the bridge. It is a visual tree whose
trunk has no body on the sight ray, so no probe names it as a collider. The
bridge's lanterns were raised in the model (shaft 1.30 → 2.35 m, pane at 2.82 m,
orb at 3.18 m, model hash `a56596ca1fd540e0b8ad2ced4ccc323fb2400cd3150d79ae8396121789e6fce8`) so the two warm lights clear the pickup and
creature line, and they do show. The trunk still cuts the deck's silhouette.

**Answer: the bridge still first reads as a bridge at 4 m.** The trunk, not the
creature, is the last obstruction. It must be named by node path (the tree scene
root is an unnamed `@Node3D@`) and moved or lifted; that is the next pass.

## The crossing still stops at 5.8 m

`qa_bridge_cross.gd` after both fixes: the child walks to 5.8 m from the deck
centre and stops with **velocity 0**, 0 frames on the deck, y = -1.51. Moving
Mossy did not change it, so the creature was not the obstacle either. The deck
top is only 0.15 m above that ground, well inside the step limit, so the stop is
not a step height. It is not yet explained. The probe fails 2 of 8 checks and
stays **out of `run_suite.sh`** until it passes.

## Frame time on the new code

90 frames per spot: 12 m avg 16.22 ms / worst 22.41 / 2 over; 8 m 16.77 / 22.20 /
0 over; 4 m 16.74 / 22.61 / 2 over; deck 16.63 / 23.48 / 2 over. The 26.82 ms
deck frame from the audit run did **not** repeat (worst 23.48 here). Treated as a
one-off so far, with two more runs needed before calling it settled.

## Count

**Landmarks stay 6/10.** No upgrade: the bridge does not read at 8 m (tree trunk)
and a child still cannot walk onto it (stop at 5.8 m, cause unexplained).

## Audit fixes after the stamp (code after 9ad882c, NOT in the stamp)

- The deck collider was built in world space and then the body was rotated, so
  the yaw swung the shape round the world origin: the bridge had **no deck
  collider under it**. The body now carries the transform and the shape sits at
  local zero.
- The 28 pond rim colliders formed an invisible post wall across both
  approaches. The rim skip now works in the bridge's own frame (|along| < 6.5 m,
  across < 3.0 m).
- After both fixes the walk probe moves: the child walks from 5.8 m to **4.4 m**
  and stops in the basin at **y = -1.76** (water is -1.72). No fall-through, no
  parapet clip, camera jump 0.02 m. Still 0 frames on the deck.
- What is left is the approach the request asked for: stone ramps from bank
  height to deck at both ends. Without them the child walks into the water at
  the foot, which is exactly what these numbers now show.
