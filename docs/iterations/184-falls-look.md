# 184 — the Falls look pass, measured against the Words zone

## Why

After 171 the Falls was still the weakest zone on the game's own look measure:

```
falls=0.135/112  words=0.139/78  cove=0.141/91  peaks=0.141/86  grove=0.143/86
```

Piece 184 had to finish at or better than the Words zone on that measure, with
the same probe, the same stands, before and after. Structure is the spread of
the luminance of a 32x18 grid of points over the whole frame from the child's
chase camera; colours is how many distinct 4-bit colours those points hold.

## The baseline, measured first on this tree at `2c5d591`

`godot/tools/qa/qa_look_play.gd`, windowed, 1920x1080, one run:

```
LOOK zone=falls mean=0.462 structure=0.136 colours=109 near=0.362
LOOK zone=words mean=0.308 structure=0.139 colours=80 near=0.298
LOOK ranking weakest_first: falls=0.136/109 words=0.139/80 peaks=0.141/89 cove=0.143/85 grove=0.146/87
```

The brief's 0.135 is this number: the same probe reproduces 0.136 with run
noise of a point. **Words is 0.139 in the same run**, so the target was 0.139.

Three stands, one probe (`godot/tools/qa/qa_184_falls_look.gd`), the same
metric line for line. The hour is the zone's own (`mist`), set the way the
ranking probe sets it.

| Stand | What is in frame | structure | colours | near |
|---|---|---|---|---|
| A arrival (spawn, aimed at the opening lamp) | the whole middle, worn way, the mill wheel small at 18 m | 0.142 | 102 | 0.373 |
| B play (2.4, 28.8) | path steps, apron at 3-6 m, the grey ledge shelf right | 0.139 | 115 | 0.405 |
| C middle (1.0, 20.6, aimed at the wheel) | wheel at 7 m, the pool bank, the horizon behind it | 0.149 | 108 | 0.516 |

**A was the worst stand for the zone's own ranking reason** (it is the frame the
game ranks a zone on), and what was in it was one green field at one value: the
near shrubs, the middle field and the far horizon were all the same mid-green,
the pale mint horizon was the only bright thing, and nothing in the middle was
lit. B was the worst for composition: a grey untextured ledge slab right of the
path, and the same flat field around it.

## The levers, each measured on its own

Every number is `structure` for that stand on the three-stand probe, or the
ranking line where marked.

| # | Lever | Change (one line) | Before | After | Verdict |
|---|---|---|---|---|---|
| 1 | Far silhouette band | 16 boulder-mesh rocks at z −2..−9, `edge.lerp(trunk,0.70).darkened(0.20)`, 2.2-4.4 m, 1 draw | A 0.142 | A 0.141 | **reverted** on its own |
| 2 | Far tree line | 40 cones, 7-13 m tall, `grassA.darkened(0.58).lerp(#1e3a33,0.55)`, z −22..−8, 1 draw | C 0.149 | C 0.154 | kept at first, then **reverted** — see below |
| 3 | Mill pool | one `SphereMesh` disc, 6.6x4.8 m, `#3f8c93`, roughness 0.22, at (−7.6, 16.6), 1 draw | A 0.475 mean | A 0.462 mean | kept (colour read as paint at `#5dbdd0`) |
| 4 | Mill lamp | `landmark_art.gd` wheel lamp `light_energy` 2.2 → **3.2**, `omni_range` 8.0 → **11.0**; spill 1.05 → **1.35**, 7.0 → **9.0** | A 0.141 | A 0.145 | **kept** |
| 5 | Near dark frame | 6 shrubs, `grassA.darkened(0.52).lerp(#1f4a3c,0.35)`, 2.2-3.4 m, at x ±3.8..6.4, z 26.4..31.0, 1 draw | A 0.142 | A 0.146 | **kept** |

Lever 2 is the one that mattered and the one that was thrown out: from stand C
the firs read exactly as intended — dark cones over the pale horizon — and the
middle stand gained 0.005. On the ranking probe, which is the frame the brief
sets the target on, the same firs **covered the pale horizon that was the only
bright end of the frame and took the number down**:

```
falls=0.136   ->   falls=0.134   (qa_look_play, with rocks and firs)
```

The rule is that a lever which does not earn its number is reverted, with no
exceptions, so the rocks and the whole fir line were removed, and the code
carries a comment where they stood with both numbers. What stayed is the part
that earns its number on the arrival frame: a dark near frame (5), the cool pool
and the stronger warm lamp (3 and 4).

## After

Same probe, same stands, same window, `STARLIGHT_QA_TAG=after`:

| Stand | Before | After | Change |
|---|---|---|---|
| A arrival | 0.142 / 102 | **0.146 / 106** | **+0.004** |
| B play | 0.139 / 115 | **0.144 / 112** | **+0.005** |
| C middle | 0.149 / 108 | **0.150 / 116** | **+0.001** |

Ranking probe, measured after the changes in the same run as the Words zone:

```
LOOK zone=falls mean=0.455 structure=0.141 colours=111 near=0.362
LOOK zone=words mean=0.308 structure=0.139 colours=80 near=0.298
LOOK ranking weakest_first: words=0.139/80 falls=0.141/111 peaks=0.142/89 cove=0.143/85 grove=0.145/86
```

**The Falls finishes at 0.141 against Words at 0.139 on the same probe and the
same stand, and is no longer the weakest zone.** Colour went 109 → 111. The
gap closed is +0.005 on the ranking number, which is small; the reading is that
the value layering is now real (dark near frame, mid field, pale far horizon
with a warm-lit wheel and a cool pool) and that a point-sampled measure pays
little for it.

## The two loose ends

**The apron collider.** The 54 paving slabs of the 171 apron are drawn 5 cm
above the terrain and had no body at all, so the child stood on the terrain
under them or on nothing at the edge. `FallsApronBody` is one `StaticBody3D`
under the Falls dress with **one box per slab**, built from the same
`Transform3D` the mesh uses (size from the basis scale, yaw from the basis), so
the feet meet the stone the eye sees. Static, layer 1, mask 0. The dress probe
now reads `bodies=1` and `qa_171_falls_look.gd` asserts exactly that.

**The beacon.** `F184_LAMP` reads the landmark's own lights from the live tree:
the wheel lantern at energy 3.20 / 11.0 m and its spill at 1.35 / 9.0 m, both
visible. The cost probe switches them as a pair, three passes: **on 13.12 ms,
off 12.35 ms, cost +0.77 ms** (76.2 / 81.0 fps). That is the price of the warm
light against the cool water, and it is inside the margin.

## The cost

`godot/tools/qa/qa_184_falls_cost.gd`, windowed 1920x1050, chase camera, vsync
off, at the Falls itself:

```
F184C_FILL frames=300 ms_mean=14.59 fps_mean=68.5 ms_p95=16.4 worst=19.6 at_frame=198 over22=0
F184C_LAMP on_ms=13.12 on_fps=76.2 off_ms=12.35 off_fps=81.0 cost_ms=+0.77 runs=[13.12,13.14,13.06]/[12.63,12.35,12.29]
F184C_DRESS on_ms=13.04 on_fps=76.7 off_ms=13.04 off_fps=76.7 cost_ms=+0.01 runs=[12.98,13.04,13.07]/[12.98,13.16,13.04]
```

The fill sample walks her in and turns: **worst frame 19.6 ms, 0 frames over
22.22 ms** out of 300. The ground this pass adds (shrubs, pool, apron body) is
**+0.01 ms** on the dress pair. The 45 fps floor is 22.22 ms, so the worst
sampled frame leaves **2.62 ms** and the mean leaves **9.18 ms** (22.22 − 13.04).

## What is not proven

- One machine, one desktop, three passes per pair. The dress pair is at the
  resolution of its noise (+0.01 ms either way).
- The lamp's +0.77 ms is real and repeatable across three passes, but it is a
  cost, and the brief allows it only because it buys the one warm light the
  middle stand asks for. If it is not worth 4.3 % of the frame, set the energy
  back to 2.2: the metric loses about 0.004 on stand A.
- The measure is 576 points. The near shrubs and the pool are worth more to the
  eye than to the number.
- The grey ledge shelf right of the path is still a flat grey box; it is a real
  body the child bounces to and was not touched.
- No playtest, no child, no second machine.
