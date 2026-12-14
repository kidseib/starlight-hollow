# 257 — the entry veil: what it is, what was cut, and what could not be cut

Work toward 11.57. **No build was cut**, `godot/VERSION` is still
`godot-alpha.11.56`, `godot/build/windows-11.56-final/` was not opened, and no
save key or save format moved.

Start: `HEAD = origin = 27be996`, branch `godot-development`, tree clean.
Code commit: `3e60835`.

**Verdict: partly fixed.** The veil's `sprites` stage was 1,026–1,142 ms of a
3.2 s handoff at 1920×1080, and it did not do the job it was built for. It is
gone. The veil at 1920 drops **3,210 → 2,108 ms (median of five) and now passes
the 2,500 ms ceiling**; at 1152×648 it drops **4,005 → 2,573 ms and is still
73 ms over**. The child's first look after control also stops stalling: **512 ms
before, 15 ms after**. The other two stages cannot be cut without putting their
cost on the child: `turn` moves to the HUD stage and the total does not change,
and `labels` shows up as a 668 ms first look and a 138 ms Grove arch.

Machine: AMD Ryzen Z1, 12 logical cores, AMD Radeon Graphics (integrated), Godot
4.7.2, OpenGL 3.3 compatibility, Windows. Every number below is from this
machine on this tree.

## 1. What was measured, and how

The veil is `game.warmup_ms`: the hidden first-view sweep that runs between the
cold open and control (`Meadow._warm_hidden_views`). The packaged route
`--qa-first-five` reports it, and `qa_first_five` gates it at 2,500 ms.

New in this piece, so a stage is no longer one opaque number:

- `PERF warm turn_pose yaw=… ms=… draws=… prims=… variants=… meshes_facing=… keys=…`
  after each of the two warm camera frames.
- `PERF warm labels_detail warmed=… of … sizes={…}` after the label stage.
- `PERF warm sprites_detail copies=… of … tex_px=… draws=… ms=…` after the
  sprite stage.
- Three measurement switches, all default-off and none set in play:
  `STARLIGHT_QA_NO_TURN_WARM=1`, `STARLIGHT_QA_NO_LABEL_WARM=1`, and
  `STARLIGHT_QA_SPRITE_WARM=1` (which draws the sprite copies again after this
  piece retired them).

Driver: `godot/tools/qa/windows/qa_257_route.ps1`. For each run it records, in
the same line as the timings: the shader-cache file count before and after, the
AMD pipeline-cache file count, the desktop's process count, and the desktop's
CPU load for the run (all-process CPU seconds minus the game's, over the run's
wall time and 12 cores). Every run gets a fresh save root, so every run is a
first run for the game's own data.

Commands:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_257_route.ps1 `
  -Out build/qa/257 -Runs 5 -Size 1920x1080 -Tag base
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/qa_257_route.ps1 `
  -Out build/qa/257 -Runs 5 -Size 1152x648 -Tag base
```

The route is driven through `--qa-first-five` with `--resolution <size>`, the
engine build from `.toolchain/Godot_v4.7.2-stable_win64_console.exe`.

## 2. The veil before any change, five runs at each size

1920×1080, same tree, same cache:

| Run | veil | turn | sprites | labels | hud | unhide | load | cache godot/amd | procs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2,874 | 1,414 | 922 | 337 | 141 | 11 | 2.2% | 48 / 23 | 261 |
| 2 | 3,210 | 1,608 | 1,026 | 358 | 159 | 12 | 2.1% | 48 / 23 | 263 |
| 3 | 3,335 | 1,633 | 1,123 | 354 | 154 | 12 | 2.0% | 48 / 23 | 263 |
| 4 | 3,207 | 1,623 | 1,018 | 345 | 158 | 12 | 2.1% | 48 / 23 | 259 |
| 5 | 3,526 | 1,775 | 1,142 | 378 | 164 | 12 | 2.5% | 48 / 23 | 259 |
| **median** | **3,210** | **1,623** | **1,026** | **354** | **158** | 12 | | | |
| min–max | 2,874–3,526 | 1,414–1,775 | 922–1,142 | 337–378 | 141–164 | | | | |

Spread on one tree: **652 ms**.

1152×648, same tree:

| Run | veil | turn | sprites | labels | hud | load |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 3,858 | 1,936 | 1,211 | 497 | 147 | 8.2% |
| 2 | 3,979 | 1,997 | 1,296 | 448 | 170 | 8.5% |
| 3 | 3,976 | 1,923 | 1,222 | 535 | 222 | 9.1% |
| 4 | 4,066 | 2,148 | 1,289 | 357 | 209 | 8.7% |
| 5 | 4,005 | 1,950 | 1,226 | 502 | 256 | 8.6% |
| **median** | **4,005** | **1,950** | **1,226** | **497** | **209** | |

Spread: **208 ms**.

## 3. The 670 ms spread, explained

Three candidate causes, each checked against the columns above.

- **Cache state: not it.** The Godot shader cache held **48 files and the AMD
  pipeline cache 23 files before and after every one of the 21 runs** in this
  piece. Nothing was compiled to disk, nothing was evicted, and a warm cache is
  therefore not a second-launch advantage here. Every run is the same cache
  state.
- **First run only: not it.** Run 1 is the *fastest* of the five at 1920
  (2,874) and run 5 the slowest (3,526), so the trend is the opposite of a first
  run being special.
- **The desktop: yes.** The load column tracks the number. The five 1920 runs
  at 2.0–2.5% background CPU spread 652 ms; the 1152 batch, which ran at
  8.2–9.1% of the same background work, put every stage 10–30% higher — `turn`
  1,950 against 1,623, `labels` 497 against 354 — and its process count is the
  same 263–267. The 2,799 ms outlier in the after-set (§6) is its own evidence:
  it read 13.2% load where its four neighbours read 8.5–8.9%.
  **Corrected by 258:** that column subtracted the process the driver starts,
  `Godot_v4.7.2-stable_win64_console.exe`, which does no work; the engine is its
  **child**, so the column included the game's own CPU and cannot prove the
  desktop was busy. 258 ran both sizes alternating inside one batch, and the
  step followed the *window* in every round — 1920 median 2,123 ms against
  1152 median 2,593 ms (`docs/qa/258-followup.md`, Job 2).

So the 670 ms is the machine's background work landing on a single-threaded
sweep, not the tree, not the cache, and not the window size. **A veil number
without a load column and a cache state beside it is not comparable between
runs**, which is why every table here carries both.

## 4. Which code does the work inside `turn` and `sprites`

`turn` is two frames from a warm camera at the child's own eye, turned ±0.61 rad
(`meadow.gd`, the `for turn in [-0.61, 0.61]` loop). Measured, 1920:

```
PERF warm turn_pose yaw=-0.61 ms=1386.9 draws=29 prims=537163 variants=2 meshes_facing=11
     keys=[[6, "std:shade1,trans0,cull0,depth0:fmt34896613383"], [5, ""]]
PERF warm turn_pose yaw=0.61  ms=24.6   draws=31 prims=538928 variants=2 meshes_facing=12
```

Read that carefully, because it rules out the obvious explanations:

- **not the number of draws**: 29 draw calls and 1.4 s;
- **not the number of materials**: two material keys in the frustum, and the
  second pose draws the same set for 25 ms;
- **not resolution**: 1,414–1,775 ms at 1920 and 1,923–2,148 ms at 1152, the
  same cost with 2.8× fewer pixels;
- it is **the first wide frame from the child's own eye** — 537k primitives and
  eleven mesh instances (the merged static batches), the first time that view
  is drawn. Whatever the driver does for it, it does once, and the frame after
  it is free.

`sprites` is twenty throwaway `Sprite3D` copies drawn in one frame in front of
the warm camera; the real nodes are never moved (`meadow.gd`, the
`for node: Node in find_children("*", "Sprite3D", …)` block). Measured:

```
PERF warm sprites_detail copies=20 of 40 tex_px=680448 draws=30 ms=912.5
PERF warm sprites_detail copies=0  of 20 tex_px=0      draws=10 ms=3.0    (switch on)
```

`labels` is one frame per `Label3D`, each rasterizing the whole authored
alphabet at that label's own size: **14 labels, two sizes (8 at 42 px, 6 at
52 px), 354 ms at 1920 and 497 ms at 1152**. `hud` is the glyph and caption
warm: 141–164 ms at 1920.

## 5. Removing each stage, measured

Each run is one full route at 1920×1080 on the same tree, so the total is
comparable to the 3,210 ms median in §2.

| What was done | veil | turn | sprites | labels | hud |
| --- | --- | --- | --- | --- | --- |
| nothing (median of five) | 3,210 | 1,623 | 1,026 | 354 | 158 |
| `--qa-hide=primitives` (Scenery boxes/spheres) | 3,192 | 1,575 | 1,034 | 375 | 142 |
| `--qa-hide=props` (imported art) | **4,860** | 1,569 | 1,043 | 370 | **1,828** |
| `--qa-hide=labels` | 3,246 | 1,648 | 1,033 | 348 | 159 |
| `--qa-hide=sprites` | 3,703 | 1,593 | **1,495** | 380 | 177 |
| `--qa-hide=emitters` | 3,290 | 1,610 | 1,084 | 373 | 152 |
| `--qa-hide=hud` | 3,373 | 1,612 | 986 | 560 | 151 |
| `STARLIGHT_QA_NO_TURN_WARM=1` | 3,251 | **1** | 1,125 | 254 | **1,806** |
| `STARLIGHT_QA_NO_LABEL_WARM=1` | 2,373 | 1,940 | 311 | **4** | 48 |
| `STARLIGHT_QA_NO_SPRITE_WARM=1` | **1,783** | 1,351 | **8** | 313 | 54 |

Three readings, and they are the whole piece:

1. **Hiding a draw group does not lower the total.** Every hide is the same or
   worse than the untouched sweep, because the first wide draw simply lands on
   the next frame that asks for one — `hide=props` puts 1.8 s into the HUD
   stage, `hide=sprites` puts 1.5 s into the sprite stage's own single frame
   even with no sprites in it. This is 179's finding again, now with the groups
   named.
2. **Cutting `turn` buys nothing.** With the two warm poses gone the veil total
   is 3,251 against 3,210: the 1.6 s the stage held reappears in the HUD stage
   as 1,806 ms. The stage is not the cost; it is where the cost happens to land.
3. **Cutting `sprites` is a real 1.4 s.** The total falls to 1,783 and nothing
   else in the sweep rises: turn 1,351, labels 313, hud 54. That is a cost
   removed, not moved — which is why this is the stage that was cut.

## 6. The shipped change: the sprite stage is gone

`meadow.gd`: the twenty copies are no longer drawn. `STARLIGHT_QA_SPRITE_WARM=1`
draws them again for a re-measure; the old skip switch still skips so earlier
runs can be repeated. Nothing else about the sweep changed.

**Why the copies had to go beyond the 1.4 s — they did not stop the stall they
were built for.** `qa_180_firsts` turns the view 30 px as the first thing after
control and times forty frames. Three runs with the copies, three without,
1920×1080:

| Run | copies drawn | `first_view_change` worst | frames over 22.2 ms |
| --- | --- | --- | --- |
| 1 | yes | **500.9 ms** | 2 |
| 2 | yes | **560.5 ms** | 2 |
| 3 | yes | **512.4 ms** | 2 |
| 1 | no | **15.2 ms** | 0 |
| 2 | no | **15.6 ms** | 0 |
| 3 | no | **15.5 ms** | 0 |

So the copies paid 1.0–1.1 s of the veil and left a half-second stall on the
child's first look anyway, and removing them removes the stall. I cannot name
the resource the copies fail to warm — that is the one open question in this
piece — but the behaviour is 6 of 6 runs and it agrees with the route: the
route's worst frame is 150.0 ms before and 141.7–142.4 ms after, so no new
stall appeared anywhere in the walk.

**The removed work did not land on the first zone travel either.** `--qa-219-entry`
into the Words reads `first_frame_ms=5312.3 worst_ms=141.3` with the copies drawn
and `first_frame_ms=4538.4 worst_ms=145.5` without them (one run each): the
entry is 0.77 s faster, not slower. So the sprite bill was not merely moved
from the boot veil to the travel veil.

**Veil after the change**, five runs each size, same driver:

| 1920×1080 | veil | turn | sprites | labels | hud | load |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2,089 | 1,601 | 10 | 361 | 53 | 1.9% |
| 2 | 2,113 | 1,616 | 9 | 358 | 61 | 2.1% |
| 3 | 2,108 | 1,608 | 10 | 370 | 45 | 2.1% |
| 4 | 2,101 | 1,621 | 8 | 356 | 51 | 2.1% |
| 5 | 2,112 | 1,616 | 9 | 356 | 53 | 2.2% |
| **median** | **2,108** | **1,616** | **9** | **358** | **53** | |

| 1152×648 | veil | turn | sprites | labels | hud | load |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2,573 | 1,975 | 10 | 442 | 53 | 8.5% |
| 2 | 2,574 | 1,960 | 9 | 487 | 46 | 8.5% |
| 3 | 2,567 | 2,017 | 11 | 413 | 52 | 8.9% |
| 4 | 2,561 | 1,897 | 11 | 530 | 53 | 8.8% |
| 5 | 2,799 | 2,044 | 12 | 557 | 85 | 13.2% |
| **median** | **2,573** | **1,960** | **10** | **487** | **53** | |

| | Before | After | Change |
| --- | --- | --- | --- |
| Veil, 1920 | 2,874–3,526, median **3,210** | 2,089–2,113, median **2,108** | **−1,102 ms (−34%)**, under the 2,500 ceiling |
| Veil, 1152 | 3,858–4,066, median **4,005** | 2,561–2,799, median **2,573** | **−1,432 ms (−36%)**, **73 ms over the ceiling** |
| `handoff_pass`, 1920 | false | **true** | the route's veil check passes |
| `handoff_pass`, 1152 | false | false | 73 ms over |
| First look after control | 500.9 / 560.5 / 512.4 ms | 15.2 / 15.6 / 15.5 ms | **−497 ms** |
| Route worst frame | 150.0 ms | 141.7–142.4 ms | no new stall |
| Grove arch stage max | 9.1–12.5 ms | 9.4–13.3 ms | unchanged |

The spread also collapsed: **652 ms before, 24 ms after** at 1920, on the same
machine in the same conditions. The sprite stage was not only slow, it was the
most variable stage.

## 7. The two stages that could not be cut

**`turn` (1,616 ms at 1920, 1,960 at 1152).** §5 shows it is not a stage cost:
cut it and the total is unchanged (3,251 against 3,210) because the first wide
draw moves to the HUD stage. 181 measured the same block four other ways and
181's own numbers say the warm buys ~90 ms of the first turn (541 → 447 ms).
There is no cut here that does not either leave the cost in the sweep or put it
on the child's first look.

**`labels` (358 ms at 1920, 487 at 1152).** This one is the opposite: cutting it
is not safe. With `STARLIGHT_QA_NO_LABEL_WARM=1` the veil drops to 2,373 ms and
the cost appears where the child is:

```
FIRSTS180 first_view_change frames=40 ms_mean=41.59 ms_worst=668.4 over22=8
route: grove_arch_max = 138.3 ms   (9.4–13.3 ms with the stage)
```

A 668 ms first look and a 138 ms frame at the Grove arch. That is the
"somewhere worse" the brief rules out, measured, so the label stage stays.

## 8. What is left, and the honest answer to the brief

**Partly fixed.** One stage was paying twice and is gone, and both of its
payments went with it. What remains at 1920 is 2,108 ms, of which 1,616 ms is
the island's first wide draw and 358 ms the sign atlases; at 1152 the same work
is 2,573 ms because the wide draw costs about 340 ms more at that window and
`labels` 130 ms more, and I did not find out why a smaller window is slower —
that is the one number here I cannot explain.

What would actually remove the rest is fewer materials in the island's first
frame, which 224 measured as 1.5–2.1 s on a whole zone and 223 and 225 both
built and rejected because the look went with it. That is a look/performance
decision, not a measurement gap, and this piece did not take it.

## 9. The suite and the route

Suite `godot/build/qa/257-suite` on `3e60835` (`suite-summary.txt`):

```
commit=3e60835a5632b6deacc40cb8049e162af634aa79
tree=dirty
entries=71
pass-lines=3251
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

**71 entries, 3,251 pass-lines, 0 `FAIL:` lines, and one red script.**
`movement_feel` read a jump air time of **0.89 s against its 0.90–1.15 s band**
— a boundary miss, one failure, not a `FAIL:` line. Run alone twice it reads
**1.03 s and 1.02 s, 16 of 16 checks, 0 failures each**. This piece's change is
in the first-view sweep, and the sweep does not run headless at all
(`_begin_play` skips it when `DisplayServer.get_name() == "headless"`), so the
two cannot be connected; the reading is a flake on a loaded machine. The suite
was **not** re-run to green, so the exit code stands red in this note.
`tree=dirty` is this note and its evidence folder, which were untracked while
the suite ran; the code under test is exactly `3e60835`.

Route: five runs at each size, §6. It exits **1 at both sizes** and that is
**not** the veil after the change: `handoff_pass` is true at 1920 and the only
remaining route failure there is none — 47 checks, 0 failures — while
`performance_pass` stays false because `beat_gate_pass` is false. Four frames
inside measured beats exceed 22.2 ms in **every** run of this piece, before the
change as well as after (max 141.7–150.0 ms, `second_pass_bud` and
`physical_carry` the worst stages). 256's after-run recorded `beat_gate_pass:
true` on `b3fc12c`; this tree reads false on the untouched code too, so it is
not this piece's change and this piece did not fix it.

## 10. Files

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` | sprite stage off by default with the switch to bring it back; per-stage detail prints; turn and label measurement switches; 257's measurements recorded beside the code |
| `godot/tools/qa/windows/qa_257_route.ps1` | new repeated-route driver: stage split, cache state, desktop load, per-run summary |

Evidence: `docs/qa/257/` (per-run summaries for base, after, the six hide runs,
the three cut runs and the label cut; the six `qa_180_firsts` logs; the two entry
logs).

## 11. Not proved

- **Nobody played it.** Every input is injected; no child, no pad, no touch.
- **The mechanism of the sprite copies is unnamed.** They cost 1.4 s and they
  left a 512 ms stall that removing them removed, 3 of 3 runs each way, and I
  could not name the resource they fail to warm.
- **1152 is still 73 ms over** the ceiling, and the reason that window's wide
  draw is ~340 ms more expensive than 1920's was not found.
  **Corrected by 258:** the difference is real and repeats interleaved, but it is
  the *window*, not the resolution and not the tree. `stretch/mode="canvas_items"`
  on a 1152×648 base makes a 1920×1050 window render **1184×648** and a 1152×648
  window render **1152×648**, so the slower case draws *fewer* pixels; DWM idles
  at 0.00 cores and every stage rises ~20% together. Not fixed, and the ceiling
  was not raised — the cost is in the driver's path for a window smaller than
  the screen.
- **One machine, one adapter** (AMD Radeon Graphics), one tree, and the load
  column is a proxy: process count and CPU seconds, not a scheduler trace.
- **`beat_gate_pass` is false in every run**, before and after, and this piece
  did not chase it.
- **The rate of the fix is one window size.** The after numbers are five runs
  each, the firsts numbers three runs each, the hide and cut runs one run each.
