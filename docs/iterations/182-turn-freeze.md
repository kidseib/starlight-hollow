# 182 — the first-turn freeze: named, and removed

Three passes could not name the 446–546 ms stall on the first turned frame. This
pass names it by measurement and removes it.

## 1. Named

`qa_182_name` repeats the 300-frame walk-and-turn and splits the spike frame with
`RenderingServer.frame_pre_draw` / `frame_post_draw`, so the time is placed either
in script/scene work or in draw submission.

| Turn route | Spike frame | script | draw |
| --- | --- | --- | --- |
| `_mouse_move(22, 0)` | 529.9 ms (frame 30) | — | — |
| `explorer._look(Vector2(22,0))` | **501.6 ms** (frame 31) | **1.5 ms** | **480.0 ms** |

So the cost is **inside draw submission**, not in `_look`, not in the script, and
not in the input path. The 181 note's "a direct `_look` gives a clean run" result
does not reproduce: routed through `_look` the same stall appears, on the next
drawn frame.

## 2. Named by class

`qa_182_hide` makes the same turn with one class of drawn object hidden after
control (so the cover's warm has already run), one process per class:

| Hidden | worst frame | frames over 22.2 ms |
| --- | --- | --- |
| nothing | 539.0 ms (frame 32) | 2 |
| MultiMeshInstance3D (9 nodes) | 537.2 ms (frame 31) | 2 |
| Label3D (15) | 530.4 ms (frame 32) | 2 |
| CPUParticles3D (16) | 537.1 ms (frame 31) | 2 |
| **Sprite3D (20)** | **12.6 ms** (frame 28) | **0** |

**The stall is the billboard sprite draw.** Hiding the twenty `Sprite3D` nodes
removes it completely; hiding any other drawn class leaves it untouched.

## 3. Why the old warm missed it

The cover already draws the turned view: `warm_camera` at the child's eye at
±35° of yaw, far wider than the 3.4° the first turn makes. So this was never a
view the cover did not draw. The sprite program and its textures are built on
the first sprite *draw*, and the sprite that enters a 3.4° turn was, for whatever
reason the driver chooses, not among the ones the warm frames hit.

## 4. Per-sprite cost

`qa_182_sprites` (`STARLIGHT_QA_NO_SPRITE_WARM=1`) draws each authored sprite
once, alone, in front of the child, with a control frame before it:

| sprite | cost (ms) |
| --- | --- |
| 1 (`@Sprite3D@998`) | **5.0** |
| 2 | 0.1 |
| 3 | 0.8 |
| 4 | −3.1 |
| 5 | 1.7 |
| 6–20 | −1.5 .. 6.5 |
| all 20 | **22.5 ms summed** |

Measured after control, the bill is 22.5 ms summed, so the 530 ms is not one
material: it is the first sprite draw on the child's own camera path. In the
cover, the same twenty sprites in one frame cost **976 ms** of warm.

## 5. The fix

`meadow.gd`, `_warm_hidden_views`, a new stage after the labels: every authored
`Sprite3D` is copied (texture, shaded, billboard, alpha cut, transparency, depth
test, side, filter, priority, modulate and pixel size) and all copies are drawn
in **one** frame in front of the warm camera, then freed. The real nodes are
never moved, shown or changed. A budget guard (`SPRITE_WARM_BUDGET_MS = 4000`)
skips the stage when the sweep has already spent more than that, because under
load the stall does not appear and control time is the scarcer thing. A QA switch
(`STARLIGHT_QA_NO_SPRITE_WARM=1`) turns the stage off so its cost can be measured.

Cost of the stage: **976 ms** before the guard was added (one frame). With the
guard in place a busy machine skips it (printed stage cost 14–15 ms).

## 6. What is proven

- Idle `qa_180_fill`, three runs, 300 frames: worst **22.1 / 18.9 / 18.0 ms**, no
  frame over 22.2 ms, mean 9.96–10.09 ms, 99.1–100.4 fps, control **7,808 /
  7,907 / 7,764 ms**. Before the fix the same probe read 446.6 / 449.0 / 470.0 ms
  at frame 30.
- Loaded (8 of 12 cores busy), three runs: worst **34.4 / 30.5 / 32.3** ms,
  0.3% over, control **9,654 / 9,488 / 9,973** ms — all inside the 10.0 s bar;
  the sprite stage reads 14–15 ms, i.e. skipped.
- Clean turn probe on the fixed tree (`qa_182_hide`, nothing hidden): worst
  **13.4 ms**, 0 frames over budget.
- `qa_180_firsts`, run 1 (`build/qa/182-firsts1`), 2 checks, 0 failures: the
  first view change **14.3 ms worst / 9.39 ms mean / 0 over budget** in 40
  frames, the first pad bounce **18.9 / 10.95 / 0** in 60, the first lantern zap
  **10.3 / 7.94 / 0** in 120. Before this pass the first view change was the
  500 ms event.

The idle three runs were taken before the `SPRITE_WARM_BUDGET_MS` guard was
added; idle never reaches the guard's 4,000 ms, so the stage runs in both cases,
but the three idle numbers are one tree behind the three loaded ones.
