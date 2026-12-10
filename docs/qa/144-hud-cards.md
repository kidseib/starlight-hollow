# 144 — The card over the spawn frame: the HUD hunt

Goal: name the card that covers the lower half of the spawn frame while the child
is in control. Probe: `godot/tools/qa/qa_hud_cards.gd`. Stand and aim: the spawn,
camera at 1.45 m, aimed at (-5, -1, 21). Baseline near-ground mean: **0.852**.

## 1. Every CanvasItem over the lower middle

The probe collects each visible `CanvasItem` whose rect covers at least 10% of the
frame and meets the lower middle (0.10, 0.45)–(0.90, 1.00).

```
CARD candidates=1
CARD node path=/root/SunbeamMeadow/Screen/HUD class=Control layer=1 z=0
     rect=[P: (0.0, 0.0), S: (1231.0, 648.0)] area=1.00
     modulate=(1,1,1,1) self=(1,1,1,1) texture=- material=-
CARD_HIDE 0 Control HUD near=0.967 fall=-0.116
```

There is **one** CanvasItem over that area — the HUD root — and hiding it makes
the near ground **brighter** (0.967), not darker. So the card is not a HUD item,
not a `ColorRect`, not a `TextureRect` and not a `CanvasLayer` card.

## 2. Every 3D node that is not a MeshInstance3D

A `MultiMeshInstance3D`, a `Sprite3D`, a particle system, a decal or a CSG shape
is invisible to the mesh-triangle ray that keeps naming `Ground`. The probe lists
and hides each visible one within 40 m (20 nodes: `Grass`, `Flowers`, four
MultiMesh clusters, 8 lantern sprites, 7 particle systems, nest twigs, route
embers).

**Every one of the 20 hides gives `near=0.852 fall=+0.000`.** They are not the
card either.

## 3. What is ruled out, by measurement

| candidate | test | result |
|---|---|---|
| terrain geometry (relief) | 143 | colour did not move when the shape did |
| terrain UVs | 142 | colour did not move when the tile scale did |
| lantern sprites | 143, `/tmp/glow2.log` | 0.000 |
| HUD CanvasItem | this pass | the only item is the HUD, and hiding it raises the value |
| MultiMesh, particles, decals | this pass | 0.000 on all 20 |

## 3b. Hiding the terrain itself

A third sweep hid every `MeshInstance3D` with `no_depth_test` or a positive
`render_priority`, plus `Ground`. Only one node matched — `Ground` — and hiding it
leaves the near mean at **0.852** (`/tmp/cards3.log`):

```
CARD_OVERDRAW count=1  path=.../@Node3D@74/Ground  no_depth=false priority=0
CARD_OVERDRAW_HIDE 0 Ground near=0.852 fall=+0.000
```

**The near field is not the terrain.** Removing the ground changes nothing, so the
pale card is drawn over it by something else. That is the strongest fact of this
pass and it retires the whole terrain line of work (relief, UVs, albedo, sun) for
this defect.

## 4. What is left

The card is drawn only while the child is in control (0.232 → 0.852), it is
unlit, it survives hiding the ground, and neither the HUD nor any non-mesh 3D node
owns it. The one object the codebase describes in exactly those terms is the
**first-person Starbolt**:
`ASSET_CREDITS.md` line 84 — "`assets/models/blaster.glb` is the first-person
Starbolt held by the child" — and `qa_base.gd` says a paused capture photographs
"a paused world with no first-person model". That is a hypothesis, not a result:
this pass did not print its node path, and the probe's node sweep did not list it.

## 5. Result

- Spawn near ÷ sky: **1.81** before and after this pass (no change was made).
- Full suite on the current tree: **52 of 52, SUITE PASSED** (`/tmp/suite-144.log`).
- **No `11.33-look` stamp**: the ratio is above 0.85 and no fix was applied.
- No look value, no relief, no walking number, no ledge geometry, no bridge and
  no path was changed.

## 6. Next test, exactly

Ask the player rig which nodes are children of the camera while active:
`explorer.camera.get_children()` and their `find_children("*", "MeshInstance3D")`,
print each path and its AABB in camera space, and hide the one whose projected
rect covers the lower middle. The Starbolt is the first to check.

## 7. What this pass did not do

- The seven frames were **not** re-shot: no look value changed, so the "after" set
  in `docs/qa/frames/after/` still mixes three capture times (15:42, 16:22,
  16:47). That is a defect in the record, not in the game.
- The material column of the 3D sweep prints `-`; the probe's helper is typed for
  `CanvasItem`, so the one column the brief asked for is missing there.
- The Starbolt was not printed or hidden. It is the next test, not a result.

## 8. Resolution: the card was a worn-path disc

The probe was made able to fail: it prints a pixel checksum per capture, and it
hides every node within 3 m of the camera one at a time. The sabotage step (hide
`Ground`) keeps its near count because the **collision body** `GroundCollision`
stays, so the mask is honest; the sabotage frame has a different checksum
(`600701065` against `481536441`), so the picture is fresh.

The 3 m sweep found the owner:

```
NEAR path=/root/SunbeamMeadow/MeadowRouteLure/WornPath/@MeshInstance3D@949
     class=MeshInstance3D distance=0.13
NEAR_HIDE 24 MeshInstance3D @MeshInstance3D@949 near=0.234 md5=404926857
```

A worn-path disc sat **0.13 m from the eye**. `MeadowRouteLure._ground()` cast a
ray from 60 m down and took the first hit; at the spawn that hit is the child's
own body, so the disc was placed at eye height and its pale `#cdbb84` top filled
the lower half of the frame.

**Fix** (`godot/world/route_lure.gd`): `_ground()` now skips every collider whose
name does not contain `Ground` and asks again, up to eight times, so the path
always lies on the grass.

**Result:** spawn near mean **0.946 → 0.275**, near ÷ sky **1.79 → 0.51**
(`/tmp/rays7.log`). The other six frames are unchanged, as they should be.
