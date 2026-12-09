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
