# 162 — two new ways to move

The game was a walk, a jump, a glide and a tool. This piece adds a leaf pad that
throws the child high and a wind column that lets a glide climb. Both are in
Tallybrook Falls, both after the opening arc, and neither changes a movement
constant.

## The leaf pad

`godot/world/bounce_pad.gd`. A bundle of leaves on the ground: a dark bed, a
pale cap, eight folded leaves in one MultiMesh, a warm ring and a glowing core.
The cap is driven by a damped spring, so the landing presses it down (the
wind-up) and it pops past rest and back. A one-shot CPUParticles3D spits 18 leaf
bits. The pad has no collider: the child's feet reach it through the ordinary
floor contact, so the launch answers her own landing.

Three pads stand in the Falls: two beside the stone shelf at (4.2, 24) and one on
the trail at (9.2, 28.4). The two at the shelf make its 3.19 m top a shortcut
instead of a pull-up.

The launch is 12.6 m/s. `spring_air` holds the jump-cut off until she lands, so
letting go of jump does not cut the arc short. The camera gets a damped-spring
bob: -0.176 m down, then back through rest, never a snap.

## The rising wind

`godot/world/wind_column.gd`. One soft alpha cylinder, three rings climbing and
turning at different speeds, a foot ring, and 22 leaves rising through it. The
column is 1.55 m across and 6.75 m tall.

In `explorer.gd` the wind is a new branch on top of the glide: while she holds
the glide inside the column the vertical speed moves toward the column's 1.8 m/s
instead of `GLIDE_FALL`, and the air holds her over the axis so she climbs in it
rather than being carried out. `contains()` stops at the cap, so the lift ends
there and the sink resumes. Leaving sideways ends it in the same frame.

The perch is new stone at (14, 24): 3.6 m across, top 6.38 m over the floor, no
grab lip. A jump peaks at 2.88 m and a glide sinks, so the column is the only
way up.

## Measured

- Pad: 4.94 m rise, 0.82 s to the top, 1.65 s of flight, lands on its own ground.
- Shortcut: peak 5.31 m, lands 3.21 m on the 3.19 m shelf with the pull-up off.
- Wind: 1.02 m/s climb over the first second, peak vertical speed 1.80 m/s,
  6.49 m of climb, exit at -0.83 m/s, lands on the perch.
- Cost: 12.20 ms with the toys and 12.08 ms without, 0.12 ms a frame, 82 fps.

Probes `qa_bounce_pad` 31/0 and `qa_wind_lift` 25/0, both in the suite list.
Stills in `docs/qa/162-move-toys/`. Detail: `docs/qa/162-move-toys.md`.

## Open

The full suite did not finish inside this piece. Nobody has played the toys with
a pad, a touch screen or a child's hands, and the pad still shows the pad rather
than the child on it.
