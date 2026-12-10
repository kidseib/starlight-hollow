# 142 — Measurement pass: two probes, the slab by ray, regions by ray

No look value changed in this pass.

## 1. The two probes now read the same picture

`godot/tools/qa/qa_camera_parity.gd` runs three camera paths in one window at
the spawn, with the aim at (-5, -1, 21), and saves one PNG per path.

| path | order | near-ground mean | file |
|---|---|---|---|
| A | `qa_look._shot`: explorer placed, `_aim_at`, camera placed, `look_at`, 20 physics frames, 10 drawn, `_ensure_playing`, 3 drawn | **0.852** | `parity-A-look.png` |
| B | child probe: camera placed, `look_at`, 20 physics frames, 6 drawn | **0.852** | `parity-B-child.png` |
| C | B plus 10 drawn, `_ensure_playing`, 3 drawn | **0.852** | `parity-C-child-long.png` |

**The 0.228 was the `FirstViewWarmupVeil`.** The child probe waited 2.5 s, the
veil is a #111321 card up for 14–16 s, so the "meadow" it measured was the dark
veil. The fix is the readiness wait `qa_look` already had. The child probe now
prints `CHILD ready waited=1448 active=true` and a baseline of **0.852**, which
matches the look probe to three decimals.

Byte diff (`PARITY_DIFF`, 1920×1010, 7,756,800 bytes per image):

| pair | differing bytes | first differing pixel | delta at that pixel |
|---|---|---|---|
| A vs B | 1,651,771 | (0, 0) | (0.216, 0.259, 0.192) vs (0.196, 0.231, 0.165) |
| A vs C | 1,668,246 | (0, 0) | same pair |
| B vs C | 189,402 | (130, 0) | blue 0.294 vs 0.298 |

So the files are **not byte-identical**, and the difference is tiny and spread
over the whole frame: A is the first capture of the run, B and C are later, and
B against C differs less than A against either. The camera is in the same place
(the region means agree exactly); the residual is frame-to-frame renderer noise
in the sky (`anti_aliasing/quality/use_debanding=true`, and the sky gradient).
It is not a camera bug and it does not move a value claim. Byte identity would
need the animated sky frozen, which this pass did not build.

## 2. The slab pixel rays

Four points on the pale card in the real 0.852 spawn frame, and two points picked
as grass, unprojected through the live camera and cast into the physics world:

| point | uv | hit | distance |
|---|---|---|---|
| slab-1 | 0.50, 0.70 | `/root/SunbeamMeadow/@Node3D@74/GroundCollision` | 2.91 m |
| slab-2 | 0.15, 0.80 | `GroundCollision` | 3.07 m |
| slab-3 | 0.85, 0.75 | `GroundCollision` | 3.65 m |
| slab-4 (top edge) | 0.50, 0.45 | `GroundCollision` | 7.64 m |
| grass-1 | 0.42, 0.33 | `PondRim17` | 33.27 m |
| grass-2 | 0.35, 0.30 | `FirstSparkSapling/TrunkBody` | 8.32 m |

The slab rays hit the **terrain collider**, and the collider owns no visible
mesh, so the material columns are `-`: the pale card draws over the ground and
has **no collision at all**. The two "grass" points were bad picks (a pond rim at
33 m and a sapling trunk), so this pass has **no grass baseline** and cannot
compare the two surfaces.

Hiding evidence (valid now that the veil bug is gone): with the group visible the
near ground reads 0.852; hiding `StarlightLanternSky` clears the card; hiding any
one of its 28 children, and any leaf mesh inside `NextReturnLanterns`, moves the
region by **+0.000**. So the card is not a child of the group. It is tied to the
group's own visibility and to nothing inside it, and a physics ray cannot see it
because it has no collider. The cause is still not named.

## 3. Regions from rays

`godot/tools/qa/qa_ray_regions.gd`, 32×18 rays per frame, 400 m, layer 1:

- **no hit → sky** (so an awning can never be counted as sky);
- a hit on a collider whose path contains `Ground` or `terrain` within 6 m → near
  ground, past 6 m → far ground;
- anything else → scenery.

Mean brightness and ray count per class:

| frame | near | far | sky | scenery | near ÷ sky |
|---|---|---|---|---|---|
| `meadow-01-spawn` | **0.946** / 266 | 0.577 / 120 | 0.529 / 148 | 0.346 / 42 | 1.79 |
| `meadow-02-market-8m` | 0.306 / 68 | 0.330 / 71 | 0.325 / 245 | 0.442 / 192 | 0.94 |
| `meadow-03-market-4m` | 0.250 / 54 | 0.315 / 82 | 0.339 / 225 | 0.413 / 215 | 0.74 |
| `meadow-04-market-counter` | 0.236 / 22 | 0.391 / 71 | 0.528 / 175 | 0.441 / 308 | 0.45 |
| `meadow-06-bridge-pond` | 0.391 / 30 | 0.406 / 129 | 0.303 / 311 | 0.308 / 106 | 1.29 |
| `meadow-07-trunk-8m` | 0.252 / 42 | 0.318 / 76 | 0.477 / 330 | 0.378 / 128 | 0.53 |

Every frame has real sky pixels (no hit), so a ground-to-sky ratio can be
claimed. The honest reading: the floor is darker than the sky at 4 m, the counter
and the trunk (0.74, 0.45, 0.53), about level at 8 m (0.94), and brighter at the
bridge (1.29) because there the "sky" is the bright water-side horizon. At the
spawn the near ground is 1.79 times the sky — the pale card is the reason.

## 4. The trunk stand

`meadow-07-trunk-8m`: the stand is (0, 12), the trunk is at (0, 4), so the eye is
**8.0 m** from it, at 1.45 m, looking at (0, 3.2, 4). The frame shows the foot
flare, the roots and the bark strips; the left of the frame is a boulder, not the
trunk. The earlier 8 m market frame stood 2.2 m from the trunk, which is why it
photographed a wall.

## 5. Not proven

- The slab's owner: not a child of `StarlightLanternSky`, no collider, cleared by
  hiding the group. The next test is a render-layer or depth-test difference, not
  another visibility loop.
- Byte-identical capture: the renderer's frame noise prevents it; region values
  agree exactly.
- No grass baseline in the pixel table; the two picks missed.
