# 156 — the falls middle gets a route

## What changed

The falls middle was one flat green sheet between the landing spot and the mill.
Two pieces of geometry break it, both from the pond rim's own kit:

1. **A grass-topped low ridge** on the left of the path: two staggered rows of
   low green boxes (the zone's own `grassA`, darkened 16%) from x -3.2 to -13.8 at
   z 25.7 and 26.8, 0.26 m and 0.38 m high. One `MultiMeshInstance3D`, one draw
   call, no collider. The first version was two rows of the pond rim's rock, and
   at chase distance it read as a second stone lip next to the 154 one; the ridge
   is green ground that rises instead.
2. **The pond rim's rock kept only at the ridge foot**: one row of `Rock_1.glb`
   along z 27.2, small and low. One `MultiMeshInstance3D`, one draw call.
3. **Six worn stone steps** on the path, climbing toward the mill door from
   z 26.6 to z 22.2, each 0.20 m higher, 2.2 m wide. One `MultiMeshInstance3D`
   for the slabs, and one `StaticBody3D` that carries the walk.

`_add_falls_middle()` in `island_runtime.gd`, called from the same `falls` block
as the ledge and the 154 lip. No movement number, quality default, perf ceiling
or other scene structure changed. No new gameplay.

## The steps had to be made walkable

`godot/tools/qa/qa_falls_steps.gd` starts the child at the foot of the flight
(z 27.6), holds forward with no jump, and asserts it reaches the mill door past
the top step, climbs, never stalls, never falls through, and ends on the floor.

| collider | result |
|---|---|
| six separate 0.20 m boxes | **caught**: the child stopped at z 26.49 after 1.1 m, nine slow seconds, 5 failures |
| one ramp that follows the step tops | walked up, but walked off the end and dropped (1 failure) |
| ramp **plus a flat landing** at the head | **10 checks, 0 failures**: z 27.6 → 20.81 in 61 frames, 1.03 m up, 0 stalls, no fall-through |

The visual slabs are unchanged; only the collider is a ramp. The feet ride the
flight, and the landing means the child steps onto level ground at the top.

## Look

Same probe, same stand, chase camera at the landing spot:

| measure | 155 | 156 |
|---|---|---|
| structure | 0.113 | **0.121** |
| colours | 79 | 79 |
| mean brightness | 0.428 | 0.433 |
| rank of five | fourth | **third** (peaks 0.115) |

**My honest read:** the steps are the win — the eye follows a pale flight of worn
slabs up to the mill wheel, so the middle has a route. The ridge is quieter than
the rock rows it replaced and no longer competes with the 154 lip, but it is
still a run of flat-topped green slabs with visible seams: it reads as a low
grassy bank, not as a natural ridge. About 5 m of plain grass still sits between
the child and the first step.

## Perf at Low, falls, 5,280 frames

`godot/tools/qa/qa_falls_perf.gd`: Low quality, 1920×1080, vsync off, standing at
the landing spot and turning slowly. **The machine slowed during this session**:
the same geometry measured 67.4 fps earlier and about 50 fps later, so only runs
from the same stretch of time can be compared.

| run (same session) | mean fps | frames under 45 |
|---|---|---|
| before the middle, first run of the day | 67.4 | 30 |
| middle with rock rows | 50.0 / 51.4 | 432 / 234 |
| control: middle disabled | 50.2 / 49.2 | 337 / 668 |
| **final: ridge, stone foot, steps, ramp** | **50.6** | **325** |

The final geometry reads 50.6 fps and 325 frames under 45; the control taken with
the middle switched off in the same session reads 49.2 fps and 668 frames under
45. **The middle costs nothing measurable.** No ceiling was raised.

## Stills

`docs/qa/156-falls-middle/`:

| file | what it shows | SHA-256 |
|---|---|---|
| `middle-chase.png` | chase view from the landing spot: ridge, stone foot and steps | `8f1bbb7c9cfade83775fd0e87359d1d4e2e3287234d15ae0eb8daca6cc52cd8d` |
| `middle-ridge-base.png` | ground level at the foot of the ridge | `316369ad994bb0841430c8aaa387a7b2b5025c3d8feb234a533011a11d9b4760` |
| `middle-steps-close.png` | ground level, close to the steps | `4cf552bdf43375b4fecd8a14ca72ba6f8507cca1c48652b38fb8b46afeaa9712` |
| `middle-silhouette.png` | low side view: ridge and steps against the sky | `92737e2b15a45163a66ef2b2a8b46a48276b9cc4a47b5475dc3b45c799f6d83e` |

## Checks

- `qa_falls_steps`: **10 checks, 0 failures**.
- `qa_falls_middle` (stills): 3 checks, 0 failures.
- `qa_third_person` smoke: 46 checks, 0 failures.
- The full suite waits until the zip freeze lifts.

## Not proven

- The walk probe uses forward input only on a straight line; a child who walks
  at the flight from an angle was not tested.
- The ridge is flat-topped slabs, not a sculpted mound.
- No human or child review, and no build: the zip and both build folders were
  left alone during the freeze.
