# 188 — the suite on the reverted tree: green

Command, on `238f52d` + this piece's comment block and the new warm probe,
nothing else running:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/188-suite2
```

## Verdict

```
SUITE PASSED
exit code 0
```

| | |
|---|---|
| entries | **64**, all logs present |
| PASS lines | **3,022** (3,021 before this piece, +1 from `qa_188_words_warm`) |
| lines containing `FAIL` | **0** |
| wall clock | about **16 minutes** |

## Note on the first run

`build/qa/188-suite1` was started while the Words levers were still being
measured, and the world file was edited under it. It was stopped on purpose and
its results are **void**; `-Out build/qa/188-suite2` is the run on the final tree.
Two Godot runners were alive for a few minutes of that first window, so no timing
number from either run should be compared across the two.

## What the suite covers for this piece

Nothing in the game changed except one comment block in
`godot/world/adventure/island_runtime.gd`, so the suite is checking that the
reverted tree is the tree 187 proved. It is.
