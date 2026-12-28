# 647e — full suite on the 647c/647d tree (27e68a3)

Tree: main, branch `godot-development`, game code `27e68a3` (647d) on top of `cf5065e`
(docs-only audit commit that landed during the run, 16:46:49 UTC — no game file).
No VERSION bump, no export, no build. No game code and no probe changed this turn.

## 1. Run (`scripts/gate-647e.sh`, full 125-entry run, no -Fast)

- Command: `powershell … godot/tools/qa/windows/qa.ps1 -Out build/qa/647e-gate`
- Start 2026-12-28 16:41:05 UTC, end 17:27:43 UTC (46 min 38 s).
- `gate-summary.txt`: `entries=125`, `pass-lines=5157`, `fail-lines=1`, `exit=1`,
  `verdict=SUITE FAILED: 1 script(s)`. The summary's `commit=` is `cf5065e` (read by
  qa.ps1) and `tree=dirty` (the untracked `docs/qa/647e/` folder with this run's script
  existed before the run; `gate-status-before.txt` shows no tracked file changed).
- Console: `FAIL island_hours (exit=1 failures=1 error-lines=0)`, all other 124 entries
  `ok`. `guard_fixture` is `ok (expected loud crash: exit=1 failures=2)` as designed.
- `qa_third_person` in the suite launch: 54 checks, 0 failures, third 0.92 / first 0.96.
- The suite's `--import` rewrote 6 `godot/assets/models/*.import` files; restored with
  `git checkout -- godot/assets/models/` (same as the 647b run).

## 2. Red entry: `island_hours` (tests/island_hours_smoke.gd), 290 checks: 289 pass, 1 fail

FAIL: `The sleepy ending is visible from the ordinary approach` (smoke line 607).

The probe (lines 601-607) teleports the child to the Page Puff story stand (the game is in
third person by default, `explorer.gd` line 82), makes the camera current, then aims the
**private** `explorer.aim` RayCast3D by hand and forces an update:

```gdscript
explorer.aim.look_at(mossy_target.global_position, Vector3.UP)
explorer.aim.force_raycast_update()
_check(explorer.aim.get_collider() == mossy_target, "The sleepy ending is visible from the ordinary approach")
```

- Before 647c/647d (piece 491 code): in third person the game placed `aim` at the chase
  camera with a length of about 20 m (past head + 0.45 + 16). `look_at` re-pointed that
  ray and it reached the card 2.4 m away → green.
- After 647c/647d: in third person the game places `aim` at the child's head every
  physics tick (position and basis) with a length of 1 cm when the camera centre ray is
  not on a zap target. `look_at` changes the basis only; the length stays 1 cm → the
  ray cannot reach the card → `get_collider()` is null → red.

Reading: **the probe states the old camera-ray behaviour** (it treats the raw third-person
aim ray as a freely aimable camera ray with long reach). It is not evidence that the card
is unreachable in play: the card is an ordinary layer-2 ZapTarget 2.4 m in front of the
child; when the reticle dot is on it, the camera centre ray hits it and the shot ray from
her head is aimed at it (proven for the same class of target by qa_581_book 23/0 and the
647d hand check; not re-run on this card by hand this turn).
Per the user's rule no probe check was reworded. The probe and its checks are unchanged;
this waits for the user's ruling.

## 3. State

- Game code, probes, hud, camera, opening, save: untouched this turn.
- Tree after the run: the 6 `.import` files restored; `docs/qa/647e/` added (this record,
  script, logs: gate-summary, console, status-before/after, third_person, island_hours,
  guard_fixture).
- Nothing else is unproven beyond: the island_hours card was not hand-checked with the
  reticle on it; no packed build.
