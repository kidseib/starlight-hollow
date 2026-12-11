# 176 — control in 7.6 s, and the 11.44 story build

175 shipped the story but left two things unproven: its suite runs died with the
turn, and the child still waited 17.5 s for the controls. This piece finishes
both and cuts the build.

## The sweep

The first-view sweep was the whole cost: 11.3-14.6 s of it. It had already been
instrumented stage by stage, so the first job was to read the stages
(`PERF warm audio|ring|labels|...`) instead of guessing. The ring looked like the
culprit at 12.1 s, but cutting it from 90 poses to 6 saved 1.4 s. Turning off the
unhide saved 10.6 s in one step: the bill is the **first draw of the hidden props**
the sweep makes visible, not the number of camera poses.

So the sweep now unhides and draws only the props within 8 m of the spawn (8 of
905), keeps two close views plus the two nearest warm points (8 poses), and drops
the lesson/portal close-ups and the walk-in sweep. The cinematic's pre-control
beat is 4.8 s, with the cover lifting at 2.8-4.2 s. Measured: sweep 3,730 / 3,862
/ 3,810 ms, control 7,524 / 7,652 / 7,605 ms, probe 20/20 each run.

The trade, stated plainly: a prop farther than 8 m now compiles its pipeline on
the frame the child first sees it. That is the piece's allowed option ("warm only
what the camera can see at the start"), but it is a real risk and no probe
measured the first-sight cost.

## What the 175 suite runs actually did

The two runs were not dead: each wrote **all 64 entries**, **3,012 PASS lines**
and no `ERROR: FAIL` line. Each was red on one script, `opening_smoke`, with
`4 failure(s)`, because that test still asserted the cold open that 175 replaced.
The PowerShell summary line died with the killed turn, so the verdict is read
from the logs. Piece 176 updated the four assertions to the new opening; the same
test now reports `Opening smoke: 0 failure(s)`.

A later pair of attempts in 176 did hit `scripts is disabled on this system`
because they were launched with `-File` and no `-ExecutionPolicy Bypass`; those
produced no logs.

## Build

`godot/build/windows-11.44-story/` (eight flat files), Ally zip
`godot/build/StarlightHollow-ally-11.44.zip`, stills in `docs/qa/176-build/`.
Numbers in `docs/qa/176-build.md`.

## Left open

- The full suite verdict for this tree, and the independent audit's findings, are
  in `docs/qa/176-build.md`.
- Nobody has played the new opening with hands, a pad or a touch screen.
- The far-prop first-sight compile is unmeasured.
