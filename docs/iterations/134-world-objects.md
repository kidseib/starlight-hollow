# 11.34 — the world objects, swept with numbers

## The sweep

`godot/tools/qa/qa_world_objects.gd` visits the four chapter 1 zones in order
(portal transition, not a walk), groups each prop's mesh parts into one world
AABB, casts a ray down from the prop's base to the first ground under it (the
prop's own bodies excluded) and a ray at the prop's own mid-height from 1.2 m
outside its nearest face. The verdict comes from those numbers. **50 props
checked** (meadow 14, grove 14, words 14, falls 8). The full table is
`docs/qa/134-world-objects.md`.

| kind | count | real faults | by design |
|---|---|---|---|
| floating (gap > 0.06 m) | 31 | 0 | 14 bobbing `FunPickup`, 2 flying `honey_sculpt`, 2 Honey wings, 1 chest-height `LooseStone` pickup, 12 sub-parts of composite props |
| sunk (gap < -0.06 m) | 7 | 4: `LedgeShelf` -0.18, `falls-paddle-three` -0.54, `island-arch` -0.32, `MeadowAnswer` -0.70 | 2 `Friend0` (creature mesh dips), 1 terrain patch |
| walk-through (no collider) | 7 | 0 | 4 `Hourglass` (a zap object: `island_hours` requires the capsule to sweep through it), 2 creatures, 1 sub-part |
| collider-inside (ray hits before the mesh edge) | 3 | 0 | the ray passes a small prop and hits a neighbour behind it |
| fine | 2 | — | the `BreakPot`s now read fine |

## Fixed

- **`BreakPot`** (0.56 × 0.75 m): the child walked through it. It now has a
  0.5 × 0.6 × 0.5 m body, removed with the pot when it breaks. The sweep proves
  it: gap 0.00 m, `collider=ok` on two pots.

The `Hourglass` stand stays walk-through on purpose: `island_hours` checks that
the explorer capsule sweeps through it, because it is a zap object, not a wall.
A first attempt gave it a body; that test failed, and the body came out again.

Recorded, not fixed (each needs more than a few minutes): `LedgeShelf` sits
0.18 m into the ground and its collider is 2.05 m wide against a 1.90 m stone
(the movement note's 7.5 cm per side); `falls-paddle-three` 0.54 m into the
ground; `island-arch` 0.32 m; `MeadowAnswer` 0.70 m.

## The stalls now face the path

The three square stalls turned from west (yaw -1.55, facing the Star Tree) to
north-west (yaw -0.47, -0.50, -0.60), so a child on the path sees the counter
fronts. The straggler keeps its west facing beside the trail.

Probe `qa_village_stalls` on the rotated set: **18 checks, 0 failures**,
clearance **2.13 m** (was 2.72), colliders **4/4**, walked inside **0**, min
collider clear **2.39 m**. The first run read 1 failure on the "thin" check
because it compared axis-aligned boxes: a rotated stall's mesh AABB grows while
its collider does not. The check now compares areas in the stall's own frame,
which is rotation-invariant. The collider itself did not change.

## The route log now prints both clocks

`qa_opening_loop.gd` adds `sim_seconds` (the sum of physics deltas since the
route started) and prints it beside the wall clock:

```
OPENING_LOOP_SIM seconds=70.2 wall=83.5 gap=13.3
```

The bar and the check still read the wall clock; nothing else changed. On this
green run the game simulated 70.2 s while 83.5 s of wall time passed. That gap
is the 13 s the earlier runs argued about; it is the machine, not the route.

## What was not done

No new art, no new systems. The game code changed only in object placement
(stall yaws), one prop collider (the pot), and the route log's second clock.
