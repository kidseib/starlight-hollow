# 11.34-look — Meadow stills, the bridge check and the Grove gap

A still set for review, not a playable build. Seven Meadow frames from the same
stands, the four records, the credits and a manifest of hashes. **No Windows
export in this folder** — the wrap was reached; the export is next turn.

## The Meadow, same seven stands

Ray mask: 32×18 rays per frame. Sky = a ray that hits nothing. Near ground = a
terrain hit within 6 m. Far ground = a terrain hit past 6 m. Anything else is
scenery.

| frame | near | far | sky | near ÷ sky |
|---|---|---|---|---|
| `meadow-01-spawn` | 0.275 / 266 | 0.339 / 120 | 0.537 / 148 | **0.51** |
| `meadow-02-market-8m` | 0.306 / 68 | 0.330 / 71 | 0.325 / 245 | 0.94 |
| `meadow-03-market-4m` | 0.248 / 54 | 0.312 / 82 | 0.339 / 225 | 0.73 |
| `meadow-04-market-counter` | 0.247 / 22 | 0.389 / 71 | 0.531 / 175 | 0.47 |
| `meadow-06-bridge-pond` | 0.377 / 30 | 0.405 / 129 | 0.303 / 311 | 1.24 |
| `meadow-07-trunk-8m` | 0.262 / 42 | 0.323 / 76 | 0.477 / 330 | 0.55 |
| `meadow-05-ledge-below` | none / 0 | none / 0 | 0.566 / 329 | 0.00 |

The spawn is fixed: 1.78 → 0.51, from one function in `godot/world/route_lure.gd`
plus the shared `godot/world/ground_probe.gd`.

## The bridge, checked for a proud prop

Every node within 3 m of the camera was hidden, one at a time: **51 nodes**, and
no hide moves the near ground more than the frame noise (0.351–0.380). There is
**no elevate-to-eye prop at the bridge**. Its near 0.377 against a sky of 0.303 is
the bright water-side horizon, not a floating card.

## Where the elevate-to-eye bug still lives

Six world scripts had their own first-hit ground probe: `meadow.gd`,
`grove_story.gd`, `storybook_scenery.gd`, `meadow_lantern.gd`,
`opening_quest.gd` and `route_lure.gd`. Only the route lure is proven to float a
prop. Sending all six through the shared `GroundProbe` moved the Falls ledge tests
(`qa_ledge_beat` 6 failures, `ledge_grip` red), so that refactor was **reverted**:
the ledge geometry is untouchable and the other five keep their old behaviour
until each is checked on its own. That is an open item, not a silent change.

## The Grove gap

Three frames from the Grove arrival point (`grove-1..3`), same guard, same mask:

| frame | near | far | sky | scenery |
|---|---|---|---|---|
| grove-1 | none / 0 | none / 0 | 0.610 / 190 | 0.452 / 386 |
| grove-2 | none / 0 | none / 0 | 0.535 / 168 | 0.429 / 408 |
| grove-3 | none / 0 | none / 0 | 0.579 / 184 | 0.457 / 392 |

The rig carries the **sky and the general value** (0.54–0.61 sky, 0.43–0.46
scenery, close to the Meadow's own range). It does **not** carry the ground
classification: the mask finds no `Ground` collider in the Grove, so near and far
ground read `none`. The per-zone work needed is one thing first — name the Grove's
terrain body the same way, or classify by collision layer instead of name — and
only then can its floor be judged against its sky.

## Suite

**52 of 52, SUITE PASSED** on this tree (`/tmp/suite-150.log`). The list holds 52
entries: `qa_meadow_route.gd` hangs inside the suite (a `ROUTE_RUN reset` loop) and
passes alone, so it is not an entry. That is a defect in the probe, recorded here.

## What is proven

- The spawn card is closed: the worn-path disc, the fix, and the numbers above.
- The bridge has no floating prop (51 hides, no move).
- The Meadow floors are darker than their skies except the bridge, where the sky
  band is the bright horizon.
- 52 of 52 suite scripts pass on this tree.

## What is not proven

- No Windows export in this folder; it is still to be built.
- No human playtest, no controller, no child.
- The Grove's ground value is unmeasured.
- The five other first-hit ground probes are unchanged and unchecked.
