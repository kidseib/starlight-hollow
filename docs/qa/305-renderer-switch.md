# 305 — the renderer switch, tried under the gate and put back

14 December 2026, `godot-development`, start HEAD `2acf55d`, tree clean. The
switch was made on `b240d7e`, the suite ran on that commit, and the switch was
reverted in `43c0ecb`. `godot/project.godot` is now byte-for-byte the file at
`2acf55d` (`git diff 2acf55d -- godot/project.godot` prints nothing).

## 1. The value piece 304 wrote down does not switch the backend

Three short windowed boots of the same tree, each 90 frames, same engine:

| `project.godot` | engine's own first line | ERROR lines |
|---|---|---|
| `renderer/rendering_method="d3d12"` (304 §6, as written) | `Vulkan 1.4.359 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | 1 |
| `renderer/rendering_method="forward_plus"` | `Vulkan 1.4.359 - Forward+` | 0 |
| `forward_plus` + `rendering_device/driver.windows="d3d12"` | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | 0 |

The line the first form prints, every launch:

```
ERROR: Cannot instantiate RenderingDevice-based renderer with renderer type 'd3d12'. Defaulting to Forward+ renderer.
   at: RendererCompositorRD (servers/rendering/renderer_rd/renderer_compositor_rd.cpp:385)
```

`d3d12` is a driver name, not a renderer method name. So the literal edit cannot
meet the smoke gate (0 ERROR) and does not reach D3D12 at all — it lands on
Vulkan. The third form is the only one that starts the backend 304's nine stills
were shot on, so that is the form that was tried. The diff on
`godot/project.godot` was **3 insertions, 2 deletions, one file**: the two method
lines and one driver line. Nothing else in the file moved.

```text
[rendering]
renderer/rendering_method="forward_plus"
renderer/rendering_method.mobile="forward_plus"
rendering_device/driver.windows="d3d12"
```

## 2. Smoke on the switched tree (`b240d7e`)

**Plain windowed boot**, no probe, 900 frames, 1920x1080:

```
Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy \
  --qa-no-focus-pause --resolution 1920x1080 --quit-after 900
# D3D12 12_0 - Forward+ ; exit 0 ; ERROR=0 ; SCRIPT ERROR=0
# world built and running: GROUP265 zone=falls, STORY_NIGHT zone=falls
```

**Stills run**, the same probe the seal uses, outputs in temp:

```
Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy \
  --qa-no-focus-pause --resolution 1920x1080 --qa-build-170 \
  --qa-out=$TEMP/305smoke --data-root=$TEMP/305smoke
```

- `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.59 renderer=forward_plus adapter=AMD Radeon Graphics window=(1920, 1050)`
- `BUILD170_EXPORT ok=true checks=38 failures=0`, **nine stills**.
- 0 `ERROR` lines; **12 `SCRIPT ERROR` lines**, all the same one, and **not from
  the game**:

```
SCRIPT ERROR: Invalid call. Nonexistent function 'surface_get_format' in base 'CylinderMesh'.
   at: _variant_key (res://world/qa_draw_groups.gd:79)
```

That is a bug in the QA probe file `world/qa_draw_groups.gd`, recorded as 12
lines on the shipped backend in piece 290 too. It is not new, not backend-specific
and not in the suite. It was not fixed here (out of scope).

**First playable picture:** `170-06-meadow-arrival.png` opened at 960 px — the
child on the meadow path, the Star Tree, the stalls, the friends and the warm
lamps, under the dusk sky. The picture is the arrival beat, not a loading screen.

## 3. Suite on the switched tree: red

`godot/build/qa/305-suite/suite-summary.txt`, the runner's own file:

```
suite run 2026-12-14 20:49:28 UTC
commit=b240d7e9e79f253675e5dd8d152a8a9809603b7e
tree=clean
entries=72
pass-lines=3268
fail-lines=9
exit=1
verdict=SUITE FAILED: 1 script(s)
```

Copy under `godot/build/qa/305-suite/suite-summary.txt`; nothing partial is
reported as a result.

## 4. The nine failures, every one with a verdict

All nine are in **`art_style`** (9 failures, exit 1). `art_style` reads each
zone's live `Environment` and compares it against the shared look constants.

| Check (× count) | What it asserts | What happened | Verdict |
|---|---|---|---|
| "uses the shared exposure baseline" ×7 (meadow, grove, falls, peaks, words, cove, hollow) | `tonemap_exposure == RenderStyle.EXPOSURE` (**0.86**) | the Forward+ branch writes `FP_EXPOSURE` (**0.96**) — 304's own second grade | **check wrong**: it encodes one of two grades |
| "keeps fog light" ×2 (falls, words) | `fog_density <= 0.0010` | the Forward+ branch multiplies island fog by `FP_FOG_SCALE` (**1.9**) to hold the light shaft and hill fog | **check wrong as a single-grade pin — but its ceiling is a look limit, not a bug** |

So: **no real bug and no unknown.** Both causes are the second grade 304 added on
purpose, and the two failures have different weight:

- The exposure check should ask the style module for the value it applied
  (`RenderStyle.exposure_for()`), not compare against the one constant. That is
  the smallest fix and it does not loosen anything — it makes the check exact for
  either backend.
- The fog ceiling (`<= 0.0010`) is not a stale pin. It is the "fog stays light"
  look limit, written for the GL number. Raising it to cover ×1.9 is a **look
  decision for the owner**, so I did not touch it. On Forward+ the air is
  deliberately thicker; whether that is acceptable is exactly the question 302
  left open about the new backend's night.

None of this was "fixed" here: piece 305's rule was that a red suite takes the
switch back out, and it did.

## 5. What the next piece needs

Either

1. make `art_style` grade-aware (exposure from `RenderStyle.exposure_for()`), and
   decide the fog ceiling as a look question — then try the switch again and re-run
   the suite; or
2. thin the Forward+ fog until it passes `<= 0.0010`, re-shoot the nine stills on
   D3D12, and judge the shaft and hill fog again.

Either way the switch stays out until a full suite is 72 of 72 at exit 0.

## 6. The shipped backend, unchanged and still in place

`gl_compatibility`, the backend the art was authored against and the one 303
proved green. Its measured numbers, from 296/300/301/302/304, not re-measured
here: launch to first picture **29.8–34.4 s**, first-draw block about **24–26 s**
on every launch, because this backend stores no shader programs. The faster
backends (D3D12 warm block 390–439 ms, Vulkan 383–512 ms) stay documented
fallbacks until their suite is green.

## 7. What was not touched

The cinematic cover in the first 3 s, the wind puff, the stall work, the aim ray,
any material, any environment value, any ceiling, any check, any seal. No build
was cut. The only game file that changed in this piece is `godot/project.godot`,
and it was changed back.
