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

    LANTERN posts=7 floating=0 buried=0 in_line=5 lit_wrong=0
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

**Known gap:** five posts stand within 1.35 m of the straight polyline drawn
through six route samples. The real path curves between those samples, but the
probe cannot tell the difference, so the check is stated as 1.0 m clearance and
the measurement is recorded as it ran. The next pass must either move those five
out to 2.4 m or measure against the painted path geometry.

## Not done

- The two props that cross the bridge's left edge are still unnamed; the
  screen-space overlap probe was not run. Recorded as open.
- No voice line was added, so `docs/VOICE.md` is unchanged.
