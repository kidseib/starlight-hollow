# 189 — the suite on the warm-key / cool-fill tree

Command, on the final tree, nothing else running:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/189-suite1
```

## Verdict

```
SUITE PASSED
exit code 0
```

| | |
|---|---|
| entries | **64**, every one logged |
| PASS lines | **3,022** |
| lines containing `FAIL` | **0** |
| wall clock | about **40 minutes** (16:41 to about 17:22; the run overlapped two look probes in its first minutes) |

The suite covers the light change through the existing art-style and hour checks
(`art_style_smoke` reads the environment of every zone; `island_hours_smoke`
walks all seven hours). No suite entry was added or changed for this pass; the
frame-cost probe `qa_189_light_cost.gd` is run by hand, not from the suite list.
