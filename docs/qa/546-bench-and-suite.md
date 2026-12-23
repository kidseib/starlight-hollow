# 546 — Wick's bench facing, the five parse-error scripts, full suite

23 December 2026. Branch `godot-development`, start HEAD `858850a`, code + stills commit
`86c7122`. No export, no build stamp. `godot/VERSION` unchanged (`godot-alpha.11.75`).

## Part A — Wick's bench crank faces the mill landing; bench clear of paddle three

**What 545 left open.** `tests/island_hours_smoke.gd` headless was 289 PASS / 1 FAIL:
"The bench crank is visible from its ordinary approach" (lines 313-317). That check
teleports the explorer 2.0 m in front of the bench (`bench + basis.z * 2 + 0.08`),
then aims the explorer's `aim` RayCast at `bench.target` and expects the ray to hit
it. `aim` is a child of the chase camera, so after the teleport the ray starts from
the camera boom the camera carried over from the arrival spot: (-1.24, 3.51, 24.89).

**Cause.** At the 545 spot (-3.9, 20.1) the bench stood 0.15 m from
`falls-paddle-three`'s pickup box (1.5 x 2.0 x 1.5 m about (-4.0, 1.165, 21.0)); the
bench's crank target box (1.6 x 1.65 x 1.0) overlapped it. The probe ray met
`falls-paddle-three/@StaticBody3D@5392` at 4.67 m instead of the bench target at
5.84 m. Separately, the 545 facing rule pointed the crank at the zone centre, away
from the walk-up from the mill landing, with Wick between the landing and the crank.

**Changed** (`godot/world/adventure/island_runtime.gd`, bench block only; same mesh,
same size, no new prop, no scene change):
- Facing: the crank (bench local +z) now points at the mill landing,
  `landmark + (0, 0, 7.9)` = world (0, 21.9): `rotation.y = atan2(landing.x - bench.x,
  landing.z - bench.z)` = 0.81 rad. Front stand (-1.16, 0.25, 20.79), on grass.
- Position: turning alone could not clear the pickup-box overlap (whatever the yaw),
  so the bench moved the smallest distance that does: 1.48 m, from (-3.9, 20.1) to
  (-2.6, 19.4); offset `Vector3(-3.9, 0, 6.1)` -> `Vector3(-2.6, 0, 5.4)` from the
  landmark, on the open grass east of the pool.
- Re-measured by script on the final code: ground 0.24; pool rim ratio 1.75 at the
  centre, 1.63 at the nearest footprint corner (pool ellipse 3.3 x 2.4 m about
  (-7.6, 16.6)); the solid footprint is 0.31 m from paddle-three's pickup box and
  the crank target box is 0.26 m from it (audit 547 remeasure, still clear, no
  overlap); 2.91 m from Wick. From 545's before-move spot (-5.65, 17.35) the bench
  is now 3.6 m away. Correction (piece 548): the earlier 0.67 m figure was wrong.

**Result.** `tests/island_hours_smoke.gd` headless on `86c7122`: **290 PASS, 0
failures, exit 0** (545 final tree: 289 / 1). The same script's windowed `-Scenario`
run is not its suite mode (34 unrelated failures in 545) and was not rerun for 546.

**Stills** (`docs/qa/546/stills/`, 1280x720, probe captures, all four viewed):
- `546-approach-third.png` — third person 4.0 m out on the walk-up line from the mill
  landing: child at the landing, bench ahead with the ALMOST sign and the spoked crank
  wheel on its right, mill wheel right, pool left behind the bench, paddle-three's
  "3" ring at the left edge.
- `546-approach-first.png` — same stand, first person: bench centre frame, ALMOST and
  the crank visible, mill wheel right, paddle-three's "3" ring left.
- `546-crank-third.png` — third person 2.0 m in front, reticle on the crank (the
  probe printed `crank_third_collider_is_target=true`): the chase camera when the
  child aims down at the bench top is a steep view from above; bench and crank in
  frame, reticle on the bench.
- `546-crank-first.png` — first person 2.0 m: bench fills the centre, ALMOST sign,
  the gold crank wheel right of the sign, reticle on the crank target.

## Part B — the five parse-error scripts on the final tree

Run headless with the suite's own flags on `86c7122` (logs `build/qa/546-pb/`):

| script | flags | exit | PASS | FAIL | note |
|---|---|---|---|---|---|
| `flicker` (`qa_458_flicker`) | headless | 0 | 63 | 0 | parses, passes |
| `guard_fixture` (`qa_360_fixture_unguarded`) | headless | 1 | 2 | 2 | fails loud by design: SCRIPT ERROR `get_path` on null, then `FAIL: the probe reached its own end` and `FAIL: the probe printed no engine SCRIPT ERROR` — the suite's guard_fixture condition (non-zero exit, failures >= 1, that FAIL line) is met, entry ok |
| `adventure` (`adventure_smoke`) | `--fixed-fps 60` | 0 | 140 | 0 | parses, passes |
| `quest` (`quest_smoke`) | `--fixed-fps 60` | 0 | 78 | 0 | parses, passes |
| `quest_campaign` (`quest_campaign_smoke`) | `--fixed-fps 60` | 0 | 214 | 0 | parses, passes |

No parse error on any of the five.

## Named probes rerun on `86c7122` (logs `build/qa/546-probes/`, `godot/build/qa/546-p-*`)

| probe | mode | PASS | FAIL | note |
|---|---|---|---|---|
| `qa_545_press_tolerance` | windowed `-Scenario` (its 545 mode) | 32 | 0 | headless gives 31 checks / 5 failures: its 0.24 s real-time press timing does not hold under the headless clock; it is a windowed guard and not a suite entry |
| `qa_545_title_start` | windowed `-Scenario` | 7 | 0 | |
| `qa_545_title_start` | headless | 7 | 0 | |
| `qa_491_3p_aim` (`aim_491`) | windowed `-Scenario` | 41 | 0 | |
| `qa_238_secrets` (`finds`) | windowed `-Scenario` | 83 | 0 | |
| `qa_429_hint_prompt` (`hint_prompt`) | headless | 19 | 0 | |
| `qa_540_prompt_order` | windowed `-Scenario` | 24 | 0 | headless it hangs after 12 checks in `_capture`: no renderer in headless; not a suite entry |

## Part C — full suite on the final clean tree

**SUITE PASSED** on commit `86c7122` (clean tree), run 04:44 -> 05:15 UTC (about 29 min),
`qa.ps1 -Out build/qa/546-suite`; summary `godot/build/qa/546-suite/suite-summary.txt`,
console output `build/qa/546-suite.out`. No tracked file was edited during the run.

- entries=98
- pass-lines=4624
- fail-lines=0
- exit=0
- commit=86c7122b3db65bd60205ceeb25c53fdbdc72bde5
- tree=clean
- verdict=SUITE PASSED (`guard_fixture` ok as designed: exit=1 failures=2)


## Not proven

- The bench spot was not walked by hand with mouse and keyboard after the move; the
  stills stand in for a look. `tests/island_hours_smoke.gd:313` teleports the explorer
  2 m in front of the bench before its ray check (`bench + basis.z * 2 + 0.08`), so it
  does not prove a walk. The walk check is `qa_falls_wheel_capture.gd:55` (`The player
  can walk from the mill landing to Wick's bench`); its piece 548 result is in
  `docs/548-d1-and-numbers.md` (`docs/qa/548-d1-and-numbers.md`).
- The crank-third still is a steep top-down view when the child aims down 2 m from
  the bench; not judged by hand for feel.
- The front stand (-1.16, 20.79) is 0.06 m in plan from the `FallsSteps` landing
  collider (box 2.2 x 0.18 x 2.2 centred (0, y, 20.63); the bench body is 0.86 m from
  it with no 3D overlap); not walked by hand. Walk-in reachability is not proven
  without the `qa_falls_wheel_capture` walk check. Correction (piece 548): the
  earlier 0.6 m from the mill steps and the "island_hours walk" claims were wrong.
- Headless `qa_545_press_tolerance` failures and the headless `qa_540_prompt_order`
  hang in `_capture` are pre-existing run-mode limits of those two probes, not
  changed here (no probe edits in 546).
- No art, prompt wording, quest logic or perf number changed or measured. No export
  or build stamp in this piece; a build piece needs this suite's result.
