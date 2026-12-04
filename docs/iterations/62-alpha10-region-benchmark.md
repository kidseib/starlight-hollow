# Alpha 10 — Per-region performance tour

`godot/tools/qa/qa_region_tour.gd` measures the game the way a child plays it:
every one of the seven regions is entered through the real travel path, the
player **walks** for six seconds while the view sweeps, and then stands at the
region's busiest landmark and orbits it. A finale pass runs at the Hollow. Each
pass writes frame pacing, draw calls, primitives, video memory and process
memory to JSON.

This replaces the single 15-second idle measurement used for Alpha 10.0, which
could only describe the opening view.

## Running it

```bash
GODOT=$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe
"$GODOT" --path godot --audio-driver Dummy \
  --script res://tools/qa/qa_region_tour.gd -- \
  godot/build/qa/tour-final-1920x1080 --size=1920x1080
```

`--size=` is required: this Godot build ignores `--resolution` under the console
runner, and a tour that silently renders at 1920x1010 while claiming 720p is
worthless. The script sets the window, verifies it, and fails a check if the
window is not the requested size.

Useful flags: `--size=WxH`. The report lands in the given directory as
`region-tour-WxH.json`; a summary is printed as `QA qa_region_tour:` lines.

## Method, and what makes the numbers trustworthy

- **Real window, real GPU.** The tour refuses to be a headless benchmark; the
  window must be visible and the adapter is recorded in the report.
- **Frame deltas are wall-clock**, so they include the vsync wait a player feels.
  p50/p95/p99 plus best/worst and hitch counts (>100 ms, >250 ms) are recorded.
- **A discarded 3-second warm-up pass** runs before the first region: pipeline
  compilation and GPU clock ramp would otherwise be counted as gameplay.
- **Walking is real input.** `W` is injected through the same path a keyboard
  uses; the view is swept by mouse deltas so streaming and culling are exercised.
  The lane is probed first — twelve candidate ring points, each walked for 0.45 s
  — so a pass can never measure a player wedged against a hedge.
- **Crowded views are deterministic.** Eight fixed angles around the landmark are
  tried; the first one with ground contact and clear line of sight is used. A
  "crowded" frame that is actually facing empty grass measures nothing.
- **Auto-pause is undone** with the shared `_ensure_playing()` helper, because a
  windowed run loses focus to the console.
- **Process memory is read from the OS** (`WorkingSet64` on Windows) at the end of
  each pass: `Performance.MEMORY_STATIC` reports 0 in an exported player.

## Results — 1920x1080, AMD Radeon Graphics (integrated, windowed)

15 passes, 0 unreached, 0 failures, 191 s. `p1` is the 99th-percentile frame
expressed as FPS, which is the honest floor; `fps mean` is the average.

| Region | Pass | FPS mean | FPS p1 | ms p95 | ms p99 | draws mean/max | VRAM |
|---|---|---|---|---|---|---|---|
| Meadow | walk | 91.2 | 68.6 | 13.8 | 14.6 | 89 / 284 | 127 MB |
| Meadow | crowded | 73.0 | 60.7 | 15.3 | 16.5 | 544 / 544 | 127 MB |
| Grove | walk | 72.6 | 54.8 | 16.2 | 18.3 | 474 / 655 | 141 MB |
| Grove | crowded | 73.4 | 59.6 | 15.5 | 16.8 | 790 / 799 | 141 MB |
| Falls | walk | 94.1 | 67.7 | 13.5 | 14.8 | 229 / 360 | 154 MB |
| Falls | crowded | 73.4 | 56.1 | 15.7 | 17.8 | **879 / 881** | 154 MB |
| Peaks | walk | 95.0 | 64.9 | 13.8 | 15.4 | 227 / 333 | 150 MB |
| Peaks | crowded | 88.3 | 70.7 | 13.4 | 14.1 | 389 / 389 | 150 MB |
| Words | walk | 96.6 | 70.7 | 12.7 | 14.2 | 252 / 473 | 162 MB |
| Words | crowded | 88.8 | 71.0 | 13.3 | 14.1 | 375 / 379 | 162 MB |
| Cove | walk | 101.1 | 74.1 | 12.5 | 13.5 | 167 / 292 | 157 MB |
| Cove | crowded | 77.1 | 62.4 | 15.0 | 16.0 | 676 / 676 | 157 MB |
| Hollow | walk | 86.8 | 60.8 | 14.6 | 16.5 | 137 / 346 | 163 MB |
| Hollow | crowded | **71.7** | 54.7 | 16.7 | 18.3 | 751 / 751 | 163 MB |
| Hollow | finale | 74.6 | 56.3 | 16.2 | 17.8 | 320 / 320 | 163 MB |

## Results — 1280x720

15 passes, 0 unreached, 0 failures, 188 s.

| Region | Pass | FPS mean | FPS p1 | ms p95 | ms p99 | draws mean/max | VRAM |
|---|---|---|---|---|---|---|---|
| Meadow | walk | 115.4 | 79.4 | 11.7 | 12.6 | 76 / 249 | 100 MB |
| Meadow | crowded | 93.1 | 71.9 | 13.0 | 13.9 | 553 / 553 | 100 MB |
| Grove | walk | 93.9 | 66.4 | 13.3 | 15.1 | 461 / 627 | 114 MB |
| Grove | crowded | 87.6 | 61.4 | 14.2 | 16.3 | 788 / 797 | 114 MB |
| Falls | walk | 108.3 | 67.0 | 12.7 | 14.9 | 214 / 347 | 127 MB |
| Falls | crowded | 84.1 | 58.3 | 15.0 | 17.2 | **883 / 885** | 127 MB |
| Peaks | walk | 113.5 | 73.7 | 12.1 | 13.6 | 207 / 310 | 123 MB |
| Peaks | crowded | 103.2 | 74.7 | 12.2 | 13.4 | 409 / 409 | 123 MB |
| Words | walk | 109.2 | 78.9 | 11.7 | 12.7 | 289 / 454 | 135 MB |
| Words | crowded | 104.8 | 73.2 | 12.3 | 13.7 | 379 / 383 | 135 MB |
| Cove | walk | 113.1 | 75.0 | 11.6 | 13.3 | 196 / 321 | 130 MB |
| Cove | crowded | 91.0 | 64.0 | 13.8 | 15.6 | 674 / 674 | 130 MB |
| Hollow | walk | 112.4 | 78.9 | 11.6 | 12.7 | 135 / 283 | 133 MB |
| Hollow | crowded | 96.2 | 68.6 | 13.4 | 14.6 | 751 / 751 | 133 MB |
| Hollow | finale | 103.8 | 72.9 | 12.5 | 13.7 | 319 / 319 | 133 MB |

## What the numbers say

1. **60 FPS holds everywhere at 1080p, with margin.** The slowest measured mean
   is 71.7 FPS (Hollow crowded) and the worst p99 in the whole tour is 18.3 ms.
   No region dips below 54.7 FPS at the 1-in-100 frame.
2. **The Falls landmark is draw-call bound, not fill bound.** Its crowded view
   costs the same ~880 draw calls at both resolutions and gains only 15 % going
   from 1080p to 720p (73.4 → 84.1 FPS). Halving the pixels should have gained
   far more. This view is the clearest optimisation target: it is dense, the
   second-heaviest in the game, and resolution scaling barely touches it.
3. **The Hollow's crowded view is the heaviest at 1080p** (751 draws, 71.7 FPS
   mean). It is also resolution-sensitive (96.2 FPS at 720p), so it is fill and
   shading as much as geometry.
4. **One first-visit hitch remains.** The Grove walk shows a single 152–162 ms
   frame in both runs, the only hitch over 100 ms outside the discarded warm-up.
   That is pipeline/shader compilation on the first unique materials in that
   island, and it lands during play.
5. **Memory is bounded.** Process working set grows from 623 MB to ~770 MB as the
   seven islands are loaded and freed, then stays there (Hollow 768 MB, finale
   768 MB). VRAM tracks the same way, 127 → 163 MB. No monotonic leak was seen
   across 14 island loads, but the tour only makes one pass, so this is a bound
   rather than a soak test.

## Honest limits

- One machine, one integrated GPU, windowed at the desktop's client size.
- Input is injected through the engine, not a human — this measures rendering and
  simulation, not play feel.
- Audio was disabled (`--audio-driver Dummy`), so audio work is not represented.
- Working set includes shared pages and the editor/console runner all-in; an
  exported package's private bytes will differ.
- Nothing here says a child enjoys the game. That needs playtesting.
