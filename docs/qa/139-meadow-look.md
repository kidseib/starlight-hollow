# 139 — the Meadow look pass, after the six frames

Standard: `.claude/skills/art-craft/` — value before hue, measure through the game
camera, one change per pass, say what was not done. Frames: `godot/build/qa/look13/`
and `docs/qa/frames/`. Before set: `look6` (`/tmp/look6.log`); after set: `look13`
(`/tmp/look13.log`). Same stand points, same guard (`LOOK_FLAT` on a flat frame).

## Before and after, by the probe's own numbers

| frame | before range / colours / mean | after range / colours / mean | what the eye notices first |
|---|---|---|---|
| `meadow-01-spawn` | 0.846 / 140 / 0.728 | 0.857 / 141 / 0.723 | unchanged: the eye still lands on the pale floor |
| `meadow-02-market-8m` | 0.896 / 112 / 0.384 | 0.896 / 113 / 0.372 | the orange fruit and the red awning; the Star Tree's trunk still cuts the left edge |
| `meadow-03-market-4m` | 0.900 / 122 / 0.421 | 0.900 / 123 / 0.398 | the orange awning band and the fruit pile |
| `meadow-04-market-counter` | 0.843 / 111 / 0.465 | 0.842 / 121 / 0.460 | **the three jars: tall blue, round cream, copper** |
| `meadow-06-bridge-pond` | 0.839 / 117 / 0.330 | 0.839 / 117 / 0.330 | the bright water lights; the near canopy is still near-black |
| `meadow-05-ledge-below` | 0.862 / 130 / 0.481 | 0.814 / 118 / 0.505 | the grey stone mass from below-right. The before frame stood at a meadow point that never showed the shelf, so this row compares two different views |

The range numbers moved very little: the value spread of a frame is dominated by
the sky-to-shadow step, not by the floor. The colour count rose where shapes were
added (4 m 101→123, counter 114→121).

## The five defects

1. **Pale ground slab — not fixed, cause named.** I added eight darker grass
   patches, a nine-patch darker band at the tree line, ten clumps and four
   stones (`_build_ground_relief`), and a large-scale patch plus a tint in
   `meadow_ground.gdshader`. The floor did not change, because the pale mesh is
   **`/root/SunbeamMeadow/@Node3D@74/Ground`** — four rays at the spawn hit it
   (the fifth hits the sky lantern at 29 m) — and it does not use that shader.
   A runtime pass over every `Ground` mesh was tried and found none at that
   moment (`/tmp/look15.log`, no `GROUND_TONE` line), so it was removed. The
   defect stands, with the node named.
2. **Near canopy against the sky — not done.** No foliage or sky value was
   changed. The bridge frame is the same as before.
3. **The dark slab at 8 m — named, not moved.** The left ray at 8 m hits
   `star_tree_alpha8/trunk [star_bark]` at 6.04 m: the slab is the **Star Tree's
   trunk**, the zone's landmark, not a stall post. Moving it is not a look-pass
   change, so it stays and the frame keeps it.
4. **Pottery hidden by the counter lip — fixed.** The jars stand on a raised
   board (1.70 × 0.10 × 0.62 m at 1.28 m) on the pavilion's counter, so they sit
   above the lip. The counter frame now shows them.
5. **Only cream tops at the counter — fixed.** Three different jars: a tall blue
   column (0.74 m), a round cream jar (0.26 m radius) and a squat copper jar with
   a cream lid. They read as three shapes in the counter frame.

## The ledge frame

The shelf is **not** in the Meadow. Its node is in the **Falls** at
**(4.0, 0.0, 24.0)**, top 3.19 m, face +Z (`LOOK_LEDGE at=(4.0, 0.0, 24.0)
face=(0.0, 0.0, 1.0) top=3.19`). The probe reads the node, travels to the Falls,
and stands read from the node's own face: (10.0, 0.0, 31.0), because the answer
sign stands south of the shelf and blocks the straight line. The frame shows the
grey stone mass from below-right; the warm lip is on the far face.

## Not done

- The ground value, the canopy/sky value, the warm key light, and the whole-zone
  consistency pass. No other zone was touched.
- No walking number, ledge geometry, bridge or path changed.
