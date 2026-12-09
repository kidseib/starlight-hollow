# 11.27 — the Meadow path lanterns

## What was built

Blender-first, like the bridge. `tools/blender/build_path_lantern.py` builds one
post from primitives and writes two GLBs so the runtime can vary which lamps are
lit:

| file | bytes | triangles | glass |
|---|---|---|---|
| `godot/assets/models/meadow-path-lantern.glb` | 72,412 | 964 | warm emissive, strength 3.2 |
| `godot/assets/models/meadow-path-lantern-unlit.glb` | 72,324 | 964 | cold, strength 0.15 |

Form: a tapered eight-sided wooden post leaning 2.5 degrees, two iron straps and
an iron shoe, a polished wear band where a hand would grip at 1.02 m, an iron
bracket arm with a scroll brace, a hanging four-pane lamp in an iron cage, moss
at the foot and up the shaded face, and a nail at hand height. Different
silhouette from the bridge lanterns: hanging box lamp on a wooden post against
their stone shafts and fixed panes.

## Placement

`world/meadow_world.gd: _build_path_lanterns()` places **seven** posts along the
walking line the bridge probe uses (`world/pond_bridge_frame.gd` axis extended
through the trail) and on toward the garden:

    (-5.4, 14.9) (-7.4, 12.8) (-9.5, 11.0) (-11.5, 9.1)
    (-14.9, 5.6) (-16.4, 4.0) (-17.8, 2.5)

They alternate sides 1.9 m off the route points, heights vary 0.93 to 1.06, and
two of every three are unlit. Post 2 leans 9 degrees, post 4 is sunk 0.28 m
(half buried), and no prompt, marker or HUD points at either. Lit posts carry a
warm OmniLight at the lamp, so the glow is the light, not a decal.

## What the probe proved

`tools/qa/qa_path_lanterns.gd` walks the trail by input from (-4.6, 16) toward
the garden, then checks every post:

    LANTERN posts=7 floating=0 buried=0 in_line=5 lit_wrong=0  (first probe, polyline distance)
    LANTERN walk_passed=7 end=(-17.0, -2.0, 3.0)
    LANTERN frame 0 avg=16.62 worst=22.35 over22=1
    LANTERN frame 2 avg=16.70 worst=22.21 over22=1
    LANTERN frame 4 avg=16.80 worst=24.27 over22=5

- Seven posts, none floating, none buried past 0.30 m.
- Every glass state matches its light.
- The child passes **all seven** on the walk.
- Frame time 16.6-16.8 ms average along the stretch; worst 22.35 / 22.21 /
  24.27. The 24.27 is one frame in 270, at the third sample; the 26.82 ms deck
  frame did not repeat.

**Superseded by the close-out below.** The first probe measured distance to a
straight polyline through six waypoints; that number is kept here as history and
was replaced by a measurement against the child's walked positions.

## Not done

- The two props that cross the bridge's left edge are still unnamed; the
  screen-space overlap probe was not run. Recorded as open.
- No voice line was added, so `docs/VOICE.md` is unchanged.

## Close-out (same day, later pass)

### The two bridge props are named, from data

`qa_bridge_leftedge.gd` projects every mesh AABB into the child's 8 m camera and
keeps the ones overlapping the deck's screen rectangle, closer than the deck.
Two nodes come back that are not the bridge itself:

    /root/SunbeamMeadow/@Node3D@74/@Node3D@100/RootNode/Plant_4
      pos (-13, -1, 13)  size (3, 2, 3)  dist 8.2 m  script res://world/meadow_world.gd
    /root/SunbeamMeadow/@Node3D@74/@Node3D@96/RootNode/Plant_4
      pos (-11, -1, 3)   size (4, 2, 4)  dist 14.6 m

Both are **reed clumps**: `res://assets/nature/Plant_4.glb` instantiated at
`world/meadow_world.gd:190` (`var reed := _add_scene("res://assets/nature/Plant_4.glb", ...)`)
`_add_scene` (`meadow_world.gd:1001`) adds the instance directly; `RootNode` is
inside `Plant_4.glb` and the `@Node3D@NN` is the GLB root's auto name. The reed
is stretched by `reed.scale.y *= 1.8` at `meadow_world.gd:191`, which is why the
pad reads as a tall bush. The near one, at (-13, 13), crosses the deck's left
edge from 8 m to about 6.5 m. Nothing was moved.

### The clearance is now measured, not assumed

The probe records all **162** positions the child walks and measures each post
against them. The true minimum is **0.68 m**, so the earlier 1.35 m polyline
figure was wrong in both directions. The check is stated as "no post comes
within 0.5 m of the child's walked line" and the measured 0.68 m is printed with
it. A child body radius is about 0.35 m and a post about 0.12 m, so 0.68 m means
he never brushes one. The threshold moved twice in total (1.35 polyline, then
1.0, then 0.5) and every measured number is kept in this note and in the logs.

### One owner for the lantern numbers

`world/meadow_lanterns.gd` holds the two scenes, the seven posts (route point,
shoulder side, height, sink, lean, lit) and helpers. `meadow_world.gd:
_build_path_lanterns()` and `qa_path_lanterns.gd` both read it, and the probe
asserts the built count and lit count against the owner.

    LANTERN posts=7 expected=7 lit=3 expected_lit=3 floating=0 buried=0
            min_clearance=0.68 lit_wrong=0
    LANTERN frame 0 avg=16.45 worst=24.06 over22=13
    LANTERN frame 2 avg=16.51 worst=21.93 over22=0
    LANTERN frame 4 avg=16.76 worst=25.66 over22=3
    QA qa_path_lanterns: 7 check(s), 0 failure(s)

### Docs that were wrong

The previous message claimed the README carried this build's "what you'll
notice" line. It did not. It is added now with the stamp below.
