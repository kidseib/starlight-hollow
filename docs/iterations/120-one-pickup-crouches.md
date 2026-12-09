# 11.26 — one pickup crouches, chapter 1 is whole again

## The regression, fixed properly

The wide pickup corridor (|along| < 14 m, |across| < 2.2 m) moved five to six
pickups 2.4 m off path 4 and cost the opening loop two interactions
(14 -> 12) and two fun beats (9 -> 7). Moving the single blocker 1.3 m or
2.4 m aside still cost one interaction (13 / 8): the pickup left its orbit.

**The fix that works:** the one pickup the 8 m ray hit
(`/root/SunbeamMeadow/@Node3D@1166/FunPass/FunPickup30`, at along 8.2 m,
across -0.16 m) now **crouches 0.45 m** instead of moving. Same place on the
route, same count, below the eye line.

    OPENING_LOOP: seconds=82.4 fun=9 story=5 interactions=14 per_minute=10.2
    destination={"one-third Grove":true,"spawn":true,"two-thirds Words":true}
    QA qa_opening_loop: 34 check(s), 8 failure(s)

**Chapter 1 is back to 14 interactions and fun 9.** The eight failures are the
same seven chapter-2 tail checks and the route max step.

## The walk frames, aimed level

The old walk-frames probe turned the whole body with `look_at`, which also tilted
the head and pitched the stills at the sky. It now sets **yaw only** and leaves
the camera at its normal near-level pitch. At 8 m the deck, its rail and one
lantern are visible between the path-side bushes; a trunk and a bush pad still
cross its left third, and the sunbeam spire rises behind it. At 4 m the deck,
both lanterns, both ramps and the water under the arch are plain.

**One sentence: the bridge reads at 6 m, and from 8 m to about 6.5 m a bush pad
and a trunk beside the path still cross its left edge.**

## Still open (not done in this pass)

- **The bridge frame still has no single owner.** `(-13.0, 7.5)` and the axis
  `(0.625, 0.781)` repeat in `meadow_world.gd`, `fun_pass.gd` and four probes.
  The owner-file change was not made because it would have invalidated the
  suite that was already running; it is the first item of the next pass.
- The sunbeam spire was not moved: with the camera level it no longer crosses
  the deck, only stands behind it.
