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

Final tree, `/tmp/crown5.log`:

| band | rays | hit leaf card | hole share |
|---|---|---|---|
| near | 119 | 107 | **0.10** |
| middle | 10 | 7 | 0.30 |
| sky | 447 | — | — |

Crown filled share: **114 of 129 rays = 0.88**.

The near crown blocks 90% of its own outline. The middle band is small because
those crowns are small on screen. The frame at this stand is 78% sky — that is
the composition, not the tree.

## The probe can fail

`--scratch=half` keeps every other leaf triangle, on a scratch copy, and measures
again (`/tmp/crown6.log`):

| | near hole | crown filled | checks |
|---|---|---|---|
| full tree | **0.10** | **0.88** | 8, 0 failures |
| half the cards | **0.26** | **0.72** | 8, **2 failures** |

The number moves with the card count, and the suite bar is set between the two:
near hole at most **0.18**, filled share at least **0.78**. A tree that loses half
its cards fails the suite. This is a new bar for a new probe, not a moved one.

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

## Frame rate

`godot/tools/qa/qa_route_perf.gd`, windowed, vsync off so the 75+ target is
measurable. It walks the meadow route for 60 s after a 3 s warm-up and records
every frame delta. It also prints the real sizes: the window is set to 1280×720,
but the project renders at a **1152×648 viewport**, so that is the resolution the
numbers below belong to.

`/tmp/perf2.log`:

```
ROUTE_PERF window=1280x720 viewport=1152x648 frames=6217 seconds=60.0
fps_min=7.2 fps_mean=103.6 below45=20 slow_seconds=0 of=60
ms_p95=14.8 ms_p99=17.7 ms_max=138.9 moved=274.3 creeps=18
```

- **Mean 103.6 fps**, p95 14.8 ms, p99 17.7 ms.
- **20 frames of 6,217 under 45 fps** (0.3%), all one-off: **no one-second bucket
  had a mean under 45**.
- **Low 7.2 fps** is a single 139 ms frame, not a repeatable dip.

A second sample on the same tree, `/tmp/perf1.log`, read mean **141.9 fps** over
8,514 frames, low 7.2, 18 of 8,514 under 45, and again no slow second. The mean
varies with machine load; the floor does not.

The 45 fps floor holds with a wide margin and the 75+ target holds (mean above
75 in both samples).

## The old stand, three bands

Same stand and grid as the look pass, shot twice (trees shown and hidden) by
`qa_canopy_step.gd` (`/tmp/canopystep9.log`, the tree is unchanged since):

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

## Suite

**56 of 56, SUITE PASSED** on this tree (`/tmp/suite58.log`, 56 `ok`, 0 `FAIL`).
`crown_density` is entry 11: 8 checks, 0 failures, 4 s, near hole 0.10, filled
0.88. `qa_route_perf.gd` is windowed only and is not an entry; it measures frame
time, not correctness.

## What a human should look at

The still `docs/qa/146-canopy-shown.png` is unchanged and still the best view of
the stand. If the crown reads flat there, the cause is the composition (78% sky,
one tree against it), not the leaf cards. A camera or framing change would be the
next honest experiment; more cards are not.
