# Iteration 85 — fail-closed packaged first-five proof and the product first-view warmup

**Date:** 6 December 2026  
**Branch:** `godot-development`  
**Code:** `fa21831` (route and product fixes), `245679d` (benchmark pacing and input warmup), `e010c53` (fail-closed route, real walking, save application, product warmup)  
**Build stamp:** `builds/2026-12-06_2025_e010c53/`  
**Tag:** none new; `godot-alpha.11.0`–`11.3` remain at `c4a263e` / `f7dbaf1` / `fea35f6` / `00a640e`.

## What this proves

The exported Windows executable was driven through the complete first-five route,
not a direct lesson call and not a headless shortcut. The route starts at the title
screen, clicks the real Play button, waits for the cold open to hand over control,
then uses the ordinary movement and zap inputs to walk the real Meadow path:

1. title → real Play click → cold open → control;
2. cold open (two lines and two cues);
3. Mossy vines and the Leafwhisk;
4. walking to the floating trail sunbeam;
5. golden bud and the Grove arch;
6. **walking onto the Meadow physical lesson's answer stones**, carrying and placing;
7. the solved lesson's replay ring and a practice round solved the same way;
8. a real disk save, applied to the live game, then rebuilt and checked.

The stamped EXE reports:

```text
route_complete=True checks=46 failures=0 soft_locks=0
cold_open_lines=opening-cold-open-ahem,opening-cold-open-sunbeams
cold_open_cues=snore,leaf
lesson: meadow-color first=True practice=True replay=True reward_unchanged=True
save_loaded=True reload_solved=True
input: turns=70 pitch=16 look_fallbacks=0 move_fallbacks=0
frames=5461 seconds=38.974
fps_mean=140.1 frame_ms_mean=7.14 median=6.94 p95=10.61 p99=11.23 max=14.15
performance_pass=True
```

The measured interaction slice has **195 mean / 1,044 max draw calls**, **9.16 ms
mean process** and **4.02 ms mean physics**. The explicit save/reload transition is
**47 ms** (`reload_transition_ms`) and is excluded from the interaction frames.

## Fail-closed route changes

The earlier route could still pass while a signal was doing work that looked like a
real input, and it did not apply the on-disk save to the live game before rebuilding.
Those gaps were real and are now fixed in the product/tooling:

- Play is a **real mouse click** on the title button. If the button is not present,
  the route fails instead of waking play through a signal.
- Walking is real injected input; there are no movement fallback calls. The route
  rejects any **look or move fallback** and reports both counters.
- Both answer stones are reached by **walking**, not by setting an answer state.
- The reload path loads the save file, assigns the restored progress to the live
  game (`game.progress = loaded`) and to the HUD (`game.hud.save = loaded`) before
  `_travel` rebuilds the island. The old code could rebuild without applying it.
- Every check has its own named result in `check_results`; the Windows driver
  rejects fewer than **46** results, any failed check, any soft lock, any fallback,
  a missing loaded save, or a missed frame goal. A process crash cannot be read as a
  pass because the driver requires the report and the process exit code is checked.
- The report path is read from the actual `$dataRoot/first_five.json`; the old
  `data/logs/` lookup could report a false missing report.

## Root causes and fixes

The earlier 130–150 ms stalls were not measurement noise or a generic “first frame”
problem. Product paths were doing expensive work at the exact moment the child
succeeded, and the first view of hidden props had never been drawn:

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
4. **First view of hidden props.** The Grove arch, celebration and first caption
   had never been rendered before the child reached them. `meadow.gd` now performs
   a covered warmup after the cold open and before control: it shows hidden Node3D
   props, warms the celebration and zap flash, measures the caption, restores the
   exact hidden/visible state and player camera, and removes the plain dark veil.
   The cold open has already finished, so its camera handoff is not disturbed. This
   is a **product** path, not a QA-only warmup.
5. **First sampled input/VSync handoff.** VSync and the real input path are warmed
   before sampling; this cannot land on the first measured gameplay frame.

## Verification

| Check | Result |
|---|---|
| Full headless suite (`build/qa/alpha11.6-first-five-audit1.out`) | **PASS — 34 scripts, 0 failures** on the final tree, exit 0 |
| Packaged route (`builds/2026-12-06_2025_e010c53/SMOKE.txt`) | **PASS — 46 checks, 0 failures, 0 soft locks**, exit 0 |
| Packaged frame slice, `-NoPrewarm` (`first_five_summary.txt`, `benchmark.json`) | **PASS — 5,461 frames / 38.974 s, 140.1 fps mean, 7.14 ms mean, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7 fps)**; 195 mean / 1,044 max draws |
| Save/reload | **PASS — save loaded=True, reload solved=True**; the loaded progress is applied to the live game; transition 47 ms reported separately |
| Cold open | **PASS — 2 lines, 2 cues** |
| Physical lesson and replay | **PASS — both answer stones reached on foot; first solve, practice and replay; reward counts unchanged** |
| Input | **PASS — 70 turns / 16 pitch, 0 look / 0 move fallbacks** |

The no-prewarm packaged run is the final proof: it disables the QA route's extra
visual warmup, so the first-view result depends on the product warmup. The route
still uses a benchmark-only **input** warmup before sampling; it does not skip
gameplay, and the counter reports every injected turn and pitch.

No native campaign was rerun for this slice, so the campaign result remains the
previous `108/0` checkpoint rather than new evidence.

## Build identity

- `builds/2026-12-06_2025_e010c53/StarlightHollow.exe`
- **212,182,264 bytes**
- SHA-256 `5ad422c61661b38a658ecad6b5ad9de96fb567bafe38ce55e3c6864c79418a30`
- `godot-alpha.11.3`, BUILD timestamp 2026-12-06 20:46 UTC
- The folder contains `README.md`, `BUILD.txt`, `SHA256.txt`, `SMOKE.txt`,
  `benchmark.json`, `first_five.json` and `first_five_summary.txt`. It is stamped
  and must not be overwritten.

## Honest limits

- This is automated software evidence. No human, child, controller, touch,
  classroom or broad-hardware validation was done, and no person listened to the
  audio.
- The product warmup is a real first-run cost hidden behind a plain dark veil. It
  has not had a human visual review for how the pause feels; the route proves that
  the cold open, control, cues and frame budget survive it, not that a person finds
  it pleasant.
- The numbers are from one Windows machine with the AMD Radeon Graphics adapter
  named in the report. They are not a claim about integrated GPUs, older drivers,
  4K, or every first view in the later game.
- The client area is 1920×1010 for a 1920×1080 request because of the Windows title
  bar.
- The full suite does not itself drive the packaged first-five route; that route is
  the packaged driver and its JSON is the evidence.
- The `builds/` tree is not committed (the repository's existing policy); the
  stamped folder is a local artifact even though its source commit is on the
  branch.

## Files

- `godot/world/qa_first_five.gd`, `godot/world/qa_first_five.gd.uid`
- `godot/tools/qa/windows/first_five.ps1`
- `godot/world/meadow.gd` — packaged trigger, product warmup, persistent celebration
- `godot/world/adventure/lesson_station.gd` — static chime cache
- `godot/world/adventure/narration_log.gd` — one append-only log handle
- `builds/2026-12-06_2025_e010c53/` — stamped EXE and evidence
