# 188 — the Words colour, second attempt: four levers, none kept

## Target and starting point

Words had to reach **colour 90** on `qa_look_play` with **brightness at least
0.139**, and at or above the Falls (0.141 / 109). It started at **0.137 / 83**.

Measured first on this tree, `qa_185_words_look.gd`, three stands, the zone's own
hour (`dusk`):

| Stand | structure | colours | mean |
|---|---|---|---|
| A arrival (spawn, aimed at the opening lamp) | 0.146 | 77 | 0.312 |
| B flank (-4.2, 29.6) | 0.178 | 71 | 0.321 |
| C page stones (6.2, 30.4) | 0.211 | 90 | 0.392 |

## The levers, each measured alone

| # | Lever | Exact value | Before -> after (A / B / C colours) | Verdict |
|---|---|---|---|---|
| 1 | Hue in the big fields | two grounded ring meshes that follow `_terrain_height + 2 cm`, 9 m and 8 m across, at `#a8c0a6` (cool sage) and `#d9c68e` (warm gold) against the field's `#c9c78c` straw, same value, 2 draws | 77/71/90 -> **81/72/89** | **reverted** — it gained 4 at the arrival stand, but the cool patch read in the still as **a grey disc lying on the field**, not as a change in the straw |
| 2 | Warm against cool at one value | a straw stack (cone 3.2 m, `#efcf7a`, emission 0.35) and a slate standing stone (1.25 x 2.7 x 0.72 m, `#7d94ab`), 8-10 m out, 2 draws | 81/72/89 -> **80/71/91** | **reverted** — one colour at A lost, one at C gained |
| 3 | Hue spread on the near kerb | the 30 kerb stones recoloured per instance sand `#eccfa4`, sage `#b6c79a`, cool grey `#9fb0b8`, same batch | 80/71/91 -> **79/72/93** | **reverted** — cost A and B |
| 4 | Saturation on the cool blooms | the 30 cool blooms taken from `#8fd9c8 / #8fb8e8 / #b49ae0` to `#5fd8c0 / #5f9ee8 / #9a6fe0` | 81/72/90 -> **82/72/90**, and alone after lever 1 went back: 77/71/90 -> **78/70/88** | **reverted** — +1 at A, -1 at B, -2 at C |

Every lever was removed again, so **the Words glade is unchanged**: the tree is
visually identical to `238f52d`, and the stand numbers are the baseline above.

## What stops it at 83

The glade is lit by **one warm setting sun and one warm ambient** (dusk), so the
terrain, the straw, the path, the kerb and the timber all normalise to one hue
family; the 32x18 sample then has few distinct 4-bit colours because the frame
genuinely holds few. The Falls reads 109 because it has a **teal pool, brass,
dark timber, cream paving, a warm lamp and the ledge stone** — different
materials, not different lighting. Small hue objects (blooms 0.4 m, stones 1.5 m,
a kerb 0.35 m) cover too few of the 576 samples to move the count; the two
large-area levers that would move it are the terrain's own vertex colours and the
sky, and both are outside one zone's own art at dusk: the terrain is a shared
imported landscape and the sky comes from the hour preset every zone uses.

The honest number is **83**, not 90. Nothing was forced: no probe, metric or check
was changed, and every lever that did not earn its place was removed with its
numbers left in the code.

## The over-budget frames in the walk-in

`qa_185_words_cost.gd` on this tree read `worst 25.9 ms, 4 over 22.2 ms`, at
frames 7 (739 draws), 128 (571), 233 and 234 (531). To test whether that is a
first-draw cost, `qa_188_words_warm.gd` draws the same stand for **180 frames
first** and then takes the same 300-frame sample:

```
W188_WARM frames=180 worst=22.4 at_frame=123 over22=1
W188_SAMPLE frames=300 ms_mean=16.62 fps_mean=60.2 worst=31.4 at_frame=218 over22=5
```

The spikes **survive a three-second warm window**, and the worst one (31.4 ms at
frame 218) has **533 draws**, the same count as the steady frames around it. So
they are not a first draw of a zone material, they are frame-time variance on
this machine under this sample. Nothing was changed for them: there is no
object to warm.

## What is not proven

- One machine, one desktop. The warm sample ran slower overall (16.62 ms mean
  against 14.38 ms) because two suite runs overlapped it for part of the window.
- The stills show the arrival, flank and page-stone stands **before** the pass
  and the arrival and page-stone stands **with lever 1 in**, which is the patch
  that looked wrong. There is no "after" set because nothing was kept.
- Whether a hue patch built into the terrain's own vertex colours would look
  natural was not tried; that is the next honest lever for this zone.
