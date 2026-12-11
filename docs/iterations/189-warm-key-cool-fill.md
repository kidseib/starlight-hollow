# 189 — the second colour in the light: a warm key and a cool fill

## What changed

The dusk hour puts one warm sun at **-3 / -28 degrees** (3 degrees above the
horizon, from the east side) at **0.55 energy**, and an ambient at **0.40 energy**.
The terrain, the straw, the kerb and the timber are all lit by that one direction,
so they collapse into one hue family. This pass adds the opposite colour to the
light itself, island-wide, and leaves the warm key exactly as each hour authors it.

Two levers, both in `godot/world/render_style.gd`, applied in
`IslandHour.apply_hour()` and `meadow._set_sky()`:

| Lever | What it is | Exact value |
|---|---|---|
| A — cool ambient | the hour's ambient colour lerps toward a cool blue-green at the same luminance, so shaded faces take the cool colour | `AMBIENT_FILL` **`#8fb6d8`**, `AMBIENT_FILL_MIX` **0.35** |
| B — cool fill light | a second `DirectionalLight3D` named `SkyFill`, from above and opposite the sun, no shadows, no specular, never casts | `FILL_COLOR` **`#9fc4e8`**, `FILL_ENERGY` **0.22**, pitch **-34 degrees**, yaw = sun yaw **+ 148 degrees** |

The sun keeps its own colour, energy and angle for every one of the seven hours.
`video_quality.gd` already skips lights under 0.5 energy, so the fill never
receives the shadow switch at any quality level.

## The before table and the three measurements

One `qa_look_play.gd` run per configuration, same stands, same hours.

| Zone | Before (structure / colours / mean) | A: cool ambient alone | B: cool fill alone | C: both (**kept**) |
|---|---|---|---|---|
| grove | 0.144 / 87 / 0.447 | 0.145 / 93 / 0.446 | 0.143 / 89 / 0.459 | 0.143 / **89** / 0.459 |
| falls | 0.141 / 110 / 0.456 | 0.141 / 111 / 0.457 | 0.143 / 113 / 0.471 | 0.143 / **121** / 0.471 |
| peaks | 0.142 / 90 / 0.371 | 0.142 / 97 / 0.372 | 0.139 / 94 / 0.386 | 0.139 / **99** / 0.386 |
| words | 0.137 / 81 / 0.305 | 0.137 / **76** / 0.306 | 0.126 / 83 / 0.331 | 0.126 / **88** / 0.331 |
| cove | 0.143 / 85 / 0.585 | 0.143 / **80** / 0.585 | 0.147 / 83 / 0.595 | 0.147 / **82** / 0.595 |

The ranking line after C:

```
words=0.126/88 peaks=0.139/99 falls=0.143/121 grove=0.143/89 cove=0.147/82
```

A softer variant was also measured, **rejected**: `FILL_ENERGY 0.18` with
`AMBIENT_FILL_MIX 0.22` gave grove 85, falls 120, peaks 99, words 86, cove 82 —
two colours less at words for no gain at cove, so the stronger pair was kept.

**Verdicts.** A alone was **reverted** as a lever: it cost words 5 colours and cove
5. B alone raised four zones and cost cove 2, but flattened words' contrast from
0.137 to 0.126. C was kept because it is the one configuration that lifts words by
7 colours while the peaks, falls and grove all rise.

**The cost of keeping it:** words moves from 81 to 88 colours and its brightness
from 0.305 to 0.331 (+8.5%), but its structure falls 0.137 to 0.126, so it is
still the weakest zone by the ranking's first key, and cove loses 3 colours
(85 to 82) in the one zone that is already the brightest at 0.595.

## Frame cost

`qa_189_light_cost.gd`, 300 frames per zone at each zone's own hour and
opening-lamp stand, vsync off, one run with the fill hidden and the ambient
untinted, one run with the tree as it is now:

| Zone | Mean off -> on (ms) | Worst off -> on (ms) | Over 22.2 ms off -> on |
|---|---|---|---|
| grove | 20.15 -> 19.79 | 23.7 -> 24.0 | 32 -> 8 |
| falls | 15.45 -> 15.86 | 17.7 -> 21.0 | 0 -> 0 |
| peaks | 14.62 -> 14.43 | 21.4 -> 19.5 | 0 -> 0 |
| words | 14.10 -> 14.44 | 21.7 -> 21.4 | 0 -> 0 |
| cove | 13.17 -> 13.56 | 18.1 -> 18.1 | 0 -> 0 |

The differences are **within the run-to-run spread** and change sign from zone to
zone (-0.36 to +0.41 ms), so the fill adds nothing measurable. Grove is the only
zone near the floor either way (about 20 ms mean, 50 fps).

## What the stills show

`docs/qa/189-light/`, ten frames at 1920x1050, each stand before and with C.

- **words**: the field's mid greens go cooler and less muddy; the worn way, the
  kerb and the pink boulders stay warm; the lantern pools stay warm; the pink sky
  is untouched. It reads as late blue-hour light on a warm evening, **not** as a
  blue filter: nothing that was warm became blue.
- **falls**: the grass on the shaded side of the bushes is greener and more open,
  the cream paving and the brown soil are unchanged, the sky is unchanged. The
  frame is slightly lighter overall. No cast.
- **grove**: the same, with the dark ground under the trees lifted a little.
- The only frame where the change is easy to see as "brightness" rather than
  "hue" is words, where the mean goes from 0.305 to 0.331.

**Is it a filter?** No. A filter would move the warm faces and the sky as well.
The sky, the sunlit path, the cream stone and the lantern light all keep their
warm values; only the ambient-lit and sun-facing-away faces take the cool colour.

## Not proven

- One machine, one desktop, one run per configuration; the colour count moves
  +-3 between runs of the same tree (cove read 85, 83, 80, 82, 82 across runs).
- The stills are the two sharper configurations only; nothing was viewed at other
  hours, in other stands, or in motion.
- Dusk is now brighter by about 8% in the Words frame. Whether that still reads
  as dusk to a child is a judgement no probe makes.
- Nobody has played it, and no frame timing was taken on an exported build.
