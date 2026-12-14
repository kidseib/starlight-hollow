# 297 — where the ~19 s first-draw block goes

**Diagnosis only. No game code, no game value, no build, no sealed folder and no
zip was changed.** Branch `godot-development`, HEAD `59edf6e` at the start; this
piece adds one note, one QA run harness (`godot/tools/qa/windows/qa_297_run.ps1`)
and its output in `godot/build/qa/297/`.

**The one answer, measured, not inferred:** the wait is **inside the first drawn
frame**. The window is on screen at **~0.55 s**, the scene is built and ready at
**~4.1 s**, the scene's first `_process` runs at **~4.2 s**, and the game's first
presented frame arrives at **10.9–25.3 s**. Everything between 4.2 s and the
first frame is **one frame's draw**: 6.8–21.0 s of wall time and 13.2–43.3 CPU
seconds at about **two cores**. It is not before the window, and it is not scene
loading.

**No machine in this piece ever had the block as 19 s exactly.** My eleven
windowed runs read the block at **6.8–26.5 s** because they drew different
things or met different machine states. The record's ~19 s is the middle of my
range, which agrees with 296's finding that it is load-sensitive.

## 1. Method

Every run is the shipped **`godot/build/windows-11.59-final/StarlightHollow.exe`**
(the sealed 11.59 EXE, 211,072,920 B, sha256 `139d79cf…9b766015a1`) — not the dev
tree, so the numbers describe what a child runs. The only instrument inside the
game is the probe the build already ships, `world/qa_294_start.gd`, switched on
by `--qa-start294`. **No probe was added and no game file was touched.**

`godot/tools/qa/windows/qa_297_run.ps1` does four things for every run:

1. stamps **the arrival of every output line** in ms from process start
   (`<tag>.timeline.txt`) — this is the engine's own output with times, taken
   from outside the engine instead of with `--verbose`, so the shipped binary
   is not changed and no second variable enters;
2. records **the moment the process owns a window** (`window_ms`);
3. samples the game process's own **CPU seconds every ~20 ms** (`<tag>.cpu.csv`),
   so a long frame can be told apart from a wait on the driver;
4. records the **AMD driver cache** (files and bytes) and the **instantaneous
   Windows CPU load** before and after, and gives the game a throwaway
   `--data-root` so no run writes beside the seal.

`cpu_in_block` below is `cpu(first_frame_ms) − cpu(frame 1)` out of that CSV: the
CPU the game burned inside the first frame's draw. It is the sturdier number of
the two, because it counts work done rather than time waited.

**State beside every run, stated plainly.** The AMD `OglCache` held **27 files /
74,522,624 B before and after every one of the eleven runs** — not one byte
moved by an 18 s first draw. The Godot `user://shader_cache` under the throwaway
data root had **0 files** before and after every run. The instantaneous Windows
load read **8–43 %** across the runs; my CPU-percent column is **not reliable on
this machine** (most processes refuse their CPU counter, so it often prints
`0.0`), so I do not use it for attribution — I use the game's own CPU seconds,
and I never compare a run at 43 % load with one at 8 %.

## 2. The timeline, one run, stage by stage

`pack-win-r2`: windowed, 1920x1080, 20 % load before, AMD cache 27/74,522,624
before and after. Times are `Time.get_ticks_msec()` inside the engine, or arrival
times from outside where marked.

| stage | ms | what runs inside it |
|---|---|---|
| process start → first engine line | **81** | OS spawn, console |
| → window handle exists (**outside stamp**) | **566** | driver/context init; **boot splash is drawn from here** |
| → `OpenGL API 3.3.0 … AMD Radeon Graphics` printed | **1,461** | GL context, adapter selection |
| → first world print (`POND_RIM_BUILD`) | **3,100** | main scene load and the first ~1.6 s of `_ready` work |
| → `START294 begin … ready_ms=4097` (**end of `meadow._ready`**) | **4,132** | the rest of the world build, island, props, HUD, fonts, audio bus |
| → `START294 frame=1 ms=4175` | **4,175** | first `_process` of the game; nothing drawn yet |
| → `START294 first_frame_ms=23128` | **23,128** | **the first frame's draw: 18.95 s, 37.3 CPU-seconds, ~2 cores** |
| → `frame=2 ms=23134` | **23,134** | back to script: **3–14 ms a frame after that**, for the rest of the run |
| → control | **29,304** | the veil's own 2.3 s warm (`warmup_ms=2317`) |

**The biggest gap is `frame=1` → `first_frame` and nothing else is close.** The
next biggest gap is 1,461 → 3,100 ms (1.6 s, scene load and early `_ready`). The
two together are 20.6 s of the 23.1 s; the block is the first of them by a
factor of eleven.

**What runs inside the 18.95 s:** one draw of the whole world. No game script
runs — the next script frame arrives 6 ms after the draw ends. Inside the draw
the game is not idle: it burns 37.3 CPU-seconds, which is **1.97 cores busy for
18.95 s**, so this is worker work inside the GL driver and the renderer, not a
GPU wait and not a blocked sleep.

## 3. Every test, with its command and its number

Windowed runs are `--resolution 1920x1080 --audio-driver Dummy
--qa-no-focus-pause --qa-start294 --qa-out=build/qa/297/<tag>`. The harness call
is, for example:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_297_run.ps1 \
  -Tag pack-win-r2 -Out build/qa/297 \
  -Exe build/windows-11.59-final/StarlightHollow.exe -Size 1920x1080 \
  -GameArgs "--qa-start294 --qa-out=build/qa/297/pack-win-r2"
```

| # | test | switch / flag | first drawn frame | block (frame1 → first frame) | CPU in block | verdict |
|---|---|---|---|---|---|---|
| r1 | baseline | — | 22,119 | **18,039** | — | reference |
| r2 | baseline, CPU sampled | — | 23,128 | **19,031** | **37.3** | reference |
| r4 | HUD + 2D draws | `--qa-hide=hud,labels,sprites,emitters` | 24,151 | **20,007** | **39.2** | **no change** — 2D and HUD are not the block |
| r5 | box/sphere/plane meshes | `--qa-hide=primitives` | 21,022 | **16,772** | **32.9** | −2.3 s wall, −4.4 CPU-s |
| r6 | imported meshes | `--qa-hide=props` | 20,331 | **15,807** | **30.7** | −3.2 s wall, −6.6 CPU-s |
| r3 | both 3D groups | `--qa-hide=props,primitives` | 10,869 | **6,843** | **13.2** | **−12.2 s wall, −24.1 CPU-s (65 %)** |
| r8 | every draw group | `--qa-hide=props,primitives,hud,labels,sprites,emitters` | 11,024 | **6,868** | **13.2** | same as r3: 6.8 s **floor** survives all hiding |
| r9 | 853 Ogg voice clips | `STARLIGHT_QA_NO_VOICE=1` | 26,537 | **22,091** | **43.2** | **no help** (above baseline, at 39 % load) |
| r10 | world + mesh merges | `STARLIGHT_QA_NO_MERGE=1` | 25,293 | **21,048** | **41.3** | **no help** |
| r11 | start picture + veil | `STARLIGHT_QA_NO_START_PICTURE=1` + `STARLIGHT_QA_NO_HANDOVER_VEIL=1` | 26,609 | **22,108** | **43.3** | **no help**; log reads `START294 off stage=handover`, `VEIL282 off`, `warmup_ms=1` |
| r7 | window size | `--resolution 480x270` | 31,170 | **26,535** | **51.5** | **did not shrink** (run met 43 % load; weak evidence) |
| h1 | headless | `--headless`, same probe | **none — never drawn** | **no draw at all** | — | `ready_ms=2518`, frames at 2,540 / 2,541 / 2,541 / 2,548 / 2,556 / 2,562 |

Every `--qa-hide` run printed its own proof (`QA_HIDE ok=true groups=… nodes=2111`
/ `nodes=2163`), so no switch is quoted without having been in force.

**Census (`pack-win-r12-census`, `--qa-variants`):** the first view holds
**1,130 visible meshes** and **26 distinct material keys** —
`QA_VARIANTS keys=26 meshes=1130`. So the block is not 1,100 shader variants; it
is 1,130 meshes' worth of first use. 37.3 CPU-seconds over 1,130 meshes is about
**33 ms of CPU per visible mesh**, once.

**One trap I hit and repaired, said plainly.** The sealed EXE resolves a
relative `--qa-out=` against **its own folder**, not the caller's. So the probe's
`run-dt.csv` (one per run, 13 in all) landed inside
`godot/build/windows-11.59-final/build/qa/297/…` and the seal grew to **37 files**.
I moved my own 13 files to `godot/build/qa/297/probe-dt/` and re-checked: the seal
is back to **24 files**, `sha256sum -c SHA256SUMS` reads **23 of 23 OK**, and there
is **0** `.import` sidecar. No sealed file was changed. Use an absolute
`--qa-out` for the sealed EXE, or expect this.

**The `ERROR` lines in these logs are mine, not the game's.** Each windowed run
writes two `ERROR: Can't save PNG … start-picture.png / control.png` lines,
because I passed a `--qa-out` folder that did not exist yet and the probe saves
its stills before it makes the folder. The logs contain **no other `ERROR:` line**
and **no `SCRIPT ERROR`**. The headless run has none at all.

## 4. What this rules out

- **Loading is not the block.** Headless builds the same world in **2,518 ms**
  and never pays a frame. Windowed is ready at **4,132 ms**. So it is not scene
  load, not resource load, not disk, and not the 853 voice clips (r9).
- **The window is not late.** It exists at **489–598 ms** in every one of the
  eleven windowed runs, and the boot splash is drawn from then on. Nothing waits
  for the window.
- **The 2D layer, HUD, labels, sprites and particles are not the block** (r4,
  +0.9 s at the same content, CPU 39.2 against 37.3).
- **The start picture and the handover veil are not the block.** They run at
  `_begin_play`, *after* the first frame; with both switched off the warm is
  **1 ms** and the first frame is unchanged (22,108). This answers the suspicion
  in the brief directly: the picture and the veil cannot own a wait that ends
  before they start.
- **The mesh merge is not the block.** Turning it off (`NO_MERGE`) leaves the
  block at 21,048 ms / 41.3 CPU-s. Whatever the merge buys, it is not this.
- **It is not a fixed wait.** The CPU-seconds move with the work (37.3 → 13.2
  when the 3D content is hidden), so it is work, not a timer, and not vsync.

## 5. What this rules in

- **The block is the first frame's 3D draw.** Hiding the world's meshes removes
  **24.1 of 37.3 CPU-seconds (65 %)** and **12.2 s of 18.9 s** of the wait. The
  cost follows what the first frame draws.
- **The work is on the CPU, in about two threads.** 1.93–1.97 cores busy for the
  whole block, in the game process. A pure GPU wait cannot produce that; the GL
  driver's worker threads can, and they are counted here inside the process.
- **It does not amortise across launches.** The AMD driver cache did not gain a
  byte in any of the eleven runs, while 37 CPU-seconds of draw work went by. So
  either the driver is not keeping what it built, or what it builds is not what
  a shader cache holds. **This is the one thing in the brief that I cannot settle
  with the tools in this repo:** I have no driver-level profiler in this piece.
- **The hiding is superlinear, and that is a clue I could not follow.** Hiding
  only the primitives saves 2.3 s; only the props, 3.2 s; both, 12.2 s. So the
  cost is not a sum over meshes — there is a threshold, and the same 33 ms a
  mesh is paid while any large part of the world is in the first draw.

**What survives every hiding: 6,868 ms / 13.2 CPU-seconds,** with all six draw
groups hidden and 2,163 nodes switched off. I did **not** attribute that floor.
It is not the draw groups; it is what is left with them gone (terrain, water,
sky, and the renderer's own first-frame setup). Anyone who promises the whole
~19 s has to explain this 6.8 s first.

## 6. The one thing I would fix first

**Cut the number of distinct things the opening frame draws — not the thing it
waits for.** The measured share that a smaller first draw can reach is
**12.2 s of the 18.9 s block (65 %)**, and the superlinear hiding says the first
useful slice is smaller than a straight proportion. My estimate: a first slice
that removes the props' own share and collapses repeated props into the existing
static merge is worth **3–6 s of the ~19 s**, and the whole 12.2 s only if the
opening frame's draw set really is small at the end.

**The cheaper-looking options are all measured and none works:** fewer voices
(+3.1 s, i.e. worse), merge off (+2.0 s), veil and start picture off (−0.9 s,
noise). **I applied no fix in this piece, as the brief says.**

## 7. What this piece did not measure

- The cause of the 6.8 s floor. No tool here can see inside the driver's first
  frame, and I did not install one.
- Whether a driver-level GPU trace (AMD Radeon GPU Profiler, RenderDoc) would
  show program creation, buffer upload or state validation. **This is the next
  measurement to take**, and it is the one that decides between "compile less"
  and "upload less".
- Any first-draw figure at a second window size that matters: the 480x270 run
  met 43 % load and got **slower**, which neither supports nor refutes fill-rate.
- A cold-cache comparison. There was no cold cache to make: the AMD cache never
  changed across eleven runs. **No run in this note compares cold with warm.**
- Anything about gameplay, frame rate after the first frame, pad, touch, voice,
  or a child's experience. The game was told to enter and quit; it was not played.

## 8. Reproduce

```text
cd godot
# one baseline, one windowed, one pass of the clock. Use an ABSOLUTE --qa-out for
# the sealed EXE: it resolves a relative path against its own folder.
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_297_run.ps1 \
  -Tag my-run -Out build/qa/297 -Exe build/windows-11.59-final/StarlightHollow.exe \
  -Size 1920x1080 -GameArgs "--qa-start294 --qa-out=$TEMP/297probe"
# headless, no frame at all:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_297_run.ps1 \
  -Tag my-head -Out build/qa/297 -Exe build/windows-11.59-final/StarlightHollow.exe \
  -Headless -GameArgs "--qa-start294"
```

Everything this piece measured is in `godot/build/qa/297/`: `<tag>.timeline.txt`
(line arrivals), `<tag>.cpu.csv` (CPU seconds and memory every ~20 ms),
`<tag>.log` (the run's output) and `<tag>.summary.txt` (one line per run).

**Nothing was changed to make any of this true.** No gameplay, no value, no
ceiling, no build, no seal. The fix is piece 298's decision, with this note as
its starting number.
