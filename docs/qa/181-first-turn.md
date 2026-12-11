# 181 — the first-turn freeze: what it is, and what did not fix it

The freeze is real and it survived this piece. Below is every measurement taken
against it, in the order it was taken, so the next pass starts from facts.

## What the freeze is not

| Test | Result | What it rules out |
| --- | --- | --- |
| `--gpu-profile` on the run | frame GPU total 12.3–13.1 ms, no task over 3 ms | a GPU-side cost |
| `STARLIGHT_QA_DROP_LOOK=1` (no turn at all) | worst frame **27.1 ms** | the freeze needs the turn |
| 1 px mouse move instead of 22 px | frame 30 = **23.4 ms**, worst 30.2 ms | a fixed first-event cost |
| 22 px mouse move | frame 30 = **441–448 ms** | the cost scales with the turn |
| `explorer.camera.rotation.y += 0.38` by script | worst **24.3 ms** | the explorer writes that value back each frame, so the view never turned — this test proves nothing |
| `explorer._look(Vector2(22,0))` called directly, then sample | `_look` itself **0.0 ms**, and the whole 300 frames ran at worst **22.2 ms**, 124.8 fps | `_look` is free; the cost is the first frame drawn from a turned view |

So: the cost is the first frame that renders a view the opening shot never had.
It is paid once, on whichever frame first draws that view, and it is about
**420–470 ms** for a 3.4° turn.

## What was tried to pay it behind the cover

| Warm | Control (idle) | Frame 30 | Verdict |
| --- | --- | --- | --- |
| none (11.45) | 6.8–7.0 s | **540.9 / 543.9 / 545.7 ms** | baseline |
| two frames at ±35° yaw, separate camera at the child's eye (11.46) | 7.5 s | **446.6 / 449.0 / 470.0 ms** | cut ~90 ms, no more |
| four quarter turns of the body (`rotate_y` on the meadow — a bug: it turned the island) | 6.4 s | 417.8 ms | no effect |
| four quarter turns of the body, `explorer.rotate_y` | 6.3 s | 448.1 ms | no effect |
| the same, with `explorer.camera.current = true` | 6.3 s | 464.0 ms | no effect |

The last three cost 0.3–1.2 s of control time and bought nothing, so the tree
keeps the 11.46 warm (two frames, ±35°) and the rest is recorded here.

## What the numbers say the cost is

- It is not GPU work (`--gpu-profile` shows 12–13 ms of GPU per frame).
- It is not `_look` (0.0 ms) and not the input event (0.2 ms inside
  `_mouse_move`).
- It scales with the size of the turn (1 px → 23 ms, 22 px → 447 ms), which is
  what a first-draw cost looks like when a bigger turn brings more of the world
  into view.
- `Performance.TIME_PROCESS` on the spike frame read 99.4, 2086.9, 249.0 and
  278.0 ms across runs — the monitor is not stable enough here to name a script
  cost, and the 2,086.9 reading is not credible.

The most likely thing left is pipeline creation for the materials of the props
that the turned view draws for the first time, done on the main thread. The warm
frames did not pay it, which means they did not draw those props: the warm camera
sits at the child's eye but the explorer's own camera is what the game restores
each frame, and the body-turn warm that should have fixed that did not either.
**I did not find the exact resource.** That is the honest state.

## Not done

- `qa_180_firsts` was not run (first view change, first pad bounce, first lantern
  zap). It is written and ready.
- The full suite was not run on this tree. The last green run is
  `build/qa/179-suite1` on `041225e`; `meadow.gd` has changed since.
- No build was cut: 11.46 is still the newest, and it carries the same freeze.
