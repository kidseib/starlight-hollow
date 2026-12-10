# 156 — the falls middle gets a route

## What changed

The falls middle was one flat green sheet between the landing spot and the mill.
Two pieces of geometry break it, both built from the pond rim's own kit:

1. **A low stone bank** on the left of the path: two staggered rows of
   `assets/nature/Rock_1.glb` (the pond rim's rock) with the pond rim's stone
   colour, from x -3.4 to -13.6 at z 25.4 and 27.0. One `MultiMeshInstance3D`,
   one draw call, no collider: it sits off the walkable route.
2. **Six worn stone steps** on the path itself, climbing toward the mill door
   from z 26.6 to z 22.2, each 0.20 m higher than the last, 2.2 m wide. One
   `MultiMeshInstance3D` plus one `StaticBody3D` with six box shapes, so the
   child walks up them. The route stays clear: the steps are the route.

`_add_falls_middle()` in `island_runtime.gd`, called from the same `falls` block
as the ledge and the 154 lip. No movement number, quality default, perf ceiling
or other scene structure changed. No new gameplay.

## Look

Same probe, same stand, chase camera at the landing spot:

| measure | 155 | 156 |
|---|---|---|
| structure | 0.113 | **0.121** |
| colours | 79 | 79 |
| mean brightness | 0.428 | 0.433 |
| rank of five | fourth | **third** (peaks 0.115) |

**My honest read:** the steps are the win. From the landing spot the eye now
follows a pale flight of worn slabs up to the mill wheel, so the middle has a
route instead of a sheet. The bank is the weaker half: at chase distance it reads
as a low stone shoulder on the left, and it is easy to confuse with the 154 lip
that already stood there. The green between the child and the first step is still
about 5 m of plain grass.

## Perf at Low, falls, 5,280 frames

`godot/tools/qa/qa_falls_perf.gd`: Low quality, 1920×1080, vsync off, standing at
the landing spot and turning slowly.

| run | mean fps | frames under 45 | p95 ms | max ms |
|---|---|---|---|---|
| before (first run, idle machine) | 67.4 | 30 | 20.1 | 39.1 |
| after, run 1 | 51.4 | 234 | 22.1 | 128.9 |
| after, run 2 | 50.0 | 432 | 22.8 | 30.5 |
| **control: geometry stashed, same session** | **50.2** | **337** | 22.5 | 27.3 |

The before run and the after runs are not comparable: the machine slowed between
them. The control run, taken minutes after the after runs with the geometry
removed, reads 50.2 fps and 337 frames under 45 — the same as with the geometry.
**So the middle costs nothing measurable**; the 67.4 figure was taken on an idle
machine and cannot be used as a baseline for this change.

## Stills

`docs/qa/156-falls-middle/`:

| file | what it shows | SHA-256 |
|---|---|---|
| `middle-chase.png` | chase view from the landing spot, steps climbing to the mill | `44e887c049255a75cb270615bca2a2b74cbe60f76f0d4ca58fabeb96686e6b93` |
| `middle-steps-close.png` | ground level, close to the steps | `08c6c183e19d02aea683f12b9b64da4d56c1bd32df8da2a7ced449803bf71a5e` |
| `middle-silhouette.png` | low side view: bank and steps against the sky | `ab6ee1fd3a59b1315c0877c109fc9670c238be9b71198419ba8cf2502cb2b7c4` |

## Smoke

`qa_third_person`: **46 checks, 0 failures**, 70 s. The full suite waits until
the zip freeze lifts.

## Not proven

- The steps' collider was not walked in a probe; the smoke run does not climb
  them. A child could still catch on a step edge.
- The bank reads weakly next to the 154 lip; it may want to be a grass-topped
  ridge rather than more rock.
- No human or child review, and no build: the zip and both build folders were
  left alone during the freeze.
