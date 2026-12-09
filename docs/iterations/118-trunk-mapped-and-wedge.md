# 11.24 — the trunk is mapped, and the ramp is a real wedge

## The trunk: no tall mesh stands on the 8 m line

`qa_trunk_map.gd` measured both candidates with a world AABB and the distance of
that AABB centre from the 8 m eye-to-crown segment:

| node | meshes | world size | centre | top | off line | script |
|---|---|---|---|---|---|---|
| `@Node3D@1692` | 5 | 1 x 1 x 1 | (-8, 1, 14) | 1.1 m | **0.76 m** | `opening_quest.gd` |
| `@Node3D@1067` | 55 | 6 x 4 x 6 | (-11, 1, 13) | 3.4 m | 2.20 m | `meadow_garden.gd` |

`@Node3D@1692` is one of Mossy's three **rescue tangles**: `opening_quest.gd:191
_build_rescue()`, offsets `[(-1.7,0.1,0.3), (1.5,0.05,1.15), (0.25,0,-1.55)]` from
the beam point, `Scenery.column` 1.0 m tall plus four leaves. `@Node3D@1067` is
the **garden station** itself: `meadow_garden.gd:26 setup()` places it at
`data.garden.at` with `data.garden.yaw`.

Neither is the trunk. The same probe then listed **every mesh taller than 2.5 m
whose centre lies within 5 m of the segment**. It returned two rows only: the
bridge's own merged AABB, and a bed rock 16 m away. **No tall mesh sits on the
8 m sight line at all.** The rays agree: all 15 hit nothing after the pickups
stepped aside.

So the trunk in the 8 m bar still is the tree **the bar camera stands under**:
its base is cut off at the bottom of the frame. It is not between the child and
the bridge; it is beside the camera, at the exact point the probe places the eye.
No world object was moved, because moving the tangle or the garden would damage
the rescue beat and the garden station for no gain. The mapping is recorded here
as the user asked. **Answer: the bridge reads at 4 m, not 8 m, because of that
foreground tree in the still.**

## The ramp is now a true wedge

The first ramp was a box rotated about the wrong axis in the model: the visible
plank stood vertical while the collider was a slope, so the walking line showed a
pale fin. `tools/blender/build_pond_bridge.py` now has a `wedge()` helper that
builds the approach from explicit vertices: top face from the deck edge to the
bank, 0.30 m thick, with a kerb and a lip. Its slope is the collider's slope
(0.42 m over 2.25 m, 10.6 deg), so the stone and the foot agree.

GLB: 9,056 triangles, 582,720 B, reimported.

## Crossing after the change

    CROSS along_start=7.8 along_end=-6.0 frames_on=75 y_min=-1.63 y_max=-1.23
          lateral=0.52 step=0.10 cam_jump=0.05 fell=false
    QA qa_bridge_cross: 8 check(s), 0 failure(s), 64 s

Still 8/8: 75 frames on the deck, peak -1.23 (0.13 over the crown), camera rise
0.05, no fall-through, no parapet clip, ends on the far bank.

## Frame time on this tree (from the crossing probe's own runs)

12 m avg 16.74 / worst 21.85 / 0 over; 8 m 16.62 / 22.00 / 0; 4 m 16.70 / 22.41
/ 1; deck 16.32 / 22.18 / 0. No repeat of the 26.82 ms deck frame; the worst on
this pass is 22.41 on the approach.

## The suite run failed on this probe, and the cause is a probe flake

The 50-script suite on `10024a3` reported **one failure: `bridge_cross`**, in 22 s.
Its log shows the child at `along_end=+34.2` with `y_max=1.18`: `_walk_to()` plus
`_turn_to()` left him facing **away** from the bridge under the suite runner, so
he walked up the meadow instead of across. The standalone run passes.

The probe no longer relies on that pair. It now places the child at 7.0 m on the
near bank with `global_position`, zeroes velocity and faces him with `look_at`.
Re-run: **8 of 8**, `along_start=7.0 along_end=-6.0 frames_on=76 y_min=-1.61
y_max=-1.26 lateral=0.03 step=0.10 cam_jump=0.04`, 73 s.

**No stamp this pass.** The suite that ran on this tree is red (the flake above);
the fix is in the tree but has not yet had its own full green suite and gate run.
The Windows export from `10024a3` exists at `godot/build/windows/11.25`
(197,796,232 B) and carries the walkable bridge, the wedge, the pickup step-off
and the taller lanterns, but it is **uncertified**: no stamp directory, no
BUILD.txt, no SHA256 publication until the suite is green on the fixed tree.
