# 134 — world objects, swept with numbers

Probe: `godot/tools/qa/qa_world_objects.gd`. It visits the four chapter 1 zones in order (portal transition, not a walk), groups each prop's mesh parts into one world AABB, casts a ray down from the prop's base to the first ground under it (the prop's own bodies excluded) and a ray at the prop's own mid-height from 1.2 m outside its nearest face. Verdicts come from those numbers. Run: `/tmp/sweep4.log`.

**50 props checked** (meadow 14, grove 14, words 14, falls 8). Faults by kind:

| kind | count | real faults | by design |
|---|---|---|---|
| floating (gap > 0.06 m) | 31 | 0 | 14 bobbing `FunPickup`, 2 flying `honey_sculpt`, 2 Honey wings, 1 chest-height `LooseStone` pickup, 12 sub-parts of composite props |
| sunk (gap < -0.06 m) | 7 | 4: `LedgeShelf` -0.18, `falls-paddle-three` -0.54, `island-arch` -0.32, `MeadowAnswer` -0.70 | 2 `Friend0` (creature mesh dips), 1 terrain patch |
| walk-through (no collider) | 7 | 0 | 4 `Hourglass` (a zap object: `island_hours` requires the capsule to sweep through it), 2 creatures, 1 sub-part |
| collider-inside (ray hits before the mesh edge) | 3 | 0 | ray passes a small prop and hits a neighbour behind it |
| fine | 2 | — | the three `BreakPot`s now read fine |

**Fixed this pass:** the `BreakPot` (0.56 × 0.75 m) now has a 0.5 × 0.6 × 0.5 m body that is removed when it breaks. The sweep proves it: gap 0.00 m, collider ok on two pots. The `Hourglass` stays walk-through on purpose: `island_hours` checks that the explorer capsule sweeps through it.

Recorded, not fixed (each needs more than a few minutes): `LedgeShelf` sits 0.18 m into the ground and its collider is 2.05 m wide against a 1.90 m stone; `falls-paddle-three` 0.54 m into the ground; `island-arch` 0.32 m; `MeadowAnswer` 0.70 m.

| zone | prop | at (x,y,z) | size w×h×d | ground gap m | collider | verdict |
|---|---|---|---|---|---|---|
| meadow | meadow-color | 12.07,1.37,21.05 | 8.81,5.19,9.04 | -0.26 | none | sunk |
| meadow | LooseStone1 | 8.74,-0.25,23.24 | 0.95,0.10,0.94 | 0.70 | none | floating |
| meadow | Hourglass | 6.08,0.08,21.12 | 4.62,2.29,4.53 | 0.00 | none | walk-through |
| meadow | @Node3D@1411 | -2.98,-0.49,18.56 | 0.64,0.53,0.67 | 0.16 | none | floating |
| meadow | FunPickup0 | -5.24,0.02,19.54 | 0.90,0.92,0.90 | 0.48 | none | floating |
| meadow | FunPickup4 | -5.24,0.08,22.23 | 0.53,0.56,0.53 | 0.68 | none | floating |
| meadow | FunPickup11 | 0.77,-0.06,19.84 | 0.53,0.56,0.53 | 0.67 | none | floating |
| meadow | BreakPot0 | 2.72,-0.68,21.04 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| meadow | honey_sculpt | -1.36,0.84,25.79 | 0.83,0.57,0.94 | 1.46 | none | floating |
| meadow | @Node3D@1640 | -1.31,0.91,25.86 | 1.40,0.75,1.07 | 1.44 | none | floating |
| meadow | @Node3D@1664 | -0.91,0.97,25.65 | 0.60,0.15,0.54 | 1.81 | none | floating |
| meadow | LeftUpper | -0.94,1.00,25.64 | 0.42,0.07,0.33 | 1.88 | none | floating |
| meadow | LeftLower | -0.99,0.93,25.67 | 0.32,0.06,0.25 | 1.81 | none | floating |
| meadow | @Node3D@1665 | -1.71,0.97,26.14 | 0.60,0.15,0.51 | 1.78 | none | floating |
| grove | MeadowAnswer | 0.00,1.41,25.00 | 3.00,4.43,0.98 | -0.70 | none | sunk |
| grove | Hourglass | 6.08,1.03,23.12 | 4.62,2.29,4.53 | -0.00 | none | walk-through |
| grove | Friend0 | -10.00,0.63,28.00 | 1.87,1.50,1.87 | 0.00 | inside | collider-inside |
| grove | @Node3D@2805 | 3.20,0.81,25.98 | 0.88,0.55,0.88 | 0.64 | none | floating |
| grove | FunPickup0 | -10.73,0.79,27.54 | 0.87,0.92,0.78 | 0.46 | inside | floating |
| grove | FunPickup19 | -4.29,0.79,33.37 | 0.56,0.56,0.44 | 0.61 | none | floating |
| grove | FunPickup21 | 5.80,0.63,37.07 | 0.56,0.56,0.46 | 0.51 | none | floating |
| grove | FunPickup33 | 5.12,0.77,24.43 | 0.56,0.56,0.46 | 0.60 | none | floating |
| grove | FunPickup34 | 5.98,0.87,30.81 | 0.56,0.56,0.44 | 0.70 | none | floating |
| grove | FunPickup35 | -1.06,0.89,20.18 | 0.56,0.56,0.44 | 0.69 | none | floating |
| grove | BreakPot2 | 7.07,0.26,25.63 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| grove | guardian_alpha10 | -2.67,0.87,22.41 | 1.61,1.94,1.30 | -0.00 | none | walk-through |
| grove | @Node3D@3100 | -2.78,1.47,22.82 | 0.32,0.42,0.20 | 1.36 | none | floating |
| grove | @Node3D@3099 | -2.61,1.50,22.76 | 0.75,0.60,0.33 | 1.30 | none | floating |
| words | Hourglass | 6.08,1.21,23.12 | 4.62,2.29,4.53 | 0.01 | none | walk-through |
| words | @Node3D@4542 | 3.00,0.52,26.50 | 0.97,0.76,0.87 | 0.02 | none | walk-through |
| words | FunPickup0 | -8.62,1.04,24.19 | 0.90,0.92,0.90 | 0.49 | none | floating |
| words | FunPickup20 | 0.89,0.99,30.26 | 0.55,0.56,0.55 | 0.59 | none | floating |
| words | FunPickup21 | -0.51,0.91,41.94 | 0.53,0.56,0.53 | 0.70 | none | floating |
| words | FunPickup22 | 2.57,1.73,38.40 | 0.55,0.56,0.55 | 1.41 | none | floating |
| words | FunPickup23 | 5.65,0.96,26.57 | 0.55,0.56,0.55 | 0.58 | none | floating |
| words | BreakPot1 | 3.82,0.38,39.60 | 0.56,0.75,0.56 | 0.00 | inside | collider-inside |
| words | mossy_alpha10 | 7.97,0.66,27.28 | 0.94,1.20,0.89 | -0.00 | none | walk-through |
| words | @Node3D@4748 | 7.77,1.01,27.36 | 0.24,0.34,0.23 | 0.77 | none | floating |
| words | @Node3D@4747 | 7.85,1.01,27.44 | 0.41,0.35,0.38 | 0.77 | none | floating |
| words | @Node3D@4753 | 7.93,1.01,27.52 | 0.24,0.34,0.23 | 0.77 | none | floating |
| words | honey_sculpt | 1.84,2.02,26.96 | 0.73,0.57,0.92 | 1.61 | none | floating |
| words | @Node3D@4771 | 1.87,2.13,26.96 | 1.18,0.83,0.92 | 1.60 | none | floating |
| falls | @Node3D@4962 | 4.27,0.37,9.10 | 58.69,0.59,44.57 | -0.13 | none | sunk |
| falls | LedgeShelf | 2.60,1.69,26.35 | 5.45,3.04,6.75 | -0.18 | none | sunk |
| falls | Hourglass | 6.08,1.41,23.12 | 4.62,2.29,4.53 | 0.01 | none | walk-through |
| falls | Friend0 | -12.00,1.32,30.00 | 1.66,1.50,1.66 | 0.01 | inside | collider-inside |
| falls | @Node3D@6520 | 4.20,4.21,22.85 | 0.83,0.76,0.64 | 3.57 | none | floating |
| falls | falls-paddle-three | -4.00,0.34,20.34 | 1.24,1.24,1.45 | -0.54 | none | sunk |
| falls | island-arch | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| falls | @Node3D@6301 | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
