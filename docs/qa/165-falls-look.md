# 165 — the Falls ground gets a shape

The Falls was the weakest zone on the game's own look measure: one broad green
sheet from the chase camera, and the middle, the bank and the wind column's foot
all read as the same flat field at 4 m. This pass gives the middle ground a shape
a child can name, and gives the wind column a marked place to stand in.

Nothing else changed: no movement constant, no collider, no shelf height, no
wind value, no new gameplay. The palette and the light are the island's own.

## What was added

Seven batched draws under one node, `FallsDress`, all decoration, none of them a
body (`LOOK_DRESS bodies=0`):

| Batch | Pieces | What it is |
|---|---|---|
| `FallsDressGrass` | 388 | grass clumps, in ten drifts, 0.3-0.7 m tall |
| `FallsDressBushes` | 11 | low-poly leafy clumps in the zone's leaf colour, 0.4-0.6 m high |
| `FallsDressBoulders` | 15 | rounded ground stone, 0.5-1.4 m across, at the edges of the middle |
| `FallsDressKerb` | 23 | set stones along both sides of the worn way and the bank foot |
| `FallsDressFlowers` | 41 | four drifts of cream and gold blooms, 0.2-0.3 m |
| `FallsWindRing` | 13 | flag stones laid in a 2.05 m ring at the column's foot |
| `FallsWindPosts` | 4 | small standing stones on the west arc of that ring |

Total 495 pieces, 7 draw calls, 0 colliders. Every drift, stone, bloom and flag
was placed so it keeps clear of the three pads' beds, the shelf, the wind foot,
the perch and the worn steps, and of the walk line into the shelf.

The wind column already carried a pale ring 1.55 m out; the new flags sit at
2.05 m with standing stones outside them on the west arc, so the base reads as a
made place with a centre and an open way in from the worn path, not as a patch of
grass that happens to move air.

## The measure

`qa_look_play`, the same probe and the same stand as before, one chain of 32x18
samples of the saved still from the chase camera:

| Zone | Structure before | Structure after | Colours before | Colours after |
|---|---|---|---|---|
| falls | **0.126** | **0.129** | 86 | 94 |
| grove | 0.135 | 0.135 | 98 | 98 |
| peaks | 0.112 | 0.112 | 72 | 73 |
| words | 0.122 | 0.122 | 67 | 66 |
| cove | 0.139 | 0.139 | 81 | 81 |

Before: `peaks=0.112/72 words=0.122/67 falls=0.126/86 grove=0.135/98 cove=0.139/81`.
After: `peaks=0.112/73 words=0.122/66 falls=0.129/94 grove=0.135/98 cove=0.139/81`.

**The structure number moved by 0.003 and the Falls is still not the brightest
read of the five zones.** It gained 8 colours, which is the part a child sees as
variety, and it moved above words, but peaks is now the weakest and the Falls sits
third of five. The measure is a whole-frame luminance spread; it does not reward
a path edge or a marked ring the way an eye does. The stills are the honest
evidence of the look; the number is the honest evidence that the measure did not
move far, and the measure was not changed to make it move.

The earlier recorded Falls figure was **0.121** in the brief. On this machine and
this tree at `769dfeb` the same probe measured **0.126** before the change, so
both the old and the new number are given as measured today.

## The cost, measured in the Falls

`qa_165_falls_cost`, on the arrival stand, the default chase camera, 120 frames a
pass, two passes with the dressing shown and two with it hidden:

```
LOOK_COST view=1920x1050 camera=chase
LOOK_COST on_ms=16.91 on_fps=59.1 off_ms=16.67 off_fps=60.0 cost_ms=0.24 floor_ms=22.22
LOOK_COST view=1280x720 camera=chase
LOOK_COST on_ms=15.05 on_fps=66.4 off_ms=14.99 off_fps=66.7 cost_ms=0.07 floor_ms=22.22
```

**16.91 ms a frame at 1920x1050 (59.1 fps), 15.05 ms at 1280x720 (66.4 fps).**
The 45 fps budget is 22.22 ms. The added ground costs **0.24 ms** at 1920x1050
and **0.07 ms** at 1280x720. This is one machine, a desktop with a discrete GPU,
measured in a window; it is not weak hardware and it is not a frame-pacing run.

## Stills

`docs/qa/165-falls-look/`, all 1920x1080 from the game's own chase camera, the
default 4 m view at her height:

| File | What it shows |
|---|---|
| `165-01-middle.png` | the middle from where she arrives: the kerb on the worn way, drifts of clumps on both sides, the steps and the mill door ahead |
| `165-02-steps.png` | the worn steps with the kerb and the stone either side |
| `165-03-wind-ring.png` | the column's foot up its own axis: the flag ring, the standing stones and the column rising |
| `165-04-ground-close.png` | the ground 2.6 m ahead of her boots, the size a child sees a clump or a bloom |
| `165-05-bank.png` | the bank and its stones from the worn way |

## What is not proven

- **Nobody has looked at this with a child.** The stills are the real camera, but
  nobody has walked it and said whether the drifts read as "a place I can tell
  from the next one". One agent judged them from the stills; that is not a child.
- **The structure measure barely moved** (0.126 -> 0.129). Do not read this pass
  as the zone score being lifted; read it as the ground gaining shape and colour.
- **The fps numbers are one machine.** No weak hardware, no frame pacing, no
  packaged build, and no export was made in this piece.
- The action-camera composition of `165-03` still has the perch's stone foot at
  the right edge; it is there because the perch stands 3 m east of the column.
- The leafy clumps are new geometry in the Falls; the zone did not have them
  before, so a child who knows the old Falls will see new bushes.
