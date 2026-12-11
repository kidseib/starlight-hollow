# 191 — the suite on the market and bridge tree

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/191-suite2
```

## Verdict

```
SUITE PASSED
exit code 0
```

| | |
|---|---|
| entries | **64** |
| PASS lines | **3,022** |
| lines containing `FAIL` | **0** |

An earlier `build/qa/191-suite1` was started while the market code was still
being changed (the bell was removed after it started) and was stopped on purpose;
its results are void. `191-suite2` is the run on the final tree, at `e060ead`.

No suite entry, probe or metric was changed by this piece. The new probe
`godot/tools/qa/qa_191_places.gd` is hand-run and is not in the suite list.
