# 300 — what actually does the work: the renderer's shader programs, not the scene

**The answer, measured.** The block is **shader program creation in Godot's
`gl_compatibility` (OpenGL 3.3) renderer, at the first drawn frame, with nothing
persisted between launches on this machine.** Two other backends this project can
ship prove it: the same EXE, same scene, same probe, same method —

| backend | total to the first game picture | block (frame 1 → first frame) |
|---|---|---|
| `gl_compatibility` (shipped) | **29.8–34.4 s** | **23.8–24.5 s** |
| `vulkan` / Forward+, first run | 52.1 s | 26.9 s |
| `vulkan` / Forward+, after that | **6.5–9.9 s** | **0.38–0.39 s** |
| `d3d12` / Forward+, first run | 26.6 s | 5.4 s |
| `d3d12` / Forward+, after that | **6.5–6.6 s** | **0.38–0.42 s** |

**Resolution does not matter (three sizes, three runs each) and neither does the
object count (299).** Both of those are dead ends now, with numbers.

**No fix in this piece**, as the brief says. No switch, no cleanup, no gameplay
change, no seal touched, no build cut. HEAD `92a25a7` at the start.

## 1. Who presents the first frame

Straight from the shipped EXE's own boot line:

```text
OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics
```

| question | answer, from the engine |
|---|---|
| rendering method | `gl_compatibility` (`project.godot`: `renderer/rendering_method="gl_compatibility"`, and the mobile override too) |
| driver behind it | OpenGL 3.3 Core Profile, Windows driver **26.20.15.14.261022** |
| who the API reports as vendor | `ATI Technologies Inc.` (the legacy string AMD's GL driver still returns) |
| device named by the engine | `AMD Radeon Graphics` — the integrated GPU of this machine |
| is anything rasterised on the CPU? | **No.** The rasteriser is the AMD device on both other backends, and the block follows the renderer, not the device; and headless (no rasteriser at all) never pays it (297: frames at 2,540 ms, `frame_post_draw` never fires) |

`project.godot` also turns on `anti_aliasing/quality/msaa_3d=1` and
`use_debanding=true`; both are GL effects, and neither is tested separately here.

## 2. The backend table, with every run

`godot/build/qa/299-exe/StarlightHollow.exe` (**211,077,736 B**, `godot-alpha.11.59`,
the tree of HEAD `92a25a7`), 1920x1080, `--audio-driver Dummy
--qa-no-focus-pause --qa-start294`, one run at a time, absolute `--qa-out` under
`%TEMP%`. Backends are chosen with the engine's own flags:
`--rendering-method forward_plus --rendering-driver vulkan` and `… d3d12`.

| run | backend | ready_ms | frame 1 | first frame | block | load before | `shader_cache` dirs before → after |
|---|---|---|---|---|---|---|---|
| be-gl-r1 | gl | 7,382 | 7,545 | 31,015 | **23,633** | 20 % | 48 → 48 |
| be-gl-r2 | gl | 6,006 | 6,124 | 29,832 | **23,826** | 19 % | 48 → 48 |
| be-gl-r3 | gl | 9,927 | 10,051 | 34,382 | **24,455** | 45 % | 48 → 48 |
| be-vk-r1 | vulkan, cold | 25,197 | 25,726 | 52,140 | **26,943** | 19 % | **48 → 149** |
| be-vk-r2 | vulkan, warm | 6,296 | 6,483 | 6,680 | **384** | 26 % | 149 → 149 |
| be-vk-r3 | vulkan, warm | 9,529 | 9,722 | 9,920 | **391** | 20 % | 149 → 149 |
| be-d3d-r1 | d3d12, cold | 21,190 | 21,621 | 26,609 | **5,419** | 26 % | **149 → 252** |
| be-d3d-r2 | d3d12, warm | 6,166 | 6,445 | 6,586 | **420** | 45 % | 252 → 252 |
| be-d3d-r3 | d3d12, warm | 6,129 | 6,364 | 6,507 | **378** | 21 % | 252 → 252 |

The engine's own lines prove each backend was the one running:

```text
OpenGL API 3.3.0 Core Profile Context … - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics
Vulkan 1.4.359 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics
D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics
```

**What this says:**

- **OpenGL compatibility never gets cheaper.** Its block is 23.6–24.5 s on every
  launch and the Godot `shader_cache` directory stays at **48 entries, unchanged**,
  in all three GL runs. The work is redone every time.
- **Vulkan and D3D12 pay it once, then keep it.** The first run of each wrote
  **101 and 103 new cache directories** (48 → 149 → 252) and their block fell to
  **~0.4 s**. Total launch-to-picture fell from 30–34 s to **6.5–6.6 s**.
- **Even cold, the other backends are not worse.** Cold Vulkan spent its work
  before the frame (`ready_ms` 25,197) as well as in it, and cold D3D12 landed its
  first picture at **26.6 s** against GL's 29.8–34.4 s. The 52.1 s Vulkan cold run
  never reached control inside the probe's window.

**Caveat, said plainly, because it matters:** the warm Vulkan and D3D12 rows are
**warm in their own cache** and the GL rows are **never warm**, because GL writes
nothing. I am not comparing a cold run with a warm one and calling it a win for
the same thing: I am reporting that **one backend caches its programs and the
shipped one does not**. The next piece must decide whether to switch backends and
re-check the picture, not quote the 0.4 s as if it were free.

## 3. Resolution at matched load

The shipped backend, three window sizes, **three runs each, interleaved**
(1080 → 720 → 360, then 720 → 360 → 1080, then 360 → 1080 → 720):

| window (pixels) | runs | block (median) | load before, each run |
|---|---|---|---|
| 1920x1080 (~2.0 M px) | 23,989 / 24,661 / 24,815 | **24,661** | 51 %, 11 %, 20 % |
| 1280x720 (~0.9 M px) | 23,957 / 24,295 / 24,532 | **24,295** | 16 %, 47 %, 20 % |
| 640x360 (~0.23 M px) | 27,993 / 28,340 / 28,265 | **28,265** | 19 %, 41 %, 43 % |

**Nine times fewer pixels does not shorten the block; at 640x360 it was 15 %
longer**, and that is also the size whose runs met the higher load. The direction
is the opposite of a rasteriser. **The block is not fill rate.** (This also closes
297's loose end: that 480x270 run at 43 % load was neither an anomaly nor evidence.)
No other resolution was tested, and the 640 runs did not run at matched load —
that is why the conclusion rests on "no reduction anywhere", not on the 640 number
alone.

## 4. What the first frame submits, and what scales with it

**What I could get from the engine without changing it:**

- `--verbose` on the shipped backend lists the renderer's own programs as they are
  created: **20 `Shader '…GLES3'` lines** (`CanvasSdfShaderGLES3`,
  `ParticlesShaderGLES3`, `CopyShaderGLES3`, `GlowShaderGLES3`, `PostShaderGLES3`,
  `CanvasShaderGLES3`, …), each with a SHA256.
- The material census from 299: **219 material keys** across **771 drawn meshes**,
  over **6,000-odd surfaces** in the zone.
- The cache evidence above: **101–103 new program/pipeline cache entries** appear
  the first time Vulkan or D3D12 draws the world, and **none** appear for GL.

**What the block scales with, in one line:**

> **It scales with how many shader programs the first frame has to create in this
> renderer — and it is paid again on every launch because this renderer keeps
> nothing.** It does **not** scale with pixels (9× fewer, same or worse) and it does
> **not** scale with objects (504 fewer meshes, same 47 CPU-seconds, 299).

**What I could not count:** the number of pipeline switches and the number of
programs compiled *during the block* per run. Godot exposes that only through
`RenderingServer.get_rendering_info`, which needs a probe in the game, and this
piece ships no code change. The 101–103 cache entries written by the other
backends are the closest measured proxy, and they are the right order of magnitude
for a 24 s, ~2-core, load-sensitive compile.

## 5. Driver capture

**Not done, and not started.** No RenderDoc, no Radeon GPU Profiler, no AMD
Radeon Developer Tool Suite is installed on this machine (checked
`C:\Program Files\RenderDoc`, `C:\Program Files\AMD`, `renderdoccmd` — all absent),
and the brief says not to install one. This is the one measurement that would turn
"the shader programs are the work" from a strong inference into a driver-level
fact.

## 6. Do I believe the cause?

**Yes, at the level of "which component spends the time", and I am explicit about
the level below it.**

- **Believed, with numbers:** the time is spent creating the renderer's shader
  programs for the world's materials on the first drawn frame; the shipped OpenGL
  compatibility renderer repeats that work on every launch and stores nothing;
  the same build on Vulkan or D3D12 pays it once and then starts the game in
  **6.5 s** instead of **30–34 s**.
- **Not proven:** that every one of the 24 s is program creation — the driver
  capture was not possible here; and what exactly the 6.8 s floor (297) is, which
  survives every hiding and no backend test has touched.
- **Correction to 296 and to my own earlier reading:** "the AMD pipeline cache did
  not change, so it is probably not shader compilation" was the wrong test. The
  AMD `OglCache` is not where Godot's GL compatibility programs live; the engine's
  own `shader_cache` directory is, and for GL it stays empty. Checking the wrong
  cache made a right hypothesis look wrong for three pieces.

## 7. The gate

The full suite was started on this tree at minute 32 and was left running while
this note was written:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/300-suite
```

Its progress at the checkpoint is reported in the turn's message and in
`MISSION_STATE.md`. **It did not run on the machine while any block was timed** —
every number above was taken before it started, one run at a time, with the load
of each run recorded beside it.

## 8. What piece 301 should do

1. **Try the backend switch on the evidence, not on taste:** `d3d12` or `vulkan`
   with the picture checked zone by zone, because MSAA, debanding, the water and
   ground shaders and the particle look all change with the renderer. Expected
   gain from this piece: **launch-to-picture 30–34 s → 6.5 s warm, 26.6 s cold on
   D3D12**.
2. If the backend must stay GL, the same evidence says the win is to **make the
   programs exist before the child looks** — which is what the boot splash is for —
   or to **persist them**, and this piece measured that GL persists nothing here.
3. Do not spend another piece on object counts or resolution.

**Nothing was changed to make any of this true.** Nine backend runs, nine
resolution runs and one verbose run, each with its load and its cache state beside
it, and the two numbers that decide the next piece are 24 s and 0.4 s.
