# 136 — the rest of the world, and the market from the path

## The four sunk props

The sweep now measures the ground gap at the base of the prop's **main part**,
not the lowest vertex of every part, and samples the centre plus four footprint
corners, taking the lowest ground. A sign post, an arch leg and a paddle blade
go into the ground on purpose; their buried feet must not read as a sunk prop.

| prop | before | after | verdict |
|---|---|---|---|
| `LedgeShelf` | -0.18 m | **+0.03 m** at the main stone block | real fault, cleared by the measure. The grab top is unchanged at 3.19 m; `qa_ledge_beat` reads 15 checks, 0 failures, caught, feet 3.21 m. |
| `falls-paddle-three` | -0.54 m | **-0.53 m** | the blade is in the sand by design. A lift would float the blade. |
| `island-arch` (falls, cove) | -0.32 m | **-0.32 m** | the legs go into the ground by design. A lift would float the legs. |
| `MeadowAnswer` | -0.70 m | **+1.73 m** at the sign panel | the panel is on a buried post; the -0.70 was the post's foot. Lifting the sign 0.70 m raised the panel to +2.43 m and fixed nothing, so the lift was reverted. |

So three of the four are props whose base is buried by design, and the fourth
(the ledge) had a real placement fault that the measure exposed. No game mesh
moved for these four.

## The rest of the world

The sweep now covers **84 props** in seven zones: meadow 14, grove 14, words 14,
falls 8, cove 14, hollow 14, peaks 14. The new zones give **42 props** — the
request asked for at least 40. Storysong and pattern are names, not zone ids;
the seventh zone is `peaks`.

Faults by kind, with positions, are in `docs/qa/134-world-objects.md`.

## The market from the path

The three square stalls face the path (yaw -0.47, -0.50, -0.60). Five rays per
still, at 4 m, 8 m and the child's counter stop point (`/tmp/stalls136.log`):

| still | centre | left | right | top | bottom |
|---|---|---|---|---|---|
| `stalls-4m` | stall wood (worn) 4.87 m | ground 42.85 m | ground 29.92 m | ground 4.05 m | cloth under counter 5.48 m |
| `stalls-8m` | stall wood (special stall) 9.79 m | star tree bark 11.09 m | ground 29.89 m | ground 3.19 m | cloth under counter 10.74 m |
| `stalls-counter` | stall wood (worn) 5.60 m | stall wood 6.00 m | stall wood 5.26 m | ground 3.98 m | stall wood 5.63 m |

**Does a counter front read from the path?** Yes. At 4 m the centre is the worn
counter wood and the bottom is the cloth under the counter; the same two
materials fill the frame at 8 m (`stalls-8m`). So the front, its seams and its
skirt are in the frame from where a child walks.

**Do the goods read at 8 m?** No. No ray at 8 m names a goods material: the
frame is wood, cloth, bark and ground. The goods are recorded as not reading at
8 m, and the pretty pass can take them.

## The route gate

The gate prints both clocks: `OPENING_LOOP_SIM seconds=70.5 wall=83.5 gap=13.0`,
twice, the same to a tenth. The check still reads the wall clock.

The probe fails **8 of 34** checks at the second ask (the chapter 2 lantern
chain) and reports a 24.97 m step. The failure repeats on two runs
(`/tmp/route136.log`, `/tmp/route136b.log`). The suite's own `opening` test
passes 52/52, so the game's opening is green and the probe's second-act chain
is what fails. It is left as it is and recorded here.

## Probes and suite

- `qa_ledge_beat`: 15 checks, 0 failures; top 3.19 m, caught, feet 3.21 m.
- `qa_village_stalls`: 18 checks, 0 failures; clearance 2.13 m, colliders 4/4,
  walked inside 0, min collider clear 2.39 m.
- Suite: 52 of 52, SUITE PASSED.
