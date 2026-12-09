# 130 — Solid market stalls on the trail

The stalls from note 123 were walk-through set dressing that read as "timber
frames with pale panels" at 8 m. This pass makes them solid, gives them a stall
shape, and moves the market ground off every walked line so the colliders cost
the opening route nothing.

## The look: what was actually wrong

The pale panels were not a missing texture. The cloth surfaces were tinted, but
three things washed the stall out:

1. The awning was one nearly flat sheet from 3.44 m to 2.90 m, over posts 3.40 m
   tall. A flat roof at 3.4 m over a 1.45 m eye is a fence, not a market.
2. The `Alt` cloth stripe was lightened 0.22, so half the awning went cream.
3. The cloth quads were single-sided. From the path the awning panels vanished
   (backface culled) and the pale timber behind them read as the stall.

The fix: the awning is now a pitched roof, ridge **2.72 m**, front edge **2.00 m**
over the counter, **2.80 m** wide, with a sag row, a seven-tab scalloped valance
in alternating shades, and short cloth wraps at the front corners. Cloth is double-sided, the
`Alt` stripe is a deeper shade (−0.12), the lining is −0.46, and the timber is
darker so it cannot read as cloth. Cloth colours: deep red `#a8322a`, mustard
`#c98a1e`, teal `#1f6f6a`, indigo `#3a3f8f` on the special. A sign on an arm
and a stacked crate break the counter line. The common stall is 1,225 tris,
98,024 bytes, 11 surfaces.

## The move: where a solid stall can stand

The opening trail is not one line in the village. The pickup dump from
`content.json` and the 12 m pickup spacing gives thirteen legs through the
village ground; the legs that touch the old row were `(0.2,17.8)→(9.2,9.9)`, `(13.5,20.1)→(3.3,12.0)`,
`z≈14` from both directions and `(6.4,9.0)→(-4.8,14.8)`. The old row sat on all
four, and the special's 4.3 m footprint enclosed the pickup at (6.4,9.0). That
is why colliders took the route from 31 to 6-11 touches a minute.

The market ground is now the open clearing south-east of path 0, the path the
child walks south past the Star Tree: three stalls in a square (deep red,
mustard, and the indigo special) at z 0-7, and one teal stall up the trail at
z 17.4. The probe walks the path and measures every walked position against each
real mesh AABB: **minimum clearance 2.72 m** (nearest stall 1), no walked point
inside a footprint.

## Solid, and touchable

Every stall carries a `StaticBody3D` on its solid parts only: the counter at
0.95 m (one box, 2.30 × 0.82 m at the common stall), the back shelves, and all
four posts. The roof is above the child's head, so it has no shape. Every prop
carries its own mesh box, capped to 0.70 m so a crate is a knee-high block.

The probe proves four new things: every stall has a collider (4/4), every
collider sits inside its mesh footprint (0 outside), every collider covers the
solid parts rather than a token box (0 thin), and no walked position enters a
collider (0, min 2.76 m). It also walks the child at the first counter from
2.2 m and stops: the child reaches **0.31 m** from the counter face and does not
pass through.

## The route

`first_sixty` with the colliders on and the market moved: **31 interactions a
minute, 37/40 reached, slowest gap 4.6 s**. The old colliders read 6-11 a
minute. Nothing was weakened: the check and the bar are untouched.

## Frame time

Five runs of the probe on the final build, 270 samples each:

| run | average | worst frame | frames over 22.2 ms |
| --- | --- | --- | --- |
| 1 | 16.72 ms | 21.95 ms | 0 |
| 2 | 16.67 ms | 20.61 ms | 0 |
| 3 | 16.71 ms | 20.71 ms | 0 |
| 4 | 16.68 ms | 64.01 ms | 16 |
| 5 | 16.68 ms | 20.57 ms | 0 |

An earlier run of the same build read 16.81 ms average, 26.21 ms worst, 58
frames over. The average is flat at 16.7 ms and the over-count does not follow
the build: it moved 0, 0, 0, 16, 0 and 58 between runs whose geometry did not
change. The 64 ms frame is a spike; its cause was not measured. Recorded as an
open wobble, not fixed with code.

## Look verdict

The 4 m still stands on the path at the square west side: a deep-red awning
over a pale, flat counter face. It reads as a counter, not as a whole stall; the
counter front is still a blank panel and that is the next thing to fix. At 8 m
one stall reads clearly (pitched red awning, scalloped valance, counter, crate)
with a sliver of mustard behind; the square reads as a group at 12 m. One honest
sentence: **the square reads as a market at 12 m, one stall reads at 8 m.** The
special reads straight on.

## Counter face (this pass)

The blank counter front got vertical plank seams, a darker base skirt, two
cross-braces, wear along the front edge, and goods on the top line: a clay bowl,
a folded cloth and a crate leaning on the end. The common stall is now 1,481
triangles, 116,308 bytes, 11 surfaces. The 4 m still from the child's camera was
re-shot (`build/qa/135.stalls`), and a second still was taken at the probe's own
counter stop point (`build/qa/136.stalls`, `stalls-counter.png`).
**Neither shows a face.** The 4 m frame is filled by a large flat tan panel
above the counter; the at-counter still, taken from 0.31 m while the camera
looks down at the counter centre, is a flat orange countertop. The seams and
braces are in the mesh but no still has shown them yet, so the face fix is **not
proven** and remains the open look issue.

## The chapter 1 gate on this tree

`qa_opening_loop` measures the child's **route time from spawn to the lit sky
lantern** (bar < 86 s), not touches. The repo record for the lanterns stamp
(`docs/iterations/122-gates-harness.md`) reads **82.5 s, 14 interactions, fun 9,
10.2/min**, 34 checks with 8 known failures; a red run the same day read 95.2 s,
13 interactions, fun 8. On this tree it reads **83.7 s, 13 interactions, 9.3/min,
fun 8**, with the same 8 known failures. The +1.2 s against the green stamp sits
inside the 86 s bar.

The Leafwhisk step passed twice on this tree with a wide margin: the child stood
**1.43 m** from the nearest vine (plan 1.40 m) against a 5.8 m range, and all
three vines cleared. One audit run failed that step. The failure did not repeat,
and the failing run has no distance print (the diagnostic was added after it), so
**the cause is unknown**. A bisect at `18af825` was attempted and could not run:
the older tree cannot parse because `creature-anim-intro-44a7651a.ogg` is not
committed. What is known: two passes at 1.43 m, one failure, the vines 14 m from
the market, and no stall collider on the spawn-to-vine path. No threshold, range
or check was changed.

`first_sixty` measures something else: **touches on the opening pickup chain per
minute** (31/min, bar 12). The two numbers are never interchangeable.

## Left alone

The 5.3 s `first_sixty` gap predates the stalls and is a known open item. The
shared words-cat save key and the ch1 interaction count wobble are accepted.
