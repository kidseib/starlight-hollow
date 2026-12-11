# 185 — Words glade colour pass, measured

Probe `godot/tools/qa/qa_185_words_look.gd` (the `qa_look_play` metric line for
line), windowed 1920x1080, the zone's own hour (`dusk`). Stills
`docs/qa/185-words/185-<stand>-{before,l2}.png`.

| Stand | Before (structure / colours / mean) | After | Change |
|---|---|---|---|
| A arrival | 0.143 / 73 / 0.312 | **0.147 / 77 / 0.313** | +0.004 / +4 |
| B flank | 0.175 / 71 / 0.321 | **0.178 / 71 / 0.321** | +0.003 / 0 |
| C page stones | 0.204 / 86 / 0.386 | **0.211 / 90 / 0.392** | +0.007 / +4 |

Ranking probe `qa_look_play.gd`, before and after, same window:

```
before  words=0.139/80   falls=0.141/111
after   words=0.137/83   falls=0.141/109   peaks=0.142/89  cove=0.143/85  grove=0.145/87
```

**Colour 80 -> 83; the target was 90. Brightness 0.139 -> 0.137.** The target is
not met, and the glade stays the weakest zone.

## What the stills show

- `185-A-arrival-*.png` — the dusk glade from the spawn: olive field, pale worn
  way, pale kerb stones, rose sky and a row of glowing lantern orbs. After: four
  hue stones stand in the field at 4-7 m (sage, coral, teal, gold) and three cool
  bloom drifts sit in the straw. The change is visible but small at this
  distance; most of the frame is still one olive value.
- `185-B-flank-*.png` — the left flank. The new cool blooms show as pale teal
  and violet specks in the straw; the hue stones are outside this frame. Colour
  is unchanged at 71.
- `185-C-stones-*.png` — the page-stone side. This is where the pass reads best:
  the teal, gold, sage and coral stones sit among straw tufts, the painted
  tangle and the coral boulders, and the frame reaches 90 colours.

## Dress

Words dress after 185: **9 draws / 696 pieces** (was 8 / 656). Nothing new has a
collider.

## Cost

```
F185C_FILL frames=300 ms_mean=14.38 fps_mean=69.5 ms_p95=18.2 worst=25.9 at_frame=7 over22=4
F185C_DRESS on_ms=15.28 on_fps=65.4 off_ms=15.07 off_fps=66.3 cost_ms=+0.21 (3 passes)
```

Floor 22.22 ms. Four frames over, worst 25.9 ms at frame 7 (739 draws); the
over-frames are the walk in, not the dress. The dress costs +0.21 ms.

## Falls shelf stills

`docs/qa/185-falls/184-D-ledge-{before,after}.png` and
`184-E-shelf-{before,after}.png`. The shelf face is warm Falls stone instead of
grey, with a broken rock band; structure at both stands is unchanged
(0.171 / 0.157).
