# 11.16 QA evidence — 7 December 2026

Stamped build: `builds/2026-12-07_0256_11.16/`.
Binary: 196,516,848 bytes, SHA-256 `a212541d284fd6ca62795121d1bf7d22197d2ef52b8a9c940064bcdc5e1040cf`.

| File | Result |
|---|---|
| `suite.log` | **39/39 scripts PASS, exit 0**; `character_beats`, `lesson_conversion`, `lesson_budget`, `moving_targets` all 0 failures |
| `parse_gate.log` | **PASS — 148 scripts, 3 shaders, 0 broken** |
| `warmup_capture.log` | Windowed loading-veil pass: **character beat previews built = 1**, **153 clips decoded**, capture **0 failures** |
| `character_beats.log` | 7/7 smoke: **0 failures**, **247 injected mouse-look moves, 0 direct-look fallbacks** |
| `route-1.txt` / `.json` / `.log` | Packaged 1920×1080 first-five, **46/46 checks, 0 failures, 0 soft locks, 0 fallbacks**, 132.67 fps mean / 7.54 ms mean / 14.58 ms worst, **0 frames over 22.2 ms** |
| `route-2.txt` / `.json` / `.log` | Packaged 1920×1080 first-five, **46/46 checks, 0 failures, 0 soft locks, 0 fallbacks**, 134.40 fps mean / 7.44 ms mean / 14.38 ms worst, **0 frames over 22.2 ms** |

Before/after stills: `docs/screenshots/11.16-character/`.
Automated evidence only; no human, child, controller or touch review.
