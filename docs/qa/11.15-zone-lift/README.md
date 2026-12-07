# 11.15 — Falls/Cove zone lift evidence

Stored logs for the physical-learning conversions, the two post-star return
props and the warm-target guard. Commands were run from the repository root on
Windows with the portable 4.7.2 build.

| File | What it proves |
|---|---|
| `warmup_targets.log` | The marker, trail, Honey nest and signpost stay in `_warmup_points()`; **0 failure(s)** |
| `zone_lift.log` | Physical station bodies, the kept `cove-memory` row, both baked character clips, both pre-warmed models, star-gated keepsakes, resident relocation, one Story page per zap, reload persistence; **0 failure(s)** |
| `voice_library.log` | **783 shipped files / 586 referenced ids** decode; every referenced line, including both return beats, has a shipped clip; **0 missing** |
| `zone_lift_windowed.log` | Real renderer, real loading-veil handoff, **both keepsake previews actually built**, and both beats solved by walking into range, aiming the camera and pressing E; **0 failure(s)** |
| `lesson_budget.log` | 29 stations (12 quiz, 17 physical), 18 staged puzzles (14 quiz); **0 failure(s)** |
| `capture-before.log` | The old answer-row build (`f29f765`) produced the before stills in `docs/screenshots/11.15-zone-lift/` |
| `capture-after.log` | The current tree produced the after stills, with both stars and both shards present |
| `parse_gate.log` | `PARSE-GATE: PASS - 142 scripts, 3 shaders, 0 broken` |
| `suite.log` | **36 scripts, 36 `ok`, `SUITE PASSED`, exit 0** on the final tree |
| `route-1.json`, `route-2.json` | Two packaged 1920×1080 first-five runs on the final binary: **46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks** in both |
| `route-preaudit-1..3.*` | Three earlier packaged runs on the pre-audit binary, kept for history; one contains the 139.6 ms outlier |

Final binary route numbers, accepted as stored rather than cleaned up:

| Run | Mean fps | p95 | Worst | Frames over 22.2 ms | Result |
|---|---:|---:|---:|---:|---|
| 1 | 132.0 | 11.67 ms | 13.89 ms | **0** | **PASS 46/46** |
| 2 | 131.7 | 11.67 ms | 14.68 ms | **0** | **PASS 46/46** |

Pre-audit history: run 1 passed 46/46 with 2 frames over budget at
`first_control` (139.57 ms); runs 2 and 3 were clean. The final binary replaced
that build after the audit fixes and did not repeat the outlier.


Build stamp: `builds/2026-12-07_0737_11.15/` — `StarlightHollow.exe`,
**196,123,160 bytes**, SHA-256
`f248b625259acfe0faa64c8b1ddcc2b495ae7fe35cddf1a364840093d17895d9`,
version `godot-alpha.11.15`, built **2026-12-07 07:37 UTC**. No tag moved.

No still, JSON or log in this folder is hand-edited.
