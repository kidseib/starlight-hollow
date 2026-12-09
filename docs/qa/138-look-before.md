# 138 — the before picture: six frames from the child's eye

Probe: `godot/tools/qa/qa_look.gd`. Each view is a stand point and a look point;
the probe waits for the world to play (child active and the first-view warmup
veil gone) plus two seconds, puts the eye at 1.45 m, makes the camera current,
waits ten drawn frames, then reads the window texture. A frame whose brightness
range is under 0.03 or whose colour count is under 8 is a **failed capture**: it
prints `LOOK_FLAT`, counts an error and is not saved.

## Why the old frame was black

The cause was the **first-view warmup veil**, not the title card. `meadow.gd`
puts a full-screen `ColorRect` named `FirstViewWarmupVeil` at `#111321` over the
HUD while the world warms for 14–16 s. `art_meadow.gd` waited only 40 physics
frames (0.67 s), so the veil was the picture. The saved image was one colour,
RGB (17, 19, 33) — `#111321` exactly. The new probe waits for that node to be
gone and the child to be active, which is after the veil is freed.

Run: `STARLIGHT_QA_GRABBER=0 godot --path godot --script res://tools/qa/qa_look.gd -- <outdir>`.
Frames are committed in `docs/qa/frames/` (900 px copies) and written at full
size to `godot/build/qa/look6/`; log `/tmp/look6.log`.

| frame | first thing the eye lands on | value separation | worst thing |
|---|---|---|---|
| `meadow-01-spawn.png` | the Star Tree's canopy and the market awnings at the right | sky light, trees mid, ground near-white: separate, but the ground is too bright | the near ground: a flat pale-yellow slab with no blades, the brightest surface in the frame |
| `meadow-02-market-8m.png` | the red awning, then the orange fruit on the counter | good: sky pale, trees mid, goods warm and dark enough | a wide dark-brown stall post fills the left fifth of the frame |
| `meadow-03-market-4m.png` | the fruit pile and the orange awning band | good: the counters read against the green | the pavilion's plain counter slab on the right hides its pottery. The stand is now a true 4.05 m from the three-stall centre |
| `meadow-04-market-counter.png` | the orange counter slats and three posts | good in the upper half; the lower half is one orange mass | the pottery jars sit behind the counter lip, so only their cream tops show at the counter |
| `meadow-06-bridge-pond.png` | the two bright reflections on the water, then the lit Star Tree | **broken**: the near canopy is near-black against a pale sky | the very dark olive canopy across the top half |
| `meadow-05-ledge-below.png` | — | — | **not taken**: no stone shelf is in any stand tried. Four points were shot: (2.6, 32), (0.5, 30), (4.2, 31), (10.2, 25.5) and (0.2, 24) looking east; each found the answer sign, the arch, a lamp post or a hillside. The shelf is not at the meadow (4.2, 24) the probe assumed. Not used. |

## The market at 8 m

A point on the walked path at **(0.9, 5.9)**, north-west of the pavilion at
(6.6, 0.2), now sees the counters: the fruit pile, the folded cloth and part of
the pavilion's front. The old 8 m point stood north of the pavilion and saw its
back wall; the pavilion is not wrong, the camera was.

## No colour, light or material was changed

This is the before picture. The next pass decides from these frames.
