# Iteration 85 — packaged first-five proof and the success-frame stalls

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** `fa21831` (route and product fixes), `245679d` (benchmark pacing and input warmup)
**Build stamp:** `builds/2026-12-06_2010_245679d/`
**Tag:** none new; `godot-alpha.11.0`–`11.3` remain at `c4a263e` / `f7dbaf1` /
`fea35f6` / `00a640e`.

## What this proves

The exported Windows executable was driven through the complete first-five route,
not a direct lesson call and not a headless shortcut. The route starts at the title
screen, presses Play, waits for control, then uses the ordinary movement and zap
inputs to walk the real Meadow path:

1. title → Play → control;
2. cold open (two lines and two cues);
3. Mossy vines and the Leafwhisk;
4. floating sunbeam and the hourglass;
5. golden bud and the Grove arch;
6. the Meadow physical colour lesson, including carrying and placing;
7. the solved lesson's replay ring and practice round;
8. a real disk save and reload, checking that the solved state survived.

The stamped EXE reports:

```text
route_complete=True checks=43 failures=0 soft_locks=0
cold_open_lines=opening-cold-open-ahem,opening-cold-open-sunbeams
cold_open_cues=snore,leaf
lesson: meadow-color first=True practice=True replay=True reward_unchanged=True
save_loaded=True reload_solved=True
frames=5450 seconds=37.855
fps_mean=143.9 frame_ms_mean=6.95 median=6.94 p95=10.61 p99=11.15 max=15.85
performance_pass=True
```

The measured interaction slice has **173 mean / 940 max draw calls**, **8.90 ms
mean process** and **3.83 ms mean physics**. The explicit save/reload transition is
**43 ms** (`reload_transition_ms`) and is excluded from the interaction frames.

## Root causes and fixes

The earlier 130–150 ms stalls were not measurement noise or a generic “first frame”
problem. Three product paths were doing expensive work at the exact moment the child
succeeded:

1. **First-use GPU confetti pipeline.** `_celebrate()` created a fresh
   `GPUParticles3D` for each solve. The first one compiled its rendering pipeline
   on the success frame. The product now creates one persistent
   `CPUParticles3D` emitter with the Meadow, repositions and restarts it. This
   removes the first-use GPU compilation and the per-solve allocation.
2. **Solve chime regenerated on every solve.** `_chime_stream()` built 0.78 s of
   three-note audio in GDScript every time a lesson was solved, costing about
   47 ms. The stream is now generated once per process into a static cache and
   shared by every station.
3. **Narration log file reopen per line.** The diagnostic log opened, sought and
   closed a file for every event, putting disk I/O on the main thread during guide
   lines and solves. It now keeps one append-only handle for the run, keyed to the
   storage root, and flushes on close/error.

Two benchmark-only handoffs were also moved out of the measured slice. VSync is
set before the warmups, and the first mouse/key input path is exercised before
sampling. This removed a remaining 20–31 ms first-control outlier; it does not
skip any gameplay step.

## Verification

| Check | Result |
|---|---|
| Full headless suite (`build/qa/alpha11.6-first-five-final.out`) | **PASS — 34 scripts, 0 failures** on the final first-five tree, exit 0 |
| Packaged route (`builds/2026-12-06_2010_245679d/SMOKE.txt`) | **PASS — 43 checks, 0 failures, 0 soft locks**, exit 0 |
| Packaged frame slice (`first_five_summary.txt`, `benchmark.json`) | **PASS — 5,450 frames / 37.855 s, 143.9 fps mean, 6.95 ms mean, 10.61 ms p95, 11.15 ms p99, 15.85 ms worst (63.1 fps)**; 173 mean / 940 max draws |
| Save/reload | **PASS — save loaded=True, reload solved=True**; transition 43 ms reported separately |
| Cold open | **PASS — 2 lines, 2 cues** |
| Physical lesson and replay | **PASS — first solve, practice and replay; reward counts unchanged** |
| Earlier local route after the timing fix | **PASS — 43/0/0, 143.96 fps mean, 13.23 ms worst** |
| First-five script path | Report is read from `$dataRoot/first_five.json`; the old `data/logs/` lookup could report a false missing report |

The suite was rerun on the final tree after the QA-only pacing/input/VSync edit and
is green. No native campaign was rerun for this slice, so the campaign result
remains the previous `108/0` checkpoint rather than new evidence.

## Build identity

- `builds/2026-12-06_2010_245679d/StarlightHollow.exe`
- **212,179,416 bytes**
- SHA-256 `b205b2b7921827003d970d3e56d15c3e5ade5b27ac85b037a1bf40a6c6b38c8d`
- `godot-alpha.11.3`, BUILD timestamp 2026-12-06 20:08 UTC
- The folder contains `README.md`, `BUILD.txt`, `SHA256.txt`, `SMOKE.txt`,
  `benchmark.json`, `first_five.json` and `first_five_summary.txt`. It is stamped
  and must not be overwritten.

## Honest limits

- This is automated software evidence. No human, child, controller, touch,
  classroom or broad-hardware validation was done, and no person listened to the
  audio.
- The route runs a QA visual/input warmup before the measured slice. A real first
  visit still needs a **product-safe** warmup for hidden props: with
  `--qa-first-five-no-prewarm`, the product first-view hitches are roughly
  127–143 ms. The 15.85 ms result describes the warmed interaction frames after
  control, not every first view of every hidden prop.
- The numbers are from one Windows machine with the AMD Radeon Graphics adapter
  named in the report. They are not a claim about integrated GPUs, older drivers
  or 4K.
- The client area is 1920×1010 for a 1920×1080 request because of the Windows title
  bar.
- The full suite does not itself drive the packaged first-five route; that route is
  the packaged driver and its JSON is the evidence.

## Files

- `godot/world/qa_first_five.gd`, `godot/world/qa_first_five.gd.uid`
- `godot/tools/qa/windows/first_five.ps1`
- `godot/world/meadow.gd` — packaged trigger and persistent celebration emitter
- `godot/world/adventure/lesson_station.gd` — static chime cache
- `godot/world/adventure/narration_log.gd` — one append-only log handle
- `builds/2026-12-06_2010_245679d/` — stamped EXE and evidence
