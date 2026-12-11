# 185 — the ledge shelf, and the Words colour pass

## The suite that never reported (piece 184)

`godot/build/qa/184-suite1/` holds **4 logs** (`movement`, `movement_feel`,
`slice`) and no verdict: the run was cut off with the previous turn. There is no
suite result on `7e593c8` to quote. `qa.ps1 -Out build/qa/185-suite1` was started
on this tree and is recorded in `docs/qa/185-suite1.md` when it lands.

## 1. The grey ledge shelf

It is `godot/world/ledge_shelf.gd`, built only by the Falls (`_add_ledge()`), so
its look can change without touching any other zone.

What changed, and what did not:

| Lever | Value | Result |
|---|---|---|
| Stone band | the four tints now come from the Falls palette: dark `edge.lerp(trunk,0.78).darkened(0.12)`, stone `edge.lerp(trunk,0.42)`, pale `edge.lerp(trunk,0.10).lightened(0.12)`, moss `grassA.darkened(0.30)`, warm lip `edge.lightened(0.10)` | the face is Falls sand-brown rock, not the generic grey `#8d8574` |
| Rock band | 10 broken stones in one `MultiMesh` (`LedgeRockBand`), 0.30-0.62 across, on both sides, the back, the top rear edge and two fallen at the foot | breaks the straight outline; one extra draw |
| Collision | unchanged: `BoxShape3D` 2.05 x 2.9 x 1.85, the same `LedgeBody`, the same `HANDS`, `CATCH_*` and `GRAB_*` constants | the pull-up, the lip line and the walk on top are as 163/169 measured them |
| Bounce | nothing added or moved; the pads around the shelf are untouched | no change |

Every rock is outside the 2.05 x 1.85 m body footprint (|x| >= 1.30 or z <= -1.24)
and carries no collider, so nothing can block the reach line at the face.

Measured stills, the Falls probe at two shelf stands:

| Stand | Before | After |
|---|---|---|
| D-ledge (1.4, 28.6) | 0.171 / 105, mean 0.534 | 0.171 / 103, mean 0.537 |
| E-shelf (1.0, 26.4) | 0.157 / 122, mean 0.553 | 0.157 / 118, mean 0.557 |

Structure is unchanged at both stands, brightness is up by 0.003-0.004, colour
drops 2-4: the warm band stones replace pale grey area. **What I see in the two
stills**: the pillar is now warm sand-brown instead of grey, its right corner is
broken by a stone, and the foot has two fallen rocks. The band is **mostly hidden
by the 0.3-0.7 m grass at this stand** — the honest read is that the value change
is visible and the irregular outline is not, from here.

## 2. The Words glade colour pass

Measured first, `godot/tools/qa/qa_185_words_look.gd`, the ranking metric line
for line, three stands, the zone's own hour (`dusk`):

| Stand | Before (structure / colours / mean) |
|---|---|
| A arrival (spawn, aimed at the opening lamp) | 0.143 / 73 / 0.312 |
| B flank (-4.2, 29.6) | 0.175 / 71 / 0.321 |
| C page stones (6.2, 30.4) | 0.204 / 86 / 0.386 |

Ranking probe before: `words=0.139/80`, `falls=0.141/111`.

The glade's hues were olive, straw, coral, sand and gold — one warm sixth of the
wheel — under a rose sky, so the frame had little to count.

| # | Lever | Exact value | Before -> after (A / B / C) | Verdict |
|---|---|---|---|---|
| 1 | Cool bloom drifts | 30 blooms in mint `#8fd9c8`, sky `#8fb8e8`, violet `#b49ae0`, in the existing bloom batch | 73/71/86 -> 74/69/89 | kept (cheap, +1 A, +3 C) |
| 2 | Hue stone band | 10 boulders 1.1-1.8 m, per-instance sage `#9BAE6A`, coral `#FF9A76`, teal `#6FB8A8`, gold `#FFE08A`, one batch | 74/69/89 -> 77/71/90 | **kept** |
| 3 | Ground gradient | `grassB` 7703634 (`#758C52`) -> 6063208 (`#5C8468`) | 77/71/90 -> 79/71/89, mean 0.313 -> 0.308 | **reverted** — two colours at A, none at B, one off at C, and it cost brightness |

Ranking probe after (same run as the other zones):
`words=0.137/83 falls=0.141/109 peaks=0.142/89 cove=0.143/85 grove=0.145/87`.

**Target not met.** Colour went **80 -> 83**, not 90, and brightness went
**0.139 -> 0.137**. The two kept levers are worth +3 colours on the ranking frame;
the point-sampled measure pays almost nothing for small blooms and for stones
that sit in 0.7 m grass. What would move it is a large-area hue (the ground
itself), and the one attempt at that — lever 3 — cost brightness and was
reverted. The glade is still last on the measure, at 0.137 against the Falls'
0.141.

## 3. The cost, both zones

`qa_185_words_cost.gd` and `qa_184_falls_cost.gd`, windowed 1920x1050, chase
camera, vsync off, 300 timed frames walking in and turning, then the dress
shown against hidden three times:

```
words F185C_FILL frames=300 ms_mean=14.38 fps_mean=69.5 ms_p95=18.2 worst=25.9 at_frame=7 over22=4
words F185C_DRESS on_ms=15.28 on_fps=65.4 off_ms=15.07 off_fps=66.3 cost_ms=+0.21
falls F184C_FILL frames=300 ms_mean=16.36 fps_mean=61.1 ms_p95=18.4 worst=23.0 at_frame=183 over22=1
falls F184C_LAMP on_ms=14.31 on_fps=69.9 off_ms=13.45 off_fps=74.3 cost_ms=+0.86
falls F184C_DRESS on_ms=14.20 on_fps=70.4 off_ms=14.44 off_fps=69.2 cost_ms=-0.24
```

Floor 22.22 ms. **Words: 4 frames over, worst 25.9 ms. Falls: 1 frame over, worst
23.0 ms.** The Words over-frames are frames 7 and 128 (739 and 571 draws) and
233-234 — the walk in, not the dress. The Falls dress pair came out at −0.24 ms,
which is noise around zero, and the lamp still costs +0.86 ms.

Both zones are above the 22.2 ms floor on single frames; their means are not
(14.38 and 16.36 ms).

## What is not proven

- **No suite verdict yet** for this tree. `184-suite1` has 4 logs and no exit.
- The ledge band is hidden by grass at the stand I shot; I did not walk around it
  to find a stand where the outline reads.
- The Words colour target (90) is missed by 7; the measurement that says so is a
  576-point sample, and the eye sees more hue than it counts.
- One machine, no playtest, no child.
