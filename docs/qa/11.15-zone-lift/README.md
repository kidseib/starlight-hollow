# 11.15 — Falls/Cove zone lift evidence

Stored logs for the physical-learning conversions, the two post-star return
props and the warm-target guard. Commands were run from the repository root on
Windows with the portable 4.7.2 build.

| File | What it proves |
|---|---|
| `warmup_targets.log` | The marker, trail, Honey nest and signpost stay in `_warmup_points()`; **0 failure(s)** |
| `zone_lift.log` | Physical station bodies, the kept `cove-memory` row, star-gated keepsakes, resident relocation, one Story page per zap, reload persistence; **0 failure(s)** |
| `lesson_budget.log` | 29 stations (12 quiz, 17 physical), 18 staged puzzles (14 quiz); **0 failure(s)** |
| `capture-before.log` | The old answer-row build (`f29f765`) produced the before stills in `docs/screenshots/11.15-zone-lift/` |
| `capture-after.log` | The current tree produced the after stills, with both stars and both shards present |
| `parse_gate.log` | `PARSE-GATE: PASS - 142 scripts, 3 shaders, 0 broken` |
| `suite.log` | **36 scripts, 36 `ok`, `SUITE PASSED`, exit 0** on the final tree |
| `route-1.json`, `route-2.json`, `route-3.json` | Three packaged 1920×1080 first-five runs: **46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks** in each |

Route numbers, accepted as stored rather than cleaned up:

| Run | Mean fps | p95 | Worst | Frames over 22.2 ms | Result |
|---|---:|---:|---:|---:|---|
| 1 | 130.8 | 12.12 ms | 139.57 ms | 2, both `first_control` at 1.7/2.2 s | **PASS 46/46**; outlier did not repeat |
| 2 | 116.5 | 13.33 ms | 17.26 ms | **0** | **PASS 46/46** |
| 3 | 126.1 | 12.12 ms | 15.34 ms | **0** | **PASS 46/46** |


Build stamp: `builds/2026-12-07_0700_11.15/` — `StarlightHollow.exe`,
**195,943,000 bytes**, SHA-256
`7e8572ed66c9c0fdf2f5569f9efc2cadc75c9fb4ab564bd313228f7bc8408e32`,
version `godot-alpha.11.15`, built **2026-12-07 07:03 UTC**. No tag moved.

No still, JSON or log in this folder is hand-edited.
