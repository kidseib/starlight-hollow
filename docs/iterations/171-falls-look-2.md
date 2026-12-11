# 171 — the Falls look pass, measured lever by lever

## Why

After 169 the Falls was the weakest zone on the game's own look measure:

```
falls=0.130/112  words=0.139/78  cove=0.141/91  peaks=0.141/86  grove=0.143/86
```

Structure is the luminance spread of a 32x18 grid of points over the whole
frame from the child's chase camera; colours is how many distinct 4-bit colours
those points hold. The Falls' colour was never the problem — it has the most of
the five — so this pass did not touch the palette. The problem was that the
frame read as one green sheet with a brown line on it.

## The baseline, measured first on this tree

`godot/tools/qa/qa_look_play.gd`, windowed, 1920x1080, this tree at `1a809c0`:

```
LOOK zone=falls mean=0.450 structure=0.130 colours=112 near=0.362
```

That is the same 0.130 the 169 record quotes, so the brief's numbers are right
and were not trusted before they were reproduced.

## What the measure can actually see

Before choosing levers, one question had to be answered: the measure samples
**576 points** over the whole frame, so what can move it? A throwaway probe hid
one dress batch at a time and compared the frame on the same 32x18 grid
(`VIS` lines, not committed):

| Hidden | Changed points |
|---|---|
| `FallsDressGrass` (374 pieces) | 7 / 576 |
| `FallsDressBushes` (11) | 6 / 576 |
| `FallsDressBoulders` (13) | 4 / 576 |
| `FallsDressKerb` (23) | 8 / 576 |
| `FallsDressFlowers` (38) | 3 / 576 |
| `FallsWindRing` (13) | 4 / 576 |
| `FallsWindPosts` (6) | 4 / 576 |
| `FallsRidge` (the 165 bank) | 4 / 576 |
| `FallsEdge` | 3 / 576 |
| **the whole dress** | **7 / 576, mean |delta| 0.0020** |

So **knee-high ground cannot move this number at all** — the entire 478-piece
dress of 165/169 touches 1.2 % of the samples. That is why 165 moved structure
by only 0.003 with 495 pieces. A lever for this pass had to be a shape with
**area in the frame at 3-8 m**, not more clutter.

It also showed that the mid field is not visible from the arrival stand: pieces
planted at z 12-26 west of the path changed nothing, because the terrace and the
zone's own ground rise sit in front of them.

## The levers, each measured on its own

Same probe, same stand, same window. Every number is `structure / colours` for
the Falls in that run.

| # | Lever | Change | Before | After | Verdict |
|---|---|---|---|---|---|
| 1 | A second silhouette layer at the zone's edge: belt of tall reeds on the wet ground below the wheel | 69 blades, z 12-16, 1 draw | 0.130/112 | **0.130/111** | **reverted** — behind the terrace, never in frame |
| 2 | A low bank or ledge that breaks the middle: stone face and shoulder stones on the 165 bank | 13 stones, 1 draw | 0.130/112 | **0.129/111** | **reverted** — not in frame either, and it cost 0.001 |
| 3 | Worn stone that catches the light: a flag apron where the worn way meets the middle | 30 slabs, 1 draw | 0.130/112 | **0.134/112** | **kept** — +0.004 |
| 4 | A mid-distance vertical that frames the water: rush stands on the west shoulder | 23 blades, 1 draw | 0.134/112 | **0.134/113** | **reverted**, see below |
| 4b | The same belt, widened and made taller | 46 blades, 1 draw | 0.134/113 | **0.133/113** | **reverted** — it cost structure |
| 5 | The apron carried north and wider, so the paving reads as a landing before the steps | 54 slabs (from 30), same draw | 0.134/112 | **0.135/112** | **kept** — +0.001 |

Lever 4 is the interesting one: the rushes were **visible** — a dark stand of
tall blades on the left shoulder, clear of the path — and they read well in the
still. They still did not earn a number: the belt sits on the frame's edge and
darkens the near band toward the frame mean, so 46 blades took 0.001 off. The
brief's rule is that a lever which does not earn its number is reverted, with no
exceptions, so the Falls keeps its knee-high silhouette. What is left in the
code is a comment where the belt stood, so the next pass does not try it again
blind.

## After

```
final run: LOOK zone=falls mean=0.462 structure=0.135 colours=112
LOOK ranking weakest_first: falls=0.135/112 words=0.139/79 cove=0.141/91 peaks=0.141/86 grove=0.143/86
```

| Zone | Structure | Colours |
|---|---|---|
| falls | **0.135** (was 0.130) | 112 (was 112) |
| words | 0.139 | 79 |
| cove | 0.141 | 91 |
| peaks | 0.141 | 86 |
| grove | 0.143 | 86 |

**Structure +0.005, colour held.** The Falls is still the weakest of the five
zones: it closed 1/9 of the gap to words and nothing more. The honest reading is
that the apron is a real shape in the frame — a paved landing that leads the eye
up the middle to the steps — and that **the number moved by less than the thing
is worth**, because the measure samples points and paving is a lot of thin,
mid-tone stone. Colour was left alone as the brief asked; it moved 112 -> 112
with run noise of up to 5 seen on intermediate runs (111-113).

## The cost, measured properly

`godot/tools/qa/qa_165_falls_cost.gd`, same route, windowed 1920x1050, chase
camera, 120 frames a pass, two passes with the dress shown and two hidden,
**three runs** so a spiked pair could be seen and discarded:

```
run 1  on_ms=12.55 on_fps=79.7  off_ms=12.45 off_fps=80.3  cost_ms=+0.10
run 2  on_ms=12.64 on_fps=79.1  off_ms=12.62 off_fps=79.3  cost_ms=+0.02
run 3  on_ms=12.76 on_fps=78.4  off_ms=12.52 off_fps=79.8  cost_ms=+0.23
```

**No spiked control pair appeared**, so nothing was discarded. The Falls frame
with the whole dress is **12.55-12.76 ms (78.4-79.7 fps)**; the 45 fps floor is
22.22 ms, so the margin is **9.46 ms at the worst run** (12.76 ms). The added
apron's own cost is **+0.02 to +0.23 ms**, the same "too small to measure"
band the dress has shown since 165 (+0.17 ms in 169, -0.01 to +0.24 in 165).
There is **no repeatable spike**, so nothing here is a blocker on this machine.

This is one desktop with a discrete GPU in a window with vsync on. It is not
weak hardware and **no weak-hardware number exists**.

## The draws

Read live from the scene in the same stills run
(`godot/tools/qa/qa_171_falls_look.gd`):

| Dress | Draws | Pieces |
|---|---|---|
| `FallsDress` | **8** (was 7) | **532** (was 478) |
| `PeaksDress` | **7** | **634** |

The pass adds **one draw call** — one `MultiMeshInstance3D` of a `BoxMesh` with
per-instance colours, `FallsPathApron` — and no collider
(`DRESS_BODIES falls=0`). The Peaks' 7 draws / 634 pieces are recorded in
`docs/qa/171-falls-look-2.md`; they had never been written down.

No new light, no material shader change: the apron uses a plain
`StandardMaterial3D` with `vertex_color_use_as_albedo`, the same pattern the
grass batch has used since 165.

## Stills

`docs/qa/171-falls-look-2/`, 1920x1050, from the game's own chase camera:

| File | What it shows |
|---|---|
| `171-01-arrival-wide.png` | the wide frame where she arrives: apron, worn way, steps, wheel |
| `171-02-play-distance.png` | play distance, a few steps in: the flags at the size a child reads them |
| `171-03-shelf-down.png` | from the shelf top looking down: the apron's rows, the kerb, the drifts |

`171-03` is close to a plan view because the chase camera sits above the shelf
top when she stands on it; it shows the line the paving makes through the zone.

## What changed in the code

`godot/world/adventure/island_runtime.gd`, `_add_falls_dress()` only: one new
block (item 5) that lays 54 worn flags in two rows either side of the way in,
from z 26.9 to 31.9 at x ±1.62-3.00, each cleared through the same `free_spot`
test as every other piece, so the pad beds, the shelf, the wind foot, the perch
and the path line all still keep out. No pad, no pad physics, no landing or
launch number, no movement constant, no camera value, no Peaks or Words dress,
no `Rock_1` kit.

New probe `godot/tools/qa/qa_171_falls_look.gd` (3 stills + both dress counts);
it is not in `run_suite.sh` because it needs a window.

## The checks

| Check | Result |
|---|---|
| `qa_look_play` (the measure) | 7/0, falls 0.130 -> **0.135** |
| `qa_171_falls_look` (stills + draws) | **9/0**, 8 draws / 532 pieces, 0 bodies |
| `qa_169_pad_bed` (the 169 clearance bar) | **6/0** — 0 tall vertices inside 1.6 m at all three pads |
| `qa_165_falls_cost` (frame cost) | **3/0** in each of three runs |
| Full suite, run 1 (`godot/build/qa/171-suite1`) | **63 entries, 2,939 PASS lines, 0 FAIL, exit 0** |
| Full suite, run 2 (`godot/build/qa/171-suite2`) | **63 entries, 2,939 PASS lines, 0 FAIL, exit 0** — identical to run 1 |

## What is not proven

- **Nobody has played it.** The stills are the real chase camera, but no child
  and no adult walked the zone; whether the paving reads as "a way in" is a
  judgement from three frames.
- **Structure moved 0.005.** That is small. It is above the dress's own noise
  (its whole 478-piece predecessor moved 0.003, and hiding the whole dress moves
  7 sample points), but it is not a lifted score, and the Falls is still last.
- **Four levers were reverted**, two of them because the mid field is not in
  frame from the arrival stand. That is a limitation of this stand, not proof
  that a mid-distance vertical cannot work from another viewpoint.
- **The frame cost is one machine**, in a window with vsync, with no
  frame-paced measurement and no weak-hardware run.
- The apron is **new geometry** a child who knows the old Falls will see, and it
  has **no collider** — it is flat paving 7 cm thick, so walking over it is the
  same as walking over the grass it replaces.
- `north_walk` has been flaky under load since 168; if it goes red in either
  suite run, that is recorded rather than blamed on this pass.
