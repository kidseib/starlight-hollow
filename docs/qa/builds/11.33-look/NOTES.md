# 11.33-look — a look build for review

This folder is a still set, not a playable build. It holds the seven Meadow
frames before and after the look pass, the region tables, the four records and
the asset credits.

## What changed in this pass

The pale card that covered the lower half of the first frame was **not** the
ground. It was a worn-path disc from `MeadowRouteLure`: `_ground()` cast a ray
from 60 m down and took the first hit, which at the spawn is the child's own
body, so the disc was placed at eye height. The fix skips every non-ground
collider and asks again, so the path lies on the grass. One function in
`godot/world/route_lure.gd`.

## Region table, from rays (32×18 per frame)

Sky = a ray that hits nothing. Near ground = a terrain hit within 6 m. Far ground
= a terrain hit past 6 m. Everything else is scenery. Mean brightness / ray count.

| frame | before near | before near÷sky | after near | after near÷sky |
|---|---|---|---|---|
| `meadow-01-spawn` | 0.946 / 266 | 1.78 | **0.275 / 266** | **0.51** |
| `meadow-02-market-8m` | 0.306 / 68 | 0.94 | 0.306 / 68 | 0.94 |
| `meadow-03-market-4m` | 0.248 / 54 | 0.73 | 0.248 / 54 | 0.73 |
| `meadow-04-market-counter` | 0.247 / 22 | 0.47 | 0.247 / 22 | 0.47 |
| `meadow-06-bridge-pond` | 0.380 / 30 | 1.25 | 0.377 / 30 | 1.24 |
| `meadow-07-trunk-8m` | 0.262 / 42 | 0.55 | 0.262 / 42 | 0.55 |
| `meadow-05-ledge-below` | none / 0 | 0.00 | none / 0 | 0.00 |

The spawn is the only frame that moved, because the card only covered the spawn.
The market and light numbers were already in place from the earlier pass.

## What is proven

- The spawn near ground is no longer the brightest thing: 0.275 against a sky of
  0.537, ratio **0.51** (target was 0.85).
- The card's owner is named by hiding: `MeadowRouteLure/WornPath/@MeshInstance3D@949`,
  0.13 m from the camera, hiding it moved the near mean from 0.852 to 0.234.
- The measurement can fail: hiding the card moves the number, and the sabotage
  frame (terrain hidden) has a different checksum from the normal frame.
- The full headless suite: 52 of 52.

## What is not proven

- The frames are engine captures on this machine, not a human playtest. No child
  has seen them, no controller was used, and no Windows export was run for this
  folder.
- The bridge frame's "sky" is the bright water-side horizon, so its 1.24 is not a
  clean ground-to-sky reading.
- The ledge frame has no near or far ground rays and carries no floor ratio.
- The `before` set has six frames: the trunk stand did not exist before this pass.

## How to look

Open `before/` and `after/` side by side, same names. `meadow-01-spawn.png` is the
one that changed.

## Suite

`SUITE PASSED`, 52 of 52 scripts, on the final tree (`/tmp/suite-145.log`).
