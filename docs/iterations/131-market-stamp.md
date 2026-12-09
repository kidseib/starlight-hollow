# 11.31 — what the tan panel is, and the market's certified build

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

At the counter stop point, the centre is again `StallWoodWorn` (3.94 m) and the
bottom edge is `StallClothUnder` (the awning underside).

**The tan panel is the stall's worn timber: the back panel above the counter,
not the awning and not the counter face.** The counter face is the 0.5 m band
(`y` 0.44–0.96) below that panel, and it stands in the awning's shade.

## Why no camera showed the face

A 4 m square-on stand from the west lands at about (-0.9, 3.9) — **inside the
Star Tree's trunk** (`star_tree_alpha8/trunk [star_bark]`, 6.57 m from a still
there). A stand turned 0.7 rad north puts the tree's bark in the left third of a
frame. The tree is the landmark and does not move; the counter faces it. So from
the path the child sees the back panel above the counter and the face only as a
shaded strip.

## The last art change

The counter planks now use the clay surface against dark seams (the seam boxes
are 6 cm wide and 5 cm proud). The strip is there, but in every still it is a
shadowed band at the bottom of the frame. **The face does not read at 4 m, and
this is recorded as a known limitation, not fixed.** The real fix is to turn the
market so its counters face down the path, away from the tree; that changes the
route probe's geometry and was not attempted here.

Still names and what can be named in each:

- `stalls-4m.png` — the market from the path at 4 m: red awning, posts, the worn
  back panel, crates and sacks. The counter face is a dark strip; no seam reads.
- `stalls-counter.png` — the child's own stop point at the counter: the counter
  top fills the frame (the camera looks down at it). Not a face shot.
- `stalls-8m.png` — the approach down the path: the stalls, their awnings and
  the square read as a market, the faces do not.

## Chapter 1: two routes, not noise

Five runs of `qa_opening_loop` on this tree, all with a fresh save:

| run | seconds | interactions | fun | per min | checks |
|---|---|---|---|---|---|
| earlier 1 | 83.7 | 13 | 8 | 9.3 | 34, 8 known |
| earlier 2 | 83.7 | 13 | 8 | 9.3 | 34, 8 known |
| gates | 83.8 | 13 | 8 | 9.3 | 34, 8 known |
| extra 1 | 97.3 | 14 | 9 | 8.6 | 34, 8 known |
| extra 2 | 97.2 | 14 | 9 | 8.6 | 34, 8 known |
| extra 3 | 96.7 | 14 | 9 | 8.7 | 34, 8 known |

The split is not load: every red run took the **14-interaction route** (one extra
fun touch) and every green run took the 13. The extra touch adds about 13 s and
crosses the 86 s bar by 10-11 s. Wall time agrees (229 s against 191 s for the
same 34 checks). The bar did not move. The route's extra pickup is the thing to
find and gate next.

## Chapter 2: a small payoff hitch

Three cold runs with unique save bases: **32/0 (max 18.64 ms, 0 over)**, then
**32/1 (max 23.30 ms, 3 over of 172)**, then **32/1 (max 28.17 ms, 3 over of
157)**. The failure is one check: `The chapter 2 payoff has no frame over budget`.
Three frames exceed 22.2 ms by 1-6 ms. It is a real hitch of a few frames, not a
check fault; it does not reproduce every run.

## The stamp

See `BUILD.txt` at the repository root for what this build proves and does not
prove, and the stamp folder for the logs, sha256 and stills.
