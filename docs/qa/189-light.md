# 189 — the warm key and the cool fill: the checks

Tree `godot-development` from `3ccb20f`. Probes: `qa_look_play.gd` (the per-zone
look), `qa_189_light_cost.gd` (new, 300 frames per zone with the fill on and off).
Nothing in the existing probes or the metric was changed.

## 1. Per-zone before and after

| Zone | Before | After (kept: ambient 0.35 + fill 0.22) | Change |
|---|---|---|---|
| grove | 0.144 / 87 / 0.447 | 0.143 / 89 / 0.459 | +2 colours |
| falls | 0.141 / 110 / 0.456 | 0.143 / 121 / 0.471 | +11 colours |
| peaks | 0.142 / 90 / 0.371 | 0.139 / 99 / 0.386 | +9 colours |
| words | 0.137 / 81 / 0.305 | 0.126 / 88 / 0.331 | **+7 colours** |
| cove | 0.143 / 85 / 0.585 | 0.147 / 82 / 0.595 | **-3 colours** |

Ranking after: `words=0.126/88 peaks=0.139/99 falls=0.143/121 grove=0.143/89 cove=0.147/82`.

## 2. The stills

Ten frames in `docs/qa/189-light/`, 1920x1050, `189-<zone>-before.png` and
`189-<zone>-fill.png` for grove, falls, peaks, words and cove.

- `189-words-before/fill`: the field greens beside the way go cooler and less
  muddy; the worn way, the kerb stones, the pink boulders, the lantern pools and
  the pink sky all keep their warm values. Reads as blue-hour light, not a cast.
- `189-falls-before/fill`: the grass on the shaded side of the bushes opens up and
  reads greener; cream paving and brown soil unchanged.
- `189-grove-before/fill`: the ground under the trees lifts; soil and stone keep
  their own colour.

## Nine more checks

3. **No warm face turned blue.** In every still the sunlit path ground, the cream
   stone and the lantern light keep their hue; the cool change is on ambient-lit
   and shaded surfaces only. That is the difference between a fill and a filter.
4. **The sky is untouched.** No sky or fog colour was changed; the pink horizon in
   the words and falls frames is the same value in both.
5. **The sun is untouched.** `sun.light_color`, `light_energy` and the angle from
   each hour's spec are not written by this pass.
6. **The fill never casts.** `shadow_enabled = false` on `SkyFill`, and
   `video_quality.gd` skips lights below 0.5 energy, so no quality level gives it
   a shadow map.
7. **Ambient luminance is preserved.** `RenderStyle.cool_ambient` rescales the
   tinted colour back to the authored luminance, so the lever changes hue and not
   brightness; the per-zone means confirm it (0.446-0.457 for A against 0.447).
8. **Frame cost is inside the noise.** 300 frames per zone, on and off: the means
   differ by -0.36 to +0.41 ms and the sign changes between zones.
9. **A softer pair was measured and rejected**, not shipped: `0.18` fill with
   `0.22` ambient gave words 86 and cove 82, so it bought nothing.
10. **The tree still builds and runs**: every probe run above loaded and rendered
    all five zones with no script error.
11. **Suite**: `docs/qa/189-suite1.md` — verdict, entries and exit code from
    `build/qa/189-suite1`.
12. **HEAD = origin** after the push, checked with `git log` and `git status`.
