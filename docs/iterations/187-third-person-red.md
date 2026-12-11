# 187 — why `third_person` went red, and the fix

## The question: old or new

`qa_third_person.gd` run alone, headless, with each commit's own probe and its
own `island_runtime.gd`, `ledge_shelf.gd`, `landmark_art.gd` and `content.json`
checked out (`git checkout <commit> -- <files>`), one run each:

| Commit | What it carries | Result | Where the walk stopped |
|---|---|---|---|
| `e9558b8` | build 11.47, before 184 | **44 checks, 0 failures (green)** | `walk3 at=(5.0, 0.0, 25.0)`, `LEDGE at=(4.0, 0.0, 25.0) reach=true yaw=-1.80` |
| `7e593c8` | 184 apron body in, ledge still grey | **36 checks, 5 failures (red)** | `walk3 at=(4.0, 0.0, 26.0)`, `reach=false yaw=-2.45` |
| `f58d37d` | 185 ledge re-stone with `LedgeRockBand` | **36 checks, 5 failures (red)**, identical numbers | `walk3 at=(4.0, 0.0, 26.0)`, `reach=false yaw=-2.45` |

So it is **new**, and it arrived with **184's apron body**, not with 185's ledge.
`7e593c8` and `f58d37d` fail with the same position, the same `reach=false` and
the same yaw, so the rock band and the stone colours changed nothing here.

## What actually happens at that spot

The walk-in is `_walk_to(4.2, 32.2)` then `_walk_to(4.2, 28.6)` then a third
loop that holds forward and re-aims at `(4.2, 25.4)` until it is within **0.8 m**.
On the red commits that loop ends at `(4.0, 0.0, 26.0)` — 0.63 m from the target,
so the loop is happy — and on `e9558b8` it ends at `(4.0, 0.0, 25.0)`, 0.4 m away
and 0.6 m further north. The apron's 54 slab bodies (x 1.62-3.43, z 26.9-31.9,
each 7 cm thick with a 5 cm lip over the terrain) deflect the leg while it is
still turning, so it ends further south. At `z = 26.0` the standing reach window
is not met, `can_reach` reads false, and the press that follows was taken while
she was still **2.45 rad** off the shelf — so the jump went sideways and the four
following checks went down with it.

The ledge is still reachable: with the heading settled, the same stand
`(4.0, 0.0, 26.0)` catches the lip and finishes on top in every run below. This
is a probe defect, not a game defect.

## The fix

`qa_third_person.gd`, before the press, replaces the single silent
`await _turn_to(...)` with a deterministic turn through the game's own look path:

```gdscript
for attempt in 8:
    var diff := wrapf(_yaw_to(lip_point) - ex.rotation.y, -PI, PI)
    heading_error = absf(diff)
    if heading_error <= 0.03:
        break
    ex._look(Vector2(-diff / maxf(ex.sensitivity, 0.0001), 0.0))
    await physics_frame
print("LEDGE face frames=%d error=%.3f yaw=%.2f at=%s" % ...)
_check(heading_error < 0.12, "the child faces the lip before the press (%.2f rad)" % heading_error)
```

Why this and not a longer timeout: `_turn_to` gives up silently once its 16
frames are spent, and its injected-mouse loop can oscillate — measured over six
attempts it read **2.19, 2.02, 2.36, 0.57, 0.21, 0.03 rad**. `_look` divides the
wanted angle by the live sensitivity, so the heading is one deterministic step.
This is 174's rule for the walk legs (no action while the turn is unsettled)
applied to the turn before the press.

A check was **added**, not removed or loosened: the heading is now asserted
before the jump, so a future failure names the heading instead of hiding behind
the catch.

## Five runs in a row

`third_person` alone, headless, on `a1f8dab` + this fix:

| Run | Heading frames | Heading error | Result |
|---|---|---|---|
| 1 | 1 | 0.028 rad | **45 checks, 0 failures, 27 s** |
| 2 | 1 | 0.028 | **45 checks, 0 failures, 27 s** |
| 3 | 1 | 0.028 | **45 checks, 0 failures, 27 s** |
| 4 | 1 | 0.028 | **45 checks, 0 failures, 27 s** |
| 5 | 1 | 0.028 | **45 checks, 0 failures, 27 s** |

All five read `LEDGE face frames=1 error=0.028 yaw=-0.35 at=(4.0, 0.0, 26.0)`,
byte-identical, and all five include the five checks that used to fail: lip catch
plays grab, pull plays pull_up, lip catch rumbles, child ends on top, ledge
carries a zap target within reach.

## Still not proven

- The apron's slab bodies do change the walk line near the shelf: it deflects a
  leg that is still turning, and that is what moved the stand 0.6 m south. I did
  **not** measure a straight child-driven walk north over the apron; whether a
  hand on the keyboard feels a 5 cm lip there is unknown.
- One machine; five runs is not thirty.
- Nothing about the game changed in this piece: no world file, no art, no build.

## The suite on the fixed tree

`qa.ps1 -Out build/qa/187-suite1`, one run: **`SUITE PASSED`, exit code 0**,
**64 entries, every one `0 failures`, 3,021 PASS lines, 0 lines containing
`FAIL`**, about 16 minutes. Inside it `third_person` reads **45 checks, 0
failures, 27 s** with `LEDGE face frames=1 error=0.028 yaw=-0.35`. Verdict and
counts: `docs/qa/187-suite1.md`.
