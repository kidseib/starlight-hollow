# 186 — the full suite on `f58d37d`, run once to its exit

Command, on `godot-development` at `f58d37d`, nothing else running:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/185-suite1
```

(The folder is `185-suite1`: the run was started at the end of piece 185, its
turn ended, and it was still alive and advancing when piece 186 began. It was
left to finish rather than started again, and no probe, edit, still or
measurement was run while it did.)

## Verdict

```
SUITE FAILED: 1 script(s)
exit code 1
```

| | |
|---|---|
| entries | **63** |
| PASS lines | **2,752** |
| failing entries | **1** — `third_person` |
| failing checks | **5** of that probe's 36 |
| wall clock | **14 min 18 s** (first log 13:31:29, exit 13:45:47) |

## The failing probe: `third_person` (36 checks, 5 failures, 23 s)

```
ERROR: FAIL: the lip catch plays grab
ERROR: FAIL: the pull plays pull_up
ERROR: FAIL: the lip catch rumbles (2 -> 2)
ERROR: FAIL: the child ends on top (0.56 vs 3.19)
ERROR: FAIL: the ledge carries a zap target within reach
   at _scenario (res://tools/qa/qa_third_person.gd:178..192)
```

What the probe printed on the way there:

```
LEDGE walk1=true at=(3.0, 0.0, 32.0)
LEDGE walk2=true at=(4.0, 0.0, 29.0)
WALK3 i=0  at=(4.0, 0.0, 29.0) yaw=1.64 vel=2.85
WALK3 i=30 at=(1.0, 0.0, 28.0) yaw=-0.85 vel=2.55
WALK3 i=60 at=(3.0, 0.0, 26.0) yaw=-0.93 vel=6.80
LEDGE walk3 at=(4.0, 0.0, 26.0)
RETUNE ledge lip=3.19 above_stand=2.84 at=(4.0, 0.0, 26.0)
LEDGE at=(4.0, 0.0, 26.0) reach=false grab=0 yaw=-2.45
```

The walk to the grab stand went sideways twice and stopped at **(4.0, 0.0, 26.0)**,
about 2 m short of its target. At that spot `can_reach` is **false** because the
lip is 3.19 m up and the reach window needs the feet above 1.64 m, so the jump
that follows cannot catch. The five failures are one cause: no catch, no pull, no
rumble, no top, and no zap target within 3.5 m of where she stands.

**Not diagnosed and not fixed in this piece.** It may be the walk flakiness that
`north_walk` showed in 168, 173 and 174 (a leg that turns while it walks, so the
path curves), or a new obstruction; the apron body added in 184 covers x 1.62-3.43
and z 26.9-31.9 and does **not** cover (4.0, 26.0). Nothing was loosened or
skipped to make the suite pass.

## Everything else

62 of the 63 entries ended `0 failures`, including `movement`, `movement_feel`,
`slice`, `first_sixty`, `path_lanterns`, `wind_lift`, `zone_lift`, `north_walk`,
`story_flags`, `finale`, `adventure`, `quest` and `quest_campaign`. The final
lines of the runner were `ok story_flags`, `ok finale`, `ok adventure`, `ok quest`,
`ok quest_campaign`, then the failing verdict.

Logs: `godot/build/qa/185-suite1/` (63 entry logs, one `.err`).
