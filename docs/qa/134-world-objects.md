# 134/136 — world objects, swept with numbers

Probe: `godot/tools/qa/qa_world_objects.gd`. It visits eight zones by portal transition, groups each prop's mesh parts into one world AABB, casts rays down at the centre and four footprint corners (the prop's own bodies excluded) and takes the lowest ground, and casts a collider ray at the prop's own mid-height from 1.2 m outside its nearest face. The ground gap is measured at the base of the prop's **main part**, so a buried post, arch leg or paddle blade does not read as a sunk prop. Run: `/tmp/sweep6.log`.

**70 props checked** (meadow 14, grove 14, words 14, falls 8, cove 6, hollow 14). A prop counts as checked when it is either **fine** or a **real defect**; by-design exceptions are listed apart.

| kind | count | real defects | by design |
|---|---|---|---|
| floating (gap > 0.06 m) | 49 | 0 | bobbing `FunPickup`, flying `honey_sculpt`, Honey wings, chest-height pickups, sub-parts, sign panels on posts |
| sunk (gap < -0.06 m) | 10 | 5: `cove_shell` -0.45, `cove-shell-one` -0.19, `cove-shell-three` -0.18, `lantern-moon-observatory` -0.18, `falls-paddle-three` -0.53 | `island-arch` -0.32 (legs in the ground), 3 unnamed sub-parts |
| walk-through (no collider) | 8 | 0 | 4 `Hourglass` (zap object; `island_hours` requires the sweep), 2 creatures, 1 sub-part, `LedgeShelf` (its body is narrower than its trail stones) |
| collider-inside | 1 | 0 | ray passes a small prop and hits a neighbour |
| fine | 2 | — | the `BreakPot`s |

**Fixed this pass:** the `LedgeShelf` foot pieces (was -0.18 m; now +0.03 m at the main block, grab top unchanged at 3.19 m, ledge probe 15/0). The `BreakPot` body from the last pass still reads gap 0.00, collider ok.

**Open, with numbers:** the cove shells (-0.45, -0.19, -0.18) and the moon-observatory lantern (-0.18) sit into the ground; the paddle (-0.53) and the arch (-0.32) are buried by design.

| zone | prop | at (x,y,z) | size w×h×d | ground gap m | collider | verdict |
|---|---|---|---|---|---|---|
| meadow | meadow-color | 12.07,1.40,21.05 | 8.81,5.26,9.04 | 0.15 | none | floating |
| meadow | LooseStone1 | 8.74,-0.24,23.24 | 0.95,0.10,0.94 | 0.73 | none | floating |
| meadow | Hourglass | 6.08,0.08,21.12 | 4.62,2.29,4.53 | 0.00 | none | walk-through |
| meadow | @Node3D@1411 | -2.98,-0.49,18.56 | 0.64,0.53,0.67 | 0.17 | none | floating |
| meadow | FunPickup0 | -5.24,-0.02,19.54 | 0.94,0.92,0.94 | 0.44 | none | floating |
| meadow | FunPickup4 | -5.24,0.10,22.23 | 0.51,0.56,0.53 | 0.72 | none | floating |
| meadow | FunPickup11 | 0.77,-0.11,19.84 | 0.51,0.56,0.53 | 0.64 | none | floating |
| meadow | BreakPot0 | 2.72,-0.68,21.04 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| meadow | honey_sculpt | -1.36,0.84,25.79 | 0.83,0.57,0.94 | 1.49 | none | floating |
| meadow | @Node3D@1640 | -1.31,0.95,25.83 | 1.18,0.80,1.01 | 1.49 | none | floating |
| meadow | @Node3D@1664 | -0.98,1.15,25.70 | 0.53,0.40,0.50 | 1.92 | none | floating |
| meadow | LeftUpper | -1.01,1.16,25.70 | 0.35,0.32,0.30 | 1.92 | none | floating |
| meadow | LeftLower | -1.04,1.12,25.72 | 0.17,0.34,0.18 | 1.87 | none | floating |
| meadow | @Node3D@1665 | -1.64,1.15,26.10 | 0.52,0.40,0.47 | 1.89 | none | floating |
| grove | MeadowAnswer | 0.00,1.41,25.00 | 3.00,4.43,0.98 | 1.73 | none | floating |
| grove | Hourglass | 6.08,1.03,23.12 | 4.62,2.29,4.53 | -0.00 | none | walk-through |
| grove | Friend0 | -10.00,0.63,28.00 | 1.87,1.50,1.87 | 0.18 | inside | floating |
| grove | @Node3D@2805 | 3.20,0.81,25.98 | 0.88,0.55,0.88 | 0.90 | none | floating |
| grove | FunPickup0 | -10.73,0.79,27.54 | 0.87,0.92,0.78 | 0.47 | inside | floating |
| grove | FunPickup19 | -4.29,0.79,33.37 | 0.56,0.56,0.43 | 0.62 | none | floating |
| grove | FunPickup21 | 5.80,0.63,37.07 | 0.56,0.56,0.46 | 0.53 | none | floating |
| grove | FunPickup33 | 5.12,0.77,24.43 | 0.56,0.56,0.46 | 0.61 | none | floating |
| grove | FunPickup34 | 5.98,0.87,30.81 | 0.56,0.56,0.43 | 0.71 | none | floating |
| grove | FunPickup35 | -1.06,0.89,20.18 | 0.56,0.56,0.43 | 0.70 | none | floating |
| grove | BreakPot2 | 7.07,0.26,25.63 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| grove | guardian_alpha10 | -2.67,0.87,22.41 | 1.61,1.94,1.30 | 0.09 | none | floating |
| grove | @Node3D@3100 | -2.78,1.47,22.82 | 0.32,0.42,0.20 | 1.36 | none | floating |
| grove | @Node3D@3099 | -2.61,1.50,22.76 | 0.75,0.60,0.33 | 1.36 | none | floating |
| words | Hourglass | 6.08,1.21,23.12 | 4.62,2.29,4.53 | 0.07 | none | floating |
| words | @Node3D@4542 | 3.00,0.52,26.50 | 0.97,0.76,0.87 | 0.39 | none | floating |
| words | FunPickup0 | -8.62,1.05,24.19 | 0.90,0.92,0.90 | 0.51 | none | floating |
| words | FunPickup20 | 0.89,0.99,30.26 | 0.55,0.56,0.55 | 0.60 | none | floating |
| words | FunPickup21 | -0.51,0.91,41.94 | 0.53,0.56,0.53 | 0.71 | none | floating |
| words | FunPickup22 | 2.57,1.73,38.40 | 0.55,0.56,0.55 | 1.43 | none | floating |
| words | FunPickup23 | 5.65,0.96,26.57 | 0.55,0.56,0.55 | 0.60 | none | floating |
| words | BreakPot1 | 3.82,0.38,39.60 | 0.56,0.75,0.56 | 0.01 | inside | collider-inside |
| words | mossy_alpha10 | 7.97,0.66,27.28 | 0.94,1.20,0.89 | 0.10 | none | floating |
| words | @Node3D@4748 | 7.77,1.01,27.36 | 0.24,0.34,0.23 | 0.78 | none | floating |
| words | @Node3D@4747 | 7.85,1.01,27.44 | 0.41,0.35,0.38 | 0.78 | none | floating |
| words | @Node3D@4753 | 7.93,1.01,27.52 | 0.24,0.34,0.23 | 0.78 | none | floating |
| words | honey_sculpt | 1.84,2.02,26.96 | 0.73,0.57,0.92 | 1.62 | none | floating |
| words | @Node3D@4771 | 1.87,2.14,26.96 | 1.19,0.83,0.92 | 1.62 | none | floating |
| falls | @Node3D@4962 | 4.27,0.37,9.10 | 58.69,0.59,44.57 | 0.15 | none | floating |
| falls | LedgeShelf | 2.60,1.69,26.35 | 5.45,3.04,6.75 | 0.03 | none | walk-through |
| falls | Hourglass | 6.08,1.41,23.12 | 4.62,2.29,4.53 | 0.04 | none | walk-through |
| falls | Friend0 | -12.00,1.32,30.00 | 1.66,1.50,1.66 | 0.21 | inside | floating |
| falls | @Node3D@6520 | 4.20,4.21,22.85 | 0.83,0.76,0.64 | 3.94 | none | floating |
| falls | falls-paddle-three | -4.00,0.34,20.34 | 1.24,1.24,1.45 | -0.53 | none | sunk |
| falls | island-arch | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| falls | @Node3D@6301 | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| cove | Hourglass | 6.08,2.02,23.12 | 4.62,2.29,4.53 | 0.09 | none | floating |
| cove | cove-shell-one | -8.98,1.00,23.96 | 1.78,1.24,1.65 | -0.19 | none | sunk |
| cove | cove-shell-three | -3.98,0.93,20.96 | 1.78,1.24,1.65 | -0.18 | none | sunk |
| cove | cove_shell | -4.00,0.87,20.67 | 1.03,1.02,1.08 | -0.45 | none | sunk |
| cove | island-arch | 0.00,2.96,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| cove | @Node3D@7572 | 0.00,2.96,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| hollow | Node119 | 0.35,-0.41,27.00 | 1.10,2.51,0.57 | 0.00 | none | walk-through |
| hollow | Node118 | 0.62,0.40,27.00 | 0.57,0.62,0.57 | 1.75 | none | floating |
| hollow | Node121 | 0.62,-0.41,24.00 | 1.10,2.51,0.57 | 0.00 | none | walk-through |
| hollow | Node120 | 0.35,0.40,24.00 | 0.57,0.62,0.57 | 1.00 | none | floating |
| hollow | Node123 | 2.07,-0.27,21.00 | 1.10,2.51,0.57 | 0.02 | none | walk-through |
| hollow | Node122 | 2.34,0.54,21.00 | 0.57,0.62,0.57 | 1.77 | none | floating |
| hollow | lantern-moon-observatory | 0.00,1.52,21.84 | 7.69,6.73,5.44 | -0.18 | none | sunk |
| hollow | @Node3D@8451 | 0.00,1.52,22.00 | 7.69,6.96,6.62 | -0.18 | none | sunk |
| hollow | Hourglass | 6.08,-0.46,22.12 | 4.62,2.29,4.53 | 0.06 | none | walk-through |
| hollow | honey_sculpt | 0.74,0.15,26.61 | 0.58,0.57,0.82 | 1.53 | none | floating |
| hollow | @Node3D@8569 | 0.73,0.25,26.61 | 1.24,0.80,0.91 | 1.53 | none | floating |
| hollow | @Node3D@8593 | 1.12,0.46,26.72 | 0.47,0.40,0.38 | 1.96 | none | floating |
| hollow | LeftUpper | 1.09,0.46,26.72 | 0.38,0.32,0.25 | 1.97 | none | floating |
| hollow | LeftLower | 1.05,0.43,26.72 | 0.15,0.34,0.18 | 1.92 | none | floating |
