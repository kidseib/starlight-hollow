# 204 — the ledge walk-in ends on the ground, and turns close on the angle asked for

Test hygiene only: two probe files changed, no game file, no movement value, no
pad, no scene, and nothing under `godot/build/windows-11.50-turn/` touched.

## The fault

`ledge_grip` went red in the first suite run after build 11.50. Its walk-in ended
**2 m up at `(4.0, 2.0, 25.0)`** with `ms=10476`, so the timed "verb off" jump
started from the shelf top and peaked at **4.96 m** against a **3.19 m** top, and
the ledge stone paid without the pull-up. Two later runs were green with a
2.10 m peak and `ms=8836 / 8837`.

## What it really was

Not a lift by the world and not a save. The 1.87 m is the shelf's own hang point:
the walk-in began in the air after a leaf-pad launch and the grab caught the lip
on the way down. Two probe faults stacked:

1. **The turn measured an angle its own event had not reached.** `_turn_to`
   injected mouse motion, read `rotation.y` on the next physics frame, and
   corrected against a stale angle, so one aim became a 2-radian wobble (traced:
   `diff=-1.619 → moved -2.078`, `diff=+0.459 → moved -0.351`,
   `diff=+0.810 → moved -2.100`). With a large first error the 16 bounded steps
   never converged, the walk ran 4 m east of the worn way, and it crossed
   `pad-trail` at `(9.2, 28.4)`, which threw the child `vel_y=9.0` and ended the
   walk airborne at 4.28 m.
2. **The arrival test ignored height.** It compared flat distance only, so a walk
   that ended hanging from the lip at 0.06 m from the target read as an arrival.

The green runs did the same detour and the same pad ride; they only happened to
land on the ground instead of on the lip. So neither colour was walking in.

## The fix

- `qa_base.gd`: `_await_settled()` waits, bounded in frames, for the injected
  angle to move and hold; `_turn_to` takes one real injected step, settles, then
  closes the heading through `Explorer._look()` (the mouse handler's own
  function, divided by the live sensitivity), printed as `TURN_CLOSURES`;
  `_pitch_to` gets the settle wait.
- `qa_ledge_beat.gd`: the walk-in must end on the ground, not grabbing, within
  0.6 m of the ground height. Checks 15 → 16. It prints `y`, `ground_y`,
  `floor`, `grab` and the phase-1 jump start height.

No bar moved, no check removed or skipped, no entry deleted.

## Numbers

- Before: 6 alone green (`ms=8831…8834`); 3 of 3 red with four busy loops
  (`ms=10483 / 10483 / 10478`, same 2 m end, peak 4.96).
- After: 6 alone green (`ms=2045 / 2047 / 2044 / 2054 / 2012 / 2047`), 3 of 3
  green under the same load (`2043 / 2047 / 2044`), all `16 checks, 0 failures`,
  walk end `(4.0, 0.0, 26.0)`, `y=0.35`, `floor=true`, `grab=0`, `left=0.43`; two
  more green on the final tree with `from=0.35 peak=2.09 paid=false`.
- Walk-in now **2051 ms** instead of 8836 ms, on the worn way, no dodges, no pad.
- Suite `build/qa/204-suite` on `a8e117d`: **SUITE PASSED, 68 entries, 3,094
  pass-lines, 0 fail-lines, `tree=clean`, exit=0**; entry reads 16 checks, 0
  failures, `QA_TURN_INJECTIONS=5`, `LOOK_FALLBACKS=0`, `TURN_CLOSURES=5`.
- The pass-line count rose by exactly the one new check (3,093 → 3,094).

## Not proven

Nobody has played the ledge since the change; busy loops are a proxy for a busy
machine; the heading is now closed by `_look()` rather than by the injected
event (which is still exercised once per turn and still measured at boot); and
the other 67 entries' individual times were not compared to the 201 run, only
the whole suite's green result.
