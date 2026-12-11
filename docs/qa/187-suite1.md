# 187 — the suite on the fixed tree: green

Command, on `a1f8dab` + the `qa_third_person.gd` heading fix, nothing else
running:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/187-suite1
```

## Verdict

```
SUITE PASSED
exit code 0
```

| | |
|---|---|
| entries | **64**, every one `ok`, every one `0 failures` |
| PASS lines | **3,021** |
| lines containing `FAIL` | **0** |
| `third_person` | **45 checks, 0 failures, 27 s** |
| wall clock | about **16 minutes** (first entry log finished 13:55:26, runner exit 14:09:01) |

The probe that was red in 186 now reads, inside the suite:

```
LEDGE face frames=1 error=0.028 yaw=-0.35 at=(4.0, 0.0, 26.0)
QA qa_third_person: 45 check(s), 0 failure(s), 27 s
```

45 checks, not 36: the heading check is new, and the five that failed in 186
(lip catch plays grab, pull plays pull_up, lip catch rumbles, child ends on top,
ledge carries a zap target within reach) are in the 45 and pass.

Last three runner lines: `ok adventure (0 failures)`, `ok quest (0 failures)`,
`ok quest_campaign (0 failures)`, then `SUITE PASSED`.

Logs: `godot/build/qa/187-suite1/` (64 entry logs, no `.err`).
