# 169 — the Falls pad beds clear themselves

## Why

The pad merge in 168 moved `pad-shelf-north` from (4.2, 21.65) to (7.0, 20.2).
The Falls ground dressing from 165 still cleared the **old** spot: its `keep` list
held six typed-in positions, one of them the pad's old place. A 1.25 m boulder at
(6.6, 19.6) therefore stood on the new landing bed — a pad with a rock on it that
a child can see. The 165 note had already named this as a known gap: the cleared
spots were hard-coded instead of read off the pads, "the same coupling caused the
163 placement bug, so this belongs in a later pass". This is that pass.

## The defect, measured before anything changed

The probe `godot/tools/qa/qa_169_pad_bed.gd` reads the dress pieces' own vertices
(the box of a grass clump is square and its corner is empty air; a vertex is
geometry a child can see). For each pad it counts the vertices inside a 1.6 m
circle that stand more than 0.25 m over the pad's ground.

On the merged tree, `092ccd0`, same probe, same stills:

| Pad | Vertices inside 1.6 m | Taller than 0.25 m | Tallest | Closest |
|---|---|---|---|---|
| `pad-shelf-north` (7.0, 20.2) | 1481 | **668** | **1.15 m** (`FallsDressBoulders`) | **0.09 m** from the centre |
| `pad-trail` (9.2, 28.4) | 3 | 3 | 0.64 m (`FallsDressGrass`) | 1.47 m |
| `pad-shelf-south` (7.0, 24.0) | 0 | 0 | — | — |

So it was not one rock: the north bed carried the boulder **and** the grass drift
at (8.4, 21.0), and the trail pad carried three tall blades. The brief named the
north pad; the same class of piece stood on the trail pad too.

Stills, from the child's chase camera, at the same framing before and after:
`docs/qa/169-falls-pad-bed/169-00-before-north-pad.png` (boulder across the pad's
rim) against `169-01-north-pad.png` (pad whole), and
`169-00-before-boulder.png` against `169-02-north-pad-boulder.png`.

## What changed

`godot/world/adventure/island_runtime.gd`, `_add_falls_dress()` only:

1. **The pads stand before the dress.** `_add_move_toys()` now runs before
   `_add_falls_dress()`, so the pads exist when the dress is placed.
2. **The beds are read off the live pads.** The three typed-in pad entries are
   gone from `keep`; the list keeps only the shelf, the wind foot, the perch and
   the worn steps. A `beds` array is built from `bounce_pads` and every scatter
   tests `distance to pad centre - reach < 1.6`. A pad that moves takes its bed
   with it; nothing has to be retyped.
3. **`reach` is the piece's own half width**, passed by each scatter: the
   furthest blade tip (0.34 x size), the bush's 0.5 m sphere, the boulder's
   1.05 m ring (1.1 x size), the kerb and bank cubes, the bloom petals and the
   standing stones. A stone whose centre sits just outside the bed still leans
   its shoulder into it, so the whole 1.6 m has to be clear.
4. **One bush moved** from (9.0, 20.6) to (9.9, 18.9) so the bed could clear
   without losing it.

The boulder at (6.6, 19.6) and its smaller neighbour at (6.2, 18.7) are no
longer planted; they were not moved to another spot. No pad, no pad physics, no
launch number, no landing number, no movement constant, no shelf, no wind value,
no Peaks or Words dress and no `Rock_1` kit was touched.

Dress after the change: **374 grass, 11 bushes, 13 boulders, 23 kerb stones,
38 blooms, 13 flags, 6 posts — 467 pieces in 7 draws, 0 colliders** (165 had 495
in the same 7 draws).

## The bar, measured after the change

| Pad | Tall vertices inside 1.6 m | Tallest |
|---|---|---|
| `pad-shelf-north` | **0** | none inside |
| `pad-shelf-south` | **0** | none inside |
| `pad-trail` | **0** | none inside |

## The look still holds

`qa_look_play`, same stand, same probe, untouched measure:

| Reading | 168 | 169 |
|---|---|---|
| Falls structure | 0.130 | **0.130** |
| Falls colours | 106 | **111** |
| Falls ranking | weakest of five | weakest of five |

Ranking after the change: `falls=0.130/111 words=0.139/80 peaks=0.141/86
cove=0.141/91 grove=0.143/86`. The move is **+0 structure** and **+5 colours**,
and colours vary by up to 11 between runs on one commit, so the colour move is
probe noise, not a gain. The fix costs no structure.

`qa_165_falls_cost` on the chase camera at 1920x1050: **12.67 ms with the dress,
12.51 ms with it hidden, +0.17 ms** (78.9 and 80.0 fps), against a 45 fps floor
of 22.22 ms. The last reading of this probe on the piece was 18.20 ms and
+0.14 ms; this machine read faster on the day, and the dress cost stays below
noise either way.

## Probes

| Probe | Result |
|---|---|
| `qa_169_pad_bed` (new) | **6 checks, 0 failures** — 3 pads clear, 2 stills |
| `qa_look_play` | 7/0 |
| `qa_165_falls_cost` | 3/0 |
| `qa_bounce_pad` (in suite) | **46/0** |
| `qa_165_pad_landing` | **4/0** (flight 4.20 m, touchdown 3.21 m) |
| `qa_north_walk` | see below |
| Full suite, `build/qa/169-suite` (before the probe fix) | 63 entries, 62 ok, 1 fail — `north_walk` 5 failures |
| Full suite, `build/qa/169-suite2` (final tree) | **63 entries, 63 ok, 0 fail, 2,939 PASS lines, 0 FAIL, SUITE PASSED, exit 0** |

### The north walk probe

The first full suite run went red on `qa_north_walk`: the walk in from the north
drifted to 0.46 m of the north pad's centre and fired it once. Rerun alone at the
suite's 1280x720 it failed differently: the first leg covered **0 m of its 4 m**
(`NORTH_WALK line_end_z=18.50`), while the later legs walked and the pull-up
landed on the top.

That second failure is not the fix. The same probe run on the merged tree with
the Falls change **stashed** also read `line_end_z=18.50, launches=0, 1 failure`.
Cause: `qa_north_walk` never waited for control after `_go("falls", true)`, so its
first `_walk_to` pressed forward while the child was still behind the cold-open
veil. One `await _wait_control()` was added at the top of the probe. The suite
was then run again on the result.

## What is not proven

- No child, no hands and no controller has played this; the bed is measured and
  photographed, not played.
- The 0.25 m / 1.6 m bar is checked at the **vertices** of each piece. A triangle
  that spans the 1.6 m edge with no vertex inside it would not be counted; the
  pieces here are small enough (0.28 m blades, 1.05 m stones) that this cannot
  hide a tall thing on the bed, but it is a vertex test, not a solid test.
- `qa_north_walk`'s **approach** is still flaky: it wanders into the pad trigger
  on some runs whatever the weather. The probe fix removes the no-control
  failure; the route itself is still the 168 route.
- One desktop machine, one resolution for the cost. No weak hardware.
- The choreography is the 165/166 one: nothing was re-aimed, only cleared.

## Numbers to remember

- Bed: north 668 tall vertices, tallest 1.15 m at 0.09 m -> **0**.
- Trail: 3 tall vertices -> **0**. South: 0 -> **0**.
- Falls look: structure **0.130 -> 0.130**, colours **106 -> 111** (noise).
- Cost: **+0.17 ms** on 12.67 ms, floor 22.22 ms.
