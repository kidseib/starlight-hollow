# 184 — Falls look, measured from its three stands

Probe `godot/tools/qa/qa_184_falls_look.gd` (structure / colours, the
`qa_look_play` metric line for line), windowed 1920x1080, the zone's own hour.
Stills `184-<stand>-{before,after}.png`, 1920x1050.

| Stand | Before | After | Change |
|---|---|---|---|
| A arrival (spawn, aimed at the opening lamp) | 0.142 / 102 | **0.146 / 106** | +0.004 |
| B play (2.4, 28.8) | 0.139 / 115 | **0.144 / 112** | +0.005 |
| C middle (1.0, 20.6, aimed at the wheel) | 0.149 / 108 | **0.150 / 116** | +0.001 |

Ranking probe `qa_look_play.gd`, same tree, same window:

```
before  falls=0.136/109  words=0.139/80  peaks=0.141/89  cove=0.143/85  grove=0.146/87
after   falls=0.141/111  words=0.139/80  peaks=0.142/89  cove=0.143/85  grove=0.145/86
```

Falls 0.141 against Words 0.139: the target is met on the ranking probe, and the
Falls is no longer the weakest zone.

## What the stills show

- `184-A-arrival-*.png` — the near field now has two dark shrubs each side of
  the worn way instead of one bright green plane; the mill wheel sits at 18 m
  with a stronger warm lantern on it; the pale mint horizon is still open, by
  design. Before: the same frame with no dark near value and a dim wheel.
- `184-B-play-*.png` — from the play distance the dark shrubs frame the bottom
  corners, the paving apron leads up to the steps, and the wheel is warm.
- `184-C-middle-*.png` — at 7 m the wheel is the vertical, warm-lit; the mill
  pool west of it is a deep teal low band, not the bright cyan sheet the first
  build had; the reach behind is still flat green, because the fir line that
  fixed it cost the arrival frame its bright end and was reverted.

## Dress

Falls dress after 184: **9 draws / 537 pieces / 1 collider** (`FallsApronBody`,
54 slab boxes). Before: 8 draws / 532 pieces / 0 colliders.

## Draw counts the probe reads live

```
F184_DRESS draws=9 pieces=537 bodies=1
F184_LAMP 1 energy=3.20 range=11.0 at=(3.0, 3.0, 14.0) visible=true
F184_LAMP 2 energy=1.35 range=9.0 at=(0.0, 3.0, 16.0) visible=true
F184_LAMPS landmark=2
```

## Cost, at the Falls

```
F184C_FILL frames=300 ms_mean=14.59 fps_mean=68.5 ms_p95=16.4 worst=19.6 at_frame=198 over22=0
F184C_LAMP on_ms=13.12 off_ms=12.35 cost_ms=+0.77 (3 passes)
F184C_DRESS on_ms=13.04 off_ms=13.04 cost_ms=+0.01 (3 passes)
```

Floor 22.22 ms (45 fps). Worst sampled frame 19.6 ms; margin 2.62 ms on the
worst frame and 9.18 ms on the mean.
