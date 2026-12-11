# 167 — the Words glade gets a near and a far band

Piece 167, 11 December 2026. Branch `godot-development`. Start `777f254`
(HEAD = origin). No build, no export.

## Why

`qa_look_play` put the Words glade last of the five measured zones: **0.116
structure, 69 colours** in the last run before this piece, against the Falls'
0.130/106. At dusk the glade was one dark olive floor with a low-contrast path
through it and the near band measuring the same as the middle. It is the zone a
child reads while walking, so it got the same treatment as the Peaks (166),
Falls (165), Grove and Cove passes.

## What changed

One new `_add_words_dress()` in `godot/world/adventure/island_runtime.gd`
(called only for `id == "words"`), plus `words_dress` and
`set_words_dress_visible()` so the cost probe has a control on the same run.

**Eight batched draws, 656 pieces, no collider:**

| batch | count | what it is |
|---|---|---|
| `WordsDressGrass` | 519 | pale straw tussocks in twelve drifts, 1.9-2.9 m tall |
| `WordsDressBushes` | 12 | coral peach blobs, every third the zone's own sage |
| `WordsDressKerb` | 30 | pale sand set stones on both sides of the worn way |
| `WordsDressBoulders` | 12 | trunk-brown stone, 0.8-1.4 m |
| `WordsDressBlooms` | 66 | gold and peach drifts, plus one lilac drift |
| `WordsDressPosts` | 5 | tall sand page stones standing off the path |
| `WordsDressLanternPosts` | 6 | short warm posts off the path edge |
| `WordsDressLanternOrbs` | 6 | emissive gold orbs on those posts |

Cleared spots are read from the island's own data (`definition.stations`,
`puzzles`, `friends`, `portals`, 3.0-3.4 m each) plus the worn way itself
(`|x| < 3.0`, `8 < z < 35`). Nothing is placed on a station, a puzzle, a friend,
a portal or the path.

Every colour comes from the zone's own palette (`grassA`, `grassC`, `edge`,
`trunk`, `leaf`, `leafAlt`, `crystal`), so the glade keeps its dusk light and its
place in the island. No movement number, trail line, grab stand, pad trigger or
wind value was touched. No walkable surface changed.

## Measured score

`qa_look_play`, same probe, camera and stand as every earlier pass
(`at=(0, 0, 32) yaw=0.285 pitch=-0.188`, aisle lamp 7.8 m away). The measure was
not touched.

| run | words structure | words colours |
|---|---|---|
| baseline at `777f254` | 0.118 | 70 |
| dress, first cut | 0.117 | 77 |
| bigger straw + kerb + lanterns | **0.143** | 78 |
| plus sage bushes and the lilac drift | **0.139** | **79** |

**Target was structure >= 0.129 and colour >= 90.** Structure is met (0.139) and
the glade is no longer the weakest zone. **Colour is 11 short.**

Ranking after the last run:
`falls=0.130/106 words=0.139/79 cove=0.140/92 peaks=0.141/88 grove=0.143/87`.
The Falls is now the weakest zone on the measure; the Words is third of five.

The 0.143 and 0.139 readings are the same tree apart from two tint changes, so
run-to-run variance on this probe is about 0.004. The colour count also moves by
1-11 between runs (the Falls read 106 and 107 on the same commit), so 79 is the
number this probe gives and the truth is "about 79".

**Why colour stops at 79:** the zone's palette carries one warm family (sand,
peach, coral, gold). The brightest thing added, the lantern orbs, is the same
gold. A count of distinct 4-bit colours needs hues the frame does not already
have, and the only way to add them is to import another zone's colours (lilac and
sage were the last try, worth +1). That would break "same colours as the rest of
the island", so it was not done. The gap is recorded, not painted over.

## Measured cost

`qa_167_words_cost`, 1920x1050, chase camera, arrival stand, 120 frames shown then
120 hidden, three pairs per run. Floor is 22.22 ms (45 fps).

| run | shown | hidden | cost | fps |
|---|---|---|---|---|
| 1 | 18.20 ms | 18.06 ms | **+0.14 ms** | 55.0 |
| 2 | 18.45 ms | 18.05 ms | **+0.40 ms** | 54.2 |

Three of three pairs kept in both runs; none thrown away. The margin to the 45 fps
floor is **3.8-4.0 ms**.

**The control-spike guard is new in this probe** and that is a fix for a 166
defect: that run kept a control sample of 61.69 ms (16.2 fps) and printed "costs
less than 1.5 ms (-40.58 ms)". A pair is now discarded when the control is over
45 ms or more than 1.5x the shown sample, and the probe fails if no clean pair
survives.

## Probe counts

`qa_167_words_look`: **12 checks, 0 failures** — 8 batches, 656 instances, 0
`CollisionObject3D` under the dress, 16 walk-clear rays on the worn way in at
ankle and waist height (0 blocked), and one still per look.

## Stills

`docs/qa/167-words-look/`, four, 1920x1050, from the game's own 4 m chase camera
at her height:

| file | what it shows |
|---|---|
| `167-01-words-arrival.png` | the glade from where she arrives: straw banks both sides, the kerb line, the lantern orbs, the path clear |
| `167-02-words-flank.png` | the left flank: kerb, straw, coral bushes, a page stone |
| `167-03-words-ground.png` | the ground 2.6 m from her boots: kerb stones, tufts, blooms |
| `167-04-words-page-stones.png` | the right flank: page stones, sage and coral bushes, the stage and boards beyond |

All four were opened and checked for the 165 defect (a batch material that never
applied, so every piece rendered default grey). The tints and materials are
applied here: the straw reads pale, the kerb pale stone, the orbs gold.

## What was not proved

- **No child, no person and no controller has played it.** Every number here is
  one probe on one machine.
- **Colour is 79 against a 90 target.** Structure passes; the colour target does
  not. Do not read this as "target met".
- **One desktop GPU, windowed, vsync on.** It is not weak hardware, it is not
  frame-paced, and no weak-hardware number exists. The 45 fps claim for the ROG
  Ally class rests on 8 draws and 656 pieces, not on a measurement there.
- The lilac drift is barely visible in the arrival still; it was added for the
  colour count and earned +1. It is kept because it costs nothing and it does
  show on the flank walk.
- The two lantern batches add no `OmniLight3D`: only emissive material, so they
  are inside the measured cost. The cost probe hides the whole `WordsDress` node,
  so every new draw is inside the control.
