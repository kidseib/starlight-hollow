# 548 — D1 double-fire fix, bench walk check, record numbers, full suite

23 December 2026. Branch `godot-development`, start HEAD `caad02b` (pulled, clean).
Code + guard commit `5c7dfee`. No art, scene, quest logic, prompt wording or perf
change; no export; no build stamp. `godot/VERSION` stays `godot-alpha.11.75`.

## Part A — D1: a live kept press is cleared when a later press fires a target

**Defect (547 audit D1).** `godot/player/explorer.gd:1193-1197`: when a pending
press landed on a target (`hit != null`), the code zapped it and cleared the reach
memory, but did not clear `zap_buffer`. If an earlier press had left a live kept
press (first press off-target), the buffer branch ran on the next tick and zapped
the same persistent target again.

**Fix.** In that hit branch, before `hit.zap()`: `zap_buffer = 0.0` (with a short
548 comment). Nothing else changed: same 0.30 s window, same `aim_blocked` rule,
same whisk meta gating, no repeat from a held press, same `ZapTarget.zap()`.

**Guard** `godot/tools/qa/qa_548_d1_double_zap.gd` (headless): on the Falls,
first person 2 m in front of Wick's bench, reticle down at the ground (off the
target), wait out reach memory, press E (off-target: leaves a live buffer), then
in the same frame aim at the bench target and press E again inside the window.
Counts `WickBench.activated` signals; checks one activation only, buffer spent,
no second activation on the next tick or after the window. Also checks a single
press on the now-earned persistent target activates once.

| run | tree | checks | failures | exit | log |
|---|---|---|---|---|---|
| red | `caad02b` | 13 | **4** | 1 | `build/qa/548-red/d1_guard.log` |
| green | `5c7dfee` | 13 | **0** | 0 (10 s) | `build/qa/548-green/d1_guard.log` |

Red failures: "the press spends the live buffer (buffer=0.267 s)"; "the next tick
adds no second activation (2)"; "one press pair gives exactly one activation after
the window (2)"; "the one activation is the first-time one [true, false]". Red log
lines: `P548 bench activated first_time=true n=1` then `first_time=false n=2`.

**Named probes on the final tree `5c7dfee`** (`build/qa/548-probes/summary.txt`):

| probe | mode | PASS | FAIL | exit |
|---|---|---|---|---|
| `qa_545_press_tolerance` | windowed `-Scenario` | 32 | 0 | 0 |
| `qa_491_3p_aim` (`aim_491`) | windowed `-Scenario` | 41 | 0 | 0 |
| `qa_238_secrets` (`finds`) | windowed `-Scenario` | 83 | 0 | 0 |
| `qa_429_hint_prompt` (`hint_prompt`) | headless | 19 | 0 | 0 |

Logs: `godot/build/qa/548-p-{press_tolerance,aim_491,finds}/`,
`build/qa/548-probes/hint_prompt.log`.

## Part B — bench walk-in reachability (`qa_falls_wheel_capture.gd:55`)

Ran windowed on `5c7dfee`: `qa.ps1 -Out build/qa/548-p-falls_wheel -Scenario
tools/qa/qa_falls_wheel_capture.gd` (47 s, exit 1). Log:
`godot/build/qa/548-p-falls_wheel/qa_falls_wheel_capture.log`.

- **Count: 54 checks, 16 failures** (38 PASS lines, 16 `ERROR: FAIL:` lines).
- **The walk checks PASS:**
  - `PASS: The player can walk from the Falls arrival to the mill landing`
  - `PASS: The player can walk from the mill landing to Wick's bench`
  - and then `PASS: The bench crank is visible from its ordinary approach`.
- So bench walk-in reachability now has a walk log: the child walks from the Falls
  arrival to the mill landing and from the landing to Wick's bench, and the crank
  is under the aim ray from the ordinary approach.
- The rest of this probe is red on the current tree: the bench zap chain fails
  ("The bench flips to WORKS*…", its line caption, its Codex page), then the wheel
  checks fail ("The counting wheel accepts paddle 1", "…paddle 2/3", "The counting
  wheel is repaired…", "The repaired mill fills its flume", "The repaired mill
  wheel turns"), "The Last Drop found line is captioned", the reload/rebuild/fresh
  boot bench checks, and "the probe reached its own end". This probe is not a suite
  entry and predates the 545/546 bench and click changes; **not fixed here** (this
  piece is evidence only). A single press on the bench works in headless (guard
  above, final check 13/0), so the red chain is probe-side or windowed-input
  specific, not diagnosed further here.

## Part C — full suite on the final clean tree

**SUITE PASSED** on commit `375038a` (clean tree), run 05:47:39 -> 06:19:17 UTC
(about 31.5 min), `qa.ps1 -Out build/qa/548-suite`; summary
`godot/build/qa/548-suite/suite-summary.txt`, console output
`build/qa/548-suite.out`. No tracked file was edited during the run; `git status`
was empty before the run and after it. The only commit between the code fix
`5c7dfee` and this suite is docs (record, handoff, state) plus the guard `.uid`.

- entries=98
- pass-lines=4624
- fail-lines=0
- exit=0
- commit=375038a2ed74985272a6b18e53428da4b74373a1
- tree=clean
- verdict=SUITE PASSED (`guard_fixture` ok as designed: exit=1 failures=2)

## Part D — false numbers corrected

In `docs/qa/546-bench-and-suite.md`:
- paddle-three clearance: **0.31 m** from the bench solid footprint to its pickup
  box and **0.26 m** from the crank target box to it (was 0.67 m).
- front stand: **0.06 m in plan** from the `FallsSteps` landing collider (box
  2.2 x 0.18 x 2.2 centred (0, y, 20.63)); the bench body is 0.86 m from it with no
  3D overlap (was "0.6 m from the foot of the mill steps").
- `tests/island_hours_smoke.gd:313` teleports the explorer 2 m in front of the
  bench, so it does not prove a walk; the walk check is
  `qa_falls_wheel_capture.gd:55` (Part B above).

In `docs/qa/545-cleanups.md`:
- run 2 also had `island_hours` red (289 PASS / 1 FAIL); runs 1 and 2 hold **44**
  and **86** entry logs, not 37 and 82.
- nearest corner at the 545 spot is **1.42** in the scan logs, not 1.32; the scan
  used a slightly larger 0.78 m half-width box, so the real solid corner is at
  least 1.42.
- there is no log of a walk to the bench ("the walk to the bench passes" removed;
  not proven without the Part B walk log, which now exists on `5c7dfee`).

In `MISSION_STATE.md` (545 entry):
- D26 `qa_540_prompt_order` green logs exist on `b681d0f` (`build/qa/545-d26`) and
  `1d55049` (`build/qa/545-d26b`); there is no log on `e8d5c9f` (or `0af356a`), so
  the "also on `e8d5c9f`" claim is removed. (The brief said the green was on
  `0af356a`; the log mtimes are 18:28 and 18:59 local, before `e8d5c9f` at 19:28
  and `0af356a` at 19:59, so the records now name the two trees that have logs.)
- `qa_545_press_tolerance` 32/0 is on `0af356a` (`545-fix5-qa_545_press_tolerance`,
  19:59 local; earlier green on `b681d0f`), not `1d55049`.
- nearest corner 1.42 (was 1.32); suite 2 had 86 entry logs and two failures
  (`hint_prompt` and `island_hours`).

## Not proven

- Bench walk-in reachability was checked by the probe's injected-walk path, not
  by a hand walk with mouse and keyboard.
- The red checks later in `qa_falls_wheel_capture` were not diagnosed or fixed.
- No hand test of the two-press timing; the guard injects `KEY_E`.
- No art, prompt wording, quest logic or perf number changed or measured. No
  export or build stamp in this piece.
