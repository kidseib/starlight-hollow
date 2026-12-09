# 136 — the market from the path, and the rest of the world

## The four sunk props

The sweep now measures the ground gap at the base of the prop's **main part**, not the lowest vertex of every part: a sign post, an arch leg and a paddle blade go into the ground on purpose, and their buried feet must not read as a sunk prop. It also samples the centre and four footprint corners and takes the lowest ground, so a prop on a slope is judged by its downhill side.

| prop | before | now | what it is |
|---|---|---|---|
| `LedgeShelf` | -0.18 m | **+0.03 m** | the main stone block sits flush; the -0.18 was the trail stones and the moss orb below it. The grab top is unchanged at 3.19 m, and `qa_ledge_beat` reads 15 checks, 0 failures, caught, feet 3.21 m. |
| `falls-paddle-three` | -0.54 m | **-0.53 m** | the paddle blade is in the sand on purpose; the handle and blade stand above it. Not lifted: lifting it would float the blade. |
| `island-arch` | -0.32 m | **-0.32 m** | the arch legs go into the ground on purpose. Not lifted: lifting it would float the legs. |
| `MeadowAnswer` | -0.70 m | **+1.73 m** (main part) | the sign panel is on a post; the post is buried and the panel is high. The -0.70 was the post's foot. |

So one of the four was a real placement fault (the ledge's foot pieces), and three are props whose base is buried by design. The numbers are in the table.

## The rest of the world

The sweep now visits eight zones: meadow 14, grove 14, words 14, falls 8, cove 6, hollow 14 = **70 props**. Storysong and pattern report 0 props under those ids (their content uses other zone names), so they are not covered yet.

Faults by kind, with positions, in `docs/qa/134-world-objects.md`.

## The market from the path

Stalls turned to the path (yaw -0.47, -0.50, -0.60). Five rays per still, at 4 m, 8 m and the child's counter stop point:

| still | centre | left | right | top | bottom |
|---|---|---|---|---|---|
| stalls-counter | centre: StallWoodWorn 5.60 m |
| stalls-counter | left: StallWoodWorn 6.00 m |
| stalls-counter | right: StallWoodWorn 5.26 m |
| stalls-counter | top:  3.98 m |
| stalls-counter | bottom: StallWoodWorn 5.63 m |
| stalls-4m | centre: StallWoodWorn 4.87 m |
| stalls-4m | left:  42.85 m |
| stalls-4m | right:  29.92 m |
| stalls-4m | top:  4.05 m |
| stalls-4m | bottom: StallClothUnder 5.48 m |
| stalls-8m | centre: StallWood 9.79 m |
| stalls-8m | left: star_bark 11.09 m |
| stalls-8m | right:  29.89 m |
| stalls-8m | top:  3.19 m |
| stalls-8m | bottom: StallClothUnder 10.74 m |

**Reads:** at 4 m the centre and bottom are the stall's worn wood and the cloth under the counter; at 8 m the centre is the special stall's wood and the bottom is the cloth under it. So a counter front with its wood and skirt is in the frame from the path at both distances. **The goods do not read at 8 m**: no ray names a goods material; the rays hit wood and cloth only. The frame is named `stalls-8m`, and the goods are recorded as not reading at that distance.
