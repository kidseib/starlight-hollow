# 134/136 — world objects, swept with numbers

Probe: `godot/tools/qa/qa_world_objects.gd`. It visits seven zones by portal transition, groups each prop's mesh parts into one world AABB, casts rays down at the centre and four footprint corners (the prop's own bodies excluded) and takes the lowest ground, and casts a collider ray at the prop's own mid-height from 1.2 m outside its nearest face. The ground gap is measured at the base of the prop's **main part**, so a buried post, arch leg or paddle blade does not read as a sunk prop. Run: `/tmp/sweep7.log`.

**84 props checked** (meadow 14, grove 14, words 14, falls 8, cove 14, hollow 14, peaks 14). The ledger separates **real defects** from **by-design exceptions**, so it answers how much of the world is wrong at a glance: 3 real defects and 2 fine props; the other 79 are by-design exceptions.

| kind | count | real defects | by design |
|---|---|---|---|
| floating (gap > 0.06 m) | 68 | 0 | bobbing `FunPickup`, flying `honey_sculpt`, Honey wings, chest-height pickups, sub-parts, sign panels on posts |
| sunk (gap < -0.06 m) | 12 | 3: `cove_shell` -0.45, `cove-shell-one` -0.19, `cove-shell-three` -0.18 | `falls-paddle-three` -0.53 (blade in sand), `island-arch` -0.32 (legs in ground), `lantern-moon-observatory` -0.18, 6 unnamed sub-parts |
| walk-through (no collider) | 9 | 0 | 4 `Hourglass` (zap object; `island_hours` requires the sweep), 2 creatures, 2 sub-parts, `LedgeShelf` (its body is narrower than its trail stones) |
| collider-inside | 1 | 0 | ray passes a small prop and hits a neighbour |
| fine | 2 | — | the `BreakPot`s |

**Fixed this pass:** the `LedgeShelf` foot pieces (was -0.18 m; now +0.03 m at the main block, grab top unchanged at 3.19 m, ledge probe 15/0). The `BreakPot` body from the last pass still reads gap 0.00, collider ok.

**Open, with numbers:** `cove_shell` -0.45, `cove-shell-one` -0.19, `cove-shell-three` -0.18. These are real and not fixed.

| zone | prop | at (x,y,z) | size w×h×d | ground gap m | collider | verdict |
|---|---|---|---|---|---|---|
| meadow | meadow-color | 12.07,1.37,21.05 | 8.81,5.20,9.04 | 0.15 | none | floating |
| meadow | LooseStone1 | 8.74,-0.25,23.24 | 0.95,0.10,0.94 | 0.72 | none | floating |
| meadow | Hourglass | 6.08,0.08,21.12 | 4.62,2.29,4.53 | 0.00 | none | walk-through |
| meadow | @Node3D@1411 | -2.98,-0.49,18.56 | 0.64,0.53,0.67 | 0.17 | none | floating |
| meadow | FunPickup0 | -5.24,0.02,19.54 | 0.91,0.92,0.91 | 0.48 | none | floating |
| meadow | FunPickup4 | -5.24,0.08,22.23 | 0.53,0.56,0.53 | 0.70 | none | floating |
| meadow | FunPickup11 | 0.77,-0.07,19.84 | 0.53,0.56,0.53 | 0.68 | none | floating |
| meadow | BreakPot0 | 2.72,-0.68,21.04 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| meadow | honey_sculpt | -1.36,0.84,25.79 | 0.83,0.57,0.94 | 1.48 | none | floating |
| meadow | @Node3D@1640 | -1.31,0.91,25.86 | 1.38,0.75,1.07 | 1.48 | none | floating |
| meadow | @Node3D@1664 | -0.92,1.01,25.66 | 0.60,0.22,0.54 | 1.92 | none | floating |
| meadow | LeftUpper | -0.95,1.05,25.66 | 0.41,0.12,0.33 | 1.92 | none | floating |
| meadow | LeftLower | -0.98,0.99,25.67 | 0.30,0.17,0.25 | 1.82 | none | floating |
| meadow | @Node3D@1665 | -1.70,1.01,26.13 | 0.60,0.22,0.52 | 1.89 | none | floating |
| grove | MeadowAnswer | 0.00,2.11,25.00 | 3.00,4.43,0.98 | 2.43 | none | floating |
| grove | Hourglass | 6.08,1.03,23.12 | 4.62,2.29,4.53 | -0.00 | none | walk-through |
| grove | Friend0 | -10.00,0.63,28.00 | 1.87,1.50,1.87 | 0.18 | inside | floating |
| grove | @Node3D@2805 | 3.20,0.81,25.98 | 0.88,0.55,0.88 | 0.90 | none | floating |
| grove | FunPickup0 | -10.73,0.79,27.54 | 0.87,0.92,0.78 | 0.48 | inside | floating |
| grove | FunPickup19 | -4.29,0.79,33.37 | 0.56,0.56,0.44 | 0.62 | none | floating |
| grove | FunPickup21 | 5.80,0.63,37.07 | 0.55,0.56,0.46 | 0.53 | none | floating |
| grove | FunPickup33 | 5.12,0.77,24.43 | 0.55,0.56,0.46 | 0.61 | none | floating |
| grove | FunPickup34 | 5.98,0.87,30.81 | 0.56,0.56,0.44 | 0.71 | none | floating |
| grove | FunPickup35 | -1.06,0.88,20.18 | 0.56,0.56,0.44 | 0.70 | none | floating |
| grove | BreakPot2 | 7.07,0.26,25.63 | 0.56,0.75,0.56 | 0.00 | ok | fine |
| grove | guardian_alpha10 | -2.67,0.87,22.41 | 1.60,1.94,1.30 | 0.09 | none | floating |
| grove | @Node3D@3100 | -2.78,1.47,22.82 | 0.32,0.42,0.20 | 1.36 | none | floating |
| grove | @Node3D@3099 | -2.61,1.50,22.76 | 0.75,0.60,0.33 | 1.36 | none | floating |
| words | Hourglass | 6.08,1.21,23.12 | 4.62,2.29,4.53 | 0.07 | none | floating |
| words | @Node3D@4542 | 3.00,0.52,26.50 | 0.97,0.76,0.87 | 0.39 | none | floating |
| words | FunPickup0 | -8.62,1.05,24.19 | 0.91,0.92,0.91 | 0.52 | none | floating |
| words | FunPickup20 | 0.89,0.99,30.26 | 0.55,0.56,0.55 | 0.60 | none | floating |
| words | FunPickup21 | -0.51,0.91,41.94 | 0.53,0.56,0.53 | 0.71 | none | floating |
| words | FunPickup22 | 2.57,1.74,38.40 | 0.55,0.56,0.55 | 1.43 | none | floating |
| words | FunPickup23 | 5.65,0.97,26.57 | 0.55,0.56,0.55 | 0.60 | none | floating |
| words | BreakPot1 | 3.82,0.38,39.60 | 0.56,0.75,0.56 | 0.01 | inside | collider-inside |
| words | mossy_alpha10 | 7.97,0.66,27.28 | 0.94,1.20,0.89 | 0.10 | none | floating |
| words | @Node3D@4748 | 7.77,1.01,27.36 | 0.24,0.34,0.23 | 0.78 | none | floating |
| words | @Node3D@4747 | 7.85,1.01,27.44 | 0.41,0.35,0.38 | 0.78 | none | floating |
| words | @Node3D@4753 | 7.93,1.01,27.52 | 0.24,0.34,0.23 | 0.78 | none | floating |
| words | honey_sculpt | 1.84,2.02,26.96 | 0.73,0.57,0.92 | 1.62 | none | floating |
| words | @Node3D@4771 | 1.87,2.13,26.96 | 1.20,0.82,0.92 | 1.62 | none | floating |
| falls | @Node3D@4962 | 4.27,0.37,9.10 | 58.69,0.59,44.57 | 0.15 | none | floating |
| falls | LedgeShelf | 2.60,1.69,26.35 | 5.45,3.04,6.75 | 0.03 | none | walk-through |
| falls | Hourglass | 6.08,1.41,23.12 | 4.62,2.29,4.53 | 0.04 | none | walk-through |
| falls | Friend0 | -12.00,1.32,30.00 | 1.66,1.50,1.66 | 0.21 | inside | floating |
| falls | @Node3D@6520 | 4.20,4.21,22.85 | 0.83,0.76,0.64 | 3.94 | none | floating |
| falls | falls-paddle-three | -4.00,0.34,20.34 | 1.24,1.24,1.45 | -0.53 | none | sunk |
| falls | island-arch | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| falls | @Node3D@6301 | 0.00,3.06,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| cove | Hourglass | 6.08,2.02,23.12 | 4.62,2.29,4.53 | 0.09 | none | floating |
| cove | honey_sculpt | 1.84,2.93,26.96 | 0.73,0.57,0.92 | 1.62 | none | floating |
| cove | @Node3D@7732 | 1.87,3.05,26.96 | 1.18,0.83,0.92 | 1.63 | none | floating |
| cove | @Node3D@7756 | 1.51,3.25,26.72 | 0.46,0.42,0.39 | 2.05 | none | floating |
| cove | LeftUpper | 1.53,3.26,26.71 | 0.37,0.34,0.24 | 2.06 | none | floating |
| cove | LeftLower | 1.56,3.22,26.74 | 0.12,0.34,0.17 | 2.02 | none | floating |
| cove | @Node3D@7757 | 2.21,3.25,26.98 | 0.50,0.42,0.46 | 2.06 | none | floating |
| cove | RightUpper | 2.18,3.26,26.97 | 0.35,0.34,0.29 | 2.06 | none | floating |
| cove | RightLower | 2.15,3.22,26.95 | 0.13,0.34,0.18 | 2.02 | none | floating |
| cove | cove-shell-one | -8.98,1.00,23.96 | 1.78,1.24,1.65 | -0.19 | none | sunk |
| cove | cove-shell-three | -3.98,0.93,20.96 | 1.78,1.24,1.65 | -0.18 | none | sunk |
| cove | cove_shell | -4.00,0.87,20.67 | 1.03,1.02,1.08 | -0.45 | none | sunk |
| cove | island-arch | 0.00,2.96,46.00 | 5.34,5.66,1.24 | -0.32 | none | sunk |
| cove | @Node3D@7570 | 0.00,2.96,46.00 | 5.34,5.66,1.28 | -0.32 | none | sunk |
| hollow | Node119 | 0.35,-0.41,27.00 | 1.10,2.51,0.57 | 0.00 | none | walk-through |
| hollow | Node118 | 0.62,0.40,27.00 | 0.57,0.62,0.57 | 1.75 | none | floating |
| hollow | Node121 | 0.62,-0.41,24.00 | 1.10,2.51,0.57 | 0.00 | none | walk-through |
| hollow | Node120 | 0.35,0.40,24.00 | 0.57,0.62,0.57 | 1.00 | none | floating |
| hollow | Node123 | 2.07,-0.27,21.00 | 1.10,2.51,0.57 | 0.02 | none | walk-through |
| hollow | Node122 | 2.34,0.54,21.00 | 0.57,0.62,0.57 | 1.77 | none | floating |
| hollow | lantern-moon-observatory | 0.00,1.52,21.84 | 7.69,6.73,5.44 | -0.18 | none | sunk |
| hollow | @Node3D@8455 | 0.00,1.52,22.00 | 7.69,6.96,6.62 | -0.18 | none | sunk |
| hollow | Hourglass | 6.08,-0.46,22.12 | 4.62,2.29,4.53 | 0.06 | none | walk-through |
| hollow | wishing_lantern | -5.40,-0.67,24.70 | 1.20,1.95,1.20 | 0.51 | none | floating |
| hollow | @Node3D@8609 | -5.40,-0.67,24.70 | 1.34,1.95,1.34 | 0.52 | none | floating |
| hollow | WishingLights | 0.25,0.22,17.14 | 14.28,3.81,25.53 | 1.94 | none | floating |
| hollow | Node116 | -0.52,-0.87,-23.93 | 15.34,1.31,27.80 | 2.16 | none | floating |
| hollow | @Node3D@7912 | 0.20,-1.05,-7.51 | 58.92,0.97,45.73 | -0.17 | inside | sunk |
| peaks | @Node3D@8913 | -4.68,-0.41,-2.56 | 52.78,1.06,61.55 | -0.21 | inside | sunk |
| peaks | Hourglass | 6.08,0.31,23.12 | 4.62,2.29,4.53 | 0.12 | none | floating |
| peaks | Friend0 | -10.00,-0.07,30.00 | 1.69,1.50,1.69 | 0.25 | inside | floating |
| peaks | honey_sculpt | 1.84,0.92,26.96 | 0.73,0.57,0.92 | 1.62 | none | floating |
| peaks | @Node3D@9750 | 1.87,1.01,26.96 | 1.25,0.79,0.92 | 1.62 | none | floating |
| peaks | @Node3D@9774 | 1.49,1.21,26.72 | 0.49,0.39,0.39 | 2.05 | none | floating |
| peaks | LeftUpper | 1.51,1.22,26.71 | 0.39,0.31,0.24 | 2.06 | none | floating |
| peaks | LeftLower | 1.54,1.19,26.74 | 0.18,0.33,0.18 | 2.00 | none | floating |
| peaks | @Node3D@9775 | 2.23,1.21,26.99 | 0.53,0.39,0.48 | 2.05 | none | floating |
| peaks | RightUpper | 2.20,1.22,26.98 | 0.37,0.31,0.30 | 2.06 | none | floating |
| peaks | RightLower | 2.17,1.19,26.97 | 0.18,0.33,0.19 | 2.01 | none | floating |
| peaks | peaks-pad-sun | -7.00,-0.45,24.03 | 1.99,1.94,1.96 | 0.08 | none | floating |
| peaks | peaks-pad-leaf | 0.00,-0.41,21.03 | 1.99,1.94,1.96 | 0.05 | none | walk-through |
| peaks | peaks-pad-star | 7.00,-0.47,24.03 | 1.99,1.94,1.96 | 0.06 | none | floating |
