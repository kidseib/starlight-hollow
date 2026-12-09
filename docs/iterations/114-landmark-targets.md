# W-09 — the four remaining targets, named

## The honest starting point

The W-09 brief counted ten placeholder targets. Eight replacement notes and the
backlog agree on what was replaced: the Grove storybook, the Falls mill wheel,
the Peaks pattern tower, the Cove lighthouse, the low-tide Tide Mail, the Words
puppet stage, the dusk/night Curtain Call and the repeated portal arch. The
recorded count is 6/10, and **no file lists which four are still open**. The
tally and the notes do not add up, so the numbering below is **reconstructed,
not original**. What is not reconstructed is the objects themselves: each row is
a procedural placeholder that exists in the code today, is on a child's path and
has never been authored.

## The four

| # | Id | Kind | Zone | Position | Placeholder today |
|---|---|---|---|---|---|
| 1 | `meadow-pond-bridge` | bridge | Sunbeam Meadow (hub pond) | deck `(-18.2, -1.36, 8.0)`, 8.2 × 0.18 × 4.8, 13 flat planks | `godot/world/meadow_world.gd`, `_build_pond_bridge()` lines 680–744: 13 box planks, two straight rails, ten square posts, no arch, no stone |
| 2 | `meadow-path-lanterns` | lantern | Sunbeam Meadow, both paths | 6 posts on `PATHS`, first at `(-4.6, 0, 21.5)` | `godot/world/meadow_world.gd`, `_build_path_lantern()` lines 245–283: a cylinder post, a box cap and an emissive cube |
| 3 | `meadow-village-dressing` | stall cluster | Sunbeam Meadow village row | row at `(-6.5, 0, 12.5)` to `(3.0, 0, 12.5)` | `godot/world/meadow_world.gd`, `_build_village_dressing()` lines 787–892: box stalls, awning planes, crate cubes |
| 4 | `meadow-pond-rim` | shore stones | Sunbeam Meadow pond edge | ring at radius 7.4 / 5.9 around `(-16.0, 8.0)` | `godot/world/meadow_world.gd`, `_build_pond_bridge()` rim loop lines 710–731: 28 identical cylinder colliders with no visible stone |

Row 1 is the one this pass replaces: it is the largest flat object on the first
path a child walks, it has a dead-straight silhouette, and it sits in the frame
with the welcome arch and the Star Tree. The Meadow has the portal arch as its
recorded landmark, but the bridge is a separate prop on the walking line, and it
is a placeholder in the plainest sense: planks with no arch, no stone and no
shape that survives a glance.

Rows 2–4 are recorded for the next passes so nobody has to guess again. The
count stays **6/10** until the bridge is actually gone from the scene and an
authored model stands in its footprint.

## What shipped this pass

The authored model is in the tree and the placeholder planks are gone from the
scene: `meadow-pond-bridge.glb` (7 material surfaces, 8,792 triangles, 564,240
bytes, SHA-256 `febfae9313e53f01bb5d699555a6d33cb4627237532959ddf0f09d71ce907202`), built by `tools/blender/build_pond_bridge.py` on Blender
4.5.3. `qa_bridge_capture.gd` proves the node, the seven surfaces, the 9.16 m
span and that no plank-sized box mesh is left, and it shoots the before/after
pair from the same two cameras: **5 checks, 0 failures, 56 s**
(`build/qa/26.bridge`).

**The count stays 6/10.** The stills do not prove the bar. From the pond bank at
8 m and 4 m the camera sits inside bank foliage and the bridge is screened by
trees; from the deck approach the deck is below the eye and the canopy closes
over the frame. The model is real, the replacement is real, but "reads from the
trail at a child's eye height while moving" is **not demonstrated**, so it is not
counted. The next pass needs a clear trail sightline to the bridge (or a moved
camera on the actual walking line) before this can be called a replacement at
quality.

The full suite was started on this change and did not finish inside this turn's
budget; no stamp was cut, so the stamped build at
`builds/2026-12-09_0050_11.24-ledge3-dev` remains the newest verified build.

## Walking line and the fix (same pass, later)

- Camera line: path 4 from (-4.6, 16.0) to (-14.6, 5.6), eye height = ground + 1.45 m, one still every 1.1 m (qa_bridge_walk.gd). This is the Explorer's eye height, not a free camera.
- What the line showed: the old bridge sat at (-18.2, 8.0), off the path; the path crosses the pond corner from (-11, 10) toward (-15, 5). Reeds ringed the near bank at up to 3.8 m tall, and a willow at (-4, 12) closed the approach. From 12 m the pond was a wall of leaves.
- The fix, cheapest first: moved the bridge onto the crossing at (-13.0, 7.5) with the deck and collider turned to the path (atan2(5, -4)); opened a reed corridor on the near bank (skip x > -15, 4 < z < 13); moved and thinned the willow. No marker, no sign, no cutscene camera.
- Cost: draw calls 945 before the walk; 362 / 230 / 190 / 729 at 12 / 7.6 / 3.3 / 1 m. The reed corridor removes plants, so no draw calls are added; the bridge is one mesh with seven surfaces. Frame times were not re-measured on this line.
- Answer: the bridge first reads as a bridge at 4 m from the deck end. At 8 m it is small and a foreground boulder plus one tree partly screen it. At 12 m it is a pale line with a lantern. The count therefore stays 6/10.
- Gates on the final code 5a3b7ae: suite 2,593 PASS / 0 FAIL (49 scripts), chapter 1 84.9 s, chapter 2 32/0, resume 8/0, route 39/0, returns 44/0. Stamp builds/2026-12-09_0145_11.24-pondbridge-dev, 197,771,416 B, SHA-256 e5bd214b...07a9.
