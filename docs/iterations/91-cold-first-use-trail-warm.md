# Iteration 91 — the cold first-use trail and marker warm

**Date:** 7 December 2026 · **Version:** `godot-alpha.11.14` · **Code:** `fe9687d` · **Stamp:** `builds/2026-12-07_0550_11.14/` · **No new tag**

This removes the **reproduced cold first-use class** that remained after 11.7's
golden-bud glyph fix, and the 17 s mark is clean in every stored final run. The
exact historical 17.0 s signature was not directly reproduced, including on an
11.7 control under the same dual-cache procedure; that limit is stated below.
It is a load-time warmup change only; gameplay, level design, content, copy and
the warmup veil are unchanged.

## The measurement that was missing

Deleting only Godot's shader cache was not a cold run. The AMD OpenGL driver
keeps its own pipeline cache in
`%LOCALAPPDATA%/AMD/OglCache`, and a later run of the 11.7 EXE under the
Godot-only procedure was still clean (max 16.67 ms). The first genuinely cold
11.14 run cleared **both** caches and reproduced the class:

- **128.96 ms** at `mossy_vines` (7.853 s), 241 draws, `process_ms` 13.95.
- The spike-frame capture looked straight up at the opening marker above Mossy.
- A second cold diagnostic, with the opening marker, Honey nest and shape
  signpost hidden, moved the stall to **150.00 ms** at `golden_bud` (18.309 s),
  exactly when `grove_trail` became visible on opening completion. This is a
  timing inference, not a capture of the 150 ms frame: the stored spike at
  17.907 s is 51.78 ms and shows the ground before completion.

The 11.14 warmup already drew every hidden node and the story-beat close views,
but `_warmup_points()` never included the opening marker, Honey's nest, the
shape signpost or the Grove trail pieces. Hidden nodes were made visible for
the sweep, yet the camera had no target that actually framed them.

## Fix

`godot/world/meadow.gd`, `_warmup_points()` now adds:

- `opening.marker.global_position`;
- `honey_nest.global_position`;
- `station.global_position` (the shape signpost/lesson station);
- every `Node3D` child of `grove_trail`.

The existing covered sweep renders each target from four angles for one frame
before control. No new emitter, material, effect or content was added.

## True-cold procedure

Before **each** run:

```bash
rm -rf "$APPDATA/Godot/app_userdata/Starlight Hollow/shader_cache"
find "$LOCALAPPDATA/AMD/OglCache" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/first_five.ps1 \
  -Exe build/windows-11.14-stallfix/StarlightHollow.exe \
  -Resolution 1920x1080 -TimeoutSeconds 330
```

The Radeon process held one 4 KiB `OglCache` entry open during cleanup; all
removable entries were deleted. The pre-fix and post-fix runs used the same
procedure, so the comparison is like-for-like. The game's own shader cache was
absent at every launch.

**11.7 control:** the stored 11.7 EXE was run under the same dual-cache cold
procedure. It reported **46/46, 0 failures, max 14.51 ms, 0 over budget**
(`diagnostic-11.7-dual-cache.json`); the historical 17.0 s frame did not
reproduce on it either. The exact original signature therefore remains
unreproduced; what is proven is that the reproduced 128.96/150.00 ms class is
gone and the final 17 s beat is clean.

## Three stored cold runs

Final binary, 1920×1080, full packaged route. All are **46/46 checks, 0
failures, 0 soft locks, 0 teleports, 0 input fallbacks**.

| Run | Max ms | p99 ms | p95 ms | Mean fps | Over 22.2 ms | 17 s beat |
|---|---:|---:|---:|---:|---:|---:|
| `cold-1.json` | 15.14 | 12.38 | 10.61 | 139.7 | **0** | below max |
| `cold-2.json` | 14.37 | 12.18 | 10.61 | 139.9 | **0** | below max |
| `cold-3.json` | 13.12 | 12.12 | 10.61 | 140.5 | **0** | **13.12 ms at 16.950 s** |

The reports are stored at `godot/build/qa/windows/cold-runs/cold-{1,2,3}.json`
and in the stamp. The pre-fix 128.96 ms diagnostic is
`diagnostic-prefix-driver-cache.json`; the 150 ms isolation report and its
17.907 s capture are `diagnostic-isolation-hide-trail.json` and
`diagnostic-isolation-spike.{json,png}`.

## Verification and limits

- Parse gate: **PASS — 138 scripts, 3 shaders, 0 broken**; `GODOT-RUN: PASS`.
- Full headless suite: **34 scripts, SUITE PASSED, exit 0**
  (`godot/build/qa/11.14-stallfix-suite/`).
- Windows export: **212,195,784 bytes**, `godot-alpha.11.14`; stamp in
  `builds/2026-12-07_0550_11.14/`.
- The exact historical 17.0 s timestamp did not reproduce as a single frame on
  11.14 or on the 11.7 control; the same first-use class surfaced at 7.85 s and
  18.31 s under true-cold conditions. The 17 s beat is covered by the third run
  at 13.12 ms, and no final cold run has a frame over the 22.2 ms budget.
- The route's `process_ms` monitor records 124–310 ms samples at first control
  and at the post-reload second pass while the frame delta stays 12.5–13.0 ms.
  These are not explained by a frame-level trace, so they are not claimed
  harmless; they are excluded from the frame-budget evidence.
- Automated evidence on one AMD Radeon machine only. No human, child,
  controller or touch review. Broad-hardware behaviour is still open.
- `godot-alpha.11.3` remains the last published tag; no tag was moved.
