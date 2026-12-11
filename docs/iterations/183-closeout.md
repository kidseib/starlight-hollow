# 183 — 182 closed out, and build 11.47

The 182 fix is not changed in this piece. Everything below is proof of the tree
that 182 left, plus a Windows build of it.

## 1. Full suite, once, on this tree

`build/qa/183-suite`, runner `godot/tools/qa/windows/qa.ps1`, read from the logs:

| Line | Value |
| --- | --- |
| `ok` entries | **64** |
| `FAIL` entries | **0** |
| `PASS:` lines across every entry log | **3,020** |
| entry logs containing `FAIL:` | **none** |
| verdict | **SUITE PASSED**, `EXIT=0` |

The suite list is read from `tools/qa/run_suite.sh`, so this is the same 64
entries CI runs, including `qa_complete_campaign`, `finale_smoke`,
`honey_personality_smoke`, `mystery_trail_smoke` and `story_flags_smoke`.

## 2. The three cold-start events, three runs

`qa_180_firsts`, one process per run, each from a cold start:

| Run | first view change | first pad bounce | first lantern zap |
| --- | --- | --- | --- |
| 1 | 13.9 ms worst, 0 over | 21.3 ms worst, 0 over | 10.6 ms worst, 0 over |
| 2 | 12.4 ms worst, 0 over | 14.6 ms worst, 0 over | 10.3 ms worst, 0 over |
| 3 | 13.1 ms worst, 0 over | 14.0 ms worst, 0 over | 10.6 ms worst, 0 over |

“over” counts frames above 22.2 ms (the 45 fps budget). 40, 60 and 120 frames are
sampled for the three events. Every run: 2 checks, 0 failures. The first view
change was the 446–470 ms event this piece is closing; it is 12.4–13.9 ms now.

## 3. The first 300 frames, final tree, idle, three runs

`qa_180_fill`, vsync off, max_fps 0, 300 frames, forward held, a 22 unit turn
every 30 frames:

| Run | fps mean | ms mean | worst frame | frame | over 22.2 ms | control |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 98.2 | 10.18 | **18.8** | 162 | 0.0% | 7,793 ms |
| 2 | 100.8 | 9.92 | **18.2** | 228 | 0.0% | 7,726 ms |
| 3 | 100.3 | 9.97 | **18.2** | 166 | 0.0% | 7,822 ms |

Before 182 the same probe read 446.6 / 449.0 / 470.0 ms at frame 30.

The three **loaded** runs (8 of 12 cores busy) are **182's numbers on the same
code**, kept as they are because the loaded path skips the new sprite stage
(`SPRITE_WARM_BUDGET_MS`) and nothing else on that path changed: worst 34.4 /
30.5 / 32.3 ms, control 9,654 / 9,488 / 9,973 ms. They were not re-run for this
piece; that is an inference from the stage being skipped, not a new measurement.

## 4. The sprite warm cannot be seen

`qa_183_stills` (`docs/qa/182-build/`), 1920x1080 windowed, 9 checks, 0 failures:

| Still | What it shows |
| --- | --- |
| `183-01-before-control.png` | the cover: mean luminance **0.0005**, 35 of 57,600 sampled pixels above 0.25 — that is the HUD legend bar already on screen, none of it a sprite |
| `183-02-first-frame.png` | the first controllable frame: the child on the glowing spawn pad, the market arch, lantern posts and their soft halos in their places, nothing floating in front of the camera |
| `183-03-after-walk.png` | 6.7 m later, under the arch: the same scene, lantern halos round and attached to their posts, no stray card anywhere |

Measured, not just looked at:

- **No copy is left behind**: zero `Sprite3D` children of the meadow after the
  warm; the world carries its own 2 *visible* sprites before control and 2 after
  (20 exist in the tree, 18 hidden at spawn).
- **The first controllable frame is the same with and without the warm**: a
  second run with `STARLIGHT_QA_NO_SPRITE_WARM=1` was compared pixel by pixel
  (`qa_183_diff`): **0.73% of 921,600 pixels differ, mean difference 0.00098,
  worst single-channel 0.83** — grass sway and particle motion, not a billboard.

## 5. Build 11.47

See `docs/qa/182-build.md` for the folder, hashes, boots and the stills table.

## Still not proven

- **The loaded three runs are 182's**, not re-measured here (see §3).
- The sprite stage costs **976 ms of the cover** on an idle machine; control is
  7.7–7.9 s against an 8.0 s bar, so the margin is about 0.1–0.3 s.
- **Nobody has played this build.** No child, no pad, no touch screen, no Ally.
- The stills are this desktop's AMD adapter at 1920x1080, not the handheld.
