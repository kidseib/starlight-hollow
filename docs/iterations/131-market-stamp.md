# 11.31 — what the tan panel is, and the market's candidate build

## The pixels, by name

The probe now casts the camera's own rays through five screen points of each
still and intersects them with every mesh surface in the world, in the surface's
own space, so the answer is a mesh plus a material, not a guess
(`qa_village_stalls.gd`, `_name_pixels`). On the path still at 4 m:

| screen point | mesh | material | distance |
|---|---|---|---|
| centre | `VillageStall0/meadow-village-stall` | `StallWoodWorn` | 4.70 m |
| left | `Ground` | — | 42.59 m |
| right | `VillageStall1/meadow-village-stall` | `StallWoodWorn` | 5.06 m |
| top | `Ground` | — | 3.96 m |
| bottom | `VillageStall0/meadow-village-stall` | `StallClothUnder` | 5.50 m |

**The tan panel is the stall's worn timber — the counter top and the shelf
boards above it, not the awning and not the counter face.** The ray names a
material, not a part, so the exact board is an inference; what the numbers show
is that the panel is stall timber at counter height. The counter face is the
0.5 m band (`y` 0.44–0.96) below it, in the awning's shade.

At the counter stop point the centre is again `StallWoodWorn` (3.94 m) and the
bottom edge is `StallClothUnder`, the awning underside.

## Why no camera showed the face

A 4 m square-on stand from the west lands at about (-0.9, 3.9) — **inside the
Star Tree's trunk** (`star_tree_alpha8/trunk [star_bark]`, 6.57 m from a still
there). A stand turned 0.7 rad north puts the tree's bark in the left third of
the frame. The tree is the landmark and does not move; the counter faces it. So
from the path the child sees stall timber above the counter and the face only as
a shaded strip.

## The last art change

The counter planks now use the clay surface against dark seams (the seam boxes
are 6 cm wide and 5 cm proud). The strip is there, but in every still it is a
shadowed band at the bottom of the frame. **The face does not read at 4 m, and
this is recorded as a known limitation, not fixed.** The real fix is to turn the
market so its counters face down the path, away from the tree; that changes the
route probe's geometry and was not attempted here.

Still names and what can be named in each:

- `stalls-4m.png` — the market from the path at 4 m: red awning, posts, worn
  timber, crates and sacks. The counter face is a dark strip; no seam reads.
- `stalls-counter.png` — the child's stop point at the counter: a flat orange
  field. The pixel test there names `StallWoodWorn` at 3.94 m at the centre and
  `StallClothUnder` at the bottom edge, so it is timber and the awning
  underside; the nearly level camera sees over the counter. Not a face shot.
- `stalls-8m.png` — the approach down the path: the stalls, their awnings and
  the square read as a market, the faces do not.

## Chapter 1: one green of four on this build

| tree | run | seconds | interactions | fun | checks |
|---|---|---|---|---|---|
| previous | head, first | **92.6** | 13 | 8 | 34, 8 known |
| previous | head, second | **83.7** | 13 | 8 | 34, 8 known |
| **final** | gates | **83.8** | 13 | 8 | 34, 8 known |
| **final** | extra 1 | **97.3** | 14 | 9 | 34, 8 known |
| **final** | extra 2 | **97.2** | 14 | 9 | 34, 8 known |
| **final** | extra 3 | **96.7** | 14 | 9 | 34, 8 known |

Scenario: the two "previous" runs ran before the counter planks were changed to
clay (visual only, colliders unchanged); the four "final" runs ran on the tree
that was exported.

**On the final tree: one green of four.** The three reds each took one extra fun
touch (14 against 13), worth about 13 s. The earlier 92.6 s red took the same 13
touches as the green runs and is **not explained**; its wall clock (202 s) sits
between the green 189 s and the 14-touch 229 s. So the extra touch explains the
three 97 s reds, and the 92.6 s red is a wall-clock wobble of the same kind
recorded at the lanterns stamp (82.5 s green, 95.2 s red on identical code). The
bar did not move. The route's extra pickup and the wall-clock wobble are the two
things to chase.

## Chapter 2: a small payoff hitch

Three cold runs with unique save bases: **32/0 (max 18.64 ms, 0 over of 224
frames)**, then **32/1 (max 23.30 ms, 3 over of 172)**, then **32/1 (max 28.17
ms, 3 over of 157)**. The failure is one check: `The chapter 2 payoff has no
frame over budget`. Three frames exceed 22.2 ms by 1-6 ms. It is a real hitch of
a few frames, not a check fault; it does not reproduce every run.

## The stamp

`godot/build/windows/11.31-market/` holds the exe (197,962,984 B), `BUILD.txt`,
`SHA256SUMS.txt` (verified with `sha256sum -c`), the five stills, the numbered
walk strip, and the gate, suite, extra-run and frame logs. The sha256 is
`615fdaf0fa3c252d8c408d0f2c760b568fa395013b1a2be4655f3c4be89e523d`.

This is a **candidate**, not a certified build: chapter 1 is 2 green of 6 and
chapter 2's frame check is 1 green of 3. No bar and no check was moved.
