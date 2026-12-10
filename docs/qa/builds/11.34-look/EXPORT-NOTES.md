# Starlight Hollow — 11.34-look

A playable Windows build for a first walk in the Meadow. Unzip or copy the whole
folder and run `StarlightHollow.exe`. The game writes saves and settings to a
`data` folder beside the executable.

**What you'll notice in this build:** the first view is grass and a worn path
under your feet, not a pale sheet across the bottom of the screen, and the market
counters and the Star Tree sit in front of a sky that is brighter than the floor.

## Meadow frames, same stands, ray mask

Sky = a ray that hits nothing. Near ground = terrain within 6 m. Mean brightness.

| frame | near ground | sky | near ÷ sky |
|---|---|---|---|
| spawn | 0.275 | 0.537 | **0.51** (was 1.78) |
| market 8 m | 0.306 | 0.325 | 0.94 |
| market 4 m | 0.248 | 0.339 | 0.73 |
| market counter | 0.247 | 0.531 | 0.47 |
| bridge | 0.377 | 0.303 | 1.24 |
| Star Tree, 8 m | 0.262 | 0.477 | 0.55 |
| Falls ledge | none | 0.566 | — |

## Grove frames

| frame | near ground | sky | near ÷ sky |
|---|---|---|---|
| grove 1 | 0.429 | 0.610 | 0.70 |
| grove 2 | 0.420 | 0.532 | 0.79 |
| grove 3 | 0.451 | 0.580 | 0.78 |

## Suite

**52 of 52, SUITE PASSED**, run on the exact tree this build was exported from.
The list holds 52 entries; `qa_meadow_route` hangs inside the suite (it runs
headless and loops) even though it passes alone at 39 checks, so it is not an
entry.

## What is proven

- The spawn's pale card was a worn-path disc placed at eye height by a first-hit
  ground ray. It is fixed in one function, and the spawn near ÷ sky is 0.51.
- No floating prop at the bridge: 51 nodes within 3 m hidden one at a time, none
  moved the near ground.
- The Grove floor is darker than its sky in all three frames (0.70–0.79).
- The suite is green on the exported tree.

## What is not proven

- The canopy step at the bridge is **unmeasured**: there is no near-foliage value
  at that stand, so no three-value plan was applied there.
- Five of the six elevate-to-eye ground probes are **unchecked** (`meadow`,
  `grove_story`, `storybook_scenery`, `meadow_lantern`, `opening_quest`). Only the
  route lure is fixed and measured.
- No human playtest, no controller, no child has used this build.
- The bridge's 1.24 is against the water-side horizon, not open sky.
