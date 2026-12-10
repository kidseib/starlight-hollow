# 147 — Crown density, measured from mesh triangles

The job: make the near crown of `CommonTree_2` dense enough to read as a tree,
prove the density without a render, and keep the frame rate.

The answer is that the crown was already dense. The see-through reading came from
the loose canopy box in the old mask, not from holes in the crown.

## The probe

`godot/tools/qa/qa_crown_density.gd`, suite entry `crown_density`. Headless; no
window, no render.

At the same canopy stand, (-16, -1, 22), eye 1.45 m, looking at (-17, 2, 26), it
casts the same 32×18 ray grid and asks one question per ray: does it meet a leaf
card of the crown it is inside, or pass clean through?

The crown's volume is its **silhouette**, not its AABB. The leaf points of each
tree are projected to the stand's view and their convex hull is the outline a
child sees. The AABB also covers air beside the crown, which no card can fill;
the first version of the probe used the AABB and read 0.76 holes before and after
a fix, because most of those rays never crossed the crown at all.

Bands are the same as the look pass: near is the nearest crown within 6 m, middle
is 6–30 m, sky is no crown inside 30 m. A hole is a ray through a crown that meets
none of **that crown's** cards.

## Numbers

Final tree, `/tmp/crown3a.log` (run before the shell experiment, same tree as now):

| band | rays | hit leaf card | hole share |
|---|---|---|---|
| near | 119 | 107 | **0.10** |
| middle | 16 | 8 | 0.50 |
| sky | 441 | — | — |

Crown filled share: **115 of 135 rays = 0.85**.

The near crown blocks 90% of its own outline. The middle band is small and dimmer
because those crowns are small on screen (16 rays). The frame at this stand is
77% sky — that is the composition, not the tree.

## The probe can fail

`--scratch=half` keeps every other leaf triangle, on a scratch copy, and measures
again (`/tmp/crown4.log`):

| | near hole | crown filled |
|---|---|---|
| full tree | **0.10** | **0.85** |
| half the cards | **0.26** | **0.70** |

The number moves with the card count. The suite bar is set between the two:
near hole at most **0.18**, filled share at least **0.78**. A tree that loses half
its cards fails. This is a new bar for a new probe, not a moved one.

## Why no cards were added

A second layer of the same cards, turned 0.45 rad and scaled to 0.86 about the
crown centre, was built and measured (`/tmp/crown3b.log`):

| | near hole | crown filled | leaf triangles |
|---|---|---|---|
| without the layer | 0.10 | 0.85 | 46,860 |
| with the layer | 0.10 | **0.86** | 48,630 |

It buys 0.01 of fill for 590 triangles on each `CommonTree_2` (+20% on the tree:
2,950 → 3,540 triangles) and 1,770 triangles in the meadow. It was removed:
no measured benefit, and an art change with no benefit is not worth its risk.
No dark shell, no fog, no overlay, no material change is shipped.

The tree's own count, from the GLB: 2,360 wood triangles + 590 leaf triangles =
**2,950**. Unchanged. The probe finds 46,860 leaf triangles across the 37 tree
meshes in the meadow.

## Suite

**56 of 56, SUITE PASSED** on this tree (`/tmp/suite57.log`, 56 `ok`, 0 `FAIL`).
`crown_density` is entry 11: 8 checks, 0 failures, 4 s, near hole 0.10, filled
0.85. `qa_route_perf.gd` is windowed only and is not an entry; it measures frame
time, not correctness.

## Frame rate

`godot/tools/qa/qa_route_perf.gd`, windowed, 1280×720, vsync off so the 75+
target is measurable. It walks the meadow route for 60 s after a 3 s warm-up and
records every frame delta (`/tmp/perf1.log`):

```
ROUTE_PERF frames=8514 seconds=60.0 fps_min=7.2 fps_mean=141.9 below45=18
slow_seconds=0 of=60 ms_p95=10.6 ms_p99=11.6 ms_max=138.2 moved=273.7
```

- **Mean 141.9 fps**, p95 10.6 ms, p99 11.6 ms.
- **18 frames of 8,514 under 45 fps** (0.2%), all one-off: **no one-second bucket
  had a mean under 45**.
- **Low 7.2 fps** is a single 138 ms frame, not a repeatable dip. One such hitch in
  60 s of travel is allowed by the brief; 18 slow frames in 8,514 is 0.2%.

The 45 fps floor holds with a wide margin and the 75+ target holds.

## The old stand, three bands

Same stand and grid as the look pass, shot twice (trees shown and hidden) by
`qa_canopy_step.gd` (`/tmp/canopystep9.log`):

| band | before | after |
|---|---|---|
| near, band mean | 0.372 | 0.372 |
| near, real leaf pixels | 0.217 | 0.217 |
| middle, band mean | 0.389 | 0.389 |
| middle, real leaf pixels | 0.254 | 0.254 |
| sky | ~0.52 | ~0.52 |

Before and after are the same number because no world change shipped. The near
band is 64% not-leaves, but the crown probe shows that is the frame's sky beside
the crown: inside the crown's own outline 90% of rays meet a card.

## What a human should look at

The still `docs/qa/146-canopy-shown.png` is unchanged and still the best view of
the stand. If the crown reads flat there, the cause is the composition (77% sky,
one tree against it), not the leaf cards. A camera or framing change would be the
next honest experiment; more cards are not.
