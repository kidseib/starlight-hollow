# 11.23 — the approach works; the trunk is one row away from being named

## 1. The approach: steps failed, a ramp works

Box treads cannot be climbed: the movement code is a CharacterBody3D and has no
step-up, so three 0.14 m treads stopped the child like a wall. The approach is
now a **ramped abutment** at both ends, a 2.45 m stone slab that rises 0.42 m
from the bank to the deck at 10.6°. Its collider is a child of the deck body, so
it turns with the bridge and cannot drift from it. The visible ramp is in the
same GLB (`Ramp±1`, `RampLip±1`).

That also explains the earlier 5.8 m stop: the first tread was a vertical wall.

## 2. The crossing is green: 8 of 8

`qa_bridge_cross.gd`, run on the new code:

    CROSS along_start=7.8 along_end=-6.0 frames_on=75 y_min=-1.63 y_max=-1.23
          lateral=0.52 step=0.10 cam_jump=0.05 fell=false
    QA qa_bridge_cross: 8 check(s), 0 failure(s), 64 s

- Frames on the deck: **75**.
- Peak height: **-1.23 m**, 0.13 m over the deck top (-1.36) at the crown.
- Camera rise at the crown: **0.05 m** between frames.
- Fall-through: **none** (`y_min -1.63`, water -1.72).
- Parapet clips: **none** (lateral 0.52 m, rail at 1.68).
- The child **ends on the far bank** at -6.0 m, having walked the whole bridge.
- The probe is now in `run_suite.sh` (line 23), beside the ledge probe.

## 3. The trunk: the ray and the picture disagree, and both are now named

`qa_trunk_probe.gd` fired a 5 x 3 ray grid from the 8 m eye at the bridge face.
Every ray hit one node:

    /root/SunbeamMeadow/@Node3D@1166/FunPass/FunPickup30/@StaticBody3D@1507
    script res://world/zap_target.gd at (-9, 0, 14)

Data path: `adventure/island_runtime.gd:215 _add_fun_pass()` ->
`island_runtime.gd:1471 FunPass.new()` -> `fun_pass.gd:233 _create_pickup()`
(`FunPickup%d`) -> `fun_pass.gd:244` the 1.25 m `ZapTarget` static body. So the
8 m ray was blocked by a **fun-pass pickup's zap target**, not by a tree.

Fix: `fun_pass.gd` now steps pickups off the bridge corridor (|along| < 14 m,
|across| < 2.2 m, in the bridge's own frame) by 2.4 m. Count and rhythm are
unchanged. The sight probe now returns `nothing` for the crown at 12, 8 and 4 m.

**But the picture still shows a trunk.** `qa_trunk_probe2.gd` walked every
`MeshInstance3D` near the 8 m segment and named the meshes closest to it:

    @Node3D@1692   pos (-8, 0, 14)  script res://world/adventure/opening_quest.gd
    @Node3D@1067   pos (-8, 0, 13)  script res://world/adventure/meadow_garden.gd

Both are at the crossing, both unnamed autoloads. Neither is yet mapped to the
data row that spawns it, so the trunk's exact row is **not named**. It has no
collider on the line, which is why no ray can see it.

**Answer: the bridge reads as a bridge at 4 m, not 8 m.** The 8 m still still
shows the trunk in the centre.

## 4. State

No stamp. The suite and the five gates were not re-run after the ramp and pickup
changes, so nothing here is stamped. Next pass must: (a) map @Node3D@1067 and
@Node3D@1692 to their data rows with one more AABB probe, then move or thin the
trunk row; (b) run the suite (now 50 scripts) and the five gates on that tree;
(c) stamp.
