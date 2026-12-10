# The lantern's children, tested at the defective frame

Probe: `godot/tools/qa/qa_lantern_children.gd`. Stand: the spawn, camera at eye
height, aimed at (-5, -1, 21) — the `meadow-01-spawn` frame. It waits for
`FirstViewWarmupVeil` to go and for two seconds of play, then hides one child of
`StarlightLanternSky` at a time and reads the near-ground region
(0.20, 0.88, 0.60, 0.10).

**The first run of this probe was invalid.** It waited 2.5 s, the warmup veil is
a #111321 card up for 14–16 s, and its "baseline" of 0.228 was the veil. The run
below waits like `qa_look` does: `CHILD ready waited=1448 active=true`,
**baseline 0.852**, the same value the look probe reads at that stand
(`docs/qa/142-measurement.md` §1).

## Result

Every child, hidden alone, moves the region by **+0.000**, including
`@MeshInstance3D@1867`, the mesh the bottom ray named, and every leaf mesh inside
`NextReturnLanterns` (its script re-shows it each frame, so the probe walks into
its children).

```
CHILD baseline ground=0.852 at=(0.0, -1.0, 30.0) children=28
CHILD_LEAF ... ground=0.852 fall=+0.000   (9 of 9 leaf meshes)
```

**Conclusion: the pale card is not a child of `StarlightLanternSky`.** Hiding the
group still clears it (`/tmp/s1.png`), so the card follows the group's own
visibility but not any node inside it; and it has no collider, so a physics ray
passes through it and hits the terrain at 2.9–7.6 m behind it. The cause is not
named yet. The next test is the group's render layer and depth-test state, not
another visibility loop.
